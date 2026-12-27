/// 色の付いた短い文字列。
struct Segment: Sendable, Hashable {
    let text: String
    let style: Style
}
