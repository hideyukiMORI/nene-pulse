import NeNePulseCore
import NeNePulseEngine

/// 画面全体を描く入口。状態と計測値から格子を作る純粋関数（時計も乱数も読まない）。
public enum Dashboard {
    public static func draw(_ scene: Scene) -> Grid {
        var canvas = Canvas.blank(scene.size, theme: scene.theme)
        if scene.monitor.phase.isStartingUp {
            canvas.rain(scene.rain, in: Rect(x: 0, y: 0, width: scene.size.columns, height: scene.size.rows))
            Splash.draw(progress: scene.status.bootProgress, on: &canvas)
            return canvas.grid
        }
        guard let layout = layout(scene.size, monitor: scene.monitor) else {
            Splash.drawTooSmall(on: &canvas)
            return canvas.grid
        }
        SystemPanel.draw(layout.system, scene: scene, on: &canvas)
        CpuPanel.draw(layout.cpu, scene: scene, on: &canvas)
        MemoryPanel.draw(layout.memory, scene: scene, on: &canvas)
        NetworkPanel.draw(layout.network, scene: scene, on: &canvas)
        ProcessPanel.draw(layout.process, scene: scene, on: &canvas)
        if let history = layout.history {
            HistoryPanel.draw(history, scene: scene, on: &canvas)
        }
        FooterBar.draw(layout.footer, scene: scene, on: &canvas)
        return canvas.grid
    }

    /// 雨を降らせる範囲の大きさ。起動画面では全面、計測中は HISTORY パネルの内側（パネルが無ければ 0 × 0）。
    public static func rainArea(_ size: ScreenSize, monitor: Monitor) -> ScreenSize {
        if monitor.phase.isStartingUp {
            return size
        }
        let inner = layout(size, monitor: monitor)?.history?.inner
        return ScreenSize(columns: inner?.width ?? 0, rows: inner?.height ?? 0)
    }

    private static func layout(_ size: ScreenSize, monitor: Monitor) -> Layout? {
        Layout.compute(size, coreCount: monitor.metrics?.cores.count ?? 0)
    }
}
