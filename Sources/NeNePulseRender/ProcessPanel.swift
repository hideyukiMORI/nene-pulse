import NeNePulseCore
import NeNePulseEngine

/// TOP PROCESS パネル（上位のプロセスの表）。
enum ProcessPanel {
    /// 表に出す行数の上限。
    static let limit = 10

    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let theme = canvas.theme
        let inner = rect.inner
        let order = scene.monitor.order
        let processes = scene.monitor.metrics?.processes
        let sort = order == .cpu ? "CPU" : "MEM"
        let badge = Segment(
            text: "sort: \(sort)  \(processes?.entries.count ?? 0) tasks", style: canvas.ink(theme.dim))
        canvas.box(rect, title: "TOP PROCESS", badge: badge)
        guard inner.height > 0 else {
            return
        }
        let nameWidth = max(8, inner.width - 41)
        let header =
            NumberText.padLeft("PID", 7) + " " + NumberText.pad("NAME", nameWidth)
            + NumberText.padLeft((order == .cpu ? "▼" : " ") + "CPU%", 7)
            + NumberText.padLeft((order == .memory ? "▼" : " ") + "MEM%", 7) + NumberText.padLeft("RSS", 9)
            + NumberText.padLeft("THR", 5) + "  S"
        canvas.write(
            NumberText.clip(header, inner.width - 2), x: inner.x + 1, y: inner.y,
            style: canvas.ink(theme.title, bold: true))
        let top = processes?.top(by: order, limit: min(limit, inner.height - 1)) ?? []
        for (offset, process) in top.enumerated() {
            let cells = row(process, nameWidth: nameWidth, first: offset == 0, scene: scene)
            var x = inner.x + 1
            for cell in cells where x < inner.maxX - 1 {
                x += canvas.write(
                    NumberText.clip(cell.text, inner.maxX - 1 - x), x: x, y: inner.y + 1 + offset, style: cell.style)
            }
        }
    }

    /// 表の 1 行（左から順の、色の付いた切れ）。
    private static func row(
        _ process: ProcessUsage, nameWidth: Int, first: Bool, scene: Scene
    ) -> [Segment] {
        let theme = scene.theme
        let order = scene.monitor.order
        let base = theme.style(first ? theme.accent : theme.text, bold: first)
        let memory = process.memoryShare.value
        return [
            Segment(text: NumberText.padLeft("\(process.pid)", 7) + " ", style: theme.style(theme.dim)),
            Segment(text: NumberText.pad(process.name, nameWidth), style: base),
            Segment(
                text: NumberText.padLeft(NumberText.tenths(process.cpuPermille), 7),
                style: theme.style(theme.level(min(1000, process.cpuPermille)), bold: order == .cpu)),
            Segment(
                text: NumberText.padLeft(NumberText.tenths(memory), 7),
                style: theme.style(theme.level(memory * 2), bold: order == .memory)),
            Segment(
                text: NumberText.padLeft(NumberText.compactBytes(NumberText.bytes(kilobytes: process.residentKB)), 9),
                style: base),
            Segment(text: NumberText.padLeft("\(process.threadCount)", 5), style: theme.style(theme.dim)),
            Segment(
                text: "  " + String(process.state), style: theme.style(process.state == "R" ? theme.good : theme.dim)),
        ]
    }
}
