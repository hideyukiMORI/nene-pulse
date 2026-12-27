import NeNePulseCore

/// インターフェース 1 つの転送速度（バイト毎秒）と累積。
public struct InterfaceRate: Sendable, Hashable {
    public let name: String
    public let receivedPerSecond: UInt64
    public let sentPerSecond: UInt64
    public let receivedBytes: UInt64
    public let sentBytes: UInt64

    /// 合計に数えるか。ループバックと、コンテナや仮想ブリッジのインターフェースは二重に数えるので除く。
    public var countsTowardTotal: Bool {
        name != "lo" && !["veth", "br-", "docker"].contains { name.hasPrefix($0) }
    }

    /// 前回に同じ名前が無ければ速度は 0。
    static func measure(_ current: InterfaceReading, since prior: PriorReading?) -> InterfaceRate {
        var received: UInt64 = 0
        var sent: UInt64 = 0
        if let prior, let previous = prior.reading.interfaces.first(where: { $0.name == current.name }) {
            let elapsed = prior.elapsedMilliseconds
            received = Rate.perSecond(
                from: previous.receivedBytes, to: current.receivedBytes, elapsedMilliseconds: elapsed)
            sent = Rate.perSecond(from: previous.sentBytes, to: current.sentBytes, elapsedMilliseconds: elapsed)
        }
        return InterfaceRate(
            name: current.name, receivedPerSecond: received, sentPerSecond: sent, receivedBytes: current.receivedBytes,
            sentBytes: current.sentBytes)
    }
}
