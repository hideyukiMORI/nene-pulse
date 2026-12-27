/// 解析の結果。読めなかったら理由を返し、既定値へ黙って落とさない（ARC-010）。
public enum ParseOutcome<Value: Sendable & Hashable>: Sendable, Hashable {
    case parsed(Value)
    case rejected(ParseRejection)
}
