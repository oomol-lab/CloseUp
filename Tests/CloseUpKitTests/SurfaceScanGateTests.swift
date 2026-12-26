import CoreGraphics
import Testing

@testable import CloseUpKit

@Suite("SurfaceScanGate")
struct SurfaceScanGateTests {
    private func gate(scanned ids: [CGWindowID], surfacePresent: Bool = false) -> SurfaceScanGate {
        var gate = SurfaceScanGate()
        gate.recordScan(windowIDs: ids, surfacePresent: surfacePresent)
        return gate
    }

    private func expectSkip(_ expected: Bool, _ gate: inout SurfaceScanGate, _ ids: [CGWindowID]) {
        let skipped = gate.canSkipScan(windowIDs: ids)
        #expect(skipped == expected)
    }

    @Test("the first look always scans")
    func firstLookScans() {
        var gate = SurfaceScanGate()
        expectSkip(false, &gate, [1, 2])
    }

    @Test("an unchanged surface-free list is skipped")
    func unchangedSkips() {
        var gate = gate(scanned: [1, 2])
        expectSkip(true, &gate, [1, 2])
    }

    @Test("a new, removed or restacked window scans at once", arguments: [[3, 1, 2], [1], [2, 1]] as [[CGWindowID]])
    func changeScans(ids: [CGWindowID]) {
        var gate = gate(scanned: [1, 2])
        expectSkip(false, &gate, ids)
    }

    @Test("a list that contained the surface is never skipped")
    func surfacePresentScans() {
        var gate = gate(scanned: [1, 2], surfacePresent: true)
        expectSkip(false, &gate, [1, 2])
    }

    @Test("a failed read never skips")
    func emptyScans() {
        var gate = gate(scanned: [])
        expectSkip(false, &gate, [])
    }

    @Test("an unchanged list is still re-scanned periodically")
    func backstopScans() {
        var gate = gate(scanned: [1, 2])
        for _ in 0..<SurfaceScanGate.maxConsecutiveSkips { expectSkip(true, &gate, [1, 2]) }
        expectSkip(false, &gate, [1, 2])
        gate.recordScan(windowIDs: [1, 2], surfacePresent: false)
        expectSkip(true, &gate, [1, 2])
    }
}
