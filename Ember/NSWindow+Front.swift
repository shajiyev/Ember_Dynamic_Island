import AppKit
extension NSWindow {
    /// Shows one of Ember's windows (Settings, onboarding) in front of every app and makes
    /// Ember the active app, with its Dock icon while the window is open.
    ///
    /// Ember has no Dock icon until then. Since macOS 14 asking to become active is only a
    /// request the app in front can turn down; it is granted while Ember handles the user's
    /// click, so everything here happens at once, during it. Over a full-screen app, macOS
    /// takes the user to the window's desktop only if the window already exists, so Settings
    /// is built ahead (`SettingsWindow.prepare()`).
    ///
    /// On a desktop the window comes to the one the user is on; over a full-screen app it
    /// stays on its own desktop, where macOS takes the user (`spaceBehavior`). The screen
    /// looked at is the pointer's: the user has just clicked there.
    func showInFront() {
        let pointer = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) } ?? NSScreen.main
        collectionBehavior = Self.spaceBehavior(collectionBehavior,
                                                overFullScreen: screen.map(FullScreenCheck.isFullScreen) ?? false)
        NSApp.setActivationPolicy(.regular)
        makeKeyAndOrderFront(nil)
        NSApp.activate()
    }

    /// `behavior` with "move to the active space" on, unless the user is in a full-screen app,
    /// whose space a normal window cannot join.
    nonisolated static func spaceBehavior(_ behavior: CollectionBehavior, overFullScreen: Bool) -> CollectionBehavior {
        var behavior = behavior
        if overFullScreen { behavior.remove(.moveToActiveSpace) } else { behavior.insert(.moveToActiveSpace) }
        return behavior
    }
}

extension NSApplication {
    /// Ember's window closed: it gives up the front and its Dock icon. macOS would then make
    /// another app active, perhaps one on another desktop, and switch there; so the front goes
    /// first to the app whose window is frontmost on this desktop. On a desktop with no app's
    /// window, Ember stays in front until the user clicks elsewhere, and steps back then
    /// (unless one of its windows was opened again meanwhile).
    func stepBack() {
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]] ?? []
        let chosen = Self.frontApp(in: list, excluding: ProcessInfo.processInfo.processIdentifier)
        guard let pid = chosen, let app = NSRunningApplication(processIdentifier: pid) else {
            var observer: NSObjectProtocol?
            observer = NotificationCenter.default.addObserver(forName: NSApplication.didResignActiveNotification,
                                                              object: self, queue: .main) { [weak self] _ in
                if let observer { NotificationCenter.default.removeObserver(observer) }
                guard let self, !self.windows.contains(where: { $0.isVisible && $0.styleMask.contains(.titled) }) else { return }
                self.setActivationPolicy(.accessory)
            }
            return
        }
        yieldActivation(to: app)
        app.activate()
        setActivationPolicy(.accessory)
    }

    /// The owner of the frontmost normal window (layer 0, visible, not tiny) in a window list,
    /// which is ordered front to back, other than `pid`'s.
    nonisolated static func frontApp(in windows: [[String: Any]], excluding pid: pid_t) -> pid_t? {
        for info in windows {
            guard let owner = info[kCGWindowOwnerPID as String] as? pid_t, owner != pid,
                  info[kCGWindowLayer as String] as? Int == 0,
                  (info[kCGWindowAlpha as String] as? Double ?? 1) > 0,
                  let bounds = info[kCGWindowBounds as String] as? [String: Any],
                  let rect = CGRect(dictionaryRepresentation: bounds as CFDictionary),
                  rect.width > 50, rect.height > 50 else { continue }
            return owner
        }
        return nil
    }
}
