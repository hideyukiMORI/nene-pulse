/// 1 回の収集の計測値（累積のまま）。使用率や転送速度は、2 回の差から Engine が出す。
public struct SystemReading: Sendable, Hashable {
    public let cpu: CpuReading
    public let memory: MemoryReading
    public let interfaces: [InterfaceReading]
    public let processes: [ProcessReading]
    public let load: LoadAverage
    public let uptime: Uptime
    /// センサーが無い機械では nil。
    public let temperature: Temperature?

    /// テキストを値にする。機械全体の計測値が 1 つでも読めなければ、その出どころを返す。
    /// プロセスは読んでいる間に消えるものなので、読めなかった分は黙って数えない。
    public static func parse(_ texts: ProcTexts) -> ReadingOutcome {
        guard case .parsed(let cpu) = CpuReading.parse(texts.system.stat) else {
            return .unreadable(.stat)
        }
        guard case .parsed(let memory) = MemoryReading.parse(texts.system.meminfo) else {
            return .unreadable(.meminfo)
        }
        guard case .parsed(let interfaces) = InterfaceReading.parseAll(texts.system.netDev) else {
            return .unreadable(.netDev)
        }
        guard case .parsed(let load) = LoadAverage.parse(texts.host.loadavg) else {
            return .unreadable(.loadavg)
        }
        guard case .parsed(let uptime) = Uptime.parse(texts.host.uptime) else {
            return .unreadable(.uptime)
        }
        var temperature: Temperature?
        if let text = texts.host.temperature {
            guard case .parsed(let value) = Temperature.parse(text) else {
                return .unreadable(.temperature)
            }
            temperature = value
        }
        return .read(
            SystemReading(
                cpu: cpu, memory: memory, interfaces: interfaces, processes: processes(texts.processStats), load: load,
                uptime: uptime, temperature: temperature))
    }

    private static func processes(_ stats: [String]) -> [ProcessReading] {
        var readings: [ProcessReading] = []
        for text in stats {
            if case .parsed(let reading) = ProcessReading.parse(text) {
                readings.append(reading)
            }
        }
        return readings
    }
}
