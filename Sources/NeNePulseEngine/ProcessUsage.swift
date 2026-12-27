import NeNePulseCore

/// プロセス 1 つの使用量。
public struct ProcessUsage: Sendable, Hashable {
    public let pid: Int32
    public let name: String
    public let state: Character
    /// CPU の使用率（千分率。1 コアを使い切ると 1000。上限はコア数 × 1000）。
    public let cpuPermille: Int
    public let memoryShare: Permille
    public let residentKB: UInt64
    public let threadCount: Int
}
