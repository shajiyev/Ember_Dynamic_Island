import AppKit
import SwiftUI

/// The Settings window. Built ahead (`prepare()`), after launch and again after each closing:
/// building it holds the main thread for about 0.2 s, and to open in front the window must
/// already exist when Ember asks to come forward, during the user's click (docs/decisions.md,
/// 2026-11-24). Each opening gets a new window because macOS opens a used one on the desktop
/// it was last on. While it is open, Ember shows its icon in the Dock and ⌘-Tab.
final class SettingsWindow: NSObject, NSWindowDelegate {
    private let settings: AppSettings
    private let calendar: CalendarModel
    private let levels: LevelModel
    private let clipboard: ClipboardModel
    private let keepAwake: KeepAwakeModel
    private let updater: Updater
    /// The panel's keyboard shortcut, for the recorder (paused while recording; taken or not).
    private let hotKey: GlobalHotKey
    /// The notch's width on the pill's display, read when the window is built.
    private let notchWidth: () -> CGFloat?
    /// Plays a brief activity in the notch: Battery → Show an example, a glow's Preview.
    private let showExample: (LiveActivity) -> Void
    /// Plays onboarding again (About → Show Welcome Again).
    private let showWelcome: () -> Void
    private let navigation = SettingsNavigation()
    private var window: NSWindow?
    /// The window's place is saved under this name.
    private static let frameName = "Settings"

    init(settings: AppSettings, calendar: CalendarModel, levels: LevelModel, clipboard: ClipboardModel,
         keepAwake: KeepAwakeModel, updater: Updater, hotKey: GlobalHotKey,
         notchWidth: @escaping () -> CGFloat?,
         showExample: @escaping (LiveActivity) -> Void, showWelcome: @escaping () -> Void) {
        self.settings = settings
        self.calendar = calendar
        self.levels = levels
        self.clipboard = clipboard
        self.keepAwake = keepAwake
        self.updater = updater
        self.hotKey = hotKey
        self.notchWidth = notchWidth
        self.showExample = showExample
        self.showWelcome = showWelcome
        super.init()
    }

    /// Builds the window, hidden, so the first opening is as quick as the others.
    func prepare() {
        if window == nil { _ = makeWindow() }
    }

    /// Opens the window on General, or on `page` when given, and brings it to the front.
    /// When it is already open it keeps its page unless `page` is given.
    func show(page: SettingsPage? = nil) {
        // Left open on another desktop: a new window opens on this one, on the same page.
        if let window, window.isVisible, !window.isOnActiveSpace { drop(window) }
        let window = self.window ?? makeWindow()
        if let page { navigation.page = page }
        if !window.isVisible { place(window) }
        window.showInFront()
    }

    /// Puts the window where the user left it, also after a restart of Ember, when that is on
    /// the display they are using.
    private func place(_ window: NSWindow) {
        // Read at the opening, not when the window is built: its size is not final until laid
        // out, and macOS moved it off the screen and saved that place over the user's.
        window.layoutIfNeeded()
        if window.frameAutosaveName.isEmpty {
            window.setFrameUsingName(Self.frameName)
            window.setFrameAutosaveName(Self.frameName)
        }
        // `NSMouseInRect` counts a pointer pushed against the top edge, where the menu bar is.
        guard let display = NSScreen.screens.first(where: { NSMouseInRect(NSEvent.mouseLocation, $0.frame, false) }) else { return }
        window.setFrameOrigin(WindowPlacement.origin(of: window.frame, on: display.visibleFrame))
    }

    /// Takes the window off the screen for good.
    private func drop(_ window: NSWindow) {
        window.orderOut(nil)
        window.setFrameAutosaveName("")   // free for the next window
        self.window = nil
    }

    private func makeWindow() -> NSWindow {
        // Without a notched display, a 14" MacBook Pro's notch (185 pt) for the drawings.
        let hosting = NSHostingController(rootView: SettingsView(navigation: navigation, settings: settings,
                                                                 calendar: calendar, levels: levels, clipboard: clipboard,
                                                                 keepAwake: keepAwake, updater: updater,
                                                                 hotKey: hotKey,
                                                                 notchWidth: notchWidth() ?? 185,
                                                                 showExample: showExample, showWelcome: showWelcome))
        hosting.sceneBridgingOptions = [.title, .toolbars]
        let window = NSWindow(contentViewController: hosting)
        window.styleMask = [.titled, .closable, .miniaturizable, .fullSizeContentView]
        window.toolbarStyle = .unified
        // Before macOS 26 the toolbar above the page is an empty grey strip with a line under
        // it (the page header shows the title); see-through, the page runs up to the top edge
        // as on 26. Set here: SwiftUI's toolbarBackground(.hidden) took effect only after a
        // redraw there (seen in the macOS 15 VM, 2026-12-10).
        if #unavailable(macOS 26.0) {
            window.titlebarAppearsTransparent = true
            window.titlebarSeparatorStyle = .none
        }
        // macOS 14 cannot remove the title from SwiftUI (`ToolbarWithoutTitle`).
        if #unavailable(macOS 15.0) {
            window.titleVisibility = .hidden
        }
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        self.window = window
        return window
    }

    /// The next window is ready on General with an empty search.
    func windowShouldClose(_ sender: NSWindow) -> Bool {
        NSApp.stepBack(closing: sender)
        drop(sender)
        navigation.page = .general
        navigation.searchText = ""
        Task { prepare() }
        return false
    }
}
