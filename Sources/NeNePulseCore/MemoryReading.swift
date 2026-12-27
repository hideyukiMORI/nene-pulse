/// `/proc/meminfo` から読んだメモリの量（単位は kB）。
public struct MemoryReading: Sendable, Hashable {
    public let totalKB: UInt64
    public let freeKB: UInt64
    public let availableKB: UInt64
    public let buffersKB: UInt64
    /// Cached と SReclaimable の合計。
    public let cachedKB: UInt64
    public let swapTotalKB: UInt64
    public let swapFreeKB: UInt64

    /// 使っている量（全体から、すぐ使える量を引いたもの）。
    public var usedKB: UInt64 {
        totalKB > availableKB ? totalKB - availableKB : 0
    }

    public var swapUsedKB: UInt64 {
        swapTotalKB > swapFreeKB ? swapTotalKB - swapFreeKB : 0
    }

    public var usedShare: Permille {
        .share(of: usedKB, in: totalKB)
    }

    public var swapShare: Permille {
        .share(of: swapUsedKB, in: swapTotalKB)
    }

    /// `/proc/meminfo` のテキストを読む。`MemTotal` が無ければ読めない。`MemAvailable` が無い古いカーネルでは `MemFree` を使う。
    public static func parse(_ text: String) -> ParseOutcome<MemoryReading> {
        var values: [Substring: UInt64] = [:]
        for line in text.split(separator: "\n") {
            let fields = line.split(separator: " ")
            guard fields.count >= 2, fields[0].hasSuffix(":") else {
                continue
            }
            guard let number = UInt64(fields[1]) else {
                return .rejected(.notANumber)
            }
            values[fields[0].dropLast()] = number
        }
        guard let total = values["MemTotal"] else {
            return .rejected(.missingLine)
        }
        let free = values["MemFree"] ?? 0
        return .parsed(
            MemoryReading(
                totalKB: total, freeKB: free, availableKB: values["MemAvailable"] ?? free,
                buffersKB: values["Buffers"] ?? 0, cachedKB: (values["Cached"] ?? 0) &+ (values["SReclaimable"] ?? 0),
                swapTotalKB: values["SwapTotal"] ?? 0, swapFreeKB: values["SwapFree"] ?? 0))
    }
}
