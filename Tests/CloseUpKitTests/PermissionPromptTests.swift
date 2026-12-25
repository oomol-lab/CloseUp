import CoreGraphics
import Testing
@testable import CloseUpKit

@Suite("PermissionPrompt")
struct PermissionPromptTests {
    private typealias Control = PermissionPrompt.Control

    private func button(_ x: CGFloat, _ width: CGFloat, y: CGFloat = 451, height: CGFloat = 26) -> Control {
        .init(role: "AXButton", frame: CGRect(x: x, y: y, width: width, height: height))
    }

    /// The live Accessibility prompt's direct children on macOS 27.0 (26A428), as
    /// dumped via AX (CG coordinates): Open System Settings, Deny, Help.
    private var liveChildren: [Control] {
        [
            .init(role: "AXImage", frame: .null),
            .init(role: "AXImage", frame: .null),
            .init(role: "AXStaticText", frame: .null),
            .init(role: "AXStaticText", frame: .null),
            button(1325, 104),
            button(1439, 52),
            button(1068, 26),
            .init(role: "AXStaticText", frame: .null),
        ]
    }

    @Test("Deny is the default button at the right end of the three-button row")
    func liveLayout() {
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: 5) == 5)
    }

    @Test("a default button that is not the rightmost one (Open System Settings) is never pressed")
    func defaultMustBeRightmost() {
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: 4) == nil)
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: 6) == nil)
    }

    @Test("no default button, or one that is not a direct child button → nothing to press")
    func requiresDefaultButton() {
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: nil) == nil)
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: 0) == nil)
        #expect(PermissionPrompt.denyButton(children: liveChildren, defaultButton: 99) == nil)
    }

    @Test("any other button count is an unknown layout")
    func requiresExactlyThreeButtons() {
        #expect(PermissionPrompt.denyButton(children: [button(1325, 104), button(1439, 52)], defaultButton: 1) == nil)
        #expect(PermissionPrompt.denyButton(children: liveChildren + [button(1200, 80)], defaultButton: 5) == nil)
    }

    @Test("the three buttons must share one row")
    func requiresOneRow() {
        let stacked = [button(1068, 26), button(1325, 166, y: 420), button(1325, 166)]
        #expect(PermissionPrompt.denyButton(children: stacked, defaultButton: 2) == nil)
        // A slightly taller push button next to the round Help button still is one row.
        let uneven = [button(1068, 21, y: 453, height: 21), button(1325, 104, y: 448, height: 32), button(1439, 52, y: 448, height: 32)]
        #expect(PermissionPrompt.denyButton(children: uneven, defaultButton: 2) == 2)
    }

    @Test("a button whose frame could not be read makes the layout unknown")
    func requiresReadableFrames() {
        var children = liveChildren
        children[6] = .init(role: "AXButton", frame: .null)
        #expect(PermissionPrompt.denyButton(children: children, defaultButton: 5) == nil)
        children = liveChildren
        children[5] = .init(role: "AXButton", frame: .null)
        #expect(PermissionPrompt.denyButton(children: children, defaultButton: 5) == nil)
    }

    private let promptID = "com.apple.accessibility.universalAccessAuthWarn"
    private let promptPath = "/System/Library/PrivateFrameworks/UniversalAccess.framework/Versions/A/Resources/universalAccessAuthWarn.app/Contents/MacOS/universalAccessAuthWarn"

    @Test("applies only to the system prompt's process, and only when the setting is on")
    func gate() {
        #expect(PermissionPrompt.applies(to: promptID, executablePath: promptPath, enabled: true))
        #expect(!PermissionPrompt.applies(to: promptID, executablePath: promptPath, enabled: false))
        #expect(!PermissionPrompt.applies(to: "com.example.other", executablePath: promptPath, enabled: true))
        #expect(!PermissionPrompt.applies(to: nil, executablePath: promptPath, enabled: true))
    }

    @Test("an app that merely claims the prompt's bundle id is not the prompt", arguments: [
        "/Applications/Fake.app/Contents/MacOS/universalAccessAuthWarn",
        // The writable data volume is also mounted under /System.
        "/System/Volumes/Data/Applications/Fake.app/Contents/MacOS/universalAccessAuthWarn",
        "/tmp/System/Library/universalAccessAuthWarn",
        nil, // process gone or unreadable
    ])
    func forgedBundleID(path: String?) {
        #expect(!PermissionPrompt.applies(to: promptID, executablePath: path, enabled: true))
    }

    @Test("the executable path is looked up only once the setting and bundle id match")
    func pathLookupIsLast() {
        var lookups = 0
        func path() -> String? { lookups += 1; return promptPath }
        _ = PermissionPrompt.applies(to: promptID, executablePath: path(), enabled: false)
        _ = PermissionPrompt.applies(to: "com.example.other", executablePath: path(), enabled: true)
        #expect(lookups == 0)
        #expect(PermissionPrompt.applies(to: promptID, executablePath: path(), enabled: true))
        #expect(lookups == 1)
    }
}
