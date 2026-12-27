/// 端末から届いたキー 1 つ。
public enum Key: Sendable, Hashable {
    case character(Character)
    /// Ctrl+C。
    case interrupt
    case escape
    /// 矢印キーなど、使わないエスケープ列と、ASCII でないバイト。
    case other

    /// バイト列をキーの列にする。エスケープ列（`ESC [ …` と `ESC O …`）は終わりの文字までを 1 つのキーとして読み飛ばす。
    public static func decode(_ bytes: [UInt8]) -> [Key] {
        var keys: [Key] = []
        var index = 0
        while index < bytes.count {
            let byte = bytes[index]
            index += 1
            if byte == 0x1B {
                if index < bytes.count, bytes[index] == UInt8(ascii: "[") || bytes[index] == UInt8(ascii: "O") {
                    index += 1
                    while index < bytes.count, !(0x40...0x7E).contains(bytes[index]) {
                        index += 1
                    }
                    index += 1
                    keys.append(.other)
                } else {
                    keys.append(.escape)
                }
            } else if byte == 0x03 {
                keys.append(.interrupt)
            } else {
                keys.append(byte < 0x80 ? .character(Character(Unicode.Scalar(byte))) : .other)
            }
        }
        return keys
    }

    /// このキーに割り当てた操作。割り当てが無ければ nil。
    public var intent: Intent? {
        switch self {
        case .character(let character):
            return Intent.bindings[character]
        case .interrupt:
            return .quit
        case .escape, .other:
            return nil
        }
    }
}
