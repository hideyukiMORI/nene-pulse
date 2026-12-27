import NeNePulseEngine

/// 1 フレームを描くのに要るものの全部。
public struct Scene: Sendable, Hashable {
    public let monitor: Monitor
    public let rain: Rain
    public let status: StatusLine
    public let size: ScreenSize

    public init(monitor: Monitor, rain: Rain, status: StatusLine, size: ScreenSize) {
        self.monitor = monitor
        self.rain = rain
        self.status = status
        self.size = size
    }

    var theme: Theme {
        .at(step: monitor.themeStep)
    }
}
