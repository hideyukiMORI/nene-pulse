import Testing

@testable import NeNePulseCore

/// 1 回の収集のテキストをまとめて値にする。
@Suite struct SystemReadingTests {
    static let processStat = "7 (x) R 1 7 7 0 -1 0 0 0 0 0 1 2 0 0 20 0 1 0 100 0 5 0 0 0\n"

    static func texts(
        stat: String = "cpu 1 0 1 8 0 0 0 0\n", meminfo: String = "MemTotal: 1000 kB\n", temperature: String? = nil,
        processStats: [String] = []
    ) -> ProcTexts {
        ProcTexts(
            system: SystemTexts(stat: stat, meminfo: meminfo, netDev: "h\nh\n"),
            host: HostTexts(loadavg: "0.10 0.20 0.30 1/5 99\n", uptime: "12.5 0\n", temperature: temperature),
            processStats: processStats)
    }

    @Test func readsEverything() {
        guard
            case .read(let reading) = SystemReading.parse(
                Self.texts(temperature: "45000\n", processStats: [Self.processStat]))
        else {
            Issue.record("読めなかった")
            return
        }
        #expect(reading.cpu.total == CpuTimes(total: 10, idle: 8))
        #expect(reading.memory.totalKB == 1000)
        #expect(reading.interfaces.isEmpty)
        #expect(reading.processes.map(\.pid) == [7])
        #expect(reading.uptime.seconds == 12)
        #expect(reading.temperature == Temperature(millidegrees: 45000))
    }

    @Test func missingSensorIsNotAFailure() {
        guard case .read(let reading) = SystemReading.parse(Self.texts()) else {
            Issue.record("読めなかった")
            return
        }
        #expect(reading.temperature == nil)
    }

    @Test func namesTheFirstUnreadableSource() {
        #expect(SystemReading.parse(Self.texts(stat: "")) == .unreadable(.stat))
        #expect(SystemReading.parse(Self.texts(meminfo: "")) == .unreadable(.meminfo))
        #expect(SystemReading.parse(Self.texts(stat: "", meminfo: "")) == .unreadable(.stat))
        #expect(SystemReading.parse(Self.texts(temperature: "hot")) == .unreadable(.temperature))
    }

    @Test func vanishedProcessesAreSkipped() {
        guard
            case .read(let reading) = SystemReading.parse(Self.texts(processStats: ["", Self.processStat, "garbage"]))
        else {
            Issue.record("読めなかった")
            return
        }
        #expect(reading.processes.count == 1)
    }

    @Test func hostFacts() {
        let wsl = HostFacts.make(
            hostName: "box", kernelRelease: "6.18.40.1-microsoft-standard-WSL2", clockTicksPerSecond: 0,
            pageKilobytes: -4)
        #expect(wsl.isWsl)
        #expect(wsl.clockTicksPerSecond == 1)
        #expect(wsl.pageKilobytes == 1)
        #expect(!Fixture.plain.isWsl)
    }
}
