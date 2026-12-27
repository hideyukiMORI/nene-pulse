/// 計測値の出どころ。読めなかったときに、どれが読めなかったかを言うために使う。
public enum ProcSource: Sendable, Hashable {
    /// `/proc/stat`
    case stat
    /// `/proc/meminfo`
    case meminfo
    /// `/proc/net/dev`
    case netDev
    /// `/proc/loadavg`
    case loadavg
    /// `/proc/uptime`
    case uptime
    /// `/sys/class/thermal/thermal_zone0/temp`
    case temperature
}
