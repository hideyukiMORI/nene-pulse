/// `/proc/net/dev` から読んだ、インターフェース 1 つの累積バイト数。
public struct InterfaceReading: Sendable, Hashable {
    public let name: String
    public let receivedBytes: UInt64
    public let sentBytes: UInt64

    public init(name: String, receivedBytes: UInt64, sentBytes: UInt64) {
        self.name = name
        self.receivedBytes = receivedBytes
        self.sentBytes = sentBytes
    }

    /// `/proc/net/dev` のテキストを読む。先頭 2 行は見出し。受信バイトは 1 列目、送信バイトは 9 列目。
    public static func parseAll(_ text: String) -> ParseOutcome<[InterfaceReading]> {
        var readings: [InterfaceReading] = []
        for line in text.split(separator: "\n").dropFirst(2) {
            guard let colon = line.firstIndex(of: ":") else {
                return .rejected(.tooFewFields)
            }
            let fields = line[line.index(after: colon)...].split(separator: " ")
            guard fields.count >= 9, let name = line[..<colon].split(separator: " ").first else {
                return .rejected(.tooFewFields)
            }
            guard let received = UInt64(fields[0]), let sent = UInt64(fields[8]) else {
                return .rejected(.notANumber)
            }
            readings.append(InterfaceReading(name: String(name), receivedBytes: received, sentBytes: sent))
        }
        return .parsed(readings)
    }
}
