# Full review fixes and version 1.0.2

Date: 2026-12-14. Version 1.0.2 (build 1).

A second full review read version 1.0.1 (the build on the App Store) end to end: the core package with all nine drivers, the shared app code, both apps, both widget extensions, the string catalogs, the privacy manifests, the legal text and the docs. It found 1 high, 7 medium, 21 low and 6 docs items. This round fixes every finding that does not need a camera in hand, and bumps `MARKETING_VERSION` to 1.0.2 with `CURRENT_PROJECT_VERSION` back at 1 (a new marketing version restarts the build number).

Outcomes: **33 fixed** (M1 also needs a device check; L20 and L21 each keep one part as it is, on purpose) and **2 left for a device check** with no code change (M3, M4). The three items still open from October (C11, C24, A12) stay open.

The package tests grew from 202 to 210 and pass on Swift 6.1 (Linux). The Core Bluetooth and Keychain files and everything in `Apps/` compile only with Xcode.

## High

| ID | Outcome |
|---|---|
| H1 | Fixed. A GoPro timelapse waited `interval + 5 s` after every frame for a *ready* notification that only Sony sends, so it ran slow, counted every frame as an overrun, and blocked the shutter after Stop. `ShotScript` now has `reportsReady` (true for Sony only), the sequencer waits for *ready* only then, and Stop ends a ready wait as it ends a bulb hold. `ShotScript.swift`, `SonyDriver.swift`, `ShotSequencer.swift`, `Intervalometer.swift`, new `TimelapseReadyWaitTests.swift` |

## Medium

| ID | Outcome |
|---|---|
| M1 | Fixed, needs a device check. When Bluetooth leaves *poweredOn*, the central now also reports a drop for a transport that was waiting on the system's reconnect, so the session connects again when the radio returns. After a reset the cached peripherals are discarded, and a transport adopts the fresh peripheral object. `CoreBluetoothCentral.swift`, `CoreBluetoothTransport.swift` |
| M2 | Fixed. A camera this device has never paired (a restored backup, a new phone, a removed bond) raises the new `GATTError.unknownPeripheral`, and the app says "This device has no pairing for this camera. Forget the camera and pair it again." instead of "The camera disconnected". The saved list still travels with a backup; the privacy policy now says so. `GATT.swift`, `CoreBluetoothCentral.swift`, `FakeCamera.swift`, `CameraSession.swift`, `AppModel.swift` |
| M3 | Open, needs a device. Whether LUMIX and THETA bodies (no bond) still reconnect after their Bluetooth address changes can only be seen on hardware. A find-by-name fallback waits for that result. |
| M4 | Open, needs a device. Whether the GoPro keep-alive holds the camera awake, and whether the preset should be sent only once, waits for a GoPro. |
| M5 | Fixed. The Live Activity uses the 60 s stale rule only while fixes are flowing (geotag state *tagging*), with a margin of two push intervals. In every other state it uses the idle rule, so the shutter button stays. `ActivityPlanner.swift`, `LiveActivityController.swift`, `AppModel.swift` |
| M6 | Fixed. All four `PrivacyInfo.xcprivacy` files declare `NSPrivacyAccessedAPICategoryUserDefaults` with reasons `CA92.1` and `1C8F.1`. |
| M7 | Fixed. The draft banners are gone, contact goes through <https://xdqin.com/contact/>, and the governing law is the law of the place where the developer resides (the maintainer's choice). The policy now says that tracks and the saved camera list are part of a device backup, and that pairing keys in the Keychain can outlive deleting the app. To back the second statement up, the first launch after an install now clears pairing keys left by an earlier install. `privacy-policy.md`, `user-agreement.md`, `Secrets.swift`, `Records.swift` |

## Low

