import BLEKit
@testable import CameraKit
import Foundation
import LocationKit
import Persistence
@testable import SessionKit
import Testing

/// The other half of each 2026-12-29 review fix: the cases the review's
/// "fix and verify" notes name beside the failing case in
/// `ReviewRegressionTests`.
@Suite("Review follow-up cases")
struct ReviewFollowUpTests {
    let clock = ManualClock()

    private func sony(bulb: Bool = true) async throws -> (FakeCamera, SonyDriver, ShotSequencer<ManualClock>) {
        var behavior = FakeCamera.Behavior.instant
        behavior.bulbMode = bulb
        let camera = FakeCamera(behavior: behavior)
        let driver = SonyDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        return (camera, driver, sequencer)
    }

    // MARK: XR-01

    @Test("A bulb frame whose camera stayed open across a link drop is closed once, by the reconnect")
    func linkDropDuringBulbFrameCameraStayedOpen() async throws {
        let (camera, driver, sequencer) = try await sony()
        let frame = Task { await sequencer.frame(focus: false, exposure: .seconds(60), readyTimeout: nil) }
        try #require(await eventually { await camera.isBulbOpen && clock.sleeperCount == 1 })
        await settle()
        await camera.dropLink()
        await sequencer.linkLost()
        // The hold ends at once; the frame leaves the close to the reconnect.
        #expect(await value(of: frame, within: .seconds(2)) == .unconfirmed(.linkLost))
        await camera.restoreLink()
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        await sequencer.linkRestored()
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        // The old deadline passes with nothing more sent.
        let closes = await camera.commands().filter { $0 == Sony.Command.fullDown }.count
        await clock.advance(by: .seconds(64))
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        #expect(await camera.commands().filter { $0 == Sony.Command.fullDown }.count == closes)
        await sequencer.stop()
    }

    // MARK: XR-02

    @Test("A timelapse cannot start over a manual bulb; the bulb's own close and the frames after it still work")
    func timelapseRefusedDuringManualBulb() async throws {
        let (camera, _, sequencer) = try await sony()
        var config = SequencerConfiguration()
        config.bulbDuration = .seconds(60)
        await sequencer.setConfiguration(config)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        #expect(await sequencer.isShutterBusy)
        #expect(await sequencer.frame(focus: false, exposure: nil, readyTimeout: nil) == .failed(.shutterHeld))
        // The user closes the bulb; the camera is closed and frames run again.
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        #expect(await sequencer.isShutterBusy == false)
        let frame = await sequencer.frame(focus: false, exposure: nil, readyTimeout: nil)
        #expect(frame.wasSent)
        await sequencer.stop()
    }

    // MARK: XR-03

    @Test("After a refused close the next tap closes the bulb, and the hint goes")
    func refusedCloseThenRetry() async throws {
        let (camera, _, sequencer) = try await sony()
        var config = SequencerConfiguration()
        config.bulbDuration = .seconds(60)
        await sequencer.setConfiguration(config)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        var behavior = await camera.behavior
        behavior.remoteControlOff = true
        await camera.setBehavior(behavior)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        #expect(await sequencer.currentSnapshot().hint == .bulbCloseFailed)
        #expect(await sequencer.bulbCloseFailed)
        // No shot or frame goes out over it.
        #expect(await sequencer.frame(focus: false, exposure: nil, readyTimeout: nil) == .failed(.shutterHeld))
        behavior.remoteControlOff = false
        await camera.setBehavior(behavior)
        await sequencer.handle(.touchDown)
        await sequencer.handle(.touchUp)
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        #expect(await sequencer.currentSnapshot().hint == nil)
        #expect(await sequencer.bulbCloseFailed == false)
        await sequencer.stop()
    }

    @Test("A normal bulb close shows the opening's result and no hint")
    func normalCloseShowsOpening() async throws {
        let (camera, _, sequencer) = try await sony()
        var config = SequencerConfiguration()
        config.bulbDuration = .seconds(60)
        await sequencer.setConfiguration(config)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        let snapshot = await sequencer.currentSnapshot()
        #expect(snapshot.hint == nil)
        if case .result(.acknowledged) = snapshot.phase {} else { Issue.record("expected the opening's result, got \(snapshot.phase)") }
        await sequencer.stop()
    }

    // MARK: XR-05

