import AppKit
import SwiftUI

/// Scrolls the shelf's row sideways while a box is drawn against its edge. SwiftUI's
/// `ScrollView` is an `NSScrollView` underneath; this finds it from inside the row, as SwiftUI
/// has no way to scroll by points before macOS 15.
@MainActor final class ShelfRowScroller {
    fileprivate weak var scrollView: NSScrollView?

    /// Scrolls by up to `step` points, never past either end; returns how far it moved.
    func scroll(by step: CGFloat) -> CGFloat {
        guard let scrollView, let content = scrollView.documentView else { return 0 }
        let clip = scrollView.contentView
        let farthest = max(0, content.frame.width - clip.bounds.width)
        let from = clip.bounds.origin.x
        let to = min(max(from + step, 0), farthest)
        guard to != from else { return 0 }
        clip.scroll(to: NSPoint(x: to, y: clip.bounds.origin.y))
        scrollView.reflectScrolledClipView(clip)
        return to - from
    }

    /// How far the row is scrolled, and how wide its visible part is.
    var visible: (offset: CGFloat, width: CGFloat) {
        guard let clip = scrollView?.contentView else { return (0, 0) }
        return (clip.bounds.origin.x, clip.bounds.width)
    }
}

/// Placed inside the row, it hands the row's scroll view to a `ShelfRowScroller`.
struct ShelfRowScrollerLink: NSViewRepresentable {
    let scroller: ShelfRowScroller

    func makeNSView(context: Context) -> NSView { Untouchable() }

    func updateNSView(_ view: NSView, context: Context) {
        // In the window only after this pass.
        DispatchQueue.main.async { scroller.scrollView = view.enclosingScrollView }
    }

    /// Never takes a click, so the box's drag on the row's empty space gets it.
    final class Untouchable: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}
