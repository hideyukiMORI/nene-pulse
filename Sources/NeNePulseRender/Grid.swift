/// 1 画面分の文字セルの格子。Render が作り、Terminal が前の格子との差分を書く。
public struct Grid: Sendable, Hashable {
    public let size: ScreenSize
    /// 格納が private なので、合成される memberwise init も private になる（外から格子を作る経路は `filled` だけ）。
    private var cells: [Cell]

    /// 表示幅が 1 と分かっている文字の範囲（ASCII・° と ·・矢印・罫線とブロック・点字）。
    private static let displayable: [ClosedRange<UInt32>] = [
        0x20...0x7E, 0xB0...0xB0, 0xB7...0xB7, 0x2190...0x21FF, 0x2500...0x25FF, 0x2800...0x28FF,
    ]

    /// 全面を空白で埋めた格子。
    static func filled(_ size: ScreenSize, style: Style) -> Grid {
        Grid(size: size, cells: Array(repeating: Cell(character: " ", style: style), count: size.columns * size.rows))
    }

    /// その位置のセル。格子の外を読むのはプログラムの欠陥。
    public subscript(column: Int, row: Int) -> Cell {
        precondition((0..<size.columns).contains(column) && (0..<size.rows).contains(row), "格子の外")
        return cells[row * size.columns + column]
    }

    /// 1 文字を置く。格子の外は捨てる。表示幅が 1 と分かっていない文字は `?` にする（プロセス名などの外から来た文字列のため）。
    mutating func put(_ character: Character, column: Int, row: Int, style: Style) {
        guard (0..<size.columns).contains(column), (0..<size.rows).contains(row) else {
            return
        }
        cells[row * size.columns + column] = Cell(character: Self.safe(character), style: style)
    }

    /// 四角を 1 つの文字で埋める。
    mutating func fill(_ rect: Rect, with character: Character, style: Style) {
        for row in rect.y..<max(rect.y, rect.maxY) {
            for column in rect.x..<max(rect.x, rect.maxX) {
                put(character, column: column, row: row, style: style)
            }
        }
    }

    static func safe(_ character: Character) -> Character {
        guard character.unicodeScalars.count == 1, let scalar = character.unicodeScalars.first,
            displayable.contains(where: { $0.contains(scalar.value) })
        else {
            return "?"
        }
        return character
    }
}
