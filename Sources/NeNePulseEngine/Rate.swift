import NeNePulseCore

/// 2 回の計測の差から、割合と速さを出す。巻き戻り・経過 0 は 0 にする（負や桁あふれにしない）。
enum Rate {
    /// CPU の使用率。合計が進んでいないか巻き戻っていれば 0。
    static func cpu(from previous: CpuTimes, to current: CpuTimes) -> Permille {
        guard current.total > previous.total, current.idle >= previous.idle else {
            return .zero
        }
        let total = current.total - previous.total
        let idle = min(current.idle - previous.idle, total)
        return .share(of: total - idle, in: total)
    }

    /// 1 秒あたりの増え方。カウンタが巻き戻ったか、経過が 0 以下なら 0。
    static func perSecond(from previous: UInt64, to current: UInt64, elapsedMilliseconds: Int) -> UInt64 {
        guard elapsedMilliseconds > 0, current >= previous else {
            return 0
        }
        let delta = current - previous
        let elapsed = UInt64(elapsedMilliseconds)
        return delta > UInt64.max / 1000 ? delta / elapsed * 1000 : delta * 1000 / elapsed
    }

    /// プロセスの CPU の使用率（千分率。1 コアを使い切ると 1000）。上限は `ceiling`。
    static func process(ticks: UInt64, elapsedMilliseconds: Int, ticksPerSecond: Int, ceiling: Int) -> Int {
        guard elapsedMilliseconds > 0, ticksPerSecond > 0 else {
            return 0
        }
        // ticks は 1 回の収集の間の差なので、100 万を掛けても UInt64 に収まる大きさに先に切る
        let capped = min(ticks, UInt64.max / 1_000_000)
        let permille = capped * 1_000_000 / (UInt64(ticksPerSecond) * UInt64(elapsedMilliseconds))
        return Int(min(permille, UInt64(max(0, ceiling))))
    }
}
