import CoreGraphics
import Testing

@testable import CloseUpKit

@Suite("MiddleClickPolicy")
struct MiddleClickPolicyTests {
    private static let window = thumbnail(x: 100)
    private var window: WindowInfo { Self.window }

    /// Window 7 with its thumbnail at `x` — the same window at different frames.
    private static func thumbnail(x: CGFloat) -> WindowInfo {
        WindowInfo(
            windowID: 7, ownerPID: 100, ownerName: "Finder",
            frame: CGRect(x: x, y: 200, width: 400, height: 300)
        )
    }

    private static let allButtons = WindowCapabilities(canClose: true, canMinimize: true, canZoom: true)

    /// A context in which a middle-click on `window`'s thumbnail closes it; each
    /// test flips exactly one input away from this baseline.
    private func context(
        surfacePresent: Bool = true,
        layoutSettled: Bool = true,
        dismissing: Bool = false,
        intercepts: Bool = true,
        buttonHit: MiddleClickTarget? = nil,
        windowAtPoint: WindowInfo? = MiddleClickPolicyTests.window,
        liveWindowAtPoint: WindowInfo? = MiddleClickPolicyTests.window,
        settleTolerance: Int = 0,
        action: WindowAction? = .close,
        capabilities: WindowCapabilities? = MiddleClickPolicyTests.allButtons
    ) -> MiddleClickContext {
        MiddleClickContext(
            surfacePresent: surfacePresent,
            layoutSettled: layoutSettled,
            dismissing: dismissing,
            intercepts: intercepts,
            buttonHit: buttonHit,
            windowAtPoint: windowAtPoint,
            liveWindowAtPoint: liveWindowAtPoint,
            settleTolerance: settleTolerance,
            action: action,
            capabilities: capabilities
        )
    }

    @Test("only button 2 is the middle button — side buttons (3/4) are not")
    func middleButtonOnly() {
        #expect(MiddleClickPolicy.isMiddleButton(2))
        #expect(!MiddleClickPolicy.isMiddleButton(0))
        #expect(!MiddleClickPolicy.isMiddleButton(1))
        #expect(!MiddleClickPolicy.isMiddleButton(3))
        #expect(!MiddleClickPolicy.isMiddleButton(4))
    }

    @Test("a middle-click on a closable thumbnail targets that window")
    func thumbnailCloses() {
        #expect(MiddleClickPolicy.target(for: context()) == .window(window, .close))
    }

    @Test("nothing is targeted once Mission Control's surface is gone")
    func surfaceGone() {
        #expect(MiddleClickPolicy.target(for: context(surfacePresent: false)) == nil)
        let hit = MiddleClickTarget.button(index: 0, windowID: 7)
        #expect(MiddleClickPolicy.target(for: context(surfacePresent: false, buttonHit: hit)) == nil)
    }

    @Test("a traffic-light hit wins over the thumbnail underneath it")
    func buttonHitWins() {
        let hit = MiddleClickTarget.button(index: 1, windowID: 7)
        #expect(MiddleClickPolicy.target(for: context(buttonHit: hit)) == hit)
    }

    @Test("a traffic-light hit still acts with the close-on-middle-click setting off")
    func buttonHitIgnoresSetting() {
        let hit = MiddleClickTarget.button(index: 0, windowID: 7)
        #expect(MiddleClickPolicy.target(for: context(intercepts: false, buttonHit: hit, action: nil)) == hit)
    }

    @Test("the setting off leaves a thumbnail middle-click alone")
    func settingOff() {
        #expect(MiddleClickPolicy.target(for: context(intercepts: false, action: nil)) == nil)
    }

    // Mission Control treats a middle-click it receives on a thumbnail as
    // SELECTING that window (it exits and switches). So a click the policy
    // declines for safety must be consumed (`.blocked`), never passed through.

    @Test("moving thumbnails are never closed — the click is consumed, not passed on")
    func unsettledLayout() {
        #expect(MiddleClickPolicy.target(for: context(layoutSettled: false)) == .blocked)
    }

