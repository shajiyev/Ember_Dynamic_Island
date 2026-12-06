import AppKit
import Testing
@testable import Ember

struct WindowSpacesTests {
    @Test func onADesktopTheWindowComesToTheDesktopTheUserIsOn() {
        #expect(NSWindow.spaceBehavior([], overFullScreen: false).contains(.moveToActiveSpace))
    }

    /// A window cannot join a full-screen app's space: it stays on its desktop and macOS takes
    /// the user there.
    @Test func overAFullScreenAppTheWindowStaysOnItsDesktop() {
        #expect(!NSWindow.spaceBehavior([.moveToActiveSpace], overFullScreen: true).contains(.moveToActiveSpace))
    }

    /// On closing, Ember hands the front to the app whose window is frontmost on this desktop
    /// (the window list is front to back): its own, other layers, hidden and tiny windows skipped.
    @Test func closingHandsTheFrontToThisDesktopsFrontmostApp() {
        func window(_ pid: pid_t, layer: Int = 0, alpha: Double = 1, width: Double = 800) -> [String: Any] {
            [kCGWindowOwnerPID as String: pid, kCGWindowLayer as String: layer, kCGWindowAlpha as String: alpha,
             kCGWindowBounds as String: ["X": 0, "Y": 0, "Width": width, "Height": 600]]
        }
        let list = [window(1), window(2, layer: 25), window(3, alpha: 0), window(4, width: 20), window(5), window(6)]
        #expect(NSApplication.frontApp(in: list, excluding: 1) == 5)
        #expect(NSApplication.frontApp(in: [window(1)], excluding: 1) == nil)
    }

    @Test func theWindowsOtherBehavioursAreKept() {
        #expect(NSWindow.spaceBehavior([.fullScreenNone], overFullScreen: false).contains(.fullScreenNone))
        #expect(NSWindow.spaceBehavior([.fullScreenNone], overFullScreen: true).contains(.fullScreenNone))
    }
}
