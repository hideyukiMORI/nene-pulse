import Testing

@testable import NeNePulseCore

/// `/proc/loadavg`・`/proc/uptime`・温度のファイルの解析。
@Suite struct HostReadingTests {
    @Test func loadAverage() {
        #expect(
            LoadAverage.parse("0.52 0.58 12.09 1/1234 5678\n")
                == .parsed(LoadAverage(oneMinute: 52, fiveMinutes: 58, fifteenMinutes: 1209)))
    }

    @Test func brokenLoadAverageIsRejected() {
        #expect(LoadAverage.parse("0.52 0.58\n") == .rejected(.tooFewFields))
        #expect(LoadAverage.parse("0.52 high 0.59\n") == .rejected(.notANumber))
        #expect(LoadAverage.parse("-0.52 0.58 0.59\n") == .rejected(.notANumber))
    }

    @Test func uptimeDropsTheFraction() {
        #expect(Uptime.parse("3600.50 7000.00\n") == .parsed(Uptime(seconds: 3600)))
        #expect(Uptime.parse("42\n") == .parsed(Uptime(seconds: 42)))
    }

    @Test func brokenUptimeIsRejected() {
        #expect(Uptime.parse("") == .rejected(.tooFewFields))
        #expect(Uptime.parse("soon\n") == .rejected(.notANumber))
        #expect(Uptime.parse("1.x\n") == .rejected(.notANumber))
    }

    @Test func temperature() {
        #expect(Temperature.parse("45000\n") == .parsed(Temperature(millidegrees: 45000)))
        #expect(Temperature.parse("-5000\n") == .parsed(Temperature(millidegrees: -5000)))
        #expect(Temperature.parse("\n") == .rejected(.tooFewFields))
        #expect(Temperature.parse("warm\n") == .rejected(.notANumber))
    }

    @Test(arguments: [
        ("0.5", 1, 5), ("0.5", 2, 50), ("0.529", 2, 52), ("7", 2, 700), ("12.", 2, 1200), ("3.14159", 0, 3),
    ])
    func decimalText(text: String, digits: Int, expected: Int) {
        #expect(DecimalText.scaled(text[...], fractionDigits: digits) == .parsed(expected))
    }

    @Test(arguments: ["", ".5", "1.2.3", "1e3", "+1", "9999999999999999"])
    func brokenDecimalText(text: String) {
        #expect(DecimalText.scaled(text[...], fractionDigits: 2) == .rejected(.notANumber))
    }
}
