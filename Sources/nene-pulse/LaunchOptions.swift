import NeNePulseRender

/// 起動オプション（ARC-008: 境界で 1 度だけ検証し、型に変えてから中へ渡す・FR-13）。
///
/// `--skip-boot` / `--theme <0〜4>` / `--frames <1 以上の整数>` / `--seed <0 以上の整数>`。`--help` と `--version` は合成ルートが先に見る。
struct LaunchOptions {
    static let usage = """
        nene-pulse — a terminal system monitor for Linux and WSL2

        usage: nene-pulse [--skip-boot] [--theme 0-4] [--frames N] [--seed N]
               nene-pulse --help | --version

          --skip-boot   start without the boot screen
          --theme N     0 Neon Green, 1 Cyberpunk, 2 Amber CRT, 3 Ice Blue, 4 Digital Rain
          --frames N    draw N frames, print the timing to stderr, and exit
          --seed N      seed of the digital rain

        keys: q quit, space pause, r reset history, +/- interval, t theme, c/m sort, [ ] rain
        """

    var skipBoot = false
    var theme = 0
    /// このフレーム数で終わる。与えられなければ nil（終わらない）。
    var frames: Int?
    /// 雨の乱数のシード。与えられなければ nil（起動時にシステムの乱数から決める）。
    var seed: UInt64?

    /// 起動オプションを読む（プログラム名を除いた引数）。
    static func parse(_ arguments: [String]) -> LaunchParsing {
        var options = LaunchOptions()
        var rest = arguments[...]
        while let name = rest.popFirst() {
            if name == "--skip-boot" {
                options.skipBoot = true
                continue
            }
            guard let value = rest.popFirst() else {
                return .rejected("\(name) に値が無いか、知らないオプション（--help で一覧）")
            }
            guard let next = options.setting(name, value) else {
                return .rejected("読めないオプション: \(name) \(value)（--help で一覧）")
            }
            options = next
        }
        return .parsed(options)
    }

    /// 文字列で分岐するので `switch` ではなく `if` で書く（SWF-002: 全捕捉を書かない）。
    private func setting(_ name: String, _ value: String) -> LaunchOptions? {
        var next = self
        if name == "--theme", let theme = Int(value), Theme.all.indices.contains(theme) {
            next.theme = theme
        } else if name == "--frames", let frames = Int(value), frames > 0 {
            next.frames = frames
        } else if name == "--seed", let seed = UInt64(value) {
            next.seed = seed
        } else {
            return nil
        }
        return next
    }
}
