/// 1 回の収集で Probe が読んだテキストの全部。
public struct ProcTexts: Sendable, Hashable {
    public let system: SystemTexts
    public let host: HostTexts
    /// `/proc/[pid]/stat` の中身（読めたものだけ）。
    public let processStats: [String]

    public init(system: SystemTexts, host: HostTexts, processStats: [String]) {
        self.system = system
        self.host = host
        self.processStats = processStats
    }
}
