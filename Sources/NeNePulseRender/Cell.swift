/// 端末の文字セル 1 つ。置くのは表示幅 1 の文字だけ（FR-12）。
public struct Cell: Sendable, Hashable {
    public let character: Character
    public let style: Style
}
