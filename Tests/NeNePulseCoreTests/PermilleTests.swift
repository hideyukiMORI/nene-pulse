import Testing

@testable import NeNePulseCore

/// 千分率の作り方（REQUIREMENTS 第 3 節「差分」: 0〜100% に収まる）。
@Suite struct PermilleTests {
    @Test func clampsIntoRange() {
        #expect(Permille.clamped(-5) == .zero)
        #expect(Permille.clamped(250).value == 250)
        #expect(Permille.clamped(4000) == .full)
    }

    @Test func shareOfWhole() {
        #expect(Permille.share(of: 10_000_000, in: 16_000_000).value == 625)
        #expect(Permille.share(of: 1, in: 3).value == 333)
        #expect(Permille.share(of: 9, in: 4) == .full)
    }

    @Test func shareOfNothingIsZero() {
        #expect(Permille.share(of: 5, in: 0) == .zero)
    }

    @Test func shareDoesNotOverflowOnHugeCounters() {
        // 先に全体を 1000 で割る近似なので、1 だけずれうる
        #expect((499...500).contains(Permille.share(of: UInt64.max / 2, in: UInt64.max).value))
        #expect(Permille.share(of: UInt64.max, in: UInt64.max) == .full)
    }

    @Test func ordersByValue() {
        #expect(Permille.clamped(10) < Permille.clamped(11))
    }
}
