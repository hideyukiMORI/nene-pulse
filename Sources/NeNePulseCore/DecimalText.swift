/// 小数の文字列（`0.52`・`3600.50`）を、`Double` を通さずに整数にする。
enum DecimalText {
    /// 小数点以下 `fractionDigits` 桁までを残した整数（`0.52` を 2 桁で読むと 52）。それより下の桁は切り捨てる。負の数は読まない。
    static func scaled(_ text: Substring, fractionDigits: Int) -> ParseOutcome<Int> {
        let parts = text.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        guard let wholeText = parts.first, let whole = digits(wholeText) else {
            return .rejected(.notANumber)
        }
        var fraction = 0
        if parts.count == 2 {
            let kept = parts[1].prefix(fractionDigits)
            guard let value = digits(kept.isEmpty ? "0" : kept), digits(parts[1].isEmpty ? "0" : parts[1]) != nil else {
                return .rejected(.notANumber)
            }
            fraction = value * power(fractionDigits - kept.count)
        }
        return .parsed(whole * power(fractionDigits) + fraction)
    }

    /// 数字だけの文字列を整数にする。空・符号つき・大きすぎるものは nil。
    private static func digits(_ text: Substring) -> Int? {
        guard !text.isEmpty, text.utf8.allSatisfy({ (48...57).contains($0) }), text.count <= 15 else {
            return nil
        }
        return Int(text)
    }

    private static func power(_ exponent: Int) -> Int {
        (0..<max(0, exponent)).reduce(1) { value, _ in value * 10 }
    }
}
