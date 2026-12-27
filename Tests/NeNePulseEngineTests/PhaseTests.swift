import Testing

@testable import NeNePulseEngine

/// 画面の状態の遷移（REQUIREMENTS 第 3 節「状態の遷移」）。
@Suite struct PhaseTests {
    static let phases: [Phase] = [.boot, .initializing, .running, .paused, .shutdown]
    static let events: [PhaseEvent] = [.bootFinished, .initialized, .togglePause, .quit]

    @Test func followsTheDiagram() {
        #expect(Phase.boot.handling(.bootFinished) == .initializing)
        #expect(Phase.initializing.handling(.initialized) == .running)
        #expect(Phase.running.handling(.togglePause) == .paused)
        #expect(Phase.paused.handling(.togglePause) == .running)
    }

    @Test func quitEndsFromAnywhere() {
        for phase in Self.phases {
            #expect(phase.handling(.quit) == .shutdown)
        }
    }

    @Test func shutdownIsFinal() {
        for event in Self.events {
            #expect(Phase.shutdown.handling(event) == .shutdown)
        }
    }

    @Test func nothingElseMoves() {
        let allowed: [Phase: [PhaseEvent]] = [
            .boot: [.bootFinished, .quit], .initializing: [.initialized, .quit], .running: [.togglePause, .quit],
            .paused: [.togglePause, .quit], .shutdown: [],
        ]
        for phase in Self.phases {
            for event in Self.events where !(allowed[phase] ?? []).contains(event) {
                #expect(phase.handling(event) == phase)
            }
        }
    }

    @Test func startingUp() {
        #expect(Self.phases.filter(\.isStartingUp) == [.boot, .initializing])
    }
}
