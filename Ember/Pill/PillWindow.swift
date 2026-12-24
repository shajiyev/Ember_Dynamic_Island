import AppKit
import SwiftUI

/// The transparent panel that holds the pill. It floats above the menu bar on every
/// Space, takes the keyboard only while its content is typed into, and lets clicks through
/// wherever nothing is drawn.
final class PillWindow: NSPanel {
    /// The panel's content is being typed into; only then may the window have the keyboard.
    private var takesKeyboard = false
    /// Called when the keyboard went elsewhere by itself: a click in another window, ⌘Tab.
    var onKeyboardLost: (() -> Void)?

    init() {
        super.init(contentRect: .zero,
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isMovable = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
    }

    override var canBecomeKey: Bool { takesKeyboard }
    override var canBecomeMain: Bool { false }

    /// Takes the keyboard without making Ember the active app (`.nonactivatingPanel`).
    func takeKeyboard() {
        takesKeyboard = true
        makeKey()
    }

    /// Gives the keyboard back to the app in front. macOS does that only when the window that
    /// has it goes away, so an invisible one takes it over and goes: the pill stays on screen.
    func giveKeyboardBack() {
        takesKeyboard = false
        guard isKeyWindow else { return }
        makeFirstResponder(nil)
        let relay = KeyboardRelay(at: frame.origin, level: level)
        relay.makeKeyAndOrderFront(nil)
        relay.orderOut(nil)
    }

    override func resignKey() {
        super.resignKey()
        if takesKeyboard { onKeyboardLost?() }
    }
}

/// An invisible window that takes the keyboard from the pill's and goes at once
/// (`PillWindow.giveKeyboardBack`).
private final class KeyboardRelay: NSPanel {
    init(at origin: NSPoint, level: NSWindow.Level) {
        super.init(contentRect: NSRect(origin: origin, size: NSSize(width: 1, height: 1)),
                   styleMask: [.borderless, .nonactivatingPanel],
                   backing: .buffered,
                   defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        self.level = level
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    }

    override var canBecomeKey: Bool { true }
}

/// A hosting view that acts on the first click even though its window is never active.
final class FirstMouseHostingView<Content: View>: NSHostingView<Content> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}
