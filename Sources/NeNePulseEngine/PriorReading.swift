import NeNePulseCore

/// 差を取る相手（前回の計測値と、そこからの経過）。
public struct PriorReading: Sendable, Hashable {
    public let reading: SystemReading
    public let elapsedMilliseconds: Int

    public init(reading: SystemReading, elapsedMilliseconds: Int) {
        self.reading = reading
        self.elapsedMilliseconds = elapsedMilliseconds
    }
}
