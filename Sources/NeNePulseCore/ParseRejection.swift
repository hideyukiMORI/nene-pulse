/// `/proc` のテキストを値にできなかった理由。
public enum ParseRejection: Sendable, Hashable {
    /// 要る行が無い（`/proc/stat` の `cpu` 行・`/proc/meminfo` の `MemTotal` など）。
    case missingLine
    /// 行の項目が足りない。
    case tooFewFields
    /// 数字であるはずの項目が数字でない。
    case notANumber
}