    @Test("A shutter ack that comes while the full press is going out still counts")
    func ackDuringPressCounts() async throws {
        let (camera, _, sequencer) = try await sony(bulb: false)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        #expect(await camera.commands().contains(Sony.Command.fullDown))
        #expect(await sequencer.currentSnapshot().confirmed == 1)
        await sequencer.stop()
    }

    // MARK: XR-07

    @Test("A shot pressed before the first fix gets no position from a later one")
    func shotBeforeFirstFix() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = TrackStore(directory: directory)
        let start = Date()
        await store.begin(startedAt: start)
        try await store.append(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4,
                                      timestamp: start.addingTimeInterval(5)))
        try await store.markShot(at: start.addingTimeInterval(2))
        try await store.markShot(at: start.addingTimeInterval(6))
        try await store.append(GeoFix(latitude: 35.001, longitude: 139, horizontalAccuracy: 4,
                                      timestamp: start.addingTimeInterval(8)))
        // Pressed at 7, confirmed after the fix of 8: placed at the fix of 5.
        try await store.markShot(at: start.addingTimeInterval(7))
        let track = try #require(await store.current())
        let shots = try await store.points(of: track).filter(\.isShot)
        #expect(shots.map(\.fix.latitude) == [35, 35])
        await store.finish()
    }

    @Test("Each sent shot publishes its press time once; a late confirmation adds none")
    func oneEventPerShot() async throws {
        let camera = FakeCamera(behavior: .init(focusAckDelay: .zero, shutterAckDelay: nil))
        let driver = SonyDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        let presses = sequencer.pressTimes()
        let before = Date()
        await sequencer.handle(.shoot)
        try #require(await eventually { await camera.commands().contains(Sony.Command.fullDown) })
        await settle()
        await clock.advance(by: .seconds(4))
        await awaitIdle(sequencer)
        #expect(await sequencer.currentSnapshot().lastResult == .unconfirmed(.shutterTimedOut))
        // The late ack upgrades the shot; no second press time.
        await camera.notify(Sony.Status.shutterActive)
        try #require(await eventually { await sequencer.currentSnapshot().confirmed == 1 })
        await sequencer.stop()
        var times: [Date] = []
        for await time in presses { times.append(time) }
        #expect(times.count == 1)
        #expect(times.allSatisfy { $0 >= before })
    }

    // MARK: XR-06

    @Test("A restart right after a Stop that overtook a write starts afresh")
    func restartAfterStopDuringWrite() async throws {
        let camera = SimulatedPeripheral.ricoh()
        let driver = RicohDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let source = SimulatedLocationSource(interval: nil)
        let streamer = GeoTagStreamer(driver: driver, source: source, clock: clock)
        let gate = AsyncStream<Void>.makeStream()
        await camera.setResponder { write, _ in
            guard write.characteristic == Ricoh.gpsInformation else { return }
            for await _ in gate.stream { break }
        }
        try #require(await streamer.start() == .waitingForFix)
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        try #require(await eventually { await camera.writes(to: Ricoh.gpsInformation).count == 1 })
        await streamer.stop()
        gate.continuation.finish()
        await settle()
        #expect(await streamer.currentSnapshot().status == .off)
        await camera.setResponder(nil)
        // Not the old run's *Tagging*: a fresh start that waits for its own fix.
        #expect(await streamer.start() == .waitingForFix)
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        #expect(await eventually { await streamer.currentSnapshot().status == .tagging })
        await streamer.stop()
    }

    // MARK: XR-08

    @Test("Inaccurate fixes still turn the page to No fix after 30 s; an accurate one brings it back")
    func noFixWithInaccurateFixes() async throws {
        let (_, driver, sequencer) = try await sony(bulb: false)
        let source = SimulatedLocationSource(interval: nil)
        var config = GeotagConfiguration()
        config.interval = .seconds(60)
        let streamer = GeoTagStreamer(driver: driver, source: source, clock: clock, configuration: config)
        try #require(await streamer.start() == .waitingForFix)
        await settle()
        await clock.advance(by: .seconds(20))
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 500, timestamp: Date()))
        await settle()
        await clock.advance(by: .seconds(9))
        #expect(await streamer.currentSnapshot().status == .waitingForFix)
        await clock.advance(by: .seconds(2))
        #expect(await streamer.currentSnapshot().status == .noFix)
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        #expect(await eventually { await streamer.currentSnapshot().status == .tagging })
        await streamer.stop()
        await sequencer.stop()
    }

    // MARK: XR-09

    @Test("After a late first fix, Ricoh's next location goes out once its 10 s minimum has passed")
    func ricohNextPushAfterMinimum() async throws {
        let camera = SimulatedPeripheral.ricoh()
        let driver = RicohDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let source = SimulatedLocationSource(interval: nil)
        let base = Date()
        let streamer = GeoTagStreamer(driver: driver, source: source, clock: clock,
                                     now: { base.addingTimeInterval(clock.now.offset.inSeconds) })
        try #require(await streamer.start() == .waitingForFix)
        await clock.advance(by: .seconds(9), afterSleepers: 1)
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: base.addingTimeInterval(9)))
        try #require(await eventually { await streamer.currentSnapshot().pushes == 1 })
        await clock.advance(by: .seconds(1))
        await settle()
        await clock.advance(by: .seconds(8))
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: base.addingTimeInterval(18)))
        await settle()
        #expect(await camera.writes(to: Ricoh.gpsInformation).count == 1)
        await clock.advance(by: .seconds(1))
        #expect(await eventually { await camera.writes(to: Ricoh.gpsInformation).count == 2 })
        await streamer.stop()
    }

    // MARK: XR-10

    @Test("GoPro loads the Photo preset once after a switch to the remote, not on every shot")
    func goProPresetOnce() async throws {
        let camera = SimulatedPeripheral.gopro()
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        await driver.setFeatures(remote: false, geotag: true)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        await driver.setFeatures(remote: true, geotag: false)
        _ = try await driver.press(.shutter)
        _ = try await driver.press(.shutter)
        let preset = GoPro.loadPresetGroup(GoPro.PresetGroup.photo)
        #expect(await camera.writes(to: GoPro.command).filter { $0 == preset }.count == 1)
        await driver.disconnect()
    }

    @Test("A connect in the remote loads the preset there and not again before the first shot")
    func goProPresetOnConnectOnly() async throws {
        let camera = SimulatedPeripheral.gopro()
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        _ = try await driver.press(.shutter)
        let preset = GoPro.loadPresetGroup(GoPro.PresetGroup.photo)
        #expect(await camera.writes(to: GoPro.command).filter { $0 == preset }.count == 1)
        await driver.disconnect()
    }

    @Test("A refused Photo preset fails the shot before its press")
    func goProPresetRefused() async throws {
        let camera = SimulatedPeripheral(services: [
            .simulated(GoPro.controlService, [
                GoPro.command: [.write], GoPro.commandResponse: [.notify],
                GoPro.settings: [.write], GoPro.settingsResponse: [.notify],
            ]),
        ], responder: { write, camera in
            guard write.characteristic == GoPro.command, write.data.count >= 2 else { return }
            let id = write.data[write.data.startIndex + 1]
            let status: UInt8 = id == GoPro.CommandID.loadPresetGroup ? 0x01 : GoPro.statusSuccess
            await camera.notify(Data([0x02, id, status]), on: GoPro.commandResponse)
        })
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        await driver.setFeatures(remote: false, geotag: true)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        await driver.setFeatures(remote: true, geotag: false)
        await #expect(throws: CameraError.rejected) { _ = try await driver.press(.shutter) }
        #expect(await !camera.writes(to: GoPro.command).contains(GoPro.shutterOn))
        await driver.disconnect()
    }

    @Test("THETA sets still mode before the first shot after a switch to the remote")
    func thetaStillModeAfterSwitch() async throws {
        let camera = SimulatedPeripheral.theta()
        let driver = ThetaDriver(transport: camera)
        await driver.setFeatures(remote: false, geotag: true)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        #expect(await camera.writes(to: Theta.setOptions).isEmpty)
        await driver.setFeatures(remote: true, geotag: false)
        _ = try await driver.press(.shutter)
        _ = try await driver.press(.shutter)
        #expect(await camera.writes(to: Theta.setOptions) == [Theta.stillMode])
        await driver.disconnect()
    }

    // MARK: XR-11

    @Test("Three GoPro refusals in a row stop the timelapse as failures, not as unconfirmed shots")
    func goProRefusalsStopTimelapse() async throws {
        let camera = SimulatedPeripheral.gopro(shutterStatus: 0x01)
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        let timer = Intervalometer(sequencer: sequencer, clock: clock)
        await timer.start(IntervalometerPlan(intervalSeconds: 1, frames: 10))
        for _ in 0..<3 {
            await settle()
            await clock.advance(by: .seconds(1))
        }
        try #require(await eventually { await !timer.currentSnapshot().isRunning })
        let snapshot = await timer.currentSnapshot()
        #expect(snapshot.state == .finished(.failures))
        #expect(snapshot.failed == 3)
        #expect(snapshot.confirmed == 0)
        await sequencer.stop()
        await driver.disconnect()
    }

    @Test("A GoPro shot the camera accepts is confirmed; other commands' answers do not confirm it")
    func goProAcceptedAndUnrelated() async throws {
        let camera = SimulatedPeripheral.gopro()
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        await settle()
        // The connect's own answers (3E, 50) came before the press.
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        if case .acknowledged? = await sequencer.currentSnapshot().lastResult {} else {
            Issue.record("expected an acknowledged shot")
        }
        await sequencer.stop()
        await driver.disconnect()
    }

    // MARK: XR-12

    @Test("Without Focus each frame a bulb frame starts with the full press")
    func bulbFrameWithoutFocus() async throws {
        let (camera, _, sequencer) = try await sony()
        let frame = Task { await sequencer.frame(focus: false, exposure: .seconds(5), readyTimeout: nil) }
        try #require(await eventually { await camera.isBulbOpen })
        #expect(await camera.commands().first == Sony.Command.fullDown)
        await sequencer.cancelFrameHold()
        await awaitIdle(sequencer)
        frame.cancel()
        #expect(await camera.isBulbOpen == false)
        await sequencer.stop()
    }

    // MARK: XR-13

    @Test("Plans keep Until stopped and finite counts through the settings file; an old file without frames is Until stopped")
    func planThroughSettings() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let stores = Stores(directory: directory, secrets: InMemorySecretStore())
        try await stores.settings.update { $0.intervalometer = IntervalometerPlan(frames: nil, exposureSeconds: 4) }
        let reloaded = Stores(directory: directory, secrets: InMemorySecretStore())
        #expect(await reloaded.settings.load().intervalometer.frames == nil)
        #expect(await reloaded.settings.load().intervalometer.exposureSeconds == 4)
        try await reloaded.settings.update { $0.intervalometer = IntervalometerPlan(frames: 250) }
        let again = Stores(directory: directory, secrets: InMemorySecretStore())
        #expect(await again.settings.load().intervalometer.frames == 250)

        let legacy = Data(#"{"intervalSeconds":10,"initialWaitSeconds":0,"focusEachFrame":false}"#.utf8)
        let plan = try JSONDecoder().decode(IntervalometerPlan.self, from: legacy)
        #expect(plan.frames == nil)
        #expect(plan.intervalSeconds == 10)
    }

    // MARK: XR-14

    @Test("End session with nothing shown leaves the saved restore state alone")
    func endWithNothingIsNoOp() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let stores = Stores(directory: directory, secrets: InMemorySecretStore())
        let id = UUID()
        try await stores.settings.update { $0.lastActiveCameraID = id }
        let logger = TranscriptLogger(header: TranscriptHeader(startedAt: Date(), os: "test", device: "test", appVersion: "0"))
        let coordinator = SessionCoordinator(stores: stores, central: DemoCentral(), logger: logger)
        await coordinator.endSession()
        #expect(await stores.settings.load().lastActiveCameraID == id)
    }

    @Test("End session after a failed restore clears the restore state, so the next launch does not retry it")
    func endAfterFailedRestore() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let stores = Stores(directory: directory, secrets: InMemorySecretStore())
        let record = CameraRecord(driverID: SonyDriver.descriptor.id, name: "Saved", modelCode: nil, peripheralID: UUID())
        try await stores.cameras.update { $0 = [record] }
        try await stores.settings.update {
            $0.lastActiveCameraID = record.id
            $0.openGeotagSession = true
        }
        let logger = TranscriptLogger(header: TranscriptHeader(startedAt: Date(), os: "test", device: "test", appVersion: "0"))
        let coordinator = SessionCoordinator(stores: stores, central: DemoCentral(), logger: logger)
        #expect(await coordinator.restoreSession() == false)
        await coordinator.endSession()
        let settings = await stores.settings.load()
        #expect(settings.lastActiveCameraID == nil)
        #expect(settings.openGeotagSession == false)
        var iterator = coordinator.sessionSnapshots().makeAsyncIterator()
        #expect(await iterator.next()?.camera == nil)
    }
}
