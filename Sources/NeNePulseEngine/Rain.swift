/// デジタルレイン。セルごとに明るさを持ち、1 ステップごとに 1 ずつ暗くなる。
/// 雨粒の先頭が通ったセルはいちばん明るくなり、尾を引いて消えていく。乱数源は引数で受け取る（ARC-007）。
public struct Rain: Sendable, Hashable {
    public static let maxIntensity = 16
    static let alphabet = Array("0123456789ABCDEF")

    public private(set) var columns = 0
    public private(set) var rows = 0
    private var intensities: [Int] = []
    private var glyphs: [Character] = []
    private var heads: [Bool] = []
    private var drops: [RainDrop] = []

    public init() {}

    /// 落ちている雨粒の数。
    public var dropCount: Int {
        drops.count
    }

    /// 大きさを変える。変わったときは雨を全部消す。
    public mutating func resize(columns: Int, rows: Int) {
        let (width, height) = (max(0, columns), max(0, rows))
        guard width != self.columns || height != self.rows else {
            return
        }
        self.columns = width
        self.rows = height
        intensities = Array(repeating: 0, count: width * height)
        glyphs = Array(repeating: " ", count: width * height)
        heads = Array(repeating: false, count: width * height)
        drops = []
    }

    /// そのセルの明るさ（0 は何も無い）。範囲の外を読むのはプログラムの欠陥。
    public func intensity(column: Int, row: Int) -> Int {
        intensities[index(column, row)]
    }

    public func glyph(column: Int, row: Int) -> Character {
        glyphs[index(column, row)]
    }

    /// 雨粒の先頭が居るセルか。
    public func isHead(column: Int, row: Int) -> Bool {
        heads[index(column, row)]
    }

    /// 1 ステップ進める。`density` は 0（降らない）〜10。
    public mutating func step(density: Int, using random: inout some RandomNumberGenerator) {
        guard columns > 0, rows > 0 else {
            return
        }
        fade(using: &random)
        spawn(density: density, using: &random)
        fall(using: &random)
    }

    private func index(_ column: Int, _ row: Int) -> Int {
        precondition((0..<columns).contains(column) && (0..<rows).contains(row), "雨の範囲の外")
        return row * columns + column
    }

    private mutating func fade(using random: inout some RandomNumberGenerator) {
        for cell in intensities.indices {
            heads[cell] = false
            if intensities[cell] > 0 {
                intensities[cell] -= 1
                if Int.random(in: 0..<40, using: &random) == 0 {
                    glyphs[cell] = Self.alphabet[Int.random(in: 0..<Self.alphabet.count, using: &random)]
                }
            }
        }
    }

    /// 列ごとに、濃さ × 0.3% の確率で雨粒を 1 つ生む。
    private mutating func spawn(density: Int, using random: inout some RandomNumberGenerator) {
        let chance = min(10, max(0, density)) * 3
        guard chance > 0 else {
            return
        }
        for column in 0..<columns where Int.random(in: 0..<1000, using: &random) < chance {
            drops.append(
                RainDrop(column: column, position: -1000, speed: Int.random(in: 250...900, using: &random)))
        }
    }

    private mutating func fall(using random: inout some RandomNumberGenerator) {
        for drop in drops.indices {
            let from = drops[drop].row
            drops[drop].position += drops[drop].speed
            let reached = drops[drop].row
            for row in max(0, from + 1)..<max(max(0, from + 1), min(reached + 1, rows)) {
                let cell = row * columns + drops[drop].column
                intensities[cell] = Self.maxIntensity
                glyphs[cell] = Self.alphabet[Int.random(in: 0..<Self.alphabet.count, using: &random)]
            }
            if (0..<rows).contains(reached) {
                heads[reached * columns + drops[drop].column] = true
            }
        }
        drops.removeAll { $0.row >= rows }
    }
}
