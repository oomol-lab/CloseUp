/// How long the engine's lifecycle poll waits between looks for the exposé surface.
public enum LifecyclePollCadence {
    /// - `sessionActive`: Mission Control is (or was just) open.
    /// - `trusted`: Accessibility is granted; without it the feature is inert.
    /// - `displayAsleep`: nobody is looking at a screen.
    ///
    /// Everything that can lead to showing the lights stays at 120 ms: the
    /// AX-expose notification lags by up to ~1 s on macOS ≤26 and is gone on 27, so
    /// this poll is what makes opening feel instant. A sleeping display re-checks
    /// every second, so the poll is back at full speed at most 1 s after wake,
    /// without depending on a wake notification that could be missed.
    public static func interval(sessionActive: Bool, trusted: Bool, displayAsleep: Bool) -> Duration {
        if sessionActive { return .milliseconds(120) }
        guard trusted else { return .seconds(3) }
        return displayAsleep ? .seconds(1) : .milliseconds(120)
    }
}
