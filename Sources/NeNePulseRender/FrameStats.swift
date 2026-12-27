/// 描画と収集にかかった時間。合成ルートが測って渡す（Render は時計を読まない）。
public struct FrameStats: Sendable, Hashable {
    public let framesPerSecond: Int
    public let frameMicroseconds: Int
    /// 前のフレームから変わったセルの数。
    public let changedCells: Int
    public let collectMicroseconds: Int

    public init(framesPerSecond: Int, frameMicroseconds: Int, changedCells: Int, collectMicroseconds: Int) {
        self.framesPerSecond = framesPerSecond
        self.frameMicroseconds = frameMicroseconds
        self.changedCells = changedCells
        self.collectMicroseconds = collectMicroseconds
    }

    public static let none = FrameStats(
        framesPerSecond: 0, frameMicroseconds: 0, changedCells: 0, collectMicroseconds: 0)
}
