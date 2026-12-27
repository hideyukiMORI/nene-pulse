/// `/proc/[pid]/stat` から読んだ、プロセス 1 つの計測値。
public struct ProcessReading: Sendable, Hashable {
    public let pid: Int32
    public let name: String
    /// 状態の 1 文字（`R` は実行中、`S` は待ち）。
    public let state: Character
    /// utime と stime の合計（clock tick）。
    public let cpuTicks: UInt64
    public let threadCount: Int
    /// 常駐しているページの数。
    public let residentPages: UInt64

    /// `/proc/[pid]/stat` のテキストを読む。名前は空白や括弧を含みうるので、最後の `)` で区切る。
    public static func parse(_ text: String) -> ParseOutcome<ProcessReading> {
        guard let open = text.firstIndex(of: "("), let close = text.lastIndex(of: ")"), open < close else {
            return .rejected(.tooFewFields)
        }
        guard let pid = Int32(text[..<open].filter { $0 != " " }) else {
            return .rejected(.notANumber)
        }
        // rest[0] が 3 番目の項目（state）。N 番目の項目は rest[N - 3]。
        let rest = text[text.index(after: close)...].split(whereSeparator: { $0 == " " || $0 == "\n" })
        guard rest.count >= 22, let state = rest[0].first else {
            return .rejected(.tooFewFields)
        }
        guard let user = UInt64(rest[11]), let system = UInt64(rest[12]), let threads = Int(rest[17]),
            let resident = Int64(rest[21])
        else {
            return .rejected(.notANumber)
        }
        return .parsed(
            ProcessReading(
                pid: pid, name: String(text[text.index(after: open)..<close]), state: state, cpuTicks: user &+ system,
                threadCount: threads, residentPages: UInt64(max(0, resident))))
    }
}
