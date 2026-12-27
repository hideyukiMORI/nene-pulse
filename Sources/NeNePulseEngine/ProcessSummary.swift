import NeNePulseCore

/// プロセス全体の集計。
public struct ProcessSummary: Sendable, Hashable {
    public let entries: [ProcessUsage]
    /// 実行中（状態が `R`）の数。
    public let runningCount: Int
    public let threadCount: Int

    /// 上位 `limit` 件。同じ値のときは PID の小さい順にして、並びが毎回入れ替わらないようにする。
    public func top(by order: ProcessOrder, limit: Int) -> [ProcessUsage] {
        let sorted = entries.sorted { left, right in
            let (first, second) = Self.keys(left, right, order)
            if first.0 != first.1 {
                return first.0 > first.1
            }
            if second.0 != second.1 {
                return second.0 > second.1
            }
            return left.pid < right.pid
        }
        return Array(sorted.prefix(max(0, limit)))
    }

    /// 比べる値の組（第 1 の鍵・第 2 の鍵）。
    private static func keys(
        _ left: ProcessUsage, _ right: ProcessUsage, _ order: ProcessOrder
    ) -> ((UInt64, UInt64), (UInt64, UInt64)) {
        let cpu = (UInt64(left.cpuPermille), UInt64(right.cpuPermille))
        let memory = (left.residentKB, right.residentKB)
        switch order {
        case .cpu:
            return (cpu, memory)
        case .memory:
            return (memory, cpu)
        }
    }

    /// 前回に同じ PID が無いか、CPU 時間が巻き戻っていれば（PID の使い回し）、CPU の使用率は 0。
    static func measure(_ current: SystemReading, since prior: PriorReading?, host: HostFacts) -> ProcessSummary {
        var previousTicks: [Int32: UInt64] = [:]
        for process in prior?.reading.processes ?? [] {
            previousTicks[process.pid] = process.cpuTicks
        }
        let ceiling = max(1, current.cpu.cores.count) * 1000
        let entries = current.processes.map { process in
            var cpu = 0
            if let prior, let previous = previousTicks[process.pid], process.cpuTicks >= previous {
                cpu = Rate.process(
                    ticks: process.cpuTicks - previous, elapsedMilliseconds: prior.elapsedMilliseconds,
                    ticksPerSecond: host.clockTicksPerSecond, ceiling: ceiling)
            }
            let (resident, overflowed) = process.residentPages.multipliedReportingOverflow(
                by: UInt64(host.pageKilobytes))
            let residentKB = overflowed ? UInt64.max : resident
            return ProcessUsage(
                pid: process.pid, name: process.name, state: process.state, cpuPermille: cpu,
                memoryShare: .share(of: residentKB, in: current.memory.totalKB), residentKB: residentKB,
                threadCount: process.threadCount)
        }
        return ProcessSummary(
            entries: entries, runningCount: entries.filter { $0.state == "R" }.count,
            threadCount: entries.reduce(0) { $0 &+ $1.threadCount })
    }
}
