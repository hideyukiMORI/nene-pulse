/// 負荷・稼働時間・温度のテキスト（Probe が読んだまま）。
public struct HostTexts: Sendable, Hashable {
    public let loadavg: String
    public let uptime: String
    /// 温度のファイルの中身。センサーが無い機械（WSL など）では nil。
    public let temperature: String?

    public init(loadavg: String, uptime: String, temperature: String?) {
        self.loadavg = loadavg
        self.uptime = uptime
        self.temperature = temperature
    }
}
