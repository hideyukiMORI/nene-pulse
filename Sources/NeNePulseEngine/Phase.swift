/// 画面の状態。起動画面 → 初期化 → 計測中 ⇄ 一時停止 → 終了。
public enum Phase: Sendable, Hashable {
    case boot
    case initializing
    case running
    case paused
    case shutdown

    /// 出来事を受けた後の状態。図に無い組み合わせでは動かない。終了からはどこへも行かない。
    public func handling(_ event: PhaseEvent) -> Phase {
        switch (self, event) {
        case (.shutdown, _):
            return .shutdown
        case (_, .quit):
            return .shutdown
        case (.boot, .bootFinished):
            return .initializing
        case (.initializing, .initialized):
            return .running
        case (.running, .togglePause):
            return .paused
        case (.paused, .togglePause):
            return .running
        case (.boot, .initialized), (.boot, .togglePause), (.initializing, .bootFinished),
            (.initializing, .togglePause),
            (.running, .bootFinished), (.running, .initialized), (.paused, .bootFinished), (.paused, .initialized):
            return self
        }
    }

    /// 起動画面を出している間か。
    public var isStartingUp: Bool {
        self == .boot || self == .initializing
    }
}
