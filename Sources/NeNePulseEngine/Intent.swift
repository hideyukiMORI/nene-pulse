/// 人の操作。
public enum Intent: Sendable, Hashable {
    case quit
    case togglePause
    /// 履歴を消す。
    case reset
    case faster
    case slower
    case nextTheme
    case sortByCpu
    case sortByMemory
    /// 雨を濃く。
    case denser
    /// 雨を薄く。
    case sparser

    /// 文字のキーの割り当て。
    static let bindings: [Character: Intent] = [
        "q": .quit, "Q": .quit, " ": .togglePause, "r": .reset, "R": .reset, "+": .faster, "=": .faster, "-": .slower,
        "_": .slower, "t": .nextTheme, "T": .nextTheme, "c": .sortByCpu, "C": .sortByCpu, "m": .sortByMemory,
        "M": .sortByMemory, "]": .denser, "[": .sparser,
    ]
}
