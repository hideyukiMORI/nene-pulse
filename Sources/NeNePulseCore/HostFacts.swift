/// 起動してから変わらない機械の情報。Probe が 1 度だけ読む。
public struct HostFacts: Sendable, Hashable {
    public let hostName: String
    /// カーネルの版（`uname -r` と同じ）。
    public let kernelRelease: String
    /// 1 秒の clock tick の数（プロセスの CPU 時間の単位）。1 以上。
    public let clockTicksPerSecond: Int
    /// 1 ページの大きさ（kB）。1 以上。
    public let pageKilobytes: Int

    private init(hostName: String, kernelRelease: String, clockTicksPerSecond: Int, pageKilobytes: Int) {
        self.hostName = hostName
        self.kernelRelease = kernelRelease
        self.clockTicksPerSecond = clockTicksPerSecond
        self.pageKilobytes = pageKilobytes
    }

    /// 0 以下の単位は 1 に直して作る（後の割り算を 0 で割らせない）。
    public static func make(
        hostName: String, kernelRelease: String, clockTicksPerSecond: Int, pageKilobytes: Int
    ) -> HostFacts {
        HostFacts(
            hostName: hostName, kernelRelease: kernelRelease, clockTicksPerSecond: max(1, clockTicksPerSecond),
            pageKilobytes: max(1, pageKilobytes))
    }

    /// WSL の中で動いているか（カーネルの版に microsoft が入る）。
    public var isWsl: Bool {
        kernelRelease.lowercased().contains("microsoft")
    }
}
