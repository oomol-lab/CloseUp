import CoreGraphics

/// Reads the on-screen windows. The live implementation is in the app shell;
/// tests use a fake.
public protocol OnScreenWindowListProviding {
    /// The ids of the on-screen windows, front to back; empty if the read failed.
    func windowIDs() -> [CGWindowID]
    /// The full `CGWindowListCopyWindowInfo` array for the same windows, or `nil`
    /// if the read failed. Several times the cost of `windowIDs()`.
    func windowInfo() -> [[String: Any]]?
}

/// Answers "is the exposé surface on screen?" for the lifecycle poll, scanning the
/// windows only when `SurfaceScanGate` can't rule the surface out.
public struct ExposeSurfaceScanner {
    private let windowList: any OnScreenWindowListProviding
    private var gate = SurfaceScanGate()

    public init(windowList: any OnScreenWindowListProviding) {
        self.windowList = windowList
    }

    /// - `sessionActive`: a live session scans on every call, so noticing the close
    ///   never depends on the gate.
    /// - `containsSurface`: whether a window-info array contains the surface.
    public mutating func surfacePresent(
        sessionActive: Bool, containsSurface: ([[String: Any]]) -> Bool
    ) -> Bool {
        let windowIDs = sessionActive ? [] : windowList.windowIDs()
        if gate.canSkipScan(windowIDs: windowIDs) { return false }
        // A failed read says nothing about the surface, so don't record it: the next
        // call has to scan again.
        guard let info = windowList.windowInfo() else { return false }
        let present = containsSurface(info)
        gate.recordScan(windowIDs: windowIDs, surfacePresent: present)
        return present
    }
}
