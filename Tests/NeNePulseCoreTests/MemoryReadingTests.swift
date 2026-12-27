import Testing

@testable import NeNePulseCore

/// `/proc/meminfo` の解析。
@Suite struct MemoryReadingTests {
    static let sample = """
        MemTotal:       16000000 kB
        MemFree:         2000000 kB
        MemAvailable:    6000000 kB
        Buffers:          100000 kB
        Cached:          3000000 kB
        SwapCached:            0 kB
        SReclaimable:     200000 kB
        SwapTotal:       4000000 kB
        SwapFree:        3000000 kB
        HugePages_Total:       0
        """

    @Test func parsesFields() throws {
        guard case .parsed(let memory) = MemoryReading.parse(Self.sample) else {
            Issue.record("読めなかった")
            return
        }
        #expect(memory.totalKB == 16_000_000)
        #expect(memory.usedKB == 10_000_000)
        #expect(memory.cachedKB == 3_200_000)
        #expect(memory.buffersKB == 100_000)
        #expect(memory.swapUsedKB == 1_000_000)
        #expect(memory.usedShare.value == 625)
        #expect(memory.swapShare.value == 250)
    }

    @Test func availableFallsBackToFree() {
        guard case .parsed(let memory) = MemoryReading.parse("MemTotal: 1000 kB\nMemFree: 400 kB\n") else {
            Issue.record("読めなかった")
            return
        }
        #expect(memory.availableKB == 400)
        #expect(memory.usedKB == 600)
        #expect(memory.swapShare == .zero)
    }

    @Test func missingTotalIsRejected() {
        #expect(MemoryReading.parse("") == .rejected(.missingLine))
        #expect(MemoryReading.parse("MemFree: 1 kB\n") == .rejected(.missingLine))
    }

    @Test func brokenNumberIsRejected() {
        #expect(MemoryReading.parse("MemTotal: lots kB\n") == .rejected(.notANumber))
    }
}
