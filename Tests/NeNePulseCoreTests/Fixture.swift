@testable import NeNePulseCore

/// テストで使う見本。
enum Fixture {
    static let plain = HostFacts.make(
        hostName: "box", kernelRelease: "6.8.0-45-generic", clockTicksPerSecond: 100, pageKilobytes: 4)
}
