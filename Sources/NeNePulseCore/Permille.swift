/// 千分率（0〜1000）。使用率の持ち方。小数点つきの % に直すのは Render だけ。
public struct Permille: Sendable, Hashable, Comparable {
    public let value: Int

    private init(value: Int) {
        self.value = value
    }

    public static let zero = Permille(value: 0)
    public static let full = Permille(value: 1000)

    /// 0〜1000 に収めて作る。
    public static func clamped(_ value: Int) -> Permille {
        Permille(value: min(1000, max(0, value)))
    }

    /// 全体に対する部分の割合。全体が 0 なら 0、部分が全体より大きければ 1000。
    public static func share(of part: UInt64, in whole: UInt64) -> Permille {
        guard whole > 0 else {
            return .zero
        }
        let capped = min(part, whole)
        // capped * 1000 が UInt64 に収まらない大きさのときは、先に全体を 1000 で割る（ADR 0001 の X-m）
        let scaled = capped > UInt64.max / 1000 ? capped / (whole / 1000) : capped * 1000 / whole
        return clamped(Int(min(scaled, 1000)))
    }

    public static func < (lhs: Permille, rhs: Permille) -> Bool {
        lhs.value < rhs.value
    }
}
