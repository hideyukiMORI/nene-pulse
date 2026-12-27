import Testing

@testable import NeNePulseCore

/// `/proc/[pid]/stat` の解析。
@Suite struct ProcessReadingTests {
    static let tail =
        "S 1 1234 1234 0 -1 4194560 100 0 0 0 250 50 0 0 20 0 7 0 100 12345678 2048 "
        + "18446744073709551615 0 0 0\n"

    @Test func parsesNameWithSpacesAndParentheses() {
        guard case .parsed(let process) = ProcessReading.parse("1234 (my (odd) proc) " + Self.tail) else {
            Issue.record("読めなかった")
            return
        }
        #expect(process.pid == 1234)
        #expect(process.name == "my (odd) proc")
        #expect(process.state == "S")
        #expect(process.cpuTicks == 300)
        #expect(process.threadCount == 7)
        #expect(process.residentPages == 2048)
    }

    @Test func negativeResidentPagesBecomeZero() {
        let text = "7 (x) R 1 7 7 0 -1 0 0 0 0 0 1 2 0 0 20 0 1 0 100 0 -1 0 0 0\n"
        guard case .parsed(let process) = ProcessReading.parse(text) else {
            Issue.record("読めなかった")
            return
        }
        #expect(process.residentPages == 0)
        #expect(process.cpuTicks == 3)
    }

    @Test func brokenInputIsRejected() {
        #expect(ProcessReading.parse("garbage") == .rejected(.tooFewFields))
        #expect(ProcessReading.parse("12 (x) S 1 2") == .rejected(.tooFewFields))
        #expect(ProcessReading.parse("abc (x) " + Self.tail) == .rejected(.notANumber))
        #expect(ProcessReading.parse("12 (x) " + Self.tail.replacing("250", with: "many")) == .rejected(.notANumber))
    }
}
