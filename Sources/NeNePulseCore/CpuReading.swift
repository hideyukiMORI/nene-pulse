/// `/proc/stat` から読んだ CPU の累積時間（合計とコア別）。
public struct CpuReading: Sendable, Hashable {
    public let total: CpuTimes
    public let cores: [CpuTimes]

    /// `/proc/stat` のテキストを読む。`cpu` で始まる行だけを見る。合計の `cpu` 行が無ければ読めない。
    public static func parse(_ text: String) -> ParseOutcome<CpuReading> {
        var total: CpuTimes?
        var cores: [CpuTimes] = []
        for line in text.split(separator: "\n") where line.hasPrefix("cpu") {
            let fields = line.split(separator: " ")
            switch times(fields.dropFirst()) {
            case .parsed(let times):
                if fields.first == "cpu" {
                    total = times
                } else {
                    cores.append(times)
                }
            case .rejected(let reason):
                return .rejected(reason)
            }
        }
        guard let total else {
            return .rejected(.missingLine)
        }
        return .parsed(CpuReading(total: total, cores: cores))
    }

    /// user・nice・system・idle・iowait・irq・softirq・steal の 8 つを足す（guest は user に含まれるので足さない）。
    private static func times(_ fields: ArraySlice<Substring>) -> ParseOutcome<CpuTimes> {
        guard fields.count >= 4 else {
            return .rejected(.tooFewFields)
        }
        var numbers: [UInt64] = []
        for field in fields.prefix(8) {
            guard let number = UInt64(field) else {
                return .rejected(.notANumber)
            }
            numbers.append(number)
        }
        let idle = numbers[3] &+ (numbers.count > 4 ? numbers[4] : 0)
        return .parsed(CpuTimes(total: numbers.reduce(0, &+), idle: idle))
    }
}
