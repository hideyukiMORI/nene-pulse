import NeNePulseCore

/// 起動画面（ロゴ・進捗の棒・起動の文言）と、端末が小さいときの画面。
enum Splash {
    private static let glyphs: [Character: [String]] = [
        "N": [" _  _ ", "| \\| |", "| .` |", "|_|\\_|"],
        "E": [" ___ ", "| __|", "| _| ", "|___|"],
        "P": [" ___ ", "| _ \\", "|  _/", "|_|  "],
        "U": [" _   _ ", "| | | |", "| |_| |", " \\___/ "],
        "L": [" _    ", "| |   ", "| |__ ", "|____|"],
        "S": [" ___ ", "/ __|", "\\__ \\", "|___/"],
        " ": ["   ", "   ", "   ", "   "],
    ]

    static let messages = [
        "BOOTSTRAPPING KERNEL INTERFACE", "MOUNTING /proc", "CALIBRATING CPU SENSORS", "TAPPING NETWORK INTERFACES",
        "ENUMERATING PROCESS TABLE", "ACCESS GRANTED",
    ]

    /// ロゴの 4 行。
    static func logo(_ word: String) -> [String] {
        (0..<4).map { row in word.map { glyphs[$0]?[row] ?? "" }.joined() }
    }

    static func draw(progress: Permille, on canvas: inout Canvas) {
        let theme = canvas.theme
        let size = canvas.grid.size
        let art = logo("NENE PULSE")
        let width = (art.map(\.count).max() ?? 0) + 8
        let frame = Rect(x: (size.columns - width) / 2, y: (size.rows - 13) / 2, width: width, height: 13)
        canvas.fill(frame, style: canvas.ink(theme.text))
        canvas.box(frame, title: "NENE", badge: Segment(text: "PULSE", style: canvas.ink(theme.dim)))
        for (offset, line) in art.enumerated() {
            canvas.write(line, x: frame.x + 4, y: frame.y + 2 + offset, style: canvas.ink(theme.title, bold: true))
        }
        let subtitle = "S Y S T E M   M O N I T O R   //   D I G I T A L   R A I N"
        canvas.write(
            subtitle, x: frame.x + (width - subtitle.count) / 2, y: frame.y + 7, style: canvas.ink(theme.accent))
        canvas.bar(Span(x: frame.x + 4, y: frame.y + 9, width: width - 8), share: progress.value, color: theme.accent)
        let message = messages[min(messages.count - 1, progress.value * messages.count / 1000)]
        let cursor = (progress.value / 50) % 2 == 0 ? "_" : " "
        canvas.write("> " + message + cursor, x: frame.x + 4, y: frame.y + 10, style: canvas.ink(theme.text))
        canvas.write("press any key to skip", x: frame.maxX - 25, y: frame.y + 11, style: canvas.ink(theme.dim))
    }

    /// 80 × 24 より小さい端末（FR-11）。
    static func drawTooSmall(on canvas: inout Canvas) {
        let theme = canvas.theme
        let size = canvas.grid.size
        let lines = [
            "TERMINAL TOO SMALL",
            "need \(Layout.minimum.columns)x\(Layout.minimum.rows), now \(size.columns)x\(size.rows)", "q to quit",
        ]
        for (offset, line) in lines.enumerated() {
            canvas.write(
                line, x: (size.columns - line.count) / 2, y: size.rows / 2 - 1 + offset,
                style: canvas.ink(offset == 0 ? theme.crit : theme.text, bold: offset == 0))
        }
    }
}
