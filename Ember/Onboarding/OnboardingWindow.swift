import AppKit
import SwiftUI

/// The onboarding window, opened by the greeting's Get Started. Closing it, finished or not,
/// marks onboarding done; pages not reached stay as they are (their features off).
final class OnboardingWindow: NSObject, NSWindowDelegate {
    private let settings: AppSettings
    private let calendar: CalendarModel
    private let levels: LevelModel
    private let clipboard: ClipboardModel
    /// Asks macOS for Accessibility (Volume & Brightness's Turn on).
    private let askAccessibility: () -> Void
    /// Opens Settings (the last page's Open Settings).
    private let openSettings: () -> Void
    private var window: NSWindow?
    /// Ember is quitting. AppKit then closes the window too, right after
    /// `applicationWillTerminate`.
    var isQuitting = false

    init(settings: AppSettings, calendar: CalendarModel, levels: LevelModel, clipboard: ClipboardModel,
         askAccessibility: @escaping () -> Void, openSettings: @escaping () -> Void) {
        self.settings = settings
        self.calendar = calendar
        self.levels = levels
        self.clipboard = clipboard
        self.askAccessibility = askAccessibility
        self.openSettings = openSettings
        super.init()
    }

    func show() {
        let window = self.window ?? makeWindow()
        window.center()
        window.showInFront()
    }

    private func makeWindow() -> NSWindow {
        let view = OnboardingView(settings: settings, calendar: calendar, levels: levels, clipboard: clipboard,
                                  askAccessibility: askAccessibility,
                                  openSettings: { [weak self] in
                                      self?.window?.close()   // finishes onboarding, as Done does
                                      self?.openSettings()
                                  },
                                  finish: { [weak self] in self?.window?.close() },
                                  page: settings.welcomeWaitsForClipboard ? .clipboard : .overview)
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.styleMask = [.titled, .closable, .fullSizeContentView]
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.title = "Welcome to Ember"
        window.setContentSize(OnboardingLook.windowSize)
        window.isReleasedWhenClosed = false
        window.delegate = self
        self.window = window
        return window
    }

    func windowWillClose(_ notification: Notification) {
        // Quit & Reopen while the clipboard is allowed in System Settings: the welcome goes on after it.
        if isQuitting && settings.welcomeWaitsForClipboard { return }
        settings.onboarded = true
        settings.welcomeWaitsForClipboard = false
        if let window { NSApp.stepBack(closing: window) }
        window = nil
    }
}
