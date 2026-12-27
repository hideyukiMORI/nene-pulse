import Testing

@testable import NeNePulseRender

/// 格子と部品。
@Suite struct GridTests {
    static let theme = Theme.at(step: 0)

    @Test func charactersOfUnknownWidthBecomeQuestionMarks() {
        #expect(Grid.safe("a") == "a")
        #expect(Grid.safe("█") == "█")
        #expect(Grid.safe("°") == "°")
        #expect(Grid.safe("あ") == "?")
        #expect(Grid.safe("\t") == "?")
        #expect(Grid.safe("\u{1B}") == "?")
        #expect(Grid.safe("e\u{301}") == "?")
        #expect(Grid.safe("😀") == "?")
    }

    @Test func writingOutsideIsDropped() {
        var canvas = Canvas.blank(ScreenSize(columns: 5, rows: 2), theme: Self.theme)
        canvas.write("abcdefgh", x: 3, y: 1, style: canvas.ink(1))
        canvas.write("zz", x: -1, y: 0, style: canvas.ink(1))
        canvas.write("no", x: 0, y: 5, style: canvas.ink(1))
        canvas.fill(Rect(x: -3, y: -3, width: 100, height: 1), style: canvas.ink(1))
        #expect(Fixture.text(canvas.grid) == "z    \n   ab")
    }

    @Test func barUsesEighths() {
        var canvas = Canvas.blank(ScreenSize(columns: 4, rows: 4), theme: Self.theme)
        canvas.bar(Span(x: 0, y: 0, width: 4), share: 0, color: 1)
        canvas.bar(Span(x: 0, y: 1, width: 4), share: 500, color: 1)
        canvas.bar(Span(x: 0, y: 2, width: 4), share: 1000, color: 1)
        canvas.bar(Span(x: 0, y: 3, width: 4), share: 280, color: 1)
        #expect(Fixture.text(canvas.grid) == "····\n██··\n████\n█▏··")
    }

    @Test func sparklineKeepsTheNewestAtTheRight() {
        var canvas = Canvas.blank(ScreenSize(columns: 4, rows: 1), theme: Self.theme)
        canvas.sparkline(Span(x: 0, y: 0, width: 4), values: [1000, 0, 500, 1000, 250], color: 1)
        #expect(Fixture.text(canvas.grid) == "▁▄█▂")
    }

    @Test func areaChartFillsFromTheBottom() {
        var canvas = Canvas.blank(ScreenSize(columns: 3, rows: 2), theme: Self.theme)
        canvas.areaChart(Rect(x: 0, y: 0, width: 3, height: 2), values: [1000, 500, 0]) { _ in 1 }
        #expect(Fixture.text(canvas.grid) == "█  \n██ ")
    }

    @Test func normalizedUsesAFloor() {
        #expect(Canvas.normalized([0, 512, 1024]) == [0, 500, 1000])
        #expect(Canvas.normalized([0, 5000, 10000]) == [0, 500, 1000])
        #expect(Canvas.normalized([UInt64.max, UInt64.max / 2]).map { $0 >= 499 } == [true, true])
        #expect(Canvas.normalized([]).isEmpty)
    }

    @Test func themes() {
        #expect(Theme.all.map(\.name) == ["Neon Green", "Cyberpunk", "Amber CRT", "Ice Blue", "Digital Rain"])
        #expect(Theme.at(step: 5) == Theme.at(step: 0))
        #expect(Theme.at(step: -1) == Theme.at(step: 0))
        #expect(Self.theme.level(499) == Self.theme.good)
        #expect(Self.theme.level(500) == Self.theme.warn)
        #expect(Self.theme.level(800) == Self.theme.crit)
    }
}
