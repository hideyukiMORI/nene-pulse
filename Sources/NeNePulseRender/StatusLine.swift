import NeNePulseCore

/// 計測値と状態のほかに画面へ出すもの。
public struct StatusLine: Sendable, Hashable {
    public let host: HostFacts
    /// いまの時刻の文字列（合成ルートが作る）。
    public let clock: String
    public let frame: FrameStats
    /// 起動画面の進み具合。
    public let bootProgress: Permille

    public init(host: HostFacts, clock: String, frame: FrameStats, bootProgress: Permille) {
        self.host = host
        self.clock = clock
        self.frame = frame
        self.bootProgress = bootProgress
    }
}
