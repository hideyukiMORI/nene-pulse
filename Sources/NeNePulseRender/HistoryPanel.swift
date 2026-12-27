import NeNePulseCore
import NeNePulseEngine

/// HISTORY パネル（デジタルレインの上に、CPU とネットワーク受信の履歴のグラフを重ねる・FR-07）。
enum HistoryPanel {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let theme = canvas.theme
        let inner = rect.inner
        let history = scene.monitor.history
        let badge = Segment(
            text: "rain \(scene.monitor.rainDensity)  \(history.cpu.count)/\(History.capacity)",
            style: canvas.ink(theme.dim))
        canvas.box(rect, title: "HISTORY / RAIN", badge: badge)
        canvas.rain(scene.rain, in: inner)
        let half = inner.width / 2
        let left = Rect(x: inner.x + 1, y: inner.y, width: half - 2, height: inner.height)
        let right = Rect(x: inner.x + half + 1, y: inner.y, width: inner.width - half - 2, height: inner.height)
        canvas.areaChart(left, values: history.cpu.elements) { theme.level($0) }
        canvas.areaChart(right, values: Canvas.normalized(history.received.elements)) { _ in theme.good }
        let accent = canvas.ink(theme.accent, bold: true)
        canvas.write(
            NumberText.clip(" CPU " + NumberText.percent(history.cpu.last ?? 0) + " ", left.width), x: left.x,
            y: left.y,
            style: accent)
        canvas.write(
            NumberText.clip(" NET ↓ " + NumberText.rate(history.received.last ?? 0) + " ", right.width), x: right.x,
            y: right.y, style: accent)
    }
}
