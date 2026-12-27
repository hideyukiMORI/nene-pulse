import NeNePulseCore
import Testing

@testable import NeNePulseEngine

/// 2 回の収集の差から画面の値を作る（REQUIREMENTS 第 3 節「差分」）。
@Suite struct MetricsTests {
    @Test func firstSampleHasNoRates() {
        let reading = Fixture.reading(
            busy: 100, idle: 900, network: Fixture.interface("eth0", received: 5000, sent: 700),
            processStats: [Fixture.processStat(pid: 7, ticks: 40, pages: 100)])
        let metrics = Metrics.measure(reading, since: nil, host: Fixture.host)
        #expect(metrics.cpu == .zero)
        #expect(metrics.cores == [.zero, .zero])
        #expect(metrics.network.receivedPerSecond == 0)
        #expect(metrics.network.receivedBytes == 5000)
        #expect(metrics.processes.entries.map(\.cpuPermille) == [0])
        #expect(metrics.memory.usedShare.value == 250)
    }

    @Test func ratesComeFromTheDifference() {
        let first = Fixture.reading(
            busy: 100, idle: 900, network: Fixture.interface("eth0", received: 5000, sent: 700),
            processStats: [Fixture.processStat(pid: 7, ticks: 40, pages: 100)])
        let second = Fixture.reading(
            busy: 150, idle: 950, network: Fixture.interface("eth0", received: 9000, sent: 1700),
            processStats: [Fixture.processStat(pid: 7, ticks: 90, pages: 100, state: "R")])
        let metrics = Metrics.measure(
            second, since: PriorReading(reading: first, elapsedMilliseconds: 2000), host: Fixture.host)
        #expect(metrics.cpu.value == 500)
        #expect(metrics.cores.map(\.value) == [500, 500])
        #expect(metrics.network.receivedPerSecond == 2000)
        #expect(metrics.network.sentPerSecond == 500)
        // 2 秒で 50 tick（100 tick/秒）は 1 コアの 25%
        #expect(metrics.processes.entries.map(\.cpuPermille) == [250])
        #expect(metrics.processes.entries.map(\.residentKB) == [400])
        #expect(metrics.processes.entries.map(\.memoryShare.value) == [50])
        #expect(metrics.processes.runningCount == 1)
        #expect(metrics.processes.threadCount == 2)
        #expect(metrics.load.fifteenMinutes == 30)
        #expect(metrics.uptime.seconds == 120)
        #expect(metrics.temperature == nil)
    }

    @Test func newInterfacesAndProcessesStartAtZero() {
        let first = Fixture.reading(busy: 100, idle: 900)
        let second = Fixture.reading(
            busy: 150, idle: 950, network: Fixture.interface("wlan0", received: 9000, sent: 1700),
            processStats: [Fixture.processStat(pid: 8, ticks: 500, pages: 1)])
        let metrics = Metrics.measure(
            second, since: PriorReading(reading: first, elapsedMilliseconds: 1000), host: Fixture.host)
        #expect(metrics.network.interfaces.map(\.receivedPerSecond) == [0])
        #expect(metrics.processes.entries.map(\.cpuPermille) == [0])
    }

    @Test func rollbackAndZeroElapsedGiveZero() {
        let first = Fixture.reading(
            busy: 150, idle: 950, network: Fixture.interface("eth0", received: 9000, sent: 1700),
            processStats: [Fixture.processStat(pid: 7, ticks: 90, pages: 100)])
        let second = Fixture.reading(
            busy: 100, idle: 900, network: Fixture.interface("eth0", received: 5000, sent: 700),
            processStats: [Fixture.processStat(pid: 7, ticks: 40, pages: 100)])
        let rolledBack = Metrics.measure(
            second, since: PriorReading(reading: first, elapsedMilliseconds: 1000), host: Fixture.host)
        #expect(rolledBack.cpu == .zero)
        #expect(rolledBack.network.receivedPerSecond == 0)
        #expect(rolledBack.network.sentPerSecond == 0)
        #expect(rolledBack.processes.entries.map(\.cpuPermille) == [0])
        let noTime = Metrics.measure(
            first, since: PriorReading(reading: second, elapsedMilliseconds: 0), host: Fixture.host)
        #expect(noTime.network.receivedPerSecond == 0)
        #expect(noTime.processes.entries.map(\.cpuPermille) == [0])
    }

    @Test func processUsageIsCappedAtAllCores() {
        let first = Fixture.reading(busy: 0, idle: 0, processStats: [Fixture.processStat(pid: 7, ticks: 0, pages: 1)])
        let second = Fixture.reading(
            busy: 10, idle: 10, processStats: [Fixture.processStat(pid: 7, ticks: 100_000, pages: 1)])
        let metrics = Metrics.measure(
            second, since: PriorReading(reading: first, elapsedMilliseconds: 1000), host: Fixture.host)
        #expect(metrics.processes.entries.map(\.cpuPermille) == [2000])
    }

    @Test func totalLeavesOutVirtualInterfaces() {
        let network = [
            Fixture.interface("lo", received: 1, sent: 1), Fixture.interface("eth0", received: 10, sent: 20),
            Fixture.interface("docker0", received: 100, sent: 100),
            Fixture.interface("br-184e94737623", received: 100, sent: 100),
            Fixture.interface("veth12ab", received: 100, sent: 100), Fixture.interface("wlan0", received: 5, sent: 5),
        ].joined()
        let metrics = Metrics.measure(
            Fixture.reading(busy: 1, idle: 1, network: network), since: nil, host: Fixture.host)
        #expect(metrics.network.interfaces.count == 6)
        #expect(metrics.network.interfaces.filter(\.countsTowardTotal).map(\.name) == ["eth0", "wlan0"])
        #expect(metrics.network.receivedBytes == 15)
        #expect(metrics.network.sentBytes == 25)
    }

    @Test func rankingByCpuAndMemory() {
        let first = Fixture.reading(
            busy: 0, idle: 0,
            processStats: [3, 1, 2].map { Fixture.processStat(pid: $0, ticks: 0, pages: 0) })
        let second = Fixture.reading(
            busy: 10, idle: 10,
            processStats: [
                Fixture.processStat(pid: 3, ticks: 5, pages: 100), Fixture.processStat(pid: 1, ticks: 50, pages: 10),
                Fixture.processStat(pid: 2, ticks: 5, pages: 900),
            ])
        let processes = Metrics.measure(
            second, since: PriorReading(reading: first, elapsedMilliseconds: 1000), host: Fixture.host
        ).processes
        #expect(processes.top(by: .cpu, limit: 10).map(\.pid) == [1, 2, 3])
        #expect(processes.top(by: .memory, limit: 2).map(\.pid) == [2, 3])
        #expect(processes.top(by: .cpu, limit: 0).isEmpty)
        #expect(processes.top(by: .cpu, limit: -1).isEmpty)
    }

    @Test func equalProcessesKeepPidOrder() {
        let reading = Fixture.reading(
            busy: 1, idle: 1, processStats: [9, 4, 6].map { Fixture.processStat(pid: $0, ticks: 0, pages: 5) })
        let processes = Metrics.measure(reading, since: nil, host: Fixture.host).processes
        #expect(processes.top(by: .cpu, limit: 3).map(\.pid) == [4, 6, 9])
    }
}
