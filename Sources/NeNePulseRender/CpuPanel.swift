import NeNePulseCore
import NeNePulseEngine

/// CPU パネル（合計とコア別の使用率・温度）。
enum CpuPanel {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let inner = rect.inner
        let cores = scene.monitor.metrics?.cores ?? []
        let badge = Segment(text: "\(cores.count) cores", style: canvas.ink(canvas.theme.dim))
        canvas.box(rect, title: "CPU", badge: badge)
        canvas.gauge("TOTAL", share: scene.monitor.metrics?.cpu.value ?? 0, row: inner.y, in: inner)
        canvas.write(
            NumberText.clip(info(scene), inner.width - 2), x: inner.x + 1, y: inner.y + 1,
            style: canvas.ink(canvas.theme.dim))
        drawCores(cores, in: inner, on: &canvas)
    }

    /// 温度と負荷の 1 行。温度が取れない機械では `N/A`（FR-04）。
    private static func info(_ scene: Scene) -> String {
        guard let metrics = scene.monitor.metrics else {
            return "TEMP N/A"
        }
        let degrees = metrics.temperature.map { NumberText.tenths(max(0, $0.millidegrees) / 100) + "°C" }
        return "TEMP " + (degrees ?? "N/A") + "   LOAD " + NumberText.hundredths(metrics.load.oneMinute)
    }

    /// コアは上から下、左から右の順に並べる。行が足りなければ列を増やす。
    private static func drawCores(_ cores: [Permille], in inner: Rect, on canvas: inout Canvas) {
        let rows = inner.height - 2
        guard rows > 0, !cores.isEmpty else {
            return
        }
        let columnWidth = (inner.width - 1) / ((cores.count + rows - 1) / rows)
        let barWidth = columnWidth - 9
        // 列が多すぎて番号と数字が収まらないときは描かない（隣の列や枠に重ねない）
        guard columnWidth >= 8 else {
            return
        }
        for (index, core) in cores.enumerated() {
            let x = inner.x + 1 + (index / rows) * columnWidth
            let y = inner.y + 2 + index % rows
            let color = canvas.theme.level(core.value)
            canvas.write(NumberText.padLeft("\(index)", 2, with: "0"), x: x, y: y, style: canvas.ink(canvas.theme.dim))
            if barWidth >= 2 {
                canvas.bar(Span(x: x + 3, y: y, width: barWidth), share: core.value, color: color)
            }
            canvas.write(
                NumberText.padLeft("\((core.value + 5) / 10)%", 5), x: x + 3 + max(0, barWidth), y: y,
                style: canvas.ink(color))
        }
    }
}
