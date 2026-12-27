import NeNePulseCore

/// ネットワークの転送速度。合計は `countsTowardTotal` のインターフェースだけを足す。
public struct NetworkRates: Sendable, Hashable {
    public let interfaces: [InterfaceRate]
    public let receivedPerSecond: UInt64
    public let sentPerSecond: UInt64
    public let receivedBytes: UInt64
    public let sentBytes: UInt64

    static func measure(_ current: [InterfaceReading], since prior: PriorReading?) -> NetworkRates {
        let interfaces = current.map { InterfaceRate.measure($0, since: prior) }
        let counted = interfaces.filter(\.countsTowardTotal)
        return NetworkRates(
            interfaces: interfaces, receivedPerSecond: counted.reduce(0) { $0 &+ $1.receivedPerSecond },
            sentPerSecond: counted.reduce(0) { $0 &+ $1.sentPerSecond },
            receivedBytes: counted.reduce(0) { $0 &+ $1.receivedBytes },
            sentBytes: counted.reduce(0) { $0 &+ $1.sentBytes })
    }
}
