import NeNePulseCore

/// テストで使う見本の計測値。
enum Fixture {
    static let host = HostFacts.make(
        hostName: "box", kernelRelease: "6.8.0-45-generic", clockTicksPerSecond: 100, pageKilobytes: 4)

    static let header = "Inter-| Receive | Transmit\n face |bytes packets|bytes packets\n"

    /// `/proc/[pid]/stat` の 1 行（utime に CPU 時間を全部入れ、stime は 0）。
    static func processStat(pid: Int, ticks: Int, pages: Int, state: String = "S") -> String {
        "\(pid) (proc\(pid)) \(state) 1 1 1 0 -1 0 0 0 0 0 \(ticks) 0 0 0 20 0 2 0 100 0 \(pages) 0 0 0\n"
    }

    /// 2 コアの機械の 1 回の収集。`busy` は各コアの user の tick、`idle` は各コアの idle の tick。
    static func texts(busy: Int, idle: Int, network: String = "", processStats: [String] = []) -> ProcTexts {
        let stat =
            "cpu \(busy * 2) 0 0 \(idle * 2) 0 0 0 0\ncpu0 \(busy) 0 0 \(idle) 0 0 0 0\ncpu1 \(busy) 0 0 \(idle) 0 0 0 0\n"
        return ProcTexts(
            system: SystemTexts(
                stat: stat, meminfo: "MemTotal: 8000 kB\nMemFree: 2000 kB\nMemAvailable: 6000 kB\n",
                netDev: header + network),
            host: HostTexts(loadavg: "0.10 0.20 0.30 1/5 99\n", uptime: "120.00 0.00\n", temperature: nil),
            processStats: processStats)
    }

    static func reading(busy: Int, idle: Int, network: String = "", processStats: [String] = []) -> SystemReading {
        guard
            case .read(let reading) = SystemReading.parse(
                texts(busy: busy, idle: idle, network: network, processStats: processStats))
        else {
            preconditionFailure("見本が読めない")
        }
        return reading
    }

    static func interface(_ name: String, received: Int, sent: Int) -> String {
        "\(name): \(received) 0 0 0 0 0 0 0 \(sent) 0 0 0 0 0 0 0\n"
    }
}
