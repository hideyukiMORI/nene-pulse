import NeNePulseCore
import Testing

@testable import NeNePulseEngine

/// 差分の計算（REQUIREMENTS 第 3 節「差分」）。
@Suite struct RateTests {
    @Test func cpuUsageFromDeltas() {
        #expect(Rate.cpu(from: CpuTimes(total: 1000, idle: 800), to: CpuTimes(total: 1100, idle: 825)).value == 750)
    }

    @Test func cpuUsageIsZeroWithoutProgress() {
        let times = CpuTimes(total: 1000, idle: 800)
        #expect(Rate.cpu(from: times, to: times) == .zero)
    }

    @Test func cpuUsageIsZeroWhenCountersGoBack() {
        #expect(Rate.cpu(from: CpuTimes(total: 1000, idle: 800), to: CpuTimes(total: 900, idle: 700)) == .zero)
        #expect(Rate.cpu(from: CpuTimes(total: 1000, idle: 800), to: CpuTimes(total: 1100, idle: 700)) == .zero)
    }

    @Test func cpuUsageStaysInRangeWhenIdleOutrunsTotal() {
        #expect(Rate.cpu(from: CpuTimes(total: 1000, idle: 0), to: CpuTimes(total: 1010, idle: 500)) == .zero)
    }

    @Test func bytesPerSecond() {
        #expect(Rate.perSecond(from: 1000, to: 3000, elapsedMilliseconds: 1000) == 2000)
        #expect(Rate.perSecond(from: 1000, to: 3000, elapsedMilliseconds: 250) == 8000)
        #expect(Rate.perSecond(from: 0, to: 1, elapsedMilliseconds: 5000) == 0)
    }

    @Test func rateIsZeroOnRollbackOrNoTime() {
        #expect(Rate.perSecond(from: 3000, to: 1000, elapsedMilliseconds: 1000) == 0)
        #expect(Rate.perSecond(from: 1000, to: 3000, elapsedMilliseconds: 0) == 0)
        #expect(Rate.perSecond(from: 1000, to: 3000, elapsedMilliseconds: -5) == 0)
    }

    @Test func rateDoesNotOverflowOnHugeDeltas() {
        #expect(Rate.perSecond(from: 0, to: UInt64.max, elapsedMilliseconds: 1000) == UInt64.max / 1000 * 1000)
    }

    @Test func processUsage() {
        // 100 tick/秒で 1 秒に 50 tick は、1 コアの半分
        #expect(Rate.process(ticks: 50, elapsedMilliseconds: 1000, ticksPerSecond: 100, ceiling: 4000) == 500)
        #expect(Rate.process(ticks: 300, elapsedMilliseconds: 1000, ticksPerSecond: 100, ceiling: 4000) == 3000)
        #expect(Rate.process(ticks: 900, elapsedMilliseconds: 1000, ticksPerSecond: 100, ceiling: 4000) == 4000)
        #expect(Rate.process(ticks: 50, elapsedMilliseconds: 0, ticksPerSecond: 100, ceiling: 4000) == 0)
        #expect(Rate.process(ticks: UInt64.max, elapsedMilliseconds: 1, ticksPerSecond: 1, ceiling: 2000) == 2000)
    }
}
