import BLEKit
import CameraKit
import Foundation
import LocationKit
import Persistence
@testable import SessionKit
import Testing

// Add to Packages/xGRCCore/Tests/SessionKitTests. Uses that target's existing ManualClock helpers.
// Each test states the expected behavior and should fail against 24a312f.
@Suite("xGRC review regression cases")
struct ReviewRegressionTests {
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

    @Test func powerCycleDuringBulbFrame() async throws {
        let (camera, driver, sequencer) = try await sony()
        let frame = Task { await sequencer.frame(focus: false, exposure: .seconds(60), readyTimeout: nil) }
        try #require(await eventually { await camera.isBulbOpen && clock.sleeperCount == 1 })
        await settle()
        await camera.dropLink()
        await sequencer.linkLost()
        await camera.powerCycle()
        await camera.restoreLink()
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        await sequencer.linkRestored()
        await settle()
        await clock.advance(by: .seconds(60))
        await settle()
        await clock.advance(by: .seconds(4))
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        frame.cancel()
        await sequencer.stop()
    }

    @Test func staleShutterAckDuringFocus() async throws {
        let (camera, _, sequencer) = try await sony(bulb: false)
        await camera.setBehavior(.init(focusAckDelay: nil, shutterAckDelay: nil))
        await sequencer.handle(.shoot)
        try #require(await eventually { await camera.commands().map(\.hexString) == ["01 07"] && clock.sleeperCount > 0 })
        // Simulate a late event from a prior exposure while only half-pressed.
        await camera.notify(Sony.Status.shutterActive)
        await settle()
        await clock.advance(by: .seconds(2))
        try #require(await eventually { await camera.commands().contains(Sony.Command.fullDown) })
        await settle()
        await clock.advance(by: .seconds(4))
        await awaitIdle(sequencer)
        #expect(await sequencer.currentSnapshot().confirmed == 0)
        await sequencer.stop()
    }

    @Test func bulbFrameUsesFocus() async throws {
        let (camera, _, sequencer) = try await sony()
        let frame = Task { await sequencer.frame(focus: true, exposure: .seconds(5), readyTimeout: nil) }
        try #require(await eventually { await camera.isBulbOpen })
        let commands = await camera.commands().map(\.hexString)
        #expect(commands.prefix(2) == ["01 07", "01 09"])
        await sequencer.cancelFrameHold()
        await awaitIdle(sequencer)
        frame.cancel()
        await sequencer.stop()
    }

    @Test func noFixBeforeFirstMinuteTick() async throws {
        let (_, driver, sequencer) = try await sony(bulb: false)
        let source = SimulatedLocationSource(interval: nil)
        var config = GeotagConfiguration()
        config.interval = .seconds(60)
        let streamer = GeoTagStreamer(driver: driver, source: source, clock: clock, configuration: config)
        try #require(await streamer.start() == .waitingForFix)
        await settle()
        await clock.advance(by: .seconds(31))
        #expect(await streamer.currentSnapshot().status == .noFix)
        await streamer.stop()
        await sequencer.stop()
    }

    @Test func noFixOnSilentPullCamera() async throws {
        let camera = SimulatedPeripheral.fujifilm()
        let driver = FujifilmDriver(transport: camera)
        try await driver.reconnect(identity: CameraIdentity(values: ["serial": Data([1,2,3,4,5])]), client: .generate())
        let source = SimulatedLocationSource(interval: nil)
        let streamer = GeoTagStreamer(driver: driver, source: source, clock: clock)
        try #require(await streamer.start() == .waitingForFix)
        await settle()
        await clock.advance(by: .seconds(65))
        #expect(await streamer.currentSnapshot().status == .noFix)
        await streamer.stop()
    }

    @Test func ricohMinimumAfterLateFirstFix() async throws {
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
        #expect(await camera.writes(to: Ricoh.gpsInformation).count == 1)
        await streamer.stop()
    }

    @Test func unlimitedPlanRoundTrip() throws {
        let data = try JSONEncoder().encode(IntervalometerPlan(frames: nil))
        let restored = try JSONDecoder().decode(IntervalometerPlan.self, from: data)
        #expect(restored.frames == nil)
    }

    @Test func dismissFailedActivation() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let stores = Stores(directory: directory, secrets: InMemorySecretStore())
        let logger = TranscriptLogger(header: TranscriptHeader(startedAt: Date(), os: "test", device: "test", appVersion: "0"))
        let coordinator = SessionCoordinator(stores: stores, central: DemoCentral(), logger: logger)
        let record = CameraRecord(driverID: SonyDriver.descriptor.id, name: "Saved", modelCode: nil, peripheralID: UUID())
        await #expect(throws: GATTError.unknownPeripheral) { try await coordinator.activate(record) }
        await coordinator.endSession()
        var iterator = coordinator.sessionSnapshots().makeAsyncIterator()
        let latest = await iterator.next()
        #expect(latest?.camera == nil)
    }
}

