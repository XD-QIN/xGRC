# Codex review fixes (2026-12-29)

An outside review of `main` at 24a312f (1.0.2) reported 16 findings, XR-01 to XR-16: 5 high, 10 medium, 1 low. It came with 14 regression tests that fail on that revision. This round checked every finding against the code, confirmed all 16, and fixed them. The version stays 1.0.2 (build 1); the maintainer bumps it when the next release is cut.

The review's 14 tests are in `Tests/SessionKitTests/ReviewRegressionTests.swift`, unchanged. `ReviewFollowUpTests.swift` adds 20 tests for the other cases each finding's "fix and verify" note asks for. With them the package suite has 244 tests, up from 210, and it passes on Swift 6.1 (Linux), in parallel and serially. Two existing tests changed with the behaviour: the GoPro refusal now arrives as `shutterRejected`, and the keep-alive test counts the no-fix warning's timer as a third sleeper. Code that only Xcode compiles (the Core Bluetooth transport and everything in `Apps/`) is checked by building both schemes.

## Shutter safety (P1)

| Finding | What was wrong | Fix |
|---|---|---|
| XR-01 Reconnect during a bulb frame | A link loss left the frame holding. At its deadline the frame's close went out on the new link, and on a camera that had power-cycled that press opened a new exposure. The successful write also cleared `bulbMayBeOpen`, so the reconnect skipped its own check. | `linkLost()` bumps a link epoch, wakes the frame's hold and ends any *ready* wait. A frame from before the drop sends nothing more and leaves `bulbMayBeOpen` set. The reconnect alone closes the bulb, and on Sony it checks the camera's answer. A frame queued before the drop does not run. |
| XR-02 Timelapse during a manual bulb | A frame's full press closed the open bulb, and the bulb's own timer then opened another one. | `ShotSequencer.isShutterBusy` covers an open or opening bulb, a countdown, a failed close, a reconnect still to close a bulb, and a late bulb ack still awaited. Frames return `.failed(.shutterHeld)` while it is true, checked when queued and again when run. `startIntervalometer` throws `SessionError.shutterHeld`. Both apps disable Start and the Intervalometer button while a bulb or countdown runs. |
| XR-03 Failed close shown as success | A refused close republished the opening's acknowledged result, and the intent said "Bulb closed" as soon as the close was queued. | A close that does not go out sets the `bulbCloseFailed` hint and shows the close's failure. The hint stays until a close goes out. While it shows, the next tap or Shoot tries the close again, and shots and frames wait. Nothing retries by itself, because on a toggling camera a close that did arrive would make a second one open the shutter. The Shoot intent waits for the close and returns `.bulbCloseFailed` when it failed. A bulb frame whose close fails sets the same state. |
| XR-04 iOS sheet's 2 s exposure not sent | The stepper showed 2 s without writing it into the plan. | Start sends `plan.exposureSeconds ?? 2` when *Set shutter-open time* is on. |
| XR-05 Early event confirms the next shot | One event mark covered the half-press and the full press, so a *shutter active* event during focus satisfied the shutter wait. | `run()` takes a second mark just before the firing write. Shutter and ready acks, late-ack watching and the late-bulb checks count only from that mark. Focus still counts from the list's start. |

## Medium (P2)

| Finding | Fix |
|---|---|
| XR-06 Late GPS write undoes Stop | `GeoTagStreamer` has an epoch, bumped by start, stop, failure and link loss. After `updateLocation` returns, a push changes nothing unless the epoch is unchanged. |
| XR-07 Shot placed at a later fix | The sequencer publishes `pressTimes()`: one date per shot counted as sent, taken when its firing write went out. It is published when the outcome is known, and a late confirmation adds none. `TrackStore` keeps the session's recent fixes and places a shot at the last fix taken at or before the press, still within 120 s. A fix taken after the press never places it. |
| XR-08 No-fix warning needs traffic | A timer is armed at start and after each accepted fix, and turns the page to *No fix* after `noFixWarning`. Stop and failure cancel it. Paused and failed states are kept. |
| XR-09 Ricoh gets two packets 1 s apart | `push()` refuses a push-model send within the brand's `minimumInterval` from every path. The schedule's tick then waits until the gap has passed and sends then. A reconnect inside the gap waits for that tick. |
| XR-10 Mode switch skips GoPro and THETA setup | Both drivers record whether the setup went out on this connection. Leaving the remote clears it. The first shot without it loads the Photo preset (GoPro) or sets still mode (THETA) before its press, once. A GoPro that refuses the preset (any answer to `3E` except success) fails the shot before its press with `CameraError.rejected`. If no answer comes within 1 s, the shot goes ahead. |
| XR-11 GoPro refusal becomes a timeout | Any Set Shutter status except success is `CameraEvent.shutterRejected`. The shutter wait ends on it at once, and the shot is `.failed(.rejected)`: not sent, not confirmed, and counted towards the intervalometer's three-failure stop. |
| XR-12 Focus each frame ignored for bulb frames | A bulb frame with focus runs the half-press and its focus wait before the latch, as a gesture bulb does. Clean-up already released focus. |
| XR-13 "Until stopped" reloads as 100 frames | `IntervalometerPlan` writes `frames` and `exposureSeconds` as `null` when unset. A plan without `frames` reads as unlimited, because the old encoder left the key out only for unlimited plans. |
| XR-14 End session keeps a failed camera | With no session, End session clears a camera still shown after a failed connect, or after a session that ended by itself, along with the saved restore flags. With nothing shown it is a no-op that touches no settings. Forget does the same for the shown camera. The iOS idle timer also turns off on a failed link. |
| XR-15 Discovery errors look like a firmware change | `didDiscoverCharacteristicsFor` counts its callbacks per service, so a late answer to an older request is ignored. An error fails the discovery with a transport error. The reconnect retries it instead of reporting `firmwareChanged`. |

## Low (P3)

XR-16, a stale plan when the sheet opens again: after a successful start, `AppModel` stores the plan in `settings.intervalometer`, which both sheets read.

## New user-facing text

Three strings, with drafts for every language, which need native review like the rest:

- "A bulb or release delay is running. Close or cancel it first." (timelapse or intent refused)
- "The bulb did not close. Tap to try again, or close it on the camera." (shutter hint)
- "The bulb did not close. Check the camera: the shutter may still be open." (Shoot intent)

A rejected command reuses "The camera refused the command. Check that it is not in playback or a menu."

## Still to check on hardware

- Sony: a manual and a timed bulb closed after a short drop, after a power cycle, and after a close refused with Bluetooth Rmt Ctrl off. Check the physical shutter, not only the app.
- GoPro: the Photo preset after a switch from Geotag only, a refused shutter (camera busy), and whether the camera answers Load Preset Group at all.
- THETA: still mode after a switch from Geotag only.
- Ricoh: no two GPS packets within 10 s.
- iOS and watchOS: reopen the timelapse sheet after a run, before and after a relaunch; End session after a failed connect lets the screen sleep.
