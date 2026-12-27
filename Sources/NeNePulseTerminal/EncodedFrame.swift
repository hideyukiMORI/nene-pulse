/// 1 フレーム分の出力。
public struct EncodedFrame: Sendable, Hashable {
    /// 端末へ書くバイト列。変わったセルが無ければ空。
    public let bytes: [UInt8]
    /// 書いたセルの数。
    public let changedCells: Int
}
