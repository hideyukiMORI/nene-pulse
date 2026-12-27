/// 容量固定の履歴。満杯になると古いものから上書きする。添字 0 がいちばん古い。
public struct RingBuffer<Element: Sendable & Hashable>: Sendable, Hashable {
    public let capacity: Int
    private var storage: [Element]
    /// 次に書く位置（満杯のときは、いちばん古い要素の位置）。
    private var head: Int

    private init(capacity: Int, storage: [Element], head: Int) {
        self.capacity = capacity
        self.storage = storage
        self.head = head
    }

    /// 空の履歴を作る。容量が 1 未満なのはプログラムの欠陥。
    public static func empty(capacity: Int) -> RingBuffer {
        precondition(capacity > 0, "容量は 1 以上")
        return RingBuffer(capacity: capacity, storage: [], head: 0)
    }

    public var count: Int {
        storage.count
    }

    public var isEmpty: Bool {
        storage.isEmpty
    }

    /// 古い順に並べた中身。
    public var elements: [Element] {
        Array(storage[head...] + storage[..<head])
    }

    /// いちばん新しい要素。
    public var last: Element? {
        elements.last
    }

    /// 新しい順に最大 `limit` 件を、古い順に並べて返す。
    public func suffix(_ limit: Int) -> [Element] {
        Array(elements.suffix(max(0, limit)))
    }

    public mutating func append(_ element: Element) {
        if storage.count < capacity {
            storage.append(element)
        } else {
            storage[head] = element
            head = (head + 1) % capacity
        }
    }

    public mutating func removeAll() {
        storage = []
        head = 0
    }
}
