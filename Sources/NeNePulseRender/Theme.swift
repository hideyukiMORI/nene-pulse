import NeNePulseCore

/// 配色。色は 256 色パレットの番号（FR-06）。
public struct Theme: Sendable, Hashable {
    public let name: String
    /// 画面全体の背景。端末の既定の背景を使うなら nil。
    let background: UInt8?
    let border: UInt8
    let title: UInt8
    let text: UInt8
    let dim: UInt8
    let accent: UInt8
    let good: UInt8
    let warn: UInt8
    let crit: UInt8
    /// 雨粒の先頭の色。
    let rainHead: UInt8
    /// 雨の尾の色（明るい順）。
    let rainTrail: [UInt8]

    public static let all: [Theme] = [
        Theme(
            name: "Neon Green", background: nil, border: 34, title: 46, text: 120, dim: 28, accent: 46, good: 46,
            warn: 226, crit: 196, rainHead: 231, rainTrail: [46, 40, 34, 28, 22]),
        Theme(
            name: "Cyberpunk", background: nil, border: 201, title: 51, text: 219, dim: 90, accent: 51, good: 51,
            warn: 214, crit: 197, rainHead: 231, rainTrail: [201, 165, 129, 93, 54]),
        Theme(
            name: "Amber CRT", background: nil, border: 172, title: 214, text: 214, dim: 94, accent: 220, good: 214,
            warn: 220, crit: 202, rainHead: 230, rainTrail: [214, 208, 172, 130, 94]),
        Theme(
            name: "Ice Blue", background: nil, border: 31, title: 117, text: 153, dim: 24, accent: 51, good: 117,
            warn: 229, crit: 210, rainHead: 231, rainTrail: [123, 81, 39, 32, 24]),
        Theme(
            name: "Digital Rain", background: 16, border: 22, title: 46, text: 40, dim: 22, accent: 82, good: 46,
            warn: 154, crit: 196, rainHead: 194, rainTrail: [46, 40, 34, 28, 22]),
    ]

    /// 切り替えた回数から決まるテーマ（端まで行くと先頭へ戻る）。
    public static func at(step: Int) -> Theme {
        all[max(0, step) % all.count]
    }

    func style(_ color: UInt8, bold: Bool = false) -> Style {
        Style(foreground: color, background: background, bold: bold)
    }

    /// 使用率の色。50% 未満は good、80% 未満は warn、それ以上は crit。
    func level(_ share: Int) -> UInt8 {
        if share < 500 {
            return good
        }
        return share < 800 ? warn : crit
    }
}
