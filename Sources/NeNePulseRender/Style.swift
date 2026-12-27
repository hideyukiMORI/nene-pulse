/// セルの色と太さ。色は 256 色パレットの番号。
public struct Style: Sendable, Hashable {
    public let foreground: UInt8
    /// 背景色。端末の既定の背景を使うなら nil。
    public let background: UInt8?
    public let bold: Bool
}
