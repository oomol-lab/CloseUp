import CoreGraphics

/// Closing the macOS permission prompt ("“App” would like to control this Mac…")
/// from Mission Control (issue #18).
///
/// The prompt is a real Mission Control thumbnail, but its window is `.titled`
/// only: no close button exists, so `kAXCloseButton` is absent and the normal
/// capability filter correctly keeps it dark. For this ONE system process, "close"
/// presses the prompt's own Deny button instead. Deny only takes the prompt off
/// screen and shows the next queued one; it never grants anything.
///
/// Opt-in (`OverlaySettings.closesPermissionPrompts`, default off): it answers a
/// security prompt, so the user has to ask for it.
///
/// This is deliberately NOT a general "no close button → press the default
/// button" rule: another dialog's default button can be Allow, Delete or Replace.
/// Even here the default button alone is not trusted — `denyButton` also requires
/// the exact known layout, so an OS release that rearranges the prompt gets no
/// close light instead of a wrong press.
public enum PermissionPrompt {
    public typealias Control = SelfDrawnTitleBar.Control

    /// The process that draws the prompt. Verified on macOS 27.0 (26A428):
    /// Deny is the window's `AXDefaultButton`, and `AXPress` on it dismisses the
    /// live prompt. The same window serves the process's other access types.
    public static let bundleID = "com.apple.accessibility.universalAccessAuthWarn"

    /// Where the prompt's executable must live. Any app can claim the bundle id in
    /// its Info.plist, but not run from here: the folder is on the sealed system
    /// volume. (Not just "/System/" — the writable data volume is mounted at
    /// /System/Volumes/Data.)
    static let systemRoot = "/System/Library/"

    /// Whether to look for a Deny button at all: the setting is on and the process
    /// really is the system's prompt. Callers check this first so every other app
    /// — and the setting being off — costs zero extra AX reads. `executablePath`
    /// is the kernel's path for the owning pid, read only when the rest matches.
    public static func applies(
        to bundleID: String?, executablePath: @autoclosure () -> String?, enabled: Bool
    ) -> Bool {
        enabled && bundleID == Self.bundleID && executablePath()?.hasPrefix(systemRoot) == true
    }

    /// The index of the Deny button among the prompt's direct AX children, or
    /// `nil` unless two independent signals agree: `defaultButton` (the child the
    /// window reports as its `AXDefaultButton`) is also the rightmost of exactly
    /// three buttons in one row — Help, Open System Settings, Deny. Button titles
    /// are localized, so they are never consulted.
    public static func denyButton(children: [Control], defaultButton: Int?) -> Int? {
        guard let defaultButton, children.indices.contains(defaultButton) else { return nil }
        let buttons = children.indices.filter { children[$0].role == "AXButton" }
        guard buttons.count == 3, buttons.contains(defaultButton) else { return nil }
        let deny = children[defaultButton].frame
        guard !deny.isEmpty else { return nil }
        for index in buttons where index != defaultButton {
            let other = children[index].frame
            // Same row = its center lies within Deny's height, so a push button and
            // the shorter round Help button still line up.
            guard !other.isEmpty, (deny.minY...deny.maxY).contains(other.midY), other.maxX <= deny.minX else { return nil }
        }
        return defaultButton
    }
}
