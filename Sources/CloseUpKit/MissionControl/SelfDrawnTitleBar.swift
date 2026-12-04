import CoreGraphics

/// Fallback for windows that DRAW their own traffic lights instead of using the
/// native title-bar buttons (issue #13), e.g. a frameless Qt / Electron window.
/// Such a window answers `nil` for `kAXCloseButton` & co., so the normal
/// capability filter correctly treats it as buttonless: no lights, middle-click
/// blocked. For an allow-listed app, the self-drawn buttons are located among the
/// window's direct AX children and stand in for the missing native ones — they
/// are pressed via `AXPress` on the element itself, never by synthesizing a click
/// at a pixel position.
///
/// The layout rule is GENERIC (three small `AXButton`s in one row in the window's
/// top-left corner, left to right = close / minimize / zoom, the macOS order) —
/// self-drawn buttons carry no title / description to tell them apart, only their
/// position. But it is applied ONLY to `supportedBundleIDs`: run against every
/// app, "three small buttons in the top-left corner" could press another app's
/// back / sidebar button. Adapting a new app = one line in that set, after
/// verifying its AX layout and all three presses on a real install.
public enum SelfDrawnTitleBar {
    /// Apps whose self-drawn title bar was verified to match `trafficLights`.
    ///
    /// - `cn.i4Tools.mac` 爱思助手 v9.12.019 arm64 (2026-12-04): Qt 6 frameless
    ///   window (AX subrole `AXDialog`); untitled 11x11 dots at window-relative
    ///   (10/28/45, 8), all with the same `AXIdentifier` (`…QMacArm64Button`).
    ///   `AXPress` verified: left closes the window (app keeps running), middle
    ///   minimizes to the Dock (`AXMinimized` = true), right toggles a zoom to
    ///   the visible screen frame (not full screen) and back.
    public static let supportedBundleIDs: Set<String> = [
        "cn.i4Tools.mac",
    ]

    /// Whether `bundleID` is allow-listed. Callers check this first so every
    /// other app pays zero extra AX reads.
    public static func applies(to bundleID: String?) -> Bool {
        bundleID.map(supportedBundleIDs.contains) ?? false
    }

    /// One direct AX child of the window: its role and frame (CG coordinates).
    public struct Control: Equatable, Sendable {
        public let role: String
        public let frame: CGRect

        public init(role: String, frame: CGRect) {
            self.role = role
            self.frame = frame
        }
    }

    /// Indices into the `children` passed to `trafficLights`.
    public struct TrafficLights: Equatable, Sendable {
        public let close: Int
        public let minimize: Int
        public let zoom: Int

        public init(close: Int, minimize: Int, zoom: Int) {
            self.close = close
            self.minimize = minimize
            self.zoom = zoom
        }

        /// The child index for a window-button action; `nil` for hide/quit.
        public func index(for action: WindowAction) -> Int? {
            switch action {
            case .close: close
            case .minimize: minimize
            case .zoom: zoom
            case .hide, .quit: nil
            }
        }
    }

    /// Largest width/height of a self-drawn dot (native ones are ~12-14 pt).
    static let maxDotSide: CGFloat = 20
    /// The top-left region of the window the dots must lie in.
    static let cornerSize = CGSize(width: 80, height: 30)
    /// How far the dots' vertical centers may differ and still be one row.
    static let rowTolerance: CGFloat = 2

    /// The self-drawn traffic lights among a window's direct AX children, or
    /// `nil` unless the layout is exactly: three small `AXButton`s in one row
    /// inside the window's top-left corner. Left to right they are close,
    /// minimize, zoom. Pure layout — the caller gates on `applies(to:)`.
    public static func trafficLights(windowFrame: CGRect, children: [Control]) -> TrafficLights? {
        let corner = CGRect(origin: windowFrame.origin, size: cornerSize)
        let dots = children.indices.filter { index in
            let control = children[index]
            return control.role == "AXButton"
                && control.frame.width > 0 && control.frame.width <= maxDotSide
                && control.frame.height > 0 && control.frame.height <= maxDotSide
                && corner.contains(control.frame)
        }
        guard dots.count == 3 else { return nil }
        let rows = dots.map { children[$0].frame.midY }
        guard let top = rows.min(), let bottom = rows.max(), bottom - top <= rowTolerance else { return nil }
        let ordered = dots.sorted { children[$0].frame.minX < children[$1].frame.minX }
        return TrafficLights(close: ordered[0], minimize: ordered[1], zoom: ordered[2])
    }
}
