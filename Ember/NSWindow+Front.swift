import AppKit

extension NSWindow {
    /// Shows one of Ember's windows (Settings, onboarding) in front of every app and makes
    /// Ember the active app, with its Dock icon while the window is open.
    ///
    /// Ember has no Dock icon until then. Since macOS 14 asking to become active is only a
    /// request macOS can turn down; it is likeliest to be granted while Ember handles the
    /// user's click, so the first request is made at once, during it.
    ///
    /// A new window opens on the desktop the user is on and stays there; the Dock icon takes
    /// the user to it. It never covers a full-screen app (`.fullScreenNone`): macOS slides to
    /// the desktop where the window opens, and back when it closes.
    func showInFront() {
        collectionBehavior.insert(.fullScreenNone)
        NSApp.setActivationPolicy(.regular)
        makeKeyAndOrderFront(nil)
        // macOS 14 can turn the request down even during the click, and the window then
        // opened behind the app in front (seen in the macOS 14 VM, 2026-12-12); in front of
        // every app it shows either way.
        if #unavailable(macOS 15.0) {
            orderFrontRegardless()
        }
        NSApp.activate(ignoringOtherApps: true)
        // The window is raised and Ember asks again, whether or not it already counts as
        // active, at the moments BetterDisplay does. A copy run from Xcode still does not come
        // in front of a full-screen Xcode; one opened from Applications does (2026-12-24).
        Task {
            try? await Task.sleep(for: .milliseconds(100))
            guard isVisible else { return }   // closed meanwhile
            orderFrontRegardless()
            makeKeyAndOrderFront(nil)
            try? await Task.sleep(for: .milliseconds(50))
            guard isVisible else { return }
            NSApp.activate(ignoringOtherApps: true)
        }
    }
}

extension NSApplication {
    /// Ember's `window` is closing: gives up the Dock icon, unless another of its windows is
    /// open or minimised. Called while the window is still on screen; macOS then brings back
    /// the app the user was in, or Finder on an empty desktop, without changing the desktop.
    func stepBack(closing window: NSWindow) {
        let others = windows.filter { $0 != window && $0.styleMask.contains(.titled) }
        guard !others.contains(where: { $0.isVisible || $0.isMiniaturized }) else { return }
        setActivationPolicy(.accessory)
    }
}
