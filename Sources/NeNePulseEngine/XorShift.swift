/// 決定的な乱数源（xorshift64）。同じシードなら同じ列になる。
public struct XorShift: RandomNumberGenerator, Sendable, Hashable {
    private var state: UInt64

    /// シード 0 は列が動かないので、決まった値に替える。
    public init(seed: UInt64) {
        state = seed == 0 ? 0x9E37_79B9_7F4A_7C15 : seed
    }

    public mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}
