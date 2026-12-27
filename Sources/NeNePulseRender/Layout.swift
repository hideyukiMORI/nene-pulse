/// 画面の分割（FR-01・FR-11）。
struct Layout: Sendable, Hashable {
    static let minimum = ScreenSize(columns: 80, rows: 24)
    private static let middleHeight = 8
    private static let processMaxHeight = 13
    private static let processMinHeight = 6
    private static let historyMinHeight = 5

    let system: Rect
    let cpu: Rect
    let memory: Rect
    let network: Rect
    let process: Rect
    /// 高さが足りないときは nil（出さない）。
    let history: Rect?
    let footer: Rect

    /// 出すパネルの全部（フッタを含む）。
    var panels: [Rect] {
        [system, cpu, memory, network, process, footer] + (history.map { [$0] } ?? [])
    }

    /// 端末が 80 × 24 より小さければ nil（分割しない）。
    static func compute(_ size: ScreenSize, coreCount: Int) -> Layout? {
        guard size.columns >= minimum.columns, size.rows >= minimum.rows else {
            return nil
        }
        let (width, height) = (size.columns, size.rows)
        let leftWidth = width / 2
        // CPU の欄: 合計と温度の 2 行＋コアを 2 列で並べた行数。低い端末では 8 行に抑えて列を増やす
        let top = height < 32 ? 8 : min(max((coreCount + 1) / 2 + 4, 8), 12)
        let (process, history) = split(height - 1 - top - middleHeight)
        let processY = top + middleHeight
        return Layout(
            system: Rect(x: 0, y: 0, width: leftWidth, height: top),
            cpu: Rect(x: leftWidth, y: 0, width: width - leftWidth, height: top),
            memory: Rect(x: 0, y: top, width: leftWidth, height: middleHeight),
            network: Rect(x: leftWidth, y: top, width: width - leftWidth, height: middleHeight),
            process: Rect(x: 0, y: processY, width: width, height: process),
            history: history > 0 ? Rect(x: 0, y: processY + process, width: width, height: history) : nil,
            footer: Rect(x: 0, y: height - 1, width: width, height: 1))
    }

    /// 残りの行をプロセスの表と履歴に分ける。履歴が 5 行取れなければ、全部を表に回す。
    private static func split(_ remain: Int) -> (Int, Int) {
        var process = min(processMaxHeight, remain)
        var history = remain - process
        if history < historyMinHeight {
            let give = min(historyMinHeight - history, max(0, process - processMinHeight))
            process -= give
            history += give
            if history < historyMinHeight {
                process += history
                history = 0
            }
        }
        return (process, history)
    }
}
