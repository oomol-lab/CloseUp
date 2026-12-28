/// One app's own middle-click action (issue #20): in Mission Control, a
/// middle-click on any of this app's windows performs `action` instead of the
/// default close.
public struct MiddleClickRule: Codable, Equatable, Sendable, Identifiable {
    public let bundleID: String
    public var action: WindowAction

    public var id: String { bundleID }

    public init(bundleID: String, action: WindowAction) {
        self.bundleID = bundleID
        self.action = action
    }
}

public extension OverlaySettings {
    /// Whether the middle button belongs to CloseUp at all: some click could act, so
    /// clicks on moving thumbnails must be consumed. False (nothing on, no rules)
    /// means middle-click is fully native.
    var interceptsMiddleClick: Bool {
        middleClickCloses || !middleClickRules.isEmpty
    }

    /// What a middle-click on a window of the app `bundleID` does; `nil` leaves the
    /// click to Mission Control. A rule wins over `middleClickCloses` in both
    /// directions: it replaces the close while that is on, and still applies while
    /// it is off (so middle-click can be used for the listed apps only).
    func middleClickAction(forBundleID bundleID: String?) -> WindowAction? {
        if let rule = middleClickRules.first(where: { $0.bundleID == bundleID }) { return rule.action }
        return middleClickCloses ? .close : nil
    }

    /// The app's own action, or `nil` while it follows the default. Setting `nil`
    /// removes its rule, which is not the same as a `.close` rule: the default is
    /// native while `middleClickCloses` is off.
    subscript(middleClickRuleFor bundleID: String) -> WindowAction? {
        get { middleClickRules.first { $0.bundleID == bundleID }?.action }
        set {
            guard let newValue else {
                middleClickRules.removeAll { $0.bundleID == bundleID }
                return
            }
            if let index = middleClickRules.firstIndex(where: { $0.bundleID == bundleID }) {
                middleClickRules[index].action = newValue
            } else {
                middleClickRules.append(MiddleClickRule(bundleID: bundleID, action: newValue))
            }
        }
    }

    /// Add an app with the least destructive action a user would add it for. An app
    /// that already has a rule keeps it.
    mutating func addMiddleClickRule(forBundleID bundleID: String) {
        guard !middleClickRules.contains(where: { $0.bundleID == bundleID }) else { return }
        middleClickRules.append(MiddleClickRule(bundleID: bundleID, action: .minimize))
    }
}

public extension WindowAction {
    /// Whether CloseUp may quit the app. Never Finder (it owns the desktop and
    /// re-launches anyway) and never CloseUp itself: its own Settings window can be
    /// closed or minimized, but quitting must not happen from inside Mission Control.
    static func canQuit(bundleID: String?, ownBundleID: String?) -> Bool {
        bundleID != "com.apple.finder" && bundleID != ownBundleID
    }

    /// The actions worth offering for the app `bundleID` in a rule: everything but a
    /// quit that would be refused.
    static func available(forBundleID bundleID: String, ownBundleID: String?) -> [WindowAction] {
        allCases.filter { $0 != .quit || canQuit(bundleID: bundleID, ownBundleID: ownBundleID) }
    }
}

/// Decodes to `nil` instead of throwing, so one unreadable array element (e.g. an
/// action only a newer build knows) is dropped alone.
struct LossyDecodable<Value: Decodable>: Decodable {
    let value: Value?

    init(from decoder: any Decoder) {
        value = try? Value(from: decoder)
    }
}
