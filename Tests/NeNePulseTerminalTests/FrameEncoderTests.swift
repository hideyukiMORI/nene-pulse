import Testing

@testable import NeNePulseRender
@testable import NeNePulseTerminal

/// 差分出力（REQUIREMENTS 第 3 節「差分出力」）。
@Suite struct FrameEncoderTests {
    static let plain = Style(foreground: 34, background: nil, bold: false)
    static let bold = Style(foreground: 46, background: nil, bold: true)
    static let painted = Style(foreground: 22, background: 16, bold: false)

    /// 1 行目の左端に `text` を太字で書いた格子。
    static func grid(_ text: String, columns: Int = 10, rows: Int = 3, style: Style = plain) -> Grid {
        var grid = Grid.filled(ScreenSize(columns: columns, rows: rows), style: style)
        for (offset, character) in text.enumerated() {
            grid.put(character, column: offset, row: 0, style: bold)
        }
        return grid
    }

    static func text(_ frame: EncodedFrame) -> String {
        String(decoding: frame.bytes, as: UTF8.self)
    }

    @Test func firstFrameWritesEverything() {
        let frame = FrameEncoder.encode(Self.grid("CPU"), previous: nil)
        let text = Self.text(frame)
        #expect(frame.changedCells == 30)
        #expect(text.hasPrefix("\u{1B}[0m\u{1B}[2J\u{1B}[1;1H\u{1B}[0;1;38;5;46mCPU\u{1B}[0;38;5;34m "))
        #expect(text.hasSuffix("\u{1B}[0m"))
        // 行が変わるたびにカーソルを動かす（行の折り返しに頼らない）
        #expect(text.contains("\u{1B}[2;1H") && text.contains("\u{1B}[3;1H"))
    }

    @Test func nextFrameWritesOnlyChangedCells() {
        let frame = FrameEncoder.encode(Self.grid("CPV"), previous: Self.grid("CPU"))
        #expect(frame.changedCells == 1)
        #expect(Self.text(frame) == "\u{1B}[1;3H\u{1B}[0;1;38;5;46mV\u{1B}[0m")
    }

    @Test func neighbouringChangesShareOneCursorMove() {
        let frame = FrameEncoder.encode(Self.grid("XYU"), previous: Self.grid("CPU"))
        #expect(frame.changedCells == 2)
        #expect(Self.text(frame) == "\u{1B}[1;1H\u{1B}[0;1;38;5;46mXY\u{1B}[0m")
    }

    @Test func unchangedFrameWritesNothing() {
        let frame = FrameEncoder.encode(Self.grid("CPU"), previous: Self.grid("CPU"))
        #expect(frame.bytes.isEmpty)
        #expect(frame.changedCells == 0)
    }

    @Test func redrawOrResizeWritesEverything() {
        // 描き直しは、前の格子を渡さないことで指定する
        #expect(FrameEncoder.encode(Self.grid("CPU"), previous: nil).changedCells == 30)
        let frame = FrameEncoder.encode(Self.grid("CPU", columns: 12, rows: 4), previous: Self.grid("CPU"))
        #expect(frame.changedCells == 48)
        #expect(Self.text(frame).hasPrefix("\u{1B}[0m\u{1B}[2J"))
    }

    @Test func backgroundIsWrittenOnlyWhenTheStyleHasOne() {
        let plain = Self.text(FrameEncoder.encode(Self.grid("x"), previous: nil))
        #expect(!plain.contains("48;5;"))
        #expect(!plain.contains("38;2;"))
        let painted = Self.text(FrameEncoder.encode(Self.grid("x", style: Self.painted), previous: nil))
        #expect(painted.contains("\u{1B}[0;38;5;22;48;5;16m"))
    }

    @Test func emptyScreenIsSafe() {
        let frame = FrameEncoder.encode(Self.grid("x", columns: 0, rows: 0), previous: nil)
        #expect(frame.changedCells == 0)
    }
}
