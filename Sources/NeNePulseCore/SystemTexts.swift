/// 機械全体の計測値のテキスト（Probe が読んだまま）。
public struct SystemTexts: Sendable, Hashable {
    public let stat: String
    public let meminfo: String
    public let netDev: String

    public init(stat: String, meminfo: String, netDev: String) {
        self.stat = stat
        self.meminfo = meminfo
        self.netDev = netDev
    }
}
