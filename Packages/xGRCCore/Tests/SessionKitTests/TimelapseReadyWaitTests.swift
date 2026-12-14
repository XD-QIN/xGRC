import BLEKit
@testable import CameraKit
import Foundation
import Persistence
@testable import SessionKit
import Testing

/// A timelapse frame waits for *shutter ready* only on a camera that reports
/// it, and Stop ends that wait (2026-12-14 review, H1).
@Suite("Timelapse ready wait")
struct TimelapseReadyWaitTests {
    let clock = ManualClock()

    @Test("GoPro confirms the shutter but never reports ready: frames keep their interval, with no overruns")
    func goproKeepsItsInterval() async throws {
        let camera = SimulatedPeripheral.gopro()
        let driver = GoProDriver(transport: camera, keepAliveEvery: nil)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        #expect(!driver.shotScript.reportsReady)
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        let intervalometer = Intervalometer(sequencer: sequencer, clock: clock)

        await intervalometer.start(IntervalometerPlan(intervalSeconds: 2, frames: 3))
        for _ in 0..<10 {
            if await !intervalometer.currentSnapshot().isRunning { break }
            await settle()
            await clock.advance(by: .seconds(2))
            await settle()
        }
        let s = await intervalometer.currentSnapshot()
        #expect(s.state == .finished(.completed))
        #expect(s.frame == 3 && s.confirmed == 3)
        #expect(s.overruns == 0, "a frame must not wait for a ready report GoPro never sends")
        #expect(await camera.writes(to: GoPro.command).filter { $0 == GoPro.shutterOn }.count == 3)
    }

    @Test("Only Sony reports ready")
    func onlySonyReportsReady() {
        #expect(SonyDriver.script.reportsReady)
        #expect(!GoProDriver.script.reportsReady)
        #expect(!ThetaDriver.script.reportsReady)
    }

    @Test("Stop ends a frame's wait for ready, so the next shot is not held behind it")
    func stopEndsTheReadyWait() async throws {
        let clock = self.clock
        // Set to BULB, the fake Sony confirms the press and never reports ready.
        var behavior = FakeCamera.Behavior.instant
        behavior.bulbMode = true
        let camera = FakeCamera(behavior: behavior, sleep: { duration in
            try await clock.sleep(until: clock.now.advanced(by: duration), tolerance: nil)
        })
        let driver = SonyDriver(transport: camera)
        try await driver.reconnect(identity: .bondOnly, client: .generate())
        let sequencer = ShotSequencer(driver: driver, clock: clock)
        await sequencer.start()
        let intervalometer = Intervalometer(sequencer: sequencer, clock: clock)

        await intervalometer.start(IntervalometerPlan(intervalSeconds: 600, frames: nil))
        // The first frame's press went out; the frame now waits for ready.
        #expect(await eventually { await camera.commands().map(\.hexString).contains("01 09") })
        await settle()
        await intervalometer.stop()
        // No clock advance: without the fix the queue stays busy for 605 s.
        await awaitIdle(sequencer)
        #expect(await intervalometer.currentSnapshot().state == .finished(.stopped))
    }
}
