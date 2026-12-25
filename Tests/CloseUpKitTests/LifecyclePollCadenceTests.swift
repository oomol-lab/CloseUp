import Testing

@testable import CloseUpKit

@Suite("LifecyclePollCadence")
struct LifecyclePollCadenceTests {
    @Test("trusted with the display on stays at the responsive cadence")
    func trustedIsFast() {
        #expect(LifecyclePollCadence.interval(sessionActive: false, trusted: true, displayAsleep: false) == .milliseconds(120))
    }

    @Test("a live session is always fast, whatever else is true", arguments: [true, false], [true, false])
    func sessionIsAlwaysFast(trusted: Bool, displayAsleep: Bool) {
        #expect(LifecyclePollCadence.interval(sessionActive: true, trusted: trusted, displayAsleep: displayAsleep) == .milliseconds(120))
    }

    @Test("a sleeping display backs off, but only to 1 s")
    func displayAsleepBacksOff() {
        #expect(LifecyclePollCadence.interval(sessionActive: false, trusted: true, displayAsleep: true) == .seconds(1))
    }

    @Test("untrusted and idle is the slowest keepalive", arguments: [true, false])
    func untrustedBacksOff(displayAsleep: Bool) {
        #expect(LifecyclePollCadence.interval(sessionActive: false, trusted: false, displayAsleep: displayAsleep) == .seconds(3))
    }
}
