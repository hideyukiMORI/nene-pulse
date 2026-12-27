import Testing

@testable import NeNePulseCore

/// 容量固定の履歴（REQUIREMENTS 第 3 節「履歴」）。
@Suite struct RingBufferTests {
    @Test func keepsInsertionOrder() {
        var buffer = RingBuffer<Int>.empty(capacity: 3)
        #expect(buffer.isEmpty)
        #expect(buffer.last == nil)
        buffer.append(1)
        buffer.append(2)
        #expect(buffer.elements == [1, 2])
        #expect(buffer.last == 2)
    }

    @Test func overwritesOldest() {
        var buffer = RingBuffer<Int>.empty(capacity: 3)
        for value in 1...5 {
            buffer.append(value)
        }
        #expect(buffer.count == 3)
        #expect(buffer.elements == [3, 4, 5])
        #expect(buffer.suffix(2) == [4, 5])
        #expect(buffer.suffix(10) == [3, 4, 5])
        #expect(buffer.suffix(-1).isEmpty)
    }

    @Test func holdsExactlyItsCapacity() {
        var buffer = RingBuffer<Int>.empty(capacity: 240)
        for value in 0..<300 {
            buffer.append(value)
        }
        #expect(buffer.count == 240)
        #expect(buffer.elements.first == 60)
        #expect(buffer.last == 299)
    }

    @Test func removeAllResets() {
        var buffer = RingBuffer<Int>.empty(capacity: 2)
        buffer.append(1)
        buffer.append(2)
        buffer.append(3)
        buffer.removeAll()
        #expect(buffer.isEmpty)
        buffer.append(9)
        #expect(buffer.elements == [9])
    }
}
