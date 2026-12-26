import CoreGraphics

/// Lets the idle lifecycle poll skip the expensive window scan while nothing on
/// screen has changed.
///
/// `CGWindowListCopyWindowInfo` builds a dictionary per window and was nearly all
/// of the idle CPU cost. The exposé surface cannot appear without changing the
/// ordered list of on-screen window ids, and that list costs about a quarter as
/// much to read. So the poll reads the ids every tick, and only scans when they
/// differ from the last list that was scanned and found to have no surface.
struct SurfaceScanGate {
    /// Scan anyway after this many skips in a row (~1 s at the 120 ms cadence), so
    /// a macOS release that breaks the "ids change" premise makes opening slow
    /// instead of leaving the overlay dead.
    static let maxConsecutiveSkips = 8

    private var surfaceFreeIDs: [CGWindowID] = []
    private var skips = 0

    init() {}

    /// Whether `windowIDs` is known to contain no exposé surface. An empty list
    /// means the read failed, so it never skips.
    mutating func canSkipScan(windowIDs: [CGWindowID]) -> Bool {
        guard !windowIDs.isEmpty, windowIDs == surfaceFreeIDs, skips < Self.maxConsecutiveSkips
        else { return false }
        skips += 1
        return true
    }

    /// Record a scan's result. `windowIDs` must have been read BEFORE the scan: a
    /// surface that appears in between is then either seen by the scan or changes
    /// the next list.
    mutating func recordScan(windowIDs: [CGWindowID], surfacePresent: Bool) {
        surfaceFreeIDs = surfacePresent ? [] : windowIDs
        skips = 0
    }
}
