import Testing

@testable import NeNePulseRender

/// 数を画面の文字にする経路。
@Suite struct NumberTextTests {
    @Test func bytes() {
        #expect(NumberText.bytes(0) == "0 B")
        #expect(NumberText.bytes(512) == "512 B")
        #expect(NumberText.bytes(1536) == "1.50 KiB")
        #expect(NumberText.bytes(50 * 1024 * 1024) == "50.0 MiB")
        #expect(NumberText.bytes(300 * 1024 * 1024) == "300 MiB")
        #expect(NumberText.bytes(UInt64.max) == "16777216 TiB")
        #expect(NumberText.rate(2048) == "2.00 KiB/s")
        #expect(NumberText.kilobytes(16_000_000) == "15.3 GiB")
        #expect(NumberText.kilobytes(UInt64.max) == "16777216 TiB")
    }

    @Test func compactBytes() {
        #expect(NumberText.compactBytes(900) == "900B")
        #expect(NumberText.compactBytes(3 * 1024 * 1024 * 1024 + 512 * 1024 * 1024) == "3.5G")
        #expect(NumberText.compactBytes(20 * 1024) == "20K")
    }

    @Test func roundingCarriesIntoTheWholePart() {
        // 1023.9996 KiB は 1024 KiB と出る（単位は繰り上げない）
        #expect(NumberText.bytes(1024 * 1024 - 1) == "1024 KiB")
        #expect(NumberText.compactBytes(1024 * 10 - 1) == "10.0K")
    }

    @Test func duration() {
        #expect(NumberText.duration(seconds: 59) == "00:00:59")
        #expect(NumberText.duration(seconds: 90_061) == "1d 01:01:01")
        #expect(NumberText.duration(seconds: -5) == "00:00:00")
    }

    @Test func fractions() {
        #expect(NumberText.tenths(123) == "12.3")
        #expect(NumberText.tenths(-4) == "0.0")
        #expect(NumberText.hundredths(52) == "0.52")
        #expect(NumberText.hundredths(1205) == "12.05")
        #expect(NumberText.percent(625) == " 62.5%")
        #expect(NumberText.percent(1000) == "100.0%")
    }

    @Test func interval() {
        #expect(NumberText.interval(milliseconds: 250) == "0.25s")
        #expect(NumberText.interval(milliseconds: 500) == "0.5s")
        #expect(NumberText.interval(milliseconds: 1000) == "1s")
        #expect(NumberText.interval(milliseconds: 5000) == "5s")
    }

    @Test func padding() {
        #expect(NumberText.pad("abc", 5) == "abc  ")
        #expect(NumberText.pad("abcdef", 3) == "abc")
        #expect(NumberText.padLeft("7", 3) == "  7")
        #expect(NumberText.padLeft("7", 2, with: "0") == "07")
        #expect(NumberText.clip("abcdef", -1).isEmpty)
    }
}
