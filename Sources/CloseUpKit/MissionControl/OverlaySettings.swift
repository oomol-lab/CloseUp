import Foundation

/// Which overlay controls are shown, plus how the pointer acts on a thumbnail,
/// persisted as a single JSON blob. Defaults = close + minimize + maximize all
/// on; hide/quit are keyboard-only and never appear as overlay buttons.
///
/// Forward/backward-compatible: every field decodes present-or-default, so a blob
/// written by an older build (missing a later toggle) still loads, and a blob
/// from a newer build (extra keys) loads on the fields this build knows. Each
/// default reproduces the pre-field behavior.
public struct OverlaySettings: Codable, Equatable, Sendable {
    public var showClose: Bool
    public var showMinimize: Bool
    public var showZoom: Bool
    /// Middle-clicking a thumbnail closes its window. Independent of `showClose`
    /// (an input path of its own, like the ⌘W shortcut) and not an overlay button.
    public var middleClickCloses: Bool
    /// Apps with their own middle-click action, in the order the user added them
    /// (see `middleClickAction(forBundleID:)`). Empty by default.
    public var middleClickRules: [MiddleClickRule]
    /// Closing a macOS permission prompt presses its Deny button (see
    /// `PermissionPrompt`). Off by default: it answers a security prompt, so it is
    /// opt-in — which is also the pre-field behavior.
    public var closesPermissionPrompts: Bool

    public init(
        showClose: Bool = true,
        showMinimize: Bool = true,
        showZoom: Bool = true,
        middleClickCloses: Bool = true,
        middleClickRules: [MiddleClickRule] = [],
        closesPermissionPrompts: Bool = false
    ) {
        self.showClose = showClose
        self.showMinimize = showMinimize
        self.showZoom = showZoom
        self.middleClickCloses = middleClickCloses
        self.middleClickRules = middleClickRules
        self.closesPermissionPrompts = closesPermissionPrompts
    }

    public init(from decoder: any Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let d = OverlaySettings()
        showClose = try c.decodeIfPresent(Bool.self, forKey: .showClose) ?? d.showClose
        showMinimize = try c.decodeIfPresent(Bool.self, forKey: .showMinimize) ?? d.showMinimize
        showZoom = try c.decodeIfPresent(Bool.self, forKey: .showZoom) ?? d.showZoom
        middleClickCloses = try c.decodeIfPresent(Bool.self, forKey: .middleClickCloses) ?? d.middleClickCloses
        // Never throws: a throw here would reset every other setting to its default.
        middleClickRules = (try? c.decodeIfPresent([LossyDecodable<MiddleClickRule>].self, forKey: .middleClickRules))?
            .compactMap(\.value) ?? d.middleClickRules
        closesPermissionPrompts = try c.decodeIfPresent(Bool.self, forKey: .closesPermissionPrompts) ?? d.closesPermissionPrompts
    }

    /// Whether a given action's button is enabled. Hide/quit are keyboard-only
    /// and never appear as overlay buttons, so they are always disabled here.
    public func isEnabled(_ action: WindowAction) -> Bool {
        switch action {
        case .close: showClose
        case .minimize: showMinimize
        case .zoom: showZoom
        case .hide, .quit: false
        }
    }

    /// The enabled actions in left-to-right overlay order. Always non-empty in
    /// practice (the settings UI keeps at least close on), but callers must
    /// tolerate an empty result — an empty overlay simply doesn't show.
    public var enabledActions: [WindowAction] {
        WindowAction.allCases.filter(isEnabled)
    }
}
