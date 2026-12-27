import Testing

@testable import NeNePulseCore

/// `/proc/stat` の解析。
@Suite struct CpuReadingTests {
    static let sample = """
        cpu  100 0 50 800 50 0 0 0 0 0
        cpu0 60 0 20 400 20 0 0 0 0 0
        cpu1 40 0 30 400 30 0 0 0 0 0
        intr 12345 0 0
        """

    @Test func parsesTotalAndCores() {
        let expected = CpuReading(
            total: CpuTimes(total: 1000, idle: 850),
            cores: [CpuTimes(total: 500, idle: 420), CpuTimes(total: 500, idle: 430)])
        #expect(CpuReading.parse(Self.sample) == .parsed(expected))
    }

    @Test func guestTimeIsNotCountedTwice() {
        #expect(
            CpuReading.parse("cpu 10 0 10 70 10 0 0 0 99 99\n")
                == .parsed(CpuReading(total: CpuTimes(total: 100, idle: 80), cores: [])))
    }

    @Test func missingSummaryLineIsRejected() {
        #expect(CpuReading.parse("intr 1 2 3") == .rejected(.missingLine))
        #expect(CpuReading.parse("") == .rejected(.missingLine))
    }

    @Test func shortLineIsRejected() {
        #expect(CpuReading.parse("cpu 1 2 3\n") == .rejected(.tooFewFields))
    }

    @Test func brokenNumberIsRejected() {
        #expect(CpuReading.parse("cpu 1 2 x 4 5\n") == .rejected(.notANumber))
    }
}
