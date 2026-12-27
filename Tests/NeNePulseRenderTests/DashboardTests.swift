import NeNePulseCore
import NeNePulseEngine
import Testing

@testable import NeNePulseRender

/// 画面全体（REQUIREMENTS 第 3 節「描画」）。
@Suite struct DashboardTests {
    static let sizes = [
        (0, 0), (1, 1), (20, 5), (79, 24), (80, 23), (80, 24), (80, 28), (100, 31), (120, 40), (200, 60),
    ]

    static func monitors(themeStep: Int) -> [Monitor] {
        var paused = Fixture.running(themeStep: themeStep)
        paused.apply(.togglePause)
        var stale = Fixture.running(cores: 64, themeStep: themeStep)
        stale.record(.unreadable(.stat), elapsedMilliseconds: 1000, host: Fixture.host)
        var initializing = Fixture.booting(themeStep: themeStep)
        initializing.handle(.bootFinished)
        var empty = initializing
        empty.handle(.initialized)
        var ended = Fixture.running(cores: 1, samples: 300, themeStep: themeStep)
        ended.apply(.sortByMemory)
        ended.apply(.quit)
        return [
            Fixture.booting(themeStep: themeStep), initializing, empty, Fixture.running(themeStep: themeStep), paused,
            stale, ended,
        ]
    }

    @Test func neverCrashesAndEveryCellIsOneColumnWide() {
        for themeStep in 0..<Theme.all.count {
            for monitor in Self.monitors(themeStep: themeStep) {
                for (columns, rows) in Self.sizes {
                    let grid = Dashboard.draw(Fixture.scene(monitor, columns: columns, rows: rows))
                    #expect(grid.size == ScreenSize(columns: columns, rows: rows))
                    for row in 0..<rows {
                        for column in 0..<columns {
                            let character = grid[column, row].character
                            #expect(Grid.safe(character) == character)
                        }
                    }
                }
            }
        }
    }

    @Test func showsTheSixPanels() {
        let text = Fixture.text(Dashboard.draw(Fixture.scene(Fixture.running(), columns: 120, rows: 40)))
        for title in [" SYSTEM ", " CPU ", " MEMORY ", " NETWORK ", " TOP PROCESS ", " HISTORY / RAIN "] {
            #expect(text.contains(title))
        }
        #expect(text.contains("box"))
        #expect(text.contains("[WSL2]"))
        #expect(text.contains("1d 01:01:01"))
        #expect(text.contains("0.52  0.58  0.59"))
        #expect(text.contains("TEMP N/A"))
        #expect(text.contains("15.3 GiB"))
        #expect(text.contains(" 62.5%"))
        #expect(text.contains("eth0"))
        #expect(text.contains("swift-build"))
        #expect(text.contains("????????"))
        #expect(text.contains("q:quit"))
        #expect(text.contains("> RUNNING"))
        #expect(text.contains("Neon Green"))
    }

    @Test func ratesAppearOnTheScreen() {
        let text = Fixture.text(Dashboard.draw(Fixture.scene(Fixture.running(), columns: 120, rows: 40)))
        // 1 秒ごとに 30% の使用率・受信 900,000 バイト・送信 40,000 バイト
        #expect(text.contains(" 30.0%"))
        #expect(text.contains("RX ↓ 879 KiB/s"))
        #expect(text.contains("TX ↑ 39.1 KiB/s"))
    }

    @Test func pausedAndStaleAreMarked() {
        let monitors = Self.monitors(themeStep: 0)
        let paused = Fixture.text(Dashboard.draw(Fixture.scene(monitors[4], columns: 100, rows: 30)))
        #expect(paused.contains(" PAUSED ") && paused.contains("|| PAUSED") && paused.contains("spc:resume"))
        let stale = Fixture.text(Dashboard.draw(Fixture.scene(monitors[5], columns: 100, rows: 30)))
        #expect(stale.contains(" STALE "))
    }

    @Test func smallTerminalShowsAMessage() {
        let text = Fixture.text(Dashboard.draw(Fixture.scene(Fixture.running(), columns: 60, rows: 20)))
        #expect(text.contains("TERMINAL TOO SMALL"))
        #expect(text.contains("need 80x24, now 60x20"))
        #expect(!text.contains("SYSTEM"))
    }

    @Test func bootScreenShowsTheLogoOverTheRain() {
        let scene = Fixture.scene(Fixture.booting(), columns: 100, rows: 30)
        let text = Fixture.text(Dashboard.draw(scene))
        #expect(text.contains("| \\| |"))
        #expect(text.contains("CALIBRATING CPU SENSORS"))
        #expect(text.contains("press any key to skip"))
        #expect(scene.rain.columns == 100 && scene.rain.rows == 30)
        // ロゴの枠の外（左上の隅の行）に雨が出ている
        #expect(Fixture.line(Dashboard.draw(scene), 0) != String(repeating: " ", count: 100))
    }

    @Test func rainAreaFollowsTheHistoryPanel() {
        let running = Fixture.running()
        #expect(
            Dashboard.rainArea(ScreenSize(columns: 120, rows: 40), monitor: running)
                == ScreenSize(columns: 118, rows: 8))
        #expect(
            Dashboard.rainArea(ScreenSize(columns: 80, rows: 24), monitor: running) == ScreenSize(columns: 0, rows: 0))
        #expect(
            Dashboard.rainArea(ScreenSize(columns: 80, rows: 24), monitor: Fixture.booting())
                == ScreenSize(columns: 80, rows: 24))
    }

    @Test func sameSceneGivesTheSameGrid() {
        let scene = Fixture.scene(Fixture.running(), columns: 120, rows: 40)
        #expect(Dashboard.draw(scene) == Dashboard.draw(scene))
    }

    @Test func digitalRainThemePaintsItsBackground() {
        let grid = Dashboard.draw(Fixture.scene(Fixture.running(themeStep: 4), columns: 100, rows: 30))
        #expect(grid[1, 1].style.background == 16)
        #expect(Dashboard.draw(Fixture.scene(Fixture.running(), columns: 100, rows: 30))[1, 1].style.background == nil)
    }
}
