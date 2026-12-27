import Testing

@testable import NeNePulseCore

/// `/proc/net/dev` の解析。
@Suite struct InterfaceReadingTests {
    static let header = """
        Inter-|   Receive                                                |  Transmit
         face |bytes    packets errs drop fifo frame compressed multicast|bytes    packets errs drop fifo colls carrier compressed

        """

    @Test func parsesInterfaces() {
        let text =
            Self.header + """
                    lo:    1000      10    0    0    0     0          0         0     1000      10    0    0    0     0       0          0
                  eth0: 5000000    4000    0    0    0     0          0         0   300000    2000    0    0    0     0       0          0
                """
        #expect(
            InterfaceReading.parseAll(text)
                == .parsed([
                    InterfaceReading(name: "lo", receivedBytes: 1000, sentBytes: 1000),
                    InterfaceReading(name: "eth0", receivedBytes: 5_000_000, sentBytes: 300_000),
                ]))
    }

    @Test func nameMayTouchTheFirstNumber() {
        #expect(
            InterfaceReading.parseAll(Self.header + "eth0:123 1 0 0 0 0 0 0 456 1 0 0 0 0 0 0\n")
                == .parsed([InterfaceReading(name: "eth0", receivedBytes: 123, sentBytes: 456)]))
    }

    @Test func headerOnlyIsEmpty() {
        #expect(InterfaceReading.parseAll(Self.header) == .parsed([]))
        #expect(InterfaceReading.parseAll("") == .parsed([]))
    }

    @Test func brokenLinesAreRejected() {
        #expect(InterfaceReading.parseAll(Self.header + "eth0 1 2 3\n") == .rejected(.tooFewFields))
        #expect(InterfaceReading.parseAll(Self.header + "eth0: 1 2 3\n") == .rejected(.tooFewFields))
        #expect(InterfaceReading.parseAll(Self.header + "eth0: x 1 0 0 0 0 0 0 456 1\n") == .rejected(.notANumber))
    }
}
