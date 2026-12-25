import Darwin
import Testing

@testable import CloseUpKit

@Suite("SystemProcessPIDCache")
@MainActor
struct SystemProcessPIDCacheTests {
    /// A fake process table: which pid the bundle id currently resolves to, and
    /// which executable each live pid runs. Counts the expensive lookups.
    private final class World {
        var resolved: pid_t?
        var paths: [pid_t: String] = [:]
        var resolveCount = 0

        @MainActor func makeCache() -> SystemProcessPIDCache {
            SystemProcessPIDCache(
                resolve: { self.resolveCount += 1; return self.resolved },
                executablePath: { self.paths[$0] }
            )
        }
    }

    private static let dock = "/System/Library/CoreServices/Dock.app/Contents/MacOS/Dock"

    @Test("a live process is looked up once, however often the poll asks")
    func resolvesOnceWhileAlive() {
        let world = World()
        world.resolved = 100
        world.paths = [100: Self.dock]
        let cache = world.makeCache()
        for _ in 0..<1000 { #expect(cache.pid() == 100) }
        #expect(world.resolveCount == 1)
    }

    @Test("a relaunch is picked up on the very next call")
    func reresolvesAfterRelaunch() {
        let world = World()
        world.resolved = 100
        world.paths = [100: Self.dock]
        let cache = world.makeCache()
        #expect(cache.pid() == 100)

        world.resolved = 200
        world.paths = [200: Self.dock]
        #expect(cache.pid() == 200)
        #expect(cache.pid() == 200)
        #expect(world.resolveCount == 2)
    }

    @Test("a pid reused by another executable is not trusted")
    func reresolvesOnPIDReuse() {
        let world = World()
        world.resolved = 100
        world.paths = [100: Self.dock]
        let cache = world.makeCache()
        #expect(cache.pid() == 100)

        world.resolved = 200
        world.paths = [100: "/usr/bin/yes", 200: Self.dock]
        #expect(cache.pid() == 200)
    }

    @Test("a missing process keeps being retried until it appears")
    func retriesWhileMissing() {
        let world = World()
        let cache = world.makeCache()
        #expect(cache.pid() == nil)
        #expect(cache.pid() == nil)

        world.resolved = 100
        world.paths = [100: Self.dock]
        #expect(cache.pid() == 100)
    }

    @Test("gone mid-relaunch reports nil, not the dead pid")
    func reportsNilWhileDown() {
        let world = World()
        world.resolved = 100
        world.paths = [100: Self.dock]
        let cache = world.makeCache()
        #expect(cache.pid() == 100)

        world.resolved = nil
        world.paths = [:]
        #expect(cache.pid() == nil)
    }

    @Test("a pid whose executable can't be read is returned but never cached")
    func unverifiablePIDIsNotCached() {
        let world = World()
        world.resolved = 100
        let cache = world.makeCache()
        #expect(cache.pid() == 100)
        world.resolved = 200
        #expect(cache.pid() == 200)
        #expect(world.resolveCount == 2)
    }

    @Test("the live executable-path read identifies this process and rejects a dead pid")
    func liveExecutablePath() {
        #expect(SystemProcessPIDCache.liveExecutablePath(getpid())?.isEmpty == false)
        #expect(SystemProcessPIDCache.liveExecutablePath(-1) == nil)
    }
}
