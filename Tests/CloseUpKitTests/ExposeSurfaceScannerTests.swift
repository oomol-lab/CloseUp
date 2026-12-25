import CoreGraphics
import Testing

@testable import CloseUpKit

@Suite("ExposeSurfaceScanner")
struct ExposeSurfaceScannerTests {
    private final class FakeWindowList: OnScreenWindowListProviding {
        var ids: [CGWindowID] = [1, 2]
        /// `nil` is a failed read.
        var info: [[String: Any]]? = []
        private(set) var scans = 0

        func windowIDs() -> [CGWindowID] { ids }
        func windowInfo() -> [[String: Any]]? {
            scans += 1
            return info
        }
    }

    private let surface: [[String: Any]] = [["surface": true]]

    private func look(_ scanner: inout ExposeSurfaceScanner, sessionActive: Bool = false) -> Bool {
        scanner.surfacePresent(sessionActive: sessionActive) { !$0.isEmpty }
    }

    @Test("while idle, an unchanged screen is scanned once")
    func idleSkips() {
        let list = FakeWindowList()
        var scanner = ExposeSurfaceScanner(windowList: list)
        for _ in 0..<3 {
            let present = look(&scanner)
            #expect(!present)
        }
        #expect(list.scans == 1)
    }

    @Test("a surface that changes the ids is found on the next look")
    func newSurfaceFound() {
        let list = FakeWindowList()
        var scanner = ExposeSurfaceScanner(windowList: list)
        _ = look(&scanner)
        list.ids = [3, 1, 2]
        list.info = surface
        let present = look(&scanner)
        #expect(present)
    }

    @Test("a failed scan is not remembered as surface-free: the next look retries")
    func failedScanRetries() {
        let list = FakeWindowList()
        list.info = nil
        var scanner = ExposeSurfaceScanner(windowList: list)
        let failed = look(&scanner)
        #expect(!failed)

        list.info = surface // same ids, the read works again
        let present = look(&scanner)
        #expect(present)
        #expect(list.scans == 2)
    }

    @Test("a failed id read always scans")
    func failedIDsScan() {
        let list = FakeWindowList()
        list.ids = []
        var scanner = ExposeSurfaceScanner(windowList: list)
        for _ in 0..<3 { _ = look(&scanner) }
        #expect(list.scans == 3)
    }

    @Test("a live session scans every time, even if nothing changed")
    func liveSessionAlwaysScans() {
        let list = FakeWindowList()
        var scanner = ExposeSurfaceScanner(windowList: list)
        _ = look(&scanner)
        for _ in 0..<3 { _ = look(&scanner, sessionActive: true) }
        #expect(list.scans == 4)
    }
}