| ID | Outcome |
|---|---|
| L1 | Fixed. LUMIX waits for the ready notifications only in a geotag session and only for the characteristics the body has. `LumixDriver.swift` |
| L2 | Fixed. LUMIX has its own hint: "Turn on Location Logging in the camera's Bluetooth menu". `BrandText.swift` |
| L3 | Fixed for THETA: a name of eight digits is matched only on a connectable advertisement. The Ricoh GR match on "PENTAX" stays: it follows furble's match for bodies that advertise under that name. `ThetaDriver.swift` |
| L4 | Fixed. Service discovery counts the callbacks it is owed, so a late callback from an earlier discovery cannot finish a new one, and a read that timed out gives up its place in the queue. `CoreBluetoothTransport.swift` |
| L5 | Fixed. When registration ends in *reconnecting*, the 60 s out-of-range window starts again. `CameraSession.swift` |
| L6 | Fixed. A Fujifilm push that is skipped because its time stamp is not newer throws `CameraError.locationUnchanged`, and the streamer does not count it. `CameraDriver.swift`, `FujifilmDriver.swift`, `GeoTagStreamer.swift` |
| L7 | Fixed. When geotagging fails mid-session the driver's location link is released too. `GeoTagStreamer.swift` |
| L8 | Fixed. Both timelapse sheets say to keep xGRC open, and on iPhone the Live Activity is marked stale when the app leaves the screen with a timelapse running and no geotagging to keep it alive. Both `IntervalometerView.swift`, `AppModel.swift`, `LiveActivityController.swift` |
| L9 | Fixed. `nextFrameAt` keeps fractions of a second. `Intervalometer.swift` |
| L10 | Fixed. `install` checks after its awaits that it is still the current session, and cleans up the timer and track if it was overtaken. `SessionCoordinator.swift` |
| L11 | Fixed. Pairing a camera again deletes the Keychain identity of the record it replaces. `SessionCoordinator.swift` |
| L12 | Fixed. The Bluetooth transcript holds 2,000 entries instead of 20,000, and a scan logs each peripheral once. `Transcript.swift`, `SessionCoordinator.swift` |
| L13 | Fixed. The track being recorded cannot be deleted: on iPhone and iPad its row has no delete, and on the watch its detail page shows *Recording* in place of *Delete*. Both `TracksView.swift` |
| L14 | Fixed. Track summaries are cached by file and modification date (`TrackSummaryCache`). `TrackSummary.swift`, both `TracksView.swift` |
| L15 | Fixed. The watch pairing steps are localized. Watch `AddCameraView.swift` |
| L16 | Fixed. The fallback title, the duration units (`SettingText.duration`) and the VoiceOver frame label ("Frame 3 of 10") are localized. `SettingText.swift`, both `IntervalometerView.swift`, watch `SettingsView.swift`, watch `SessionView.swift` |
| L17 | Fixed. Every language has both phrases for *Shoot* in the live key's string set, and the stale key is gone. `AppShortcuts.xcstrings` |
| L18 | Fixed. On iPad the in-app text says "this iPad". `BrandText.swift`, iOS `AddCameraView.swift` |
| L19 | Fixed. The button is called *Open Settings*. iOS `SettingsView.swift` |
| L20 | Half fixed. The shared defaults are built once. Writing `AppleLanguages` at launch stays: it is how the permission prompts and Siri phrases follow the language chosen in the app, and it is noted in the [localization doc](10-21-26_localization-03.md). `AppLanguage.swift` |
| L21 | Half fixed. `ITSAppUsesNonExemptEncryption` is `false` for both apps (the code contains no encryption of its own). The author name on earlier public commits is not rewritten: that would change the history of a published repository. `project.yml` |

## Docs

| ID | Outcome |
|---|---|
| D1 | Fixed. The README status describes the released app, and the unexplained reference to another project is gone. |
| D2 | Fixed. The product spec's out-of-scope list and brand count match the support matrix, and the transcript promise is removed. |
| D3 | Fixed. The architecture doc covers the three later drivers, the *ready* rule of H1 and the acknowledgement table, and no longer points to `docs/support/`. |
| D4 | Fixed. The phased plan opens with what actually happened: released without the full device pass. |
| D5 | Fixed. The 1.0.1 copy written on 2026-11-05 ([write-up](11-05-26_app-store-copy-1.0.1-01.md)) had never been merged; it comes in with this round, and What's New for 1.0.2 is added in every language. The open list is current. The demo video link and the *TESTED ON* line are still the maintainer's to fill. The count of files was right: ten translated files carry twelve localizations, because the Chinese and the Spanish file each hold two. |
| D6 | Fixed. The README has a *Contributing* section: a contribution is licensed under GPLv3 or later, and the contributor agrees that the maintainer may also distribute it in xGRC through Apple's App Store. |

## Still needs a device

Nothing here was run on a camera. Check these on hardware, on top of the lists in [10-19-26_full-project-review-fixes-01.md](10-19-26_full-project-review-fixes-01.md) and the two `11-03-26` docs:

1. **M1**: with a session waiting for the camera, turn Bluetooth off and on. The session should connect again by itself.
2. **M2**: remove the camera's bond in the system Bluetooth settings, then start a session. The app should say the pairing is missing, not that the camera disconnected.
3. **H1**: run a GoPro timelapse at 10 s. Frames should be 10 s apart with no overruns, and the shutter should answer right after Stop.
4. **L17**: after the build, ask Siri for *Shoot* with both phrases in a language other than English.
5. **M3, M4** when a LUMIX, THETA or GoPro body is on hand.
6. **C11, C24, A12** from October, unchanged.
