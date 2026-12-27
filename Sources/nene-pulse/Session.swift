import NeNePulseCore
import NeNePulseEngine
import NeNePulseProbe
import NeNePulseRender
import NeNePulseTerminal

/// 1 本のループ。キーとシグナルを待ち、間隔が来たら収集し、1 秒に 30 回描く（FR-10）。
/// 状態はすべてこの値の中にあり、時計を読むのはここだけ（ARC-005・ARC-007）。
struct Session {
    /// 1 フレームの長さ。
    private static let frameInterval = Duration.nanoseconds(1_000_000_000 / 30)
    /// 起動画面を見せる長さ。
    private static let bootMilliseconds = 1200

    private let options: LaunchOptions
    private let host: HostFacts
    private let clock = ContinuousClock()
    private let started: ContinuousClock.Instant
    private var random: XorShift
    private var monitor: Monitor
    private var rain = Rain()
    private var previous: Grid?
    private var lastSample: ContinuousClock.Instant?
    private var stats = FrameStats.none
    private var collectMicroseconds = 0
    private var frameCount = 0
    /// 直近の 1 秒に描いたフレームの数を数える窓。
    private var windowStart: ContinuousClock.Instant
    private var windowFrames = 0
    private var framesPerSecond = 0
    private var drawMicroseconds = 0

    init(options: LaunchOptions, seed: UInt64) {
        self.options = options
        host = ProcReader.hostFacts()
        started = clock.now
        windowStart = started
        random = XorShift(seed: seed)
        monitor = Monitor(themeStep: options.theme)
        if options.skipBoot {
            monitor.handle(.bootFinished)
        }
    }

    /// 終了の操作かシグナルが来るまで（`--frames` ならその数だけ）回す。
    mutating func run() {
        var next = clock.now
        while monitor.phase != .shutdown {
            next += Self.frameInterval
            advance()
            draw()
            frameCount += 1
            if let limit = options.frames, frameCount >= limit {
                return
            }
            // 描くのが遅れたら、遅れを取り戻そうとせずにいまから数え直す
            if clock.now > next {
                next = clock.now
            }
            receive(Console.waitForInput(milliseconds: milliseconds(until: next)))
        }
    }

    /// `--frames` の結果の 1 行（標準エラーへ出す）。
    var summary: String {
        let elapsed = microseconds(clock.now - started)
        let average = frameCount > 0 ? drawMicroseconds / frameCount : 0
        return
            "nene-pulse: \(frameCount) frames in \(elapsed / 1000) ms, draw avg \(average) us, collect last \(collectMicroseconds) us"
    }

    /// 画面の状態を進め、間隔が来ていれば収集する。
    private mutating func advance() {
        let signals = Console.takeSignals()
        if signals.interrupted {
            monitor.apply(.quit)
        }
        if signals.resized {
            previous = nil
        }
        switch monitor.phase {
        case .boot:
            if microseconds(clock.now - started) / 1000 >= Self.bootMilliseconds {
                monitor.handle(.bootFinished)
            }
        case .initializing:
            sample()
            monitor.handle(.initialized)
        case .running:
            if let last = lastSample, microseconds(clock.now - last) / 1000 >= monitor.interval.milliseconds {
                sample()
            }
        case .paused, .shutdown:
            break
        }
    }

    /// `/proc` を読んで取り込む。経過は前回の収集からの実測。
    private mutating func sample() {
        let begun = clock.now
        let outcome = SystemReading.parse(ProcReader.texts())
        let elapsed = lastSample.map { microseconds(begun - $0) / 1000 } ?? 0
        monitor.record(outcome, elapsedMilliseconds: elapsed, host: host)
        lastSample = begun
        collectMicroseconds = microseconds(clock.now - begun)
    }

    private mutating func draw() {
        let begun = clock.now
        let size = Console.size()
        let area = Dashboard.rainArea(size, monitor: monitor)
        rain.resize(columns: area.columns, rows: area.rows)
        rain.step(density: monitor.rainDensity, using: &random)
        let progress = Permille.clamped(microseconds(begun - started) / Self.bootMilliseconds)
        let status = StatusLine(host: host, clock: WallClock.text(), frame: stats, bootProgress: progress)
        let grid = Dashboard.draw(Scene(monitor: monitor, rain: rain, status: status, size: size))
        let frame = FrameEncoder.encode(grid, previous: previous)
        Console.write(frame.bytes)
        previous = grid
        let spent = microseconds(clock.now - begun)
        drawMicroseconds += spent
        windowFrames += 1
        if microseconds(begun - windowStart) >= 1_000_000 {
            framesPerSecond = windowFrames
            windowFrames = 0
            windowStart = begun
        }
        stats = FrameStats(
            framesPerSecond: framesPerSecond, frameMicroseconds: spent, changedCells: frame.changedCells,
            collectMicroseconds: collectMicroseconds)
    }

    /// 届いたキーを当てる。起動画面では、終了のほかはどのキーでも起動画面を飛ばす（FR-08）。
    private mutating func receive(_ bytes: [UInt8]) {
        for key in Key.decode(bytes) {
            if monitor.phase == .boot, key.intent != .quit {
                monitor.handle(.bootFinished)
            } else if let intent = key.intent {
                monitor.apply(intent)
                if intent == .nextTheme {
                    // 背景色が変わるテーマがあるので、全面を描き直す
                    previous = nil
                }
            }
        }
    }

    private func milliseconds(until instant: ContinuousClock.Instant) -> Int32 {
        Int32(min(1000, max(0, microseconds(instant - clock.now) / 1000)))
    }

    private func microseconds(_ duration: Duration) -> Int {
        let parts = duration.components
        return Int(parts.seconds) * 1_000_000 + Int(parts.attoseconds / 1_000_000_000_000)
    }
}