    @Test("a thumbnail that is no longer where the settled layout has it is not closed")
    func staleFrames() {
        // The refresh poll is up to one tick behind the screen: right after a close
        // re-tiles the grid, `layoutSettled` is still true and the cached frames
        // are the OLD ones. A live enumeration at the click disagrees → blocked.
        #expect(MiddleClickPolicy.target(for: context(liveWindowAtPoint: Self.thumbnail(x: 130))) == .blocked)
        // The cached thumbnail is gone from under the point altogether.
        #expect(MiddleClickPolicy.target(for: context(liveWindowAtPoint: nil)) == .blocked)
        // Another thumbnail slid under a point the cache has as empty space.
        #expect(MiddleClickPolicy.target(for: context(windowAtPoint: nil)) == .blocked)
    }

    @Test("the target carries the EVENT-TIME frame, not the cached one")
    func targetIsLiveSnapshot() {
        let live = Self.thumbnail(x: 102)
        let target = MiddleClickPolicy.target(for: context(liveWindowAtPoint: live, settleTolerance: 2))
        #expect(target == .window(live, .close))
    }

    @Test("drift beyond the tolerance BETWEEN press and release cancels, even with an unchanged cache")
    func driftAcrossEventsCancels() {
        // Degraded settle, tolerance 2, cache frozen at x=100 for both events. The
        // press sees the thumbnail at 98 and the release at 102: each is within 2 px
        // of the cache, but the thumbnail moved 4 px between the two events.
        let press = MiddleClickPolicy.target(for: context(liveWindowAtPoint: Self.thumbnail(x: 98), settleTolerance: 2))
        let release = MiddleClickPolicy.target(for: context(liveWindowAtPoint: Self.thumbnail(x: 102), settleTolerance: 2))
        #expect(press == .window(Self.thumbnail(x: 98), .close))
        #expect(release == .window(Self.thumbnail(x: 102), .close))
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(press)
        #expect(pressed)
        let released = pairing.release(release, tolerance: 2)
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("an unsettled layout blocks even where no thumbnail is known — the frames are stale")
    func unsettledEmptySpace() {
        #expect(MiddleClickPolicy.target(for: emptySpace(layoutSettled: false)) == .blocked)
    }

    @Test("a click while Mission Control is being dismissed is consumed")
    func dismissing() {
        #expect(MiddleClickPolicy.target(for: context(dismissing: true)) == .blocked)
    }

    @Test("a window without a known close button is not closed — and not selected either")
    func cannotClose() {
        let noClose = WindowCapabilities(canClose: false, canMinimize: true, canZoom: true)
        #expect(MiddleClickPolicy.target(for: context(capabilities: noClose)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(capabilities: nil)) == .blocked)
    }

    @Test("settled empty space is left to Mission Control")
    func settledEmptySpace() {
        #expect(MiddleClickPolicy.target(for: emptySpace(layoutSettled: true)) == nil)
    }

    @Test("with the setting off nothing is blocked — middle-click stays fully native")
    func settingOffNeverBlocks() {
        #expect(MiddleClickPolicy.target(for: context(layoutSettled: false, intercepts: false, action: nil)) == nil)
        #expect(MiddleClickPolicy.target(for: context(intercepts: false, action: nil, capabilities: nil)) == nil)
    }

    // Per-app rules (#20).

    @Test("an app's own action replaces the close")
    func ruledAction() {
        #expect(MiddleClickPolicy.target(for: context(action: .minimize)) == .window(window, .minimize))
        #expect(MiddleClickPolicy.target(for: context(action: .zoom)) == .window(window, .zoom))
    }

    @Test("an action whose button the window lacks is blocked, never swapped for a close")
    func ruledActionUnsupported() {
        let closeOnly = WindowCapabilities(canClose: true, canMinimize: false, canZoom: false)
        #expect(MiddleClickPolicy.target(for: context(action: .minimize, capabilities: closeOnly)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(action: .zoom, capabilities: closeOnly)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(action: .minimize, capabilities: nil)) == .blocked)
    }

    @Test("hide and quit act on the app, so they need no title-bar button")
    func appLevelActions() {
        #expect(MiddleClickPolicy.target(for: context(action: .hide, capabilities: nil)) == .window(window, .hide))
        #expect(MiddleClickPolicy.target(for: context(action: .quit, capabilities: nil)) == .window(window, .quit))
    }

    @Test("a ruled action passes the same freshness gates as a close")
    func ruledActionIsGated() {
        #expect(MiddleClickPolicy.target(for: context(layoutSettled: false, action: .quit)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(dismissing: true, action: .quit)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(liveWindowAtPoint: Self.thumbnail(x: 130), action: .quit)) == .blocked)
    }

    @Test("an app without an action is left to Mission Control, even while other apps have one")
    func noActionPassesThrough() {
        // Close-by-default off, some OTHER app has a rule.
        #expect(MiddleClickPolicy.target(for: context(action: nil)) == nil)
    }

    @Test("while the frames move, no app's thumbnail passes through — the cache cannot say whose it is")
    func noActionIsStillBlockedMidMotion() {
        // `action` comes from the CACHED window. Here the cache says "an app with no
        // action", but a listed app's thumbnail has already moved under the pointer:
        // passing the click on would make Mission Control select that window.
        let listed = WindowInfo(
            windowID: 8, ownerPID: 200, ownerName: "Listed",
            frame: CGRect(x: 100, y: 200, width: 400, height: 300)
        )
        #expect(MiddleClickPolicy.target(for: context(layoutSettled: false, liveWindowAtPoint: listed, action: nil)) == .blocked)
        #expect(MiddleClickPolicy.target(for: context(dismissing: true, action: nil)) == .blocked)
    }

    private func emptySpace(layoutSettled: Bool) -> MiddleClickContext {
        MiddleClickContext(
            surfacePresent: true, layoutSettled: layoutSettled, dismissing: false,
            intercepts: true, buttonHit: nil, windowAtPoint: nil, liveWindowAtPoint: nil,
            settleTolerance: 0, action: nil, capabilities: nil
        )
    }
}

@Suite("MiddleClickPolicy.framesCurrent")
struct MiddleClickFramesCurrentTests {
    private func window(_ id: CGWindowID, x: CGFloat) -> WindowInfo {
        WindowInfo(windowID: id, ownerPID: 100, ownerName: "App", frame: CGRect(x: x, y: 200, width: 400, height: 300))
    }

