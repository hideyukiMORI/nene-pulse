/// 画面の状態を動かす出来事。
public enum PhaseEvent: Sendable, Hashable {
    /// 起動画面を見せ終えた。
    case bootFinished
    /// 最初の計測値がそろった。
    case initialized
    case togglePause
    case quit
}
