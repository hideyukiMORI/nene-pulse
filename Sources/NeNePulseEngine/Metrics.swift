import NeNePulseCore

/// 1 回の収集から画面に出す値。Render はこれを読むだけ。
public struct Metrics: Sendable, Hashable {
    public let cpu: Permille
    public let cores: [Permille]
    public let memory: MemoryReading
    public let network: NetworkRates
    public let processes: ProcessSummary
    public let load: LoadAverage
    public let uptime: Uptime
    /// センサーが無い機械では nil。
    public let temperature: Temperature?

    /// 今回の計測値と、前回との差から作る。前回が無ければ（最初の 1 回）、使用率と速度は 0。
    public static func measure(_ current: SystemReading, since prior: PriorReading?, host: HostFacts) -> Metrics {
        var cpu = Permille.zero
        var cores = current.cpu.cores.map { _ in Permille.zero }
        if let previous = prior?.reading.cpu {
            cpu = Rate.cpu(from: previous.total, to: current.cpu.total)
            // コアの数が変わっていたら、前回に無いコアは 0 のまま
            for (index, times) in current.cpu.cores.enumerated() where index < previous.cores.count {
                cores[index] = Rate.cpu(from: previous.cores[index], to: times)
            }
        }
        return Metrics(
            cpu: cpu, cores: cores, memory: current.memory,
            network: .measure(current.interfaces, since: prior),
            processes: .measure(current, since: prior, host: host), load: current.load, uptime: current.uptime,
            temperature: current.temperature)
    }
}
