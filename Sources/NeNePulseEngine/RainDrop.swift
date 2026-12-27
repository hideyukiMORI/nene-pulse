/// 雨粒 1 つ。位置と速さは 1 行の 1000 分の 1 を単位にした整数。
struct RainDrop: Sendable, Hashable {
    let column: Int
    var position: Int
    let speed: Int

    /// いま居る行（画面の上に居る間は負）。
    var row: Int {
        position >= 0 ? position / 1000 : -((999 - position) / 1000)
    }
}
