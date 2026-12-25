import CloseUpKit
import CoreGraphics
import Foundation

/// The live `OnScreenWindowListProviding`, backed by CoreGraphics.
struct CGOnScreenWindowList: OnScreenWindowListProviding {
    func windowIDs() -> [CGWindowID] {
        guard let list = cgWindowListCreate(.optionOnScreenOnly, kCGNullWindowID)?.takeRetainedValue()
        else { return [] }
        // The array holds the ids themselves in its pointer slots, not CFNumbers.
        return (0..<CFArrayGetCount(list)).map {
            CGWindowID(truncatingIfNeeded: Int(bitPattern: CFArrayGetValueAtIndex(list, $0)))
        }
    }

    func windowInfo() -> [[String: Any]]? {
        CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]]
    }
}

/// Public CoreGraphics API, but its header marks it unavailable to Swift because
/// the returned array holds raw integers rather than objects.
@_silgen_name("CGWindowListCreate")
private func cgWindowListCreate(
    _ option: CGWindowListOption, _ relativeToWindow: CGWindowID
) -> Unmanaged<CFArray>?
