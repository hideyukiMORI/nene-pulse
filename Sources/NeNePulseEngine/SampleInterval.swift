/// 収集の間隔。決まった段の中を 1 段ずつ動く。
public struct SampleInterval: Sendable, Hashable {
    /// 選べる間隔（ミリ秒）。
    public static let steps = [250, 500, 1000, 2000, 3000, 5000]

    private let index: Int

    private init(index: Int) {
        self.index = index
    }

    /// 既定は 1 秒。
    public static let standard = SampleInterval(index: 2)

    public var milliseconds: Int {
        Self.steps[index]
    }

    /// 1 段速く（間隔を短く）。いちばん速ければそのまま。
    public var faster: SampleInterval {
        SampleInterval(index: max(0, index - 1))
    }

    /// 1 段遅く。いちばん遅ければそのまま。
    public var slower: SampleInterval {
        SampleInterval(index: min(Self.steps.count - 1, index + 1))
    }
}