    @Test("the same window at the same frame is current")
    func same() {
        #expect(MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: window(1, x: 100), tolerance: 0))
    }

    @Test("empty space in both the cached and the live layout is current")
    func bothEmpty() {
        #expect(MiddleClickPolicy.framesCurrent(cached: nil, live: nil, tolerance: 0))
    }

    @Test("a different window under the point is stale — another thumbnail slid in")
    func differentWindow() {
        #expect(!MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: window(2, x: 100), tolerance: 0))
    }

    @Test("the same window at a moved frame is stale — it is mid re-tile")
    func movedFrame() {
        #expect(!MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: window(1, x: 130), tolerance: 0))
    }

    @Test("a thumbnail appearing or vanishing under the point is stale")
    func membership() {
        #expect(!MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: nil, tolerance: 0))
        #expect(!MiddleClickPolicy.framesCurrent(cached: nil, live: window(1, x: 100), tolerance: 0))
    }

    @Test("degraded settle's tolerance absorbs micro-jitter but not a real move")
    func tolerance() {
        #expect(MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: window(1, x: 102), tolerance: 2))
        #expect(!MiddleClickPolicy.framesCurrent(cached: window(1, x: 100), live: window(1, x: 103), tolerance: 2))
    }
}

@Suite("MiddleClickPairing")
struct MiddleClickPairingTests {
    private let a = MiddleClickTarget.window(WindowInfo(
        windowID: 1, ownerPID: 10, ownerName: "A",
        frame: CGRect(x: 0, y: 0, width: 100, height: 100)
    ), .close)
    private let b = MiddleClickTarget.window(WindowInfo(
        windowID: 2, ownerPID: 20, ownerName: "B",
        frame: CGRect(x: 200, y: 0, width: 100, height: 100)
    ), .close)

