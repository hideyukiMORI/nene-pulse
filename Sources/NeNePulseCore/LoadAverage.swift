/// `/proc/loadavg` から読んだ負荷の平均（1 分・5 分・15 分）。値は 100 倍した整数（0.52 は 52）。
public struct LoadAverage: Sendable, Hashable {
    public let oneMinute: Int
    public let fiveMinutes: Int
    public let fifteenMinutes: Int

    /// `0.52 0.58 0.59 1/1234 5678` の先頭 3 つを読む。
    public static func parse(_ text: String) -> ParseOutcome<LoadAverage> {
        let fields = text.split(whereSeparator: { $0 == " " || $0 == "\n" })
        guard fields.count >= 3 else {
            return .rejected(.tooFewFields)
        }
        var values: [Int] = []
        for field in fields.prefix(3) {
            switch DecimalText.scaled(field, fractionDigits: 2) {
            case .parsed(let value):
                values.append(value)
            case .rejected(let reason):
                return .rejected(reason)
            }
        }
        return .parsed(LoadAverage(oneMinute: values[0], fiveMinutes: values[1], fifteenMinutes: values[2]))
    }
}
