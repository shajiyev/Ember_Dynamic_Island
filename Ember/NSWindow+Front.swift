import AppKit

extension NSWindow {
    /// Shows one of Ember's windows (Settings, onboarding) in front of every app and makes
    /// Ember the active app, with its Dock icon while the window is open.
    ///
    /// Ember has no Dock icon until then. Since macOS 14 asking to become active is only a
    /// request the app in front can turn down; it is granted while Ember handles the user's
    /// click, so everything here happens at once, during it. Over a full-screen app, macOS
    /// takes the user to the window's desktop only if the window already exists, so Settings
    /// is built ahead (`SettingsWindow.prepare()`). The window comes to the desktop the user
    /// is on, as a newly opened window does.
    func showInFront() {
        collectionBehavior.insert(.moveToActiveSpace)
        NSApp.setActivationPolicy(.regular)
        makeKeyAndOrderFront(nil)
        NSApp.activate()
    }
}

extension NSApplication {
    /// Ember's window closed. Like any app after closing its last window, Ember stays in
    /// front until the user clicks elsewhere, and only then gives up its Dock icon (unless
    /// one of its windows was opened again meanwhile). Giving it up at once made macOS pick
    /// the next app itself, and switch to that app's desktop.
    func stepBack() {
        var observer: NSObjectProtocol?
        observer = NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification,
                                                          object: self, queue: .main) { [weak self] _ in
            if let observer { NotificationCenter.default.removeObserver(observer) }
            guard let self, !self.windows.contains(where: { $0.isVisible && $0.styleMask.contains(.titled) }) else { return }
            self.setActivationPolicy(.accessory)
        }
    }
}
