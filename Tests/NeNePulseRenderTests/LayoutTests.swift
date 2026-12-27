import Testing

@testable import NeNePulseRender

/// 画面の分割（REQUIREMENTS 第 3 節「画面の分割」）。
@Suite struct LayoutTests {
    @Test func panelsStayInsideAndDoNotOverlap() {
        for rows in 24...60 {
            for columns in stride(from: 80, through: 200, by: 7) {
                for coreCount in [0, 1, 4, 16, 64] {
                    let size = ScreenSize(columns: columns, rows: rows)
                    guard let layout = Layout.compute(size, coreCount: coreCount) else {
                        Issue.record("分割できない: \(columns)x\(rows)")
                        continue
                    }
                    let panels = layout.panels
                    for (index, panel) in panels.enumerated() {
                        #expect(panel.x >= 0 && panel.y >= 0 && panel.maxX <= columns && panel.maxY <= rows)
                        #expect(panel.width > 0 && panel.height > 0)
                        for other in panels[(index + 1)...] {
                            #expect(!panel.intersects(other), "\(columns)x\(rows) cores \(coreCount)")
                        }
                    }
                    // 行は 1 行も余らない
                    #expect(panels.reduce(0) { $0 + $1.width * $1.height } == columns * rows)
                }
            }
        }
    }

    @Test func tooSmallIsNotSplit() {
        #expect(Layout.compute(ScreenSize(columns: 79, rows: 24), coreCount: 4) == nil)
        #expect(Layout.compute(ScreenSize(columns: 80, rows: 23), coreCount: 4) == nil)
        #expect(Layout.compute(ScreenSize(columns: 0, rows: 0), coreCount: 4) == nil)
        #expect(Layout.compute(ScreenSize(columns: 80, rows: 24), coreCount: 4) != nil)
    }

    @Test func historyAppearsWhenThereIsRoom() {
        #expect(Layout.compute(ScreenSize(columns: 80, rows: 27), coreCount: 4)?.history == nil)
        #expect(Layout.compute(ScreenSize(columns: 80, rows: 28), coreCount: 4)?.history?.height == 5)
        #expect(Layout.compute(ScreenSize(columns: 120, rows: 40), coreCount: 16)?.history != nil)
    }
}
