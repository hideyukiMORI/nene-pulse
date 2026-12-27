import NeNePulseEngine

/// いちばん下の 1 行（キーの案内と状態）。
enum FooterBar {
    static func draw(_ rect: Rect, scene: Scene, on canvas: inout Canvas) {
        let theme = canvas.theme
        let paused = scene.monitor.phase == .paused
        let bar = Style(foreground: 16, background: theme.accent, bold: false)
        let key = Style(foreground: 16, background: theme.accent, bold: true)
        canvas.fill(rect, style: bar)
        let state = " " + (paused ? "|| PAUSED" : "> RUNNING") + "  \(scene.status.frame.framesPerSecond) fps "
        let stateX = rect.maxX - state.count
        canvas.write(
            state, x: stateX, y: rect.y,
            style: Style(foreground: paused ? theme.crit : 16, background: paused ? 16 : theme.accent, bold: true))
        let items = [
            ("q", "quit"), ("spc", paused ? "resume" : "pause"), ("r", "reset"),
            ("+/-", NumberText.interval(milliseconds: scene.monitor.interval.milliseconds)), ("t", theme.name),
            ("c/m", "sort"), ("[/]", "rain"),
        ]
        var x = rect.x + 1
        for (name, description) in items where x < stateX - 1 {
            x += canvas.write(NumberText.clip(name, stateX - 1 - x), x: x, y: rect.y, style: key)
            x += canvas.write(NumberText.clip(":" + description + "  ", stateX - 1 - x), x: x, y: rect.y, style: bar)
        }
    }
}
