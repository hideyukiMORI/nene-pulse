import NeNePulseCore
import Testing

@testable import NeNePulseEngine

/// モニタ全体の状態（REQUIREMENTS 第 3 節「履歴」「状態の遷移」）。
@Suite struct MonitorTests {
    static func running() -> Monitor {
        var monitor = Monitor()
        monitor.handle(.bootFinished)
        monitor.handle(.initialized)
        return monitor
    }

    @Test func startsAtBootWithDefaults() {
        let monitor = Monitor()
        #expect(monitor.phase == .boot)
        #expect(monitor.interval.milliseconds == 1000)
        #expect(monitor.order == .cpu)
        #expect(monitor.metrics == nil)
        #expect(monitor.history.cpu.isEmpty)
    }

    @Test func intentsMoveTheState() {
        var monitor = Self.running()
        monitor.apply(.togglePause)
        #expect(monitor.phase == .paused)
        monitor.apply(.togglePause)
        #expect(monitor.phase == .running)
        monitor.apply(.sortByMemory)
        #expect(monitor.order == .memory)
        monitor.apply(.sortByCpu)
        #expect(monitor.order == .cpu)
        monitor.apply(.nextTheme)
        #expect(monitor.themeStep == 1)
        monitor.apply(.quit)
        #expect(monitor.phase == .shutdown)
    }

    @Test func intervalStopsAtBothEnds() {
        var monitor = Self.running()
        for _ in 0..<10 {
            monitor.apply(.faster)
        }
        #expect(monitor.interval.milliseconds == 250)
        for _ in 0..<10 {
            monitor.apply(.slower)
        }
        #expect(monitor.interval.milliseconds == 5000)
    }

    @Test func rainDensityStaysInRange() {
        var monitor = Self.running()
        for _ in 0..<30 {
            monitor.apply(.denser)
        }
        #expect(monitor.rainDensity == 10)
        for _ in 0..<30 {
            monitor.apply(.sparser)
        }
        #expect(monitor.rainDensity == 0)
    }

    @Test func recordsMetricsAndHistory() {
        var monitor = Self.running()
        monitor.record(.read(Fixture.reading(busy: 100, idle: 900)), elapsedMilliseconds: 0, host: Fixture.host)
        monitor.record(.read(Fixture.reading(busy: 150, idle: 950)), elapsedMilliseconds: 1000, host: Fixture.host)
        #expect(monitor.metrics?.cpu.value == 500)
        #expect(monitor.history.cpu.elements == [0, 500])
        #expect(monitor.history.memory.elements == [250, 250])
        #expect(monitor.unreadable == nil)
    }

    @Test func unreadableSampleKeepsTheLastValues() {
        var monitor = Self.running()
        monitor.record(.read(Fixture.reading(busy: 100, idle: 900)), elapsedMilliseconds: 0, host: Fixture.host)
        let before = monitor.metrics
        monitor.record(.unreadable(.meminfo), elapsedMilliseconds: 1000, host: Fixture.host)
        #expect(monitor.unreadable == .meminfo)
        #expect(monitor.metrics == before)
        #expect(monitor.history.cpu.count == 1)
        monitor.record(.read(Fixture.reading(busy: 150, idle: 950)), elapsedMilliseconds: 1000, host: Fixture.host)
        #expect(monitor.unreadable == nil)
    }

    @Test func historyHolds240SamplesAndResets() {
        var monitor = Self.running()
        for step in 0..<300 {
            monitor.record(
                .read(Fixture.reading(busy: step * 10, idle: step * 10)), elapsedMilliseconds: 1000, host: Fixture.host)
        }
        #expect(monitor.history.cpu.count == 240)
        #expect(monitor.history.sent.count == 240)
        #expect(monitor.history.cpu.last == 500)
        monitor.apply(.reset)
        #expect(monitor.history.cpu.isEmpty && monitor.history.received.isEmpty)
        #expect(monitor.metrics != nil)
    }
}
