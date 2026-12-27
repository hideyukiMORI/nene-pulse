import NeNePulseCore
import NeNePulseEngine

/// MEMORY パネル（使用量・キャッシュとバッファ・スワップ・使用率の推移）。
enum MemoryPanel {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let theme = canvas.theme
        let inner = rect.inner
        guard let memory = scene.monitor.metrics?.memory else {
            canvas.box(rect, title: "MEMORY", badge: Segment(text: "", style: canvas.ink(theme.dim)))
            return
        }
        let badge = Segment(text: NumberText.kilobytes(memory.totalKB), style: canvas.ink(theme.dim))
        canvas.box(rect, title: "MEMORY", badge: badge)
        let limit = inner.width - 8
        canvas.gauge("USED", share: memory.usedShare.value, row: inner.y, in: inner)
        let used = "\(NumberText.kilobytes(memory.usedKB)) used / \(NumberText.kilobytes(memory.availableKB)) avail"
        canvas.write(NumberText.clip(used, limit), x: inner.x + 7, y: inner.y + 1, style: canvas.ink(theme.text))
        var line = ""
        for (name, amount) in [("CACHE", memory.cachedKB), ("BUF", memory.buffersKB), ("FREE", memory.freeKB)] {
            line += name + " " + NumberText.compactBytes(NumberText.bytes(kilobytes: amount)) + "   "
        }
        canvas.write(
            NumberText.clip(line, inner.width - 2), x: inner.x + 1, y: inner.y + 2, style: canvas.ink(theme.text))
        canvas.gauge("SWAP", share: memory.swapShare.value, row: inner.y + 3, in: inner)
        let swap = "\(NumberText.kilobytes(memory.swapUsedKB)) / \(NumberText.kilobytes(memory.swapTotalKB))"
        canvas.write(NumberText.clip(swap, limit), x: inner.x + 7, y: inner.y + 4, style: canvas.ink(theme.text))
        canvas.write("TREND", x: inner.x + 1, y: inner.y + 5, style: canvas.ink(theme.dim))
        canvas.sparkline(
            Span(x: inner.x + 7, y: inner.y + 5, width: limit), values: scene.monitor.history.memory.elements,
            color: theme.accent)
    }
}
