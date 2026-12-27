/// 前回から届いたシグナル。
public struct ConsoleSignals: Sendable, Hashable {
    /// SIGINT・SIGTERM・SIGHUP・SIGQUIT。終了する。
    public let interrupted: Bool
    /// SIGWINCH。大きさを読み直して全面を描き直す。
    public let resized: Bool
}
