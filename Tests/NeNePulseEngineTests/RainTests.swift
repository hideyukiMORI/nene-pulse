import Testing

@testable import NeNePulseEngine

/// デジタルレイン（REQUIREMENTS 第 3 節「雨」）。
@Suite struct RainTests {
    static func rained(seed: UInt64, steps: Int, density: Int = 10) -> Rain {
        var random = XorShift(seed: seed)
        var rain = Rain()
        rain.resize(columns: 40, rows: 12)
        for _ in 0..<steps {
            rain.step(density: density, using: &random)
        }
        return rain
    }

    @Test func sameSeedGivesTheSameRain() {
        #expect(Self.rained(seed: 7, steps: 200) == Self.rained(seed: 7, steps: 200))
        #expect(Self.rained(seed: 7, steps: 200) != Self.rained(seed: 8, steps: 200))
    }

    @Test func staysInsideItsArea() {
        // 範囲の外に書けば配列の添字で落ちる。長く回して、明るさと先頭が範囲の中の値であることを見る
        let rain = Self.rained(seed: 3, steps: 2000)
        var lit = 0
        for row in 0..<rain.rows {
            for column in 0..<rain.columns {
                let intensity = rain.intensity(column: column, row: row)
                #expect((0...Rain.maxIntensity).contains(intensity))
                // 遅い雨粒の先頭は同じ行に数ステップ留まるので、その間に少し暗くなる（消えはしない）
                if rain.isHead(column: column, row: row) {
                    #expect(intensity > Rain.maxIntensity - 5)
                }
                lit += intensity > 0 ? 1 : 0
            }
        }
        #expect(lit > 0)
    }

    @Test func trailsFadeAwayWhenTheRainStops() {
        var random = XorShift(seed: 5)
        var rain = Self.rained(seed: 5, steps: 300)
        // 濃さ 0 では新しい雨粒が生まれない。落ち切るまでと、残像が消えるまで回す
        for _ in 0..<(12 * 4 + Rain.maxIntensity + 1) {
            rain.step(density: 0, using: &random)
        }
        #expect(rain.dropCount == 0)
        for row in 0..<rain.rows {
            for column in 0..<rain.columns {
                #expect(rain.intensity(column: column, row: row) == 0)
            }
        }
    }

    @Test func densityZeroNeverRains() {
        let rain = Self.rained(seed: 9, steps: 500, density: 0)
        #expect(rain.dropCount == 0)
    }

    @Test func resizingClearsAndEmptyAreaIsSafe() {
        var random = XorShift(seed: 1)
        var rain = Self.rained(seed: 1, steps: 100)
        rain.resize(columns: 10, rows: 3)
        #expect(rain.dropCount == 0)
        #expect(rain.intensity(column: 9, row: 2) == 0)
        rain.resize(columns: 0, rows: -4)
        rain.step(density: 10, using: &random)
        #expect(rain.columns == 0 && rain.rows == 0)
    }

    @Test func dropRowRoundsDown() {
        #expect(RainDrop(column: 0, position: -1000, speed: 1).row == -1)
        #expect(RainDrop(column: 0, position: -1, speed: 1).row == -1)
        #expect(RainDrop(column: 0, position: 0, speed: 1).row == 0)
        #expect(RainDrop(column: 0, position: 1999, speed: 1).row == 1)
    }

    @Test func zeroSeedStillMoves() {
        var random = XorShift(seed: 0)
        #expect(random.next() != random.next())
    }
}
