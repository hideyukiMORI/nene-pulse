import NeNePulseCore
import NeNePulseEngine

/// SYSTEM パネル（ホスト名・カーネル・稼働時間・負荷・プロセスの数・時刻・描画と収集の時間）。
enum SystemPanel {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        canvas.box(rect, title: "SYSTEM", badge: badge(scene, canvas))
        let inner = rect.inner
        for (offset, row) in rows(scene).prefix(inner.height).enumerated() {
            canvas.write(row.0, x: inner.x + 1, y: inner.y + offset, style: canvas.ink(canvas.theme.dim))
            canvas.write(
                NumberText.clip(row.1, inner.width - 10), x: inner.x + 9, y: inner.y + offset,
                style: canvas.ink(canvas.theme.text))
        }
    }

    /// 右上の状態。読めなかった収集があれば STALE（画面の値は前のまま）。
    private static func badge(_ scene: Scene, _ canvas: Canvas) -> Segment {
        let theme = canvas.theme
        if scene.monitor.phase == .paused {
            return Segment(text: "PAUSED", style: canvas.ink(theme.crit, bold: true))
        }
        if scene.monitor.unreadable != nil {
            return Segment(text: "STALE", style: canvas.ink(theme.warn, bold: true))
        }
        return Segment(text: "LIVE", style: canvas.ink(theme.good, bold: true))
    }

    private static func rows(_ scene: Scene) -> [(String, String)] {
        let (host, frame) = (scene.status.host, scene.status.frame)
        var rows = [("HOST", host.hostName), ("KERNEL", host.kernelRelease + (host.isWsl ? "  [WSL2]" : ""))]
        if let metrics = scene.monitor.metrics {
            let load = [metrics.load.oneMinute, metrics.load.fiveMinutes, metrics.load.fifteenMinutes]
            let tasks = metrics.processes
            rows.append(("UPTIME", NumberText.duration(seconds: metrics.uptime.seconds)))
            rows.append(("LOAD", load.map(NumberText.hundredths).joined(separator: "  ")))
            rows.append(("TASKS", "\(tasks.entries.count) procs  \(tasks.runningCount) run  \(tasks.threadCount) thr"))
        }
        let frameTime = NumberText.tenths(frame.frameMicroseconds / 100)
        let every = NumberText.interval(milliseconds: scene.monitor.interval.milliseconds)
        rows.append(("CLOCK", scene.status.clock))
        rows.append(("RENDER", "\(frame.framesPerSecond) fps  \(frameTime) ms  \(frame.changedCells) cells"))
        rows.append(("COLLECT", "\(NumberText.tenths(frame.collectMicroseconds / 100)) ms  every \(every)"))
        return rows
    }
}
