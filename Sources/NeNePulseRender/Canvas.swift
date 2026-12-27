import NeNePulseEngine

/// 描く先の格子と配色の組。パネルはこれに描く。
struct Canvas {
    static let sparks: [Character] = [" ", "▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"]
    static let partials: [Character] = ["▏", "▎", "▍", "▌", "▋", "▊", "▉"]

    private(set) var grid: Grid
    let theme: Theme

    /// 全面をテーマの背景で埋めた画面。
    static func blank(_ size: ScreenSize, theme: Theme) -> Canvas {
        Canvas(grid: .filled(size, style: theme.style(theme.text)), theme: theme)
    }

    func ink(_ color: UInt8, bold: Bool = false) -> Style {
        theme.style(color, bold: bold)
    }

    mutating func put(_ character: Character, x: Int, y: Int, style: Style) {
        grid.put(character, column: x, row: y, style: style)
    }

    /// 文字列を左から 1 文字 1 桁で書き、書いた桁数を返す。はみ出す分は捨てる。
    @discardableResult
    mutating func write(_ text: String, x: Int, y: Int, style: Style) -> Int {
        var offset = 0
        for character in text {
            grid.put(character, column: x + offset, row: y, style: style)
            offset += 1
        }
        return offset
    }

    mutating func fill(_ rect: Rect, style: Style) {
        grid.fill(rect, with: " ", style: style)
    }

    /// 枠と題。`badge` は右上に出す短い文字で、題と重なるときは出さない。
    mutating func box(_ rect: Rect, title: String, badge: Segment) {
        guard rect.width >= 2, rect.height >= 2 else {
            return
        }
        let style = ink(theme.border)
        let (right, bottom) = (rect.maxX - 1, rect.maxY - 1)
        for column in (rect.x + 1)..<right {
            put("─", x: column, y: rect.y, style: style)
            put("─", x: column, y: bottom, style: style)
        }
        for row in (rect.y + 1)..<bottom {
            put("│", x: rect.x, y: row, style: style)
            put("│", x: right, y: row, style: style)
        }
        put("┌", x: rect.x, y: rect.y, style: style)
        put("┐", x: right, y: rect.y, style: style)
        put("└", x: rect.x, y: bottom, style: style)
        put("┘", x: right, y: bottom, style: style)
        let heading = NumberText.clip(" \(title) ", rect.width - 2)
        write(heading, x: rect.x + 1, y: rect.y, style: ink(theme.title, bold: true))
        let label = " \(badge.text) "
        let column = right - 1 - label.count
        if !badge.text.isEmpty, column > rect.x + 1 + heading.count {
            write(label, x: column, y: rect.y, style: badge.style)
        }
    }

    /// 1/8 ブロックまで使って滑らかに伸びる横棒。`share` は千分率。
    mutating func bar(_ span: Span, share: Int, color: UInt8) {
        guard span.width > 0 else {
            return
        }
        let eighths = (span.width * 8 * min(1000, max(0, share)) + 500) / 1000
        let (full, rest) = (eighths / 8, eighths % 8)
        for offset in 0..<span.width {
            if offset < full {
                put("█", x: span.x + offset, y: span.y, style: ink(color))
            } else if offset == full, rest > 0 {
                put(Self.partials[rest - 1], x: span.x + offset, y: span.y, style: ink(color))
            } else {
                put("·", x: span.x + offset, y: span.y, style: ink(theme.dim))
            }
        }
    }

    /// 見出し・横棒・割合の 1 行（パネルの内側の幅いっぱい）。
    mutating func gauge(_ label: String, share: Int, row: Int, in inner: Rect) {
        write(label, x: inner.x + 1, y: row, style: ink(theme.accent, bold: true))
        bar(Span(x: inner.x + 7, y: row, width: inner.width - 15), share: share, color: theme.level(share))
        write(NumberText.percent(share), x: inner.maxX - 7, y: row, style: ink(theme.level(share), bold: true))
    }

    /// 1 行の折れ線。値は千分率で、新しいものを右端にそろえる。
    mutating func sparkline(_ span: Span, values: [Int], color: UInt8) {
        guard span.width > 0 else {
            return
        }
        let visible = values.suffix(span.width)
        let start = span.x + span.width - visible.count
        for (offset, value) in visible.enumerated() {
            let level = (min(1000, max(0, value)) * 8 + 500) / 1000
            put(Self.sparks[max(1, level)], x: start + offset, y: span.y, style: ink(color))
        }
    }

    /// 複数行の面グラフ。値が無いセルには何も描かず、背景（雨）を見せる。
    /// `color` は、下から数えた行の高さ（千分率）からその行の色を決める。
    mutating func areaChart(_ rect: Rect, values: [Int], color: (Int) -> UInt8) {
        guard rect.width > 0, rect.height > 0 else {
            return
        }
        let visible = values.suffix(rect.width)
        let start = rect.maxX - visible.count
        for (offset, value) in visible.enumerated() {
            let eighths = (min(1000, max(0, value)) * rect.height * 8 + 500) / 1000
            for row in 0..<rect.height where eighths - row * 8 > 0 {
                put(
                    Self.sparks[min(8, eighths - row * 8)], x: start + offset, y: rect.maxY - 1 - row,
                    style: ink(color((row + 1) * 1000 / rect.height)))
            }
        }
    }

    /// デジタルレインを重ねる。
    mutating func rain(_ rain: Rain, in rect: Rect) {
        let trail = theme.rainTrail
        for row in 0..<min(rect.height, rain.rows) {
            for column in 0..<min(rect.width, rain.columns) {
                let intensity = rain.intensity(column: column, row: row)
                guard intensity > 0 else {
                    continue
                }
                // 明るいほど尾の色の先頭に近い
                let index = min(trail.count - 1, (Rain.maxIntensity - intensity) * trail.count / Rain.maxIntensity)
                let style =
                    rain.isHead(column: column, row: row) ? ink(theme.rainHead, bold: true) : ink(trail[max(0, index)])
                put(rain.glyph(column: column, row: row), x: rect.x + column, y: rect.y + row, style: style)
            }
        }
    }

    /// 表示範囲の最大値に対する千分率にする。小さな揺れを強調しないよう、最大値の下限は 1 KiB。
    static func normalized(_ values: [UInt64]) -> [Int] {
        let peak = max(1024, values.max() ?? 0)
        // 1000 を掛けてあふれる大きさのときは、先に最大値を 1000 で割る
        return values.map { Int(peak > UInt64.max / 1000 ? $0 / (peak / 1000) : $0 * 1000 / peak) }
    }
}
