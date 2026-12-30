import CloseUpKit
import CoreGraphics

/// Mouse events delivered to the Dock alone. The real cursor stays where it is and no
/// other app (nor CloseUp's own event tap) sees them. Off-display points are ignored.
@MainActor
enum DockPointer {
    /// Tell the Dock the pointer is at `point`, so whatever Mission Control
    /// highlights under the real cursor is no longer the selection.
    static func move(to point: CGPoint) {
        post([.mouseMoved], at: point)
    }

    static func click(at point: CGPoint) {
        post([.mouseMoved, .leftMouseDown, .leftMouseUp], at: point)
    }

    private static func post(_ types: [CGEventType], at point: CGPoint) {
        guard let dockPID = MissionControlObserver.currentDockPID() else { return }
        for type in types {
            CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .left)?
                .postToPid(dockPID)
        }
    }
}
