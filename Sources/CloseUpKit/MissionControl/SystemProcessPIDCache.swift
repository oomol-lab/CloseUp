import AppKit
import Darwin

/// The live pid of one system process (the Dock, WindowManager), cheap enough to
/// ask for on every poll tick.
///
/// Looking a pid up by bundle id is NOT cheap: walking
/// `NSWorkspace.runningApplications` and reading `bundleIdentifier` costs one
/// synchronous LaunchServices XPC round-trip per running app, and AppKit drops
/// what it fetched on every run-loop turn, so a poll pays for all of it again each
/// tick. Those lookups were ~86 % of CloseUp's idle CPU, and put more load on
/// `launchservicesd` on top.
///
/// So the lookup runs once and every later call only re-checks that the pid still
/// runs the same executable (one ~1 µs syscall). That check covers both a relaunch
/// (the old pid is gone) and pid reuse (another binary has it), so a caller still
/// never sees a stale pid — the "overlay dead until relaunch" bug class.
@MainActor
public final class SystemProcessPIDCache {
    private let resolve: () -> pid_t?
    private let executablePath: (pid_t) -> String?
    private var cached: (pid: pid_t, path: String)?

    init(resolve: @escaping () -> pid_t?, executablePath: @escaping (pid_t) -> String?) {
        self.resolve = resolve
        self.executablePath = executablePath
    }

    public convenience init(bundleIdentifier: String) {
        self.init(
            resolve: {
                NSRunningApplication.runningApplications(withBundleIdentifier: bundleIdentifier)
                    .first?.processIdentifier
            },
            executablePath: Self.liveExecutablePath
        )
    }

    /// The process's pid right now, or `nil` while it isn't running (looked up
    /// again on every call until it is).
    public func pid() -> pid_t? {
        if let cached, executablePath(cached.pid) == cached.path { return cached.pid }
        cached = nil
        guard let pid = resolve() else { return nil }
        // No readable path means there is nothing to re-check later, so hand the
        // pid out but look it up again next time.
        if let path = executablePath(pid) { cached = (pid, path) }
        return pid
    }

    /// The executable `pid` is running, or `nil` if there is no such process.
    nonisolated static func liveExecutablePath(_ pid: pid_t) -> String? {
        let capacity = 4 * Int(MAXPATHLEN) // PROC_PIDPATHINFO_MAXSIZE
        return withUnsafeTemporaryAllocation(of: CChar.self, capacity: capacity) { buffer in
            guard let base = buffer.baseAddress,
                  proc_pidpath(pid, base, UInt32(capacity)) > 0
            else { return nil }
            return String(cString: base)
        }
    }
}
