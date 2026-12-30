import CoreGraphics
import Foundation
import Testing

@testable import CloseUpKit

/// The leftover slots of sent-away windows (#22, #7). The frames below are the ones
/// measured on macOS 26.7.3.
@Suite("DepartedThumbnails")
struct DepartedThumbnailsTests {
    private let display = CGRect(x: 0, y: 0, width: 1024, height: 768)
    private let slot = CGRect(x: 23, y: 77, width: 458, height: 301)

    private func window(_ id: CGWindowID, _ frame: CGRect) -> WindowInfo {
        WindowInfo(windowID: id, ownerPID: 42, ownerName: "App", frame: frame)
    }

    private func entry(_ id: CGWindowID, _ frame: CGRect, onScreen: Bool) -> [String: Any] {
        var entry: [String: Any] = [
            kCGWindowNumber as String: id,
            kCGWindowOwnerPID as String: pid_t(42),
            kCGWindowBounds as String: [
                "X": frame.minX, "Y": frame.minY, "Width": frame.width, "Height": frame.height,
            ],
        ]
        // CGWindowList leaves the key out for a window that is not on screen.
        if onScreen { entry[kCGWindowIsOnscreen as String] = true }
        return entry
    }

    private func departed(_ windows: [WindowInfo]) -> DepartedThumbnails {
        var departed = DepartedThumbnails()
        departed.record(windows)
        return departed
    }

    @Test("an ordered-out window leaves a slot")
    func orderedOutWindowLeavesASlot() {
        #expect(departed([window(7, slot)]).slots(in: [entry(7, slot, onScreen: false)]) == [slot])
    }

    @Test("a window still on screen is not a slot")
    func windowStillOnScreenIsNotASlot() {
        // An unsaved-changes sheet kept it open, or it is still fading out.
        #expect(departed([window(7, slot)]).slots(in: [entry(7, slot, onScreen: true)]).isEmpty)
    }

    @Test("the slot follows the Dock's re-tile")
    func slotFollowsTheDocksReTile() {
        // Expanding the Spaces strip moved the slot of the closed window as well.
        let moved = CGRect(x: 19, y: 184, width: 377, height: 248)
        #expect(departed([window(7, slot)]).slots(in: [entry(7, moved, onScreen: false)]) == [moved])
    }

    @Test("a window that no longer exists is left to the Dock")
    func windowThatNoLongerExistsHasNoKnownSlot() {
        // Its last known frame goes stale once the strip expands, and would then
        // swallow clicks on the Spaces.
        #expect(departed([window(7, slot)]).slots(in: []).isEmpty)
    }

    @Test("only sent-away windows leave slots")
    func onlySentAwayWindowsLeaveSlots() {
        let other = CGRect(x: 519, y: 78, width: 488, height: 301)
        let entries = [entry(7, slot, onScreen: false), entry(8, other, onScreen: false)]
        #expect(departed([window(7, slot)]).slots(in: entries) == [slot])
    }

    @Test("reset forgets everything")
    func resetForgetsEverything() {
        var departed = departed([window(7, slot)])
        #expect(!departed.isEmpty)
        #expect(departed.windowIDs == [7])
        departed.reset()
        #expect(departed.isEmpty)
        #expect(departed.slots(in: [entry(7, slot, onScreen: false)]).isEmpty)
    }

    @Test("the empty point is right beside the slot")
    func emptyPointIsBesideTheSlot() {
        let point = DepartedThumbnails.emptyPoint(beside: slot, avoiding: [slot], displays: [display])
        #expect(point == CGPoint(x: 15, y: slot.midY))
    }

    @Test("the empty point avoids neighbouring thumbnails")
    func emptyPointAvoidsNeighbours() {
        let left = CGRect(x: 100, y: 100, width: 200, height: 200)
        let middle = CGRect(x: 305, y: 100, width: 200, height: 200)
        let point = DepartedThumbnails.emptyPoint(beside: middle, avoiding: [left, middle], displays: [display])
        #expect(point == CGPoint(x: 513, y: 200))
    }

    @Test("the empty point stays on the slot's display")
    func emptyPointStaysOnTheSlotsDisplay() {
        // Off every display the Dock ignores the point; on the neighbouring one it
        // could be over that display's own thumbnails.
        let edge = CGRect(x: 4, y: 200, width: 400, height: 300)
        let secondary = CGRect(x: -1920, y: 0, width: 1920, height: 1080)
        let point = DepartedThumbnails.emptyPoint(beside: edge, avoiding: [edge], displays: [secondary, display])
        #expect(point == CGPoint(x: 412, y: 350))
    }

    @Test("no empty point when nothing is free")
    func noEmptyPointWhenNothingIsFree() {
        #expect(DepartedThumbnails.emptyPoint(beside: slot, avoiding: [display], displays: [display]) == nil)
        #expect(DepartedThumbnails.emptyPoint(beside: display, avoiding: [display], displays: [display]) == nil)
        #expect(DepartedThumbnails.emptyPoint(beside: slot, avoiding: [], displays: []) == nil)
    }
}
