import NeNePulseCore
import NeNePulseEngine

@testable import NeNePulseRender

/// テストで使う見本の場面。
enum Fixture {
    static let host = HostFacts.make(
        hostName: "box", kernelRelease: "6.18.40.1-microsoft-standard-WSL2", clockTicksPerSecond: 100, pageKilobytes: 4)

    /// `cores` 個のコアと、名前に幅の広い文字や制御文字を含むプロセスを持つ 1 回の収集。
    static func reading(cores: Int, step: Int) -> SystemReading {
        var stat = "cpu \(cores * step * 30) 0 0 \(cores * step * 70) 0 0 0 0\n"
        for core in 0..<cores {
            stat += "cpu\(core) \(step * 30) 0 0 \(step * 70) 0 0 0 0\n"
        }
        let names = ["swift-build", "日本語のプロセス", "tab\there", "e\u{301}", "😀", String(repeating: "x", count: 300)]
        let processStats = names.enumerated().map { index, name in
            "\(index + 1) (\(name)) R 1 1 1 0 -1 0 0 0 0 0 \(step * (index + 1) * 20) 0 0 0 20 0 3 0 100 0 \(index * 5000) 0 0 0\n"
        }
        let netDev =
            "h\nh\n  eth0: \(step * 900_000) 0 0 0 0 0 0 0 \(step * 40_000) 0 0 0 0 0 0 0\n"
            + "    lo: 5 0 0 0 0 0 0 0 5 0 0 0 0 0 0 0\n"
        let texts = ProcTexts(
            system: SystemTexts(
                stat: stat,
                meminfo: "MemTotal: 16000000 kB\nMemFree: 2000000 kB\nMemAvailable: 6000000 kB\nSwapTotal: 4000000 kB\n"
                    + "SwapFree: 3000000 kB\nCached: 3000000 kB\nBuffers: 100000 kB\n",
                netDev: netDev),
            host: HostTexts(loadavg: "0.52 0.58 0.59 1/1234 5678\n", uptime: "90061.00 0\n", temperature: nil),
            processStats: processStats)
        guard case .read(let reading) = SystemReading.parse(texts) else {
            preconditionFailure("見本が読めない")
        }
        return reading
    }

    /// 起動画面のままのモニタ。
    static func booting(themeStep: Int = 0) -> Monitor {
        Monitor(themeStep: themeStep)
    }

    /// 計測中で、`samples` 回の収集を済ませたモニタ。
    static func running(cores: Int = 8, samples: Int = 3, themeStep: Int = 0) -> Monitor {
        var monitor = Monitor(themeStep: themeStep)
        monitor.handle(.bootFinished)
        monitor.handle(.initialized)
        for step in 0..<samples {
            monitor.record(.read(reading(cores: cores, step: step + 1)), elapsedMilliseconds: 1000, host: host)
        }
        return monitor
    }

    static func rain(_ size: ScreenSize, monitor: Monitor) -> Rain {
        var random = XorShift(seed: 42)
        var rain = Rain()
        let area = Dashboard.rainArea(size, monitor: monitor)
        rain.resize(columns: area.columns, rows: area.rows)
        for _ in 0..<60 {
            rain.step(density: 10, using: &random)
        }
        return rain
    }

    static func scene(_ monitor: Monitor, columns: Int, rows: Int) -> Scene {
        let size = ScreenSize(columns: columns, rows: rows)
        let status = StatusLine(
            host: host, clock: "2026-12-27 12:34:56",
            frame: FrameStats(
                framesPerSecond: 30, frameMicroseconds: 1234, changedCells: 321, collectMicroseconds: 800),
            bootProgress: .clamped(400))
        return Scene(monitor: monitor, rain: rain(size, monitor: monitor), status: status, size: size)
    }

    /// 格子の 1 行を文字列にする。
    static func line(_ grid: Grid, _ row: Int) -> String {
        String((0..<grid.size.columns).map { grid[$0, row].character })
    }

    /// 格子の全部を 1 つの文字列にする（行は改行で区切る）。
    static func text(_ grid: Grid) -> String {
        (0..<grid.size.rows).map { line(grid, $0) }.joined(separator: "\n")
    }
}
