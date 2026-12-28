import Foundation
import Testing

@testable import CloseUpKit

@Suite("Middle-click rules")
struct MiddleClickRuleTests {
    private let browser = "com.example.browser"
    private let editor = "com.example.editor"

    @Test("with no rules, the action is the default close, or nothing with the setting off")
    func defaults() {
        let on = OverlaySettings()
        #expect(on.middleClickRules.isEmpty)
        #expect(on.interceptsMiddleClick)
        #expect(on.middleClickAction(forBundleID: browser) == .close)
        #expect(on.middleClickAction(forBundleID: nil) == .close)

        let off = OverlaySettings(middleClickCloses: false)
        #expect(!off.interceptsMiddleClick)
        #expect(off.middleClickAction(forBundleID: browser) == nil)
    }

    @Test("a rule replaces the default for its app only")
    func ruleWins() {
        let s = OverlaySettings(middleClickRules: [.init(bundleID: browser, action: .minimize)])
        #expect(s.middleClickAction(forBundleID: browser) == .minimize)
        #expect(s.middleClickAction(forBundleID: editor) == .close)
        #expect(s.middleClickAction(forBundleID: nil) == .close)
    }

    @Test("a rule still applies with middle-click-to-close off; other apps stay native")
    func ruleWithDefaultOff() {
        let s = OverlaySettings(middleClickCloses: false, middleClickRules: [.init(bundleID: browser, action: .quit)])
        #expect(s.interceptsMiddleClick)
        #expect(s.middleClickAction(forBundleID: browser) == .quit)
        #expect(s.middleClickAction(forBundleID: editor) == nil)
    }

    @Test("adding an app starts it on minimize and never duplicates or resets an existing rule")
    func add() {
        var s = OverlaySettings(middleClickRules: [.init(bundleID: browser, action: .quit)])
        s.addMiddleClickRule(forBundleID: editor)
        s.addMiddleClickRule(forBundleID: browser)
        #expect(s.middleClickRules == [
            .init(bundleID: browser, action: .quit),
            .init(bundleID: editor, action: .minimize),
        ])
    }

    @Test("setting an app's action adds a rule, then changes it in place")
    func setAction() {
        var s = OverlaySettings()
        #expect(s[middleClickRuleFor: browser] == nil)

        s[middleClickRuleFor: browser] = .minimize
        s[middleClickRuleFor: editor] = .hide
        s[middleClickRuleFor: browser] = .quit
        #expect(s[middleClickRuleFor: browser] == .quit)
        #expect(s.middleClickRules == [
            .init(bundleID: browser, action: .quit),
            .init(bundleID: editor, action: .hide),
        ])
    }

    @Test("clearing an app's action removes its rule, so it follows the default again")
    func clearAction() {
        // Not the same as a `.close` rule: with the setting off, the default is native.
        var s = OverlaySettings(middleClickCloses: false, middleClickRules: [
            .init(bundleID: browser, action: .quit),
            .init(bundleID: editor, action: .hide),
        ])
        s[middleClickRuleFor: browser] = nil
        s[middleClickRuleFor: "com.example.unlisted"] = nil
        #expect(s.middleClickRules == [.init(bundleID: editor, action: .hide)])
        #expect(s[middleClickRuleFor: browser] == nil)
        #expect(s.middleClickAction(forBundleID: browser) == nil)
    }

    @Test("rules survive a round-trip, in order")
    func roundTrip() throws {
        let original = OverlaySettings(middleClickRules: WindowAction.allCases.map {
            .init(bundleID: "com.example.\($0.rawValue)", action: $0)
        })
        let decoded = try JSONDecoder().decode(OverlaySettings.self, from: JSONEncoder().encode(original))
        #expect(decoded == original)
    }

    @Test("a rule this build cannot read is dropped alone, not the whole settings blob")
    func lenientDecode() throws {
        // A newer build's action, then a malformed entry, around a good one. A throw
        // here would make `AppState` fall back to defaults and lose every setting.
        let json = #"""
        {"showZoom":false,"middleClickRules":[
          {"bundleID":"com.example.a","action":"teleport"},
          {"bundleID":"com.example.browser","action":"minimize"},
          42
        ]}
        """#
        let s = try JSONDecoder().decode(OverlaySettings.self, from: Data(json.utf8))
        #expect(!s.showZoom)
        #expect(s.middleClickRules == [.init(bundleID: browser, action: .minimize)])

        let wrongType = try JSONDecoder().decode(
            OverlaySettings.self, from: Data(#"{"showZoom":false,"middleClickRules":"x"}"#.utf8)
        )
        #expect(!wrongType.showZoom)
        #expect(wrongType.middleClickRules.isEmpty)
    }

    @Test("persisted action names are pinned — renaming a case would drop saved rules")
    func persistedActionNames() {
        #expect(WindowAction.allCases.map(\.rawValue) == ["close", "minimize", "zoom", "hide", "quit"])
    }

    @Test("quit is offered for every app except Finder and CloseUp itself")
    func quitAvailability() {
        let own = "com.oomol.CloseUp"
        #expect(WindowAction.available(forBundleID: browser, ownBundleID: own) == WindowAction.allCases)
        #expect(WindowAction.available(forBundleID: "com.apple.finder", ownBundleID: own) == [.close, .minimize, .zoom, .hide])
        #expect(WindowAction.available(forBundleID: own, ownBundleID: own) == [.close, .minimize, .zoom, .hide])
    }
}
