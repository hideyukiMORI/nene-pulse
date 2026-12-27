/// CPU の累積時間（clock tick）。起動してからの合計で、使用率は 2 回の差から出す。
public struct CpuTimes: Sendable, Hashable {
    /// user から steal までの合計。
    public let total: UInt64
    /// idle と iowait の合計。
    public let idle: UInt64

    public init(total: UInt64, idle: UInt64) {
        self.total = total
        self.idle = idle
    }
}
