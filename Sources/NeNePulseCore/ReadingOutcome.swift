/// 1 回の収集を値にした結果。
public enum ReadingOutcome: Sendable, Hashable {
    case read(SystemReading)
    /// どれかが読めなかった（最初に読めなかったもの）。
    case unreadable(ProcSource)
}
