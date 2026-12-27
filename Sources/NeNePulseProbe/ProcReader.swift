import Glibc
import NeNePulseCore

/// `/proc` と `/sys` を読む唯一の入口（ARC-006）。読んだテキストをそのまま返し、解析はしない。状態を持たず、時計も読まない（ARC-007）。
public enum ProcReader {
    /// 1 回の収集のテキストを読む。読めなかったファイルは空文字列になり、Core の解析が「読めない」と返す。
    public static func texts() -> ProcTexts {
        ProcTexts(
            system: SystemTexts(
                stat: text(at: "/proc/stat") ?? "", meminfo: text(at: "/proc/meminfo") ?? "",
                netDev: text(at: "/proc/net/dev") ?? ""),
            host: HostTexts(
                loadavg: text(at: "/proc/loadavg") ?? "", uptime: text(at: "/proc/uptime") ?? "",
                temperature: text(at: "/sys/class/thermal/thermal_zone0/temp")),
            processStats: processIdentifiers().compactMap { text(at: "/proc/\($0)/stat") })
    }

    /// 機械の変わらない情報を読む。読めない名前は `unknown`。
    public static func hostFacts() -> HostFacts {
        var name = utsname()
        let known = uname(&name) == 0
        return HostFacts.make(
            hostName: known ? string(&name.nodename) : "unknown",
            kernelRelease: known ? string(&name.release) : "unknown",
            clockTicksPerSecond: sysconf(Int32(_SC_CLK_TCK)), pageKilobytes: sysconf(Int32(_SC_PAGESIZE)) / 1024)
    }

    /// ファイルの中身（UTF-8 として読めない部分は置き換える）。開けなければ nil。
    static func text(at path: String) -> String? {
        let descriptor = open(path, O_RDONLY | O_CLOEXEC)
        guard descriptor >= 0 else {
            return nil
        }
        var bytes: [UInt8] = []
        var buffer = [UInt8](repeating: 0, count: 16_384)
        while true {
            let count = buffer.withUnsafeMutableBytes { raw in read(descriptor, raw.baseAddress, raw.count) }
            if count <= 0 {
                break
            }
            bytes += buffer.prefix(count)
        }
        close(descriptor)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// `/proc` の下の、数字だけの名前（プロセスの番号）。
    static func processIdentifiers() -> [String] {
        guard let directory = opendir("/proc") else {
            return []
        }
        var names: [String] = []
        while let entry = readdir(directory) {
            let name = string(&entry.pointee.d_name)
            if !name.isEmpty, name.utf8.allSatisfy({ (48...57).contains($0) }) {
                names.append(name)
            }
        }
        closedir(directory)
        return names
    }

    /// C の固定長の文字の並びを文字列にする。
    private static func string<Field>(_ field: inout Field) -> String {
        withUnsafeBytes(of: &field) { raw in
            String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self)
        }
    }
}
