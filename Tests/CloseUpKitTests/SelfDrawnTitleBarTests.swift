import CoreGraphics
import Testing
@testable import CloseUpKit

@Suite("SelfDrawnTitleBar")
struct SelfDrawnTitleBarTests {
    /// The live i4Tools v9.12.019 main window, as dumped via AX (CG coordinates).
    private let window = CGRect(x: 380, y: 90, width: 1160, height: 780)

    private func button(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 11, _ h: CGFloat = 11) -> SelfDrawnTitleBar.Control {
        .init(role: "AXButton", frame: CGRect(x: x, y: y, width: w, height: h))
    }

    private func lights(_ children: [SelfDrawnTitleBar.Control]) -> SelfDrawnTitleBar.TrafficLights? {
        SelfDrawnTitleBar.trafficLights(windowFrame: window, children: children)
    }

    /// The i4Tools window's direct children: the three self-drawn dots (out of
    /// order, as AX may list them) plus the rest of its header and footer.
    private var liveChildren: [SelfDrawnTitleBar.Control] {
        [
            .init(role: "AXStaticText", frame: CGRect(x: 380, y: 90, width: 200, height: 68)),
            button(1433, 110, 44, 34),
            button(1481, 110, 36, 34),
            button(1387, 116, 22, 22),
            .init(role: "AXCheckBox", frame: CGRect(x: 604, y: 108, width: 92, height: 38)),
            .init(role: "AXGroup", frame: CGRect(x: 380, y: 158, width: 1160, height: 674)),
            button(1301, 837, 50, 28),
            button(425, 98),
            button(390, 98),
            button(408, 98),
        ]
    }

    @Test("left to right the three dots are close, minimize, zoom — whatever the child order")
    func liveLayout() {
        #expect(lights(liveChildren) == .init(close: 8, minimize: 9, zoom: 7))
    }

    @Test("index(for:) maps the window-button actions and nothing else")
    func indexForAction() {
        let found = SelfDrawnTitleBar.TrafficLights(close: 8, minimize: 9, zoom: 7)
        #expect(found.index(for: .close) == 8)
        #expect(found.index(for: .minimize) == 9)
        #expect(found.index(for: .zoom) == 7)
        #expect(found.index(for: .hide) == nil)
        #expect(found.index(for: .quit) == nil)
    }

    @Test("the fallback applies only to allow-listed apps")
    func allowList() {
        #expect(SelfDrawnTitleBar.applies(to: "cn.i4Tools.mac"))
        #expect(!SelfDrawnTitleBar.applies(to: "com.example.other"))
        #expect(!SelfDrawnTitleBar.applies(to: nil))
    }

    @Test("not exactly three dots in the top-left corner → no traffic lights")
    func requiresExactlyThreeDots() {
        #expect(lights([button(390, 98), button(408, 98)]) == nil)
        #expect(lights([button(390, 98), button(408, 98), button(425, 98), button(442, 98)]) == nil)
    }

    @Test("dots must sit on one row in the top-left corner")
    func requiresTopLeftRow() {
        // Same three dots moved to the window's bottom-left: not a title bar.
        #expect(lights([button(390, 840), button(408, 840), button(425, 840)]) == nil)
        // One dot out of line.
        #expect(lights([button(390, 98), button(408, 104), button(425, 98)]) == nil)
    }

    @Test("only small buttons count as dots")
    func requiresSmallButtons() {
        #expect(lights([button(390, 98, 30, 30), button(408, 98), button(425, 98)]) == nil)
        let notButtons = [
            SelfDrawnTitleBar.Control(role: "AXImage", frame: CGRect(x: 390, y: 98, width: 11, height: 11)),
            button(408, 98), button(425, 98),
        ]
        #expect(lights(notButtons) == nil)
    }
}
