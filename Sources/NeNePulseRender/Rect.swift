/// 画面の中の四角。
struct Rect: Sendable, Hashable {
    let x: Int
    let y: Int
    let width: Int
    let height: Int

    /// 枠線の内側。
    var inner: Rect {
        Rect(x: x + 1, y: y + 1, width: max(0, width - 2), height: max(0, height - 2))
    }

    /// 右端の次の桁。
    var maxX: Int {
        x + width
    }

    /// 下端の次の行。
    var maxY: Int {
        y + height
    }

    func intersects(_ other: Rect) -> Bool {
        x < other.maxX && other.x < maxX && y < other.maxY && other.y < maxY
    }
}
