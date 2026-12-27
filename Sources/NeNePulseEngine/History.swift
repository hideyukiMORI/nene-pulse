import NeNePulseCore

/// グラフに出す履歴。どれも同じ件数で、添字 0 がいちばん古い。
public struct History: Sendable, Hashable {
    public static let capacity = 240

    /// CPU の使用率（千分率）。
    public private(set) var cpu = RingBuffer<Int>.empty(capacity: capacity)
    /// メモリの使用率（千分率）。
    public private(set) var memory = RingBuffer<Int>.empty(capacity: capacity)
    /// 受信の速度（バイト毎秒）。
    public private(set) var received = RingBuffer<UInt64>.empty(capacity: capacity)
    /// 送信の速度（バイト毎秒）。
    public private(set) var sent = RingBuffer<UInt64>.empty(capacity: capacity)

    mutating func record(_ metrics: Metrics) {
        cpu.append(metrics.cpu.value)
        memory.append(metrics.memory.usedShare.value)
        received.append(metrics.network.receivedPerSecond)
        sent.append(metrics.network.sentPerSecond)
    }

    mutating func reset() {
        cpu.removeAll()
        memory.removeAll()
        received.removeAll()
        sent.removeAll()
    }
}
