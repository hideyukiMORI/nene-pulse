/// 受信か送信の 1 方向の値（NETWORK パネルの 2 行分）。
struct Flow: Sendable, Hashable {
    let label: String
    let perSecond: UInt64
    let total: UInt64
    let history: [UInt64]
}
