/// 数を画面の文字にする唯一の経路。標準モジュールを import しないので、小数は整数から組み立てる（ARC-003）。
enum NumberText {
    private static let units = ["B", "KiB", "MiB", "GiB", "TiB"]
    private static let compactUnits = ["B", "K", "M", "G", "T"]

    /// `1.50 KiB` の形。10 未満は小数 2 桁、100 未満は 1 桁、それ以上は整数。
    static func bytes(_ value: UInt64) -> String {
        let (unit, index) = scale(value)
        guard index > 0 else {
            return "\(value) B"
        }
        let whole = value / unit
        return decimal(value, unit: unit, digits: whole < 10 ? 2 : (whole < 100 ? 1 : 0)) + " " + units[index]
    }

    /// 表の中で使う短い形（`1.2G`）。
    static func compactBytes(_ value: UInt64) -> String {
        let (unit, index) = scale(value)
        guard index > 0 else {
            return "\(value)B"
        }
        return decimal(value, unit: unit, digits: value / unit < 10 ? 1 : 0) + compactUnits[index]
    }

    /// kB で持つ量を `bytes` の形にする。
    static func kilobytes(_ value: UInt64) -> String {
        bytes(bytes(kilobytes: value))
    }

    static func rate(_ bytesPerSecond: UInt64) -> String {
        bytes(bytesPerSecond) + "/s"
    }

    /// `01:02:03`。1 日以上は `1d 01:02:03`。
    static func duration(seconds: Int) -> String {
        let total = max(0, seconds)
        let clock = [(total % 86_400) / 3600, (total % 3600) / 60, total % 60].map { padLeft("\($0)", 2, with: "0") }
            .joined(separator: ":")
        return total >= 86_400 ? "\(total / 86_400)d \(clock)" : clock
    }

    /// 千分率を `12.3` の形にする。
    static func tenths(_ value: Int) -> String {
        let clamped = max(0, value)
        return "\(clamped / 10).\(clamped % 10)"
    }

    /// 100 倍した値を `0.52` の形にする。
    static func hundredths(_ value: Int) -> String {
        let clamped = max(0, value)
        return "\(clamped / 100)." + padLeft("\(clamped % 100)", 2, with: "0")
    }

    /// 千分率を幅 6 の ` 12.3%` の形にする。
    static func percent(_ share: Int) -> String {
        padLeft(tenths(share) + "%", 6)
    }

    /// 収集の間隔を `0.25s`・`1s` の形にする。
    static func interval(milliseconds: Int) -> String {
        let whole = "\(milliseconds / 1000)"
        var fraction = padLeft("\(milliseconds % 1000)", 3, with: "0")
        while fraction.hasSuffix("0") {
            fraction.removeLast()
        }
        return (fraction.isEmpty ? whole : whole + "." + fraction) + "s"
    }

    /// kB をバイトにする（あふれたら上限）。
    static func bytes(kilobytes: UInt64) -> UInt64 {
        let (bytes, overflowed) = kilobytes.multipliedReportingOverflow(by: 1024)
        return overflowed ? UInt64.max : bytes
    }

    /// `width` 桁で切る。
    static func clip(_ text: String, _ width: Int) -> String {
        String(text.prefix(max(0, width)))
    }

    /// 左寄せで幅をそろえる。長いものは切る。
    static func pad(_ text: String, _ width: Int) -> String {
        let count = text.count
        return count >= width ? String(text.prefix(max(0, width))) : text + String(repeating: " ", count: width - count)
    }

    /// 右寄せで幅をそろえる。長いものは切る。
    static func padLeft(_ text: String, _ width: Int, with filler: Character = " ") -> String {
        let count = text.count
        return count >= width
            ? String(text.prefix(max(0, width))) : String(repeating: filler, count: width - count) + text
    }

    /// 1024 で割れるだけ割ったときの単位（バイト数）と、その番号。
    private static func scale(_ value: UInt64) -> (UInt64, Int) {
        var unit: UInt64 = 1
        var index = 0
        while value / unit >= 1024, index < units.count - 1 {
            unit *= 1024
            index += 1
        }
        return (unit, index)
    }

    /// `value / unit` を小数 `digits` 桁（四捨五入）の文字にする。
    private static func decimal(_ value: UInt64, unit: UInt64, digits: Int) -> String {
        let factor: UInt64 = digits == 2 ? 100 : (digits == 1 ? 10 : 1)
        var whole = value / unit
        // 余りは unit 未満（2^40 以下）なので、100 を掛けてもあふれない
        var fraction = ((value % unit) * factor + unit / 2) / unit
        if fraction >= factor {
            whole += 1
            fraction = 0
        }
        return digits == 0 ? "\(whole)" : "\(whole)." + padLeft("\(fraction)", digits, with: "0")
    }
}
