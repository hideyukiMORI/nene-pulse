/// `/proc/uptime` から読んだ稼働時間。
public struct Uptime: Sendable, Hashable {
    public let seconds: Int

    /// `3600.50 7000.00` の先頭を読み、秒より下を切り捨てる。
    public static func parse(_ text: String) -> ParseOutcome<Uptime> {
        guard let field = text.split(whereSeparator: { $0 == " " || $0 == "\n" }).first else {
            return .rejected(.tooFewFields)
        }
        switch DecimalText.scaled(field, fractionDigits: 0) {
        case .parsed(let seconds):
            return .parsed(Uptime(seconds: seconds))
        case .rejected(let reason):
            return .rejected(reason)
        }
    }
}
