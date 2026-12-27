import NeNePulseRender

/// 格子を ANSI のバイト列にする。前の格子と違うセルだけを書く（FR-10）。
/// 移植元: NeNe Bolt `Sources/NeNeBoltTerminal/FrameEncoder.swift`（コミット 5c1bbd5 の時点の形）。色を 256 色にし、太字と既定の背景を足した。
public enum FrameEncoder {
    /// `previous` が無いか大きさが違えば、画面を消して全部を書く。
    public static func encode(_ grid: Grid, previous: Grid?) -> EncodedFrame {
        var out: [UInt8] = []
        let full = previous?.size != grid.size
        if full {
            out += Array("\u{1B}[0m\u{1B}[2J".utf8)
        }
        var changed = 0
        var cursor: Int?  // 次に書く位置（row * columns + column）。不明なら nil
        var styled: Style?  // いま端末に効いている色
        for row in 0..<grid.size.rows {
            for column in 0..<grid.size.columns {
                let cell = grid[column, row]
                if !full, previous?[column, row] == cell {
                    continue
                }
                let position = row * grid.size.columns + column
                if cursor != position {
                    out += Array("\u{1B}[\(row + 1);\(column + 1)H".utf8)
                }
                if styled != cell.style {
                    out += sgr(cell.style)
                    styled = cell.style
                }
                out += Array(String(cell.character).utf8)
                cursor = column + 1 >= grid.size.columns ? nil : position + 1
                changed += 1
            }
        }
        if !out.isEmpty {
            out += Array("\u{1B}[0m".utf8)
        }
        return EncodedFrame(bytes: out, changedCells: changed)
    }

    /// 色と太さの指定。毎回 0 で戻してから付けるので、前のセルの太字や背景が残らない。
    private static func sgr(_ style: Style) -> [UInt8] {
        let bold = style.bold ? ";1" : ""
        let background = style.background.map { ";48;5;\($0)" } ?? ""
        return Array("\u{1B}[0\(bold);38;5;\(style.foreground)\(background)m".utf8)
    }
}
