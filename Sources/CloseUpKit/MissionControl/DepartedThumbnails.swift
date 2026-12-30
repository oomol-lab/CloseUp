import CoreGraphics
import Foundation

/// The windows CloseUp sent away (close, minimize, hide, quit) during this Mission
/// Control session, and where their leftover slots are.
///
/// On macOS ≤26 the Dock keeps such a thumbnail's slot until Mission Control
/// closes: it still highlights under the pointer (the "leftover blue outline",
/// #7) and can still be selected, and selecting it orders the window back in
/// behind its app's back. For an app that only hides its window on close, that
/// window is then on screen but dead: the app believes it is hidden, so it gets
/// no clicks and is missing from the app's Accessibility window list (#22).
/// The engine uses this to keep the Dock from ever selecting such a slot.
public struct DepartedThumbnails: Equatable, Sendable {
    public private(set) var windowIDs: Set<CGWindowID> = []

    public init() {}

    public var isEmpty: Bool { windowIDs.isEmpty }

    public mutating func record(_ windows: [WindowInfo]) {
        windowIDs.formUnion(windows.map(\.windowID))
    }

    public mutating func reset() {
        windowIDs = []
    }

    /// The leftover slots, given the CGWindowList `entries` describing
    /// `windowIDs`. An ordered-out window keeps reporting its slot's CURRENT frame,
    /// which moves when the Dock re-tiles (e.g. expanding the Spaces strip). A window
    /// still on screen (closing was refused, or is not done yet) is an ordinary
    /// thumbnail. A window that no longer exists has no entry and is left to the
    /// Dock: nothing can bring it back, and nothing tells where its slot is now. Its
    /// last known frame could by then cover a Space in the expanded strip.
    public func slots(in entries: [[String: Any]]) -> [CGRect] {
        entries.compactMap { entry in
            guard let window = WindowInfo(cgEntry: entry), windowIDs.contains(window.windowID),
                  entry[kCGWindowIsOnscreen as String] as? Bool != true
            else { return nil }
            return window.frame
        }
    }

    /// How far outside a slot its empty point lies: past the highlight ring the Dock
    /// draws around a thumbnail, but still inside the gap to the next one.
    static let gap: CGFloat = 8

    /// A point right beside `slot` where Mission Control shows nothing: on a
    /// display (the Dock ignores points off every display), and clear of every rect
    /// in `occupied`. The sides come first: above a thumbnail may be the Spaces
    /// strip, and its app icon hangs off the bottom edge. `nil` if nothing is free.
    public static func emptyPoint(beside slot: CGRect, avoiding occupied: [CGRect], displays: [CGRect]) -> CGPoint? {
        let center = CGPoint(x: slot.midX, y: slot.midY)
        guard let display = displays.first(where: { $0.contains(center) }) else { return nil }
        return [
            CGPoint(x: slot.minX - gap, y: slot.midY),
            CGPoint(x: slot.maxX + gap, y: slot.midY),
            CGPoint(x: slot.midX, y: slot.maxY + gap),
            CGPoint(x: slot.midX, y: slot.minY - gap),
        ].first { point in
            display.contains(point) && !occupied.contains { $0.insetBy(dx: -1, dy: -1).contains(point) }
        }
    }
}