    @Test("press and release on the same target fires it and swallows both")
    func sameTargetFires() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        let released = pairing.release(a)
        #expect(released == .init(swallow: true, fire: a))
    }

    @Test("a press on nothing passes through, and so does its release")
    func missPassesThrough() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(nil)
        #expect(!pressed)
        let released = pairing.release(a)
        #expect(released == .init(swallow: false, fire: nil))
    }

    @Test("releasing on a different target cancels, but still swallows the release")
    func differentTargetCancels() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        let released = pairing.release(b)
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("releasing off every target cancels, but still swallows the release")
    func releaseOnNothingCancels() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        let released = pairing.release(nil)
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("a thumbnail that moved between press and release is not closed")
    func movedThumbnailCancels() {
        var pairing = MiddleClickPairing()
        let moved = MiddleClickTarget.window(WindowInfo(
            windowID: 1, ownerPID: 10, ownerName: "A",
            frame: CGRect(x: 40, y: 0, width: 100, height: 100)
        ), .close)
        let pressed = pairing.press(a)
        #expect(pressed)
        let released = pairing.release(moved)
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("under a settle tolerance, micro-jitter between press and release still fires")
    func toleratedJitterFires() {
        var pairing = MiddleClickPairing()
        let jittered = MiddleClickTarget.window(WindowInfo(
            windowID: 1, ownerPID: 10, ownerName: "A",
            frame: CGRect(x: 2, y: 1, width: 100, height: 100)
        ), .close)
        let pressed = pairing.press(a)
        #expect(pressed)
        // Degraded settle: the cached frame drifted 2 px between the two events.
        // The close acts on the window as last seen (the release target).
        let released = pairing.release(jittered, tolerance: 2)
        #expect(released == .init(swallow: true, fire: jittered))
    }

    @Test("a settle tolerance never bridges two different windows or a real move")
    func toleranceStaysNarrow() {
        var pairing = MiddleClickPairing()
        let moved = MiddleClickTarget.window(WindowInfo(
            windowID: 1, ownerPID: 10, ownerName: "A",
            frame: CGRect(x: 3, y: 0, width: 100, height: 100)
        ), .close)
        _ = pairing.press(a)
        let releasedMoved = pairing.release(moved, tolerance: 2)
        #expect(releasedMoved == .init(swallow: true, fire: nil))
        _ = pairing.press(a)
        let releasedOther = pairing.release(b, tolerance: 2)
        #expect(releasedOther == .init(swallow: true, fire: nil))
    }

    @Test("a release that resolves to a different action cancels")
    func differentActionCancels() {
        var pairing = MiddleClickPairing()
        guard case .window(let window, _) = a else { return }
        _ = pairing.press(a)
        let released = pairing.release(.window(window, .quit))
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("a blocked press is swallowed whole and never turns into a close on release")
    func blockedNeverCloses() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(.blocked)
        #expect(pressed)
        // The layout settled between press and release: still no close.
        let released = pairing.release(a)
        #expect(released == .init(swallow: true, fire: nil))
    }

    @Test("a release fires at most once")
    func firesOnce() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        _ = pairing.release(a)
        let released = pairing.release(a)
        #expect(released == .init(swallow: false, fire: nil))
    }

    @Test("a miss press disarms an earlier press whose release never arrived")
    func missDisarms() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        let repressed = pairing.press(nil)
        #expect(!repressed)
        let released = pairing.release(a)
        #expect(released == .init(swallow: false, fire: nil))
    }

    @Test("reset drops an armed press")
    func reset() {
        var pairing = MiddleClickPairing()
        let pressed = pairing.press(a)
        #expect(pressed)
        pairing.reset()
        let released = pairing.release(a)
        #expect(released == .init(swallow: false, fire: nil))
    }
}
