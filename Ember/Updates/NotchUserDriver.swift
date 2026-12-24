import AppKit
import Sparkle

/// Sparkle's own windows, except that an update found by the daily check waits in the notch
/// until the user installs it, skips it or asks to be reminded later. Until then Sparkle gets
/// no answer, so its window can be closed and opened again. Downloading, checking and
/// installing stay Sparkle's.
final class NotchUserDriver: SPUStandardUserDriver {
    /// The action of the Remind Me Later button in Sparkle's window.
    static let remindMeLater = NSSelectorFromString("remindMeLater:")

    private struct HeldUpdate {
        let item: SUAppcastItem
        let state: SPUUserUpdateState
        let reply: (SPUUserUpdateChoice) -> Void
    }

    var notice: UpdateNotice?
    /// Whether a screen has an island to show the notice on; without one, the window opens.
    var canShowNotice: () -> Bool = { false }
    /// The update waiting in the notch; Sparkle waits for its reply.
    private var held: HeldUpdate?
    private var isWindowOpen = false
    /// The open window closed without a choice, unless Remind Me Later was clicked in it.
    private var closingIsNoChoice = false
    /// Install was chosen for an update from the notch; if Ember is still running when Sparkle
    /// is done, it was cancelled or it failed.
    private var isInstalling = false

    override func showUpdateFound(with appcastItem: SUAppcastItem, state: SPUUserUpdateState,
                                  reply: @escaping (SPUUserUpdateChoice) -> Void) {
        isInstalling = false
        guard let notice, !state.userInitiated, canShowNotice() else {
            super.showUpdateFound(with: appcastItem, state: state, reply: reply)
            return
        }
        held = HeldUpdate(item: appcastItem, state: state, reply: reply)
        notice.wait(version: appcastItem.displayVersionString) { [weak self] answer in
            switch answer {
            case .update: self?.openWindow()
            case .later: self?.finish(.dismiss)
            case .skip: self?.finish(.skip)
            }
        }
    }

    /// Check for Updates… while the notice waits: straight to the window.
    override func showUpdateInFocus() {
        if held != nil { openWindow() } else { super.showUpdateInFocus() }
    }

    override func dismissUpdateInstallation() {
        if held != nil {
            held = nil
            notice?.withdraw()
        }
        isWindowOpen = false
        super.dismissUpdateInstallation()
    }

    /// Opens Sparkle's window for the held update, or brings it to the front. Sparkle opens the
    /// window of an update it found by itself behind other apps, so it always asks for focus.
    private func openWindow() {
        guard let held else { return }
        if !isWindowOpen {
            isWindowOpen = true
            super.showUpdateFound(with: held.item, state: held.state) { [weak self] in self?.windowClosed(with: $0) }
            closingIsNoChoice = watchRemindMeLater()
        }
        super.showUpdateInFocus()
    }

    private func windowClosed(with choice: SPUUserUpdateChoice) {
        isWindowOpen = false
        if choice == .dismiss && closingIsNoChoice { return }   // the notice keeps waiting
        isInstalling = choice == .install
        finish(choice)
    }

    /// Ends the notice and gives Sparkle its answer; Sparkle closes the window if it is open.
    private func finish(_ choice: SPUUserUpdateChoice) {
        guard let held else { return }
        self.held = nil
        notice?.withdraw()
        held.reply(choice)
    }

    // Sparkle answers "dismiss" both for Remind Me Later and for the window's close button, so
    // the button is pointed here first. Esc presses it too, and counts as closing.

    /// False when the button is not found: then closing the window means later, as in Sparkle.
    private func watchRemindMeLater() -> Bool {
        for window in NSApp.windows {
            guard let button = window.contentView?.button(withAction: Self.remindMeLater) else { continue }
            button.target = self
            button.action = #selector(remindMeLaterPressed)
            return true
        }
        return false
    }

    @objc private func remindMeLaterPressed(_ sender: NSButton) {
        let event = NSApp.currentEvent
        let isEsc = event?.type == .keyDown && event?.keyCode == 53
        if !isEsc { closingIsNoChoice = false }
        _ = sender.window?.windowController?.perform(Self.remindMeLater, with: sender)
    }
}

extension NotchUserDriver: SPUUpdaterDelegate {
    /// After a cancelled or failed install, looks again at once, so the notice comes back.
    func updater(_ updater: SPUUpdater, didFinishUpdateCycleFor updateCheck: SPUUpdateCheck, error: (any Error)?) {
        guard isInstalling else { return }
        isInstalling = false
        updater.checkForUpdatesInBackground()
    }
}

private extension NSView {
    func button(withAction action: Selector) -> NSButton? {
        if let button = self as? NSButton, button.action == action { return button }
        return subviews.lazy.compactMap { $0.button(withAction: action) }.first
    }
}
