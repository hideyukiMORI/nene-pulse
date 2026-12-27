import NeNePulseCore
import Testing

@testable import NeNePulseProbe

/// `/proc` の読み取り。このテストは動いている機械の `/proc` を読む（Linux の上でだけ意味を持つ）。
@Suite struct ProcReaderTests {
    @Test func realProcParses() {
        guard case .read(let reading) = SystemReading.parse(ProcReader.texts()) else {
            Issue.record("この機械の /proc が読めない")
            return
        }
        #expect(reading.cpu.total.total > 0)
        #expect(!reading.cpu.cores.isEmpty)
        #expect(reading.memory.totalKB > 0)
        #expect(reading.interfaces.contains { $0.name == "lo" })
        #expect(reading.uptime.seconds > 0)
        // 少なくとも、このテストを走らせているプロセスが居る
        #expect(!reading.processes.isEmpty)
    }

    @Test func missingFileIsNil() {
        #expect(ProcReader.text(at: "/proc/nene-pulse-no-such-file") == nil)
        #expect(ProcReader.text(at: "") == nil)
    }

    @Test func readsAWholeFileLargerThanOneBuffer() {
        // /proc/kallsyms か /proc/cpuinfo は 1 回の read より長いことが多い。長さは機械によるので、行が切れていないことだけを見る
        guard let text = ProcReader.text(at: "/proc/cpuinfo") else {
            Issue.record("/proc/cpuinfo が読めない")
            return
        }
        #expect(text.hasSuffix("\n"))
    }

    @Test func processIdentifiersAreNumbers() {
        let identifiers = ProcReader.processIdentifiers()
        #expect(identifiers.contains("1"))
        #expect(identifiers.allSatisfy { Int($0) != nil })
    }

    @Test func hostFactsAreFilled() {
        let facts = ProcReader.hostFacts()
        #expect(!facts.hostName.isEmpty)
        #expect(!facts.kernelRelease.isEmpty)
        #expect(facts.clockTicksPerSecond >= 1)
        #expect(facts.pageKilobytes >= 1)
    }
}
