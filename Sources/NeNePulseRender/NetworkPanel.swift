import NeNePulseCore
import NeNePulseEngine

/// NETWORK パネル（合計の転送速度と推移・インターフェースごとの速度）。
enum NetworkPanel {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let theme = canvas.theme
        let inner = rect.inner
        let network = scene.monitor.metrics?.network
        let badge = Segment(text: "\(network?.interfaces.count ?? 0) ifaces", style: canvas.ink(theme.dim))
        canvas.box(rect, title: "NETWORK", badge: badge)
        let history = scene.monitor.history
        let received = Flow(
            label: "RX ↓ ", perSecond: network?.receivedPerSecond ?? 0, total: network?.receivedBytes ?? 0,
            history: history.received.elements)
        let sent = Flow(
            label: "TX ↑ ", perSecond: network?.sentPerSecond ?? 0, total: network?.sentBytes ?? 0,
            history: history.sent.elements)
        draw(received, at: Span(x: inner.x, y: inner.y, width: inner.width), color: theme.good, on: &canvas)
        draw(sent, at: Span(x: inner.x, y: inner.y + 2, width: inner.width), color: theme.accent, on: &canvas)
        for (offset, interface) in (network?.interfaces ?? []).prefix(max(0, inner.height - 4)).enumerated() {
            let line =
                NumberText.pad(interface.name, 14) + " ↓"
                + NumberText.padLeft(NumberText.compactBytes(interface.receivedPerSecond), 6) + "/s  ↑"
                + NumberText.padLeft(NumberText.compactBytes(interface.sentPerSecond), 6) + "/s"
            let active = interface.receivedPerSecond > 0 || interface.sentPerSecond > 0
            canvas.write(
                NumberText.clip(line, inner.width - 2), x: inner.x + 1, y: inner.y + 4 + offset,
                style: canvas.ink(active ? theme.text : theme.dim))
        }
    }

    /// 速度と累計の 1 行と、その下の推移の 1 行。`span` はパネルの内側の幅。
    private static func draw(_ flow: Flow, at span: Span, color: UInt8, on canvas: inout Canvas) {
        canvas.write(
            NumberText.clip(flow.label + NumberText.rate(flow.perSecond), span.width - 14), x: span.x + 1, y: span.y,
            style: canvas.ink(color, bold: true))
        canvas.write(
            NumberText.padLeft(NumberText.compactBytes(flow.total), 10), x: span.x + span.width - 12, y: span.y,
            style: canvas.ink(canvas.theme.dim))
        canvas.sparkline(
            Span(x: span.x + 1, y: span.y + 1, width: span.width - 2), values: Canvas.normalized(flow.history),
            color: color)
    }
}
