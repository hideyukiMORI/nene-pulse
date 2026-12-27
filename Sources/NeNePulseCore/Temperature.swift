/// `/sys/class/thermal/thermal_zone*/temp` から読んだ温度。値は 1000 倍した摂氏（45000 は 45.0 度）。
public struct Temperature: Sendable, Hashable {
    public let millidegrees: Int

    /// `45000` のような 1 行を読む。
    public static func parse(_ text: String) -> ParseOutcome<Temperature> {
        guard let field = text.split(whereSeparator: { $0 == " " || $0 == "\n" }).first else {
            return .rejected(.tooFewFields)
        }
        guard let value = Int(field) else {
            return .rejected(.notANumber)
        }
        return .parsed(Temperature(millidegrees: value))
    }
}
