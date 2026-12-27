import Testing

@testable import NeNePulseEngine

/// キーの読み取りと割り当て（REQUIREMENTS 第 3 節「キー」）。
@Suite struct KeyTests {
    @Test func decodesPlainKeys() {
        #expect(Key.decode(Array("q t".utf8)) == [.character("q"), .character(" "), .character("t")])
        #expect(Key.decode([0x03]) == [.interrupt])
        #expect(Key.decode([]).isEmpty)
    }

    @Test func escapeSequencesAreOneKeyEach() {
        // 上矢印（CSI A）、Ctrl+右（CSI 1;5C）、F1（SS3 P）の後に "m"
        let bytes: [UInt8] = [0x1B, 0x5B, 0x41, 0x1B, 0x5B, 0x31, 0x3B, 0x35, 0x43, 0x1B, 0x4F, 0x50, 0x6D]
        #expect(Key.decode(bytes) == [.other, .other, .other, .character("m")])
    }

    @Test func loneEscapeAndCutSequences() {
        #expect(Key.decode([0x1B]) == [.escape])
        #expect(Key.decode([0x1B, 0x71]) == [.escape, .character("q")])
        // 途中で切れたエスケープ列も 1 つのキーで、中の数字を拾わない
        #expect(Key.decode([0x1B, 0x5B, 0x31, 0x3B]) == [.other])
    }

    @Test func nonAsciiBytesAreIgnoredKeys() {
        #expect(Key.decode([0xE3, 0x81, 0x82]) == [.other, .other, .other])
    }

    @Test func bindings() {
        let expected: [(String, Intent)] = [
            ("qQ", .quit), (" ", .togglePause), ("rR", .reset), ("+=", .faster), ("-_", .slower), ("tT", .nextTheme),
            ("cC", .sortByCpu), ("mM", .sortByMemory), ("]", .denser), ("[", .sparser),
        ]
        for (characters, intent) in expected {
            for character in characters {
                #expect(Key.character(character).intent == intent)
            }
        }
        #expect(Key.interrupt.intent == .quit)
        #expect(Key.character("x").intent == nil)
        #expect(Key.escape.intent == nil)
        #expect(Key.other.intent == nil)
    }
}
