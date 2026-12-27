import NeNePulseCore

/// モニタ全体の状態。合成ルートが 1 つ持ち、キーと計測値を渡して進める。時計は読まない（経過は引数で受け取る）。
public struct Monitor: Sendable, Hashable {
    /// 雨の濃さの範囲。
    public static let rainDensityRange = 0...10

    public private(set) var phase = Phase.boot
    public private(set) var interval = SampleInterval.standard
    public private(set) var order = ProcessOrder.cpu
    public private(set) var rainDensity = 5
    /// テーマを切り替えた回数（どのテーマかは Render が決める）。
    public private(set) var themeStep: Int
    public private(set) var history = History()
    /// いま画面に出す値。最初の計測が済むまで nil。
    public private(set) var metrics: Metrics?
    /// 直近の収集で読めなかったもの。読めていれば nil。
    public private(set) var unreadable: ProcSource?
    private var previous: SystemReading?

    /// `themeStep` は初めのテーマ（起動オプションで選んだ番号）。
    public init(themeStep: Int = 0) {
        self.themeStep = max(0, themeStep)
    }

    /// 画面の状態を動かす。
    public mutating func handle(_ event: PhaseEvent) {
        phase = phase.handling(event)
    }

    /// 人の操作を当てる。
    public mutating func apply(_ intent: Intent) {
        switch intent {
        case .quit:
            handle(.quit)
        case .togglePause:
            handle(.togglePause)
        case .reset:
            history.reset()
        case .faster:
            interval = interval.faster
        case .slower:
            interval = interval.slower
        case .nextTheme:
            themeStep += 1
        case .sortByCpu:
            order = .cpu
        case .sortByMemory:
            order = .memory
        case .denser:
            rainDensity = min(Self.rainDensityRange.upperBound, rainDensity + 1)
        case .sparser:
            rainDensity = max(Self.rainDensityRange.lowerBound, rainDensity - 1)
        }
    }

    /// 1 回の収集の結果を取り込む。`elapsedMilliseconds` は前回の収集からの経過。
    /// 読めなかったときは、前の値と履歴をそのまま残す。
    public mutating func record(_ outcome: ReadingOutcome, elapsedMilliseconds: Int, host: HostFacts) {
        switch outcome {
        case .read(let reading):
            let prior = previous.map { PriorReading(reading: $0, elapsedMilliseconds: elapsedMilliseconds) }
            let measured = Metrics.measure(reading, since: prior, host: host)
            metrics = measured
            history.record(measured)
            previous = reading
            unreadable = nil
        case .unreadable(let source):
            unreadable = source
        }
    }
}