extension ReviewRegressionTests {
    @Test func stopWhileSendingLocation() async throws {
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
        defer { gate.continuation.finish() }
        try #require(await streamer.start() == .waitingForFix)
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        try #require(await eventually { await camera.writes(to: Ricoh.gpsInformation).count == 1 })
        await streamer.stop()
        try #require(await streamer.currentSnapshot().status == .off)
        gate.continuation.finish()
        await settle()
        #expect(await streamer.currentSnapshot().status == .off)
    }

    @Test func goProEnablesPhotoBeforeShooting() async throws {
        let camera = SimulatedPeripheral.gopro()
        let driver = GoProDriver(transport: camera)
        await driver.setFeatures(remote: false, geotag: true)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        await driver.setFeatures(remote: true, geotag: false)
        _ = try await driver.press(.shutter)
        let commands = await camera.writes(to: GoPro.command)
        let beforeShot = commands.prefix { $0 != GoPro.shutterOn }
        #expect(beforeShot.contains(GoPro.loadPresetGroup(GoPro.PresetGroup.photo)))
        await driver.disconnect()
    }

    @Test func rejectedGoProCommand() async throws {
        let camera = SimulatedPeripheral.gopro(shutterStatus: 0x01)
        let driver = GoProDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        await sequencer.handle(.shoot)
        try #require(await eventually { await camera.writes(to: GoPro.command).contains(GoPro.shutterOn) })
        await settle()
        await clock.advance(by: .seconds(4))
        await awaitIdle(sequencer)
        let result = await sequencer.currentSnapshot().lastResult
        #expect(result != .unconfirmed(.shutterTimedOut), "The camera explicitly responded with an error")
        await sequencer.stop()
        await driver.disconnect()
    }
}

extension ReviewRegressionTests {
    @Test func shotLocationAtPress() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let stores = Stores(directory: directory, secrets: InMemorySecretStore())
        try await stores.settings.update { $0.showDemoCamera = true }
        let logger = TranscriptLogger(header: TranscriptHeader(startedAt: Date(), os: "test", device: "test", appVersion: "0"))
        let camera = FakeCamera(behavior: .init(focusAckDelay: .zero, shutterAckDelay: nil))
        let source = SimulatedLocationSource(interval: nil)
        let coordinator = SessionCoordinator(stores: stores, central: DemoCentral(), demoCentral: DemoCentral(camera: camera),
                                             demoLocation: source, logger: logger)
        var target: DiscoveredCamera?
        for await found in await coordinator.scan() where found.isDemo {
            target = found
            break
        }
        _ = try await coordinator.pair(try #require(target)) { _ in }
        _ = await coordinator.startGeotag()
        await source.emit(GeoFix(latitude: 35, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        try #require(await eventually { await stores.tracks.current() != nil })
        let track = try #require(await stores.tracks.current())
        await coordinator.shutter(.shoot)
        try #require(await eventually { await camera.commands().contains(Sony.Command.fullDown) })
        await source.emit(GeoFix(latitude: 35.001, longitude: 139, horizontalAccuracy: 4, timestamp: Date()))
        try #require(await eventually { (try? await stores.tracks.points(of: track).filter { !$0.isShot }.count) == 2 })
        await camera.notify(Sony.Status.shutterActive)
        try #require(await eventually { (try? await stores.tracks.points(of: track).filter(\.isShot).count) == 1 })
        let shot = try await stores.tracks.points(of: track).first(where: \.isShot)
        #expect(shot?.fix.latitude == 35)
        await coordinator.endSession()
    }
}

extension ReviewRegressionTests {
    @Test func failedBulbCloseMustWarn() async throws {
        let (camera, _, sequencer) = try await sony()
        var config = SequencerConfiguration()
        config.bulbDuration = .seconds(60)
        await sequencer.setConfiguration(config)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        try #require(await camera.isBulbOpen)
        var behavior = await camera.behavior
        behavior.remoteControlOff = true
        await camera.setBehavior(behavior)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        try #require(await camera.isBulbOpen)
        let snapshot = await sequencer.currentSnapshot()
        if case .result(.acknowledged) = snapshot.phase, snapshot.hint == nil {
            Issue.record("Shutter still open after the close was refused, but only the opening success is shown")
        }
        await sequencer.stop()
    }

    @Test func conflictingFrameDuringManualBulb() async throws {
        let (camera, _, sequencer) = try await sony()
        var config = SequencerConfiguration()
        config.bulbDuration = .seconds(60)
        await sequencer.setConfiguration(config)
        await sequencer.handle(.shoot)
        await awaitIdle(sequencer)
        try #require(await camera.isBulbOpen)
        let timer = Intervalometer(sequencer: sequencer, clock: clock)
        await timer.start(IntervalometerPlan(frames: 1))
        await settle()
        await clock.advance(by: .seconds(4))
        await settle()
        await clock.advance(by: .seconds(56))
        await settle()
        await clock.advance(by: .seconds(4))
        await awaitIdle(sequencer)
        #expect(await camera.isBulbOpen == false)
        await timer.stop()
        await sequencer.stop()
    }
}
