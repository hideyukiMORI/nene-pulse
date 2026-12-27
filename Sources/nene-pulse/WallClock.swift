import Glibc

/// 壁時計。画面の CLOCK の欄に出す文字列を作る（時計を読むのは合成ルートだけ・ARC-007）。
enum WallClock {
    /// `2026-12-27 12:34:56` の形（その機械の地方時）。
    static func text() -> String {
        var now = time(nil)
        var parts = tm()
        localtime_r(&now, &parts)
        let date = [Int(parts.tm_year) + 1900, Int(parts.tm_mon) + 1, Int(parts.tm_mday)].map(twoDigits)
        let clock = [Int(parts.tm_hour), Int(parts.tm_min), Int(parts.tm_sec)].map(twoDigits)
        return date.joined(separator: "-") + " " + clock.joined(separator: ":")
    }

    private static func twoDigits(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }
}
