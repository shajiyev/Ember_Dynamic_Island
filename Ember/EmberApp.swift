import AppKit
import SwiftUI

@main
struct EmberApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        // Settings → General → Show the menu bar icon.
        MenuBarExtra(isInserted: Binding(get: { appDelegate.settings.showsMenuBarIcon },
                                         set: { appDelegate.settings.showsMenuBarIcon = $0 })) {
            PillMenu(islands: appDelegate.islands, settingsWindow: appDelegate.settingsWindow,
                     settings: appDelegate.settings, levels: appDelegate.levels, keepAwake: appDelegate.keepAwake,
                     updater: appDelegate.updater)
        } label: {
            Image(nsImage: MenuBarIcon.image(keepingAwake: appDelegate.keepAwake.session != nil))
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    let islands = IslandScreens()
    let battery = BatteryMonitor()
    let timer = TimerModel()
    let screen = ScreenUseMonitor()
    let nowPlaying = NowPlayingModel()
    let calendar = CalendarModel()
    let panelSelection = PanelSelection()
    let levels = LevelModel(volume: SystemVolume(), brightness: BuiltInBrightness())
    let mediaKeys = MediaKeyTap()
    let keepAwake = KeepAwakeModel()
    let updater = Updater()
    let settings = AppSettings()
    let shelf = ShelfModel()
    let screenshots = ScreenshotWatcher()
    let clipboard = ClipboardModel()
    /// The keyboard shortcut that opens and closes the panel (Settings → General).
    lazy var panelHotKey = GlobalHotKey { [weak self] in self?.islands.shortcutPressed() }
    lazy var onboardingWindow = OnboardingWindow(settings: settings, calendar: calendar, levels: levels, clipboard: clipboard,
                                                 askAccessibility: { [weak self] in self?.mediaKeys.start(askForAccess: true) },
                                                 openSettings: { [weak self] in self?.settingsWindow.show() })
    lazy var settingsWindow = SettingsWindow(settings: settings, calendar: calendar, levels: levels, clipboard: clipboard,
                                             keepAwake: keepAwake, updater: updater,
                                             hotKey: panelHotKey,
                                             notchWidth: { [weak self] in self?.islands.notchWidth },
                                             showExample: { [weak self] in self?.islands.show($0) },
                                             showWelcome: { [weak self] in self?.startOnboarding() })
    /// The timer's and the music's lasting activities; the wings show one (`LastingChoice`).
    var timerActivity: LiveActivity?
    private var musicActivity: LiveActivity?
    private var calendarHeadsUpEnd: Task<Void, Never>?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // The unit tests launch the app as their host. They must not put a pill on screen.
        guard NSClassFromString("XCTestCase") == nil else { return }
        battery.onAlert = { [weak self] alert, activity in
            guard let self, settings.batteryAlertsOn else { return }
            if alert.playsLowBatterySound { settings.lowBatterySound.play() }
            islands.show(activity)
        }
        timer.onActivity = { [weak self] activity in
            self?.timerActivity = activity
            self?.showLastingActivity()
        }
        nowPlaying.onActivity = { [weak self] activity in
            self?.musicActivity = activity
            self?.showLastingActivity()
        }
        nowPlaying.onSongChange = { [weak self] song in
            guard let self, settings.showsSongOnChange else { return }
            islands.showSong(song)
        }
        // Only "Time's up" ends when seen. Once seen, it rings no more, the panel opens on
        // the Timer tab, and the wings go back to the lasting choice.
        islands.onActivitySeen = { [weak self] in
            self?.timer.stopRinging()
            self?.timerActivity = nil
            self?.panelSelection.tab = .timer   // calls showLastingActivity()
            // "Time's up" was on the pill, so the panel opens on its tab, although the music
            // has already taken the wings back.
            self?.panelSelection.alertTab = .timer
        }
        panelSelection.onChange = { [weak self] in self?.showLastingActivity() }
        calendar.onHeadsUp = { [weak self] activity in self?.showCalendarHeadsUp(activity) }
        screen.onChange = { [timer] inUse in timer.screenInUse = inUse }
        screen.start()
        levels.onReadout = { [islands] readout in islands.showLevel(readout) }
        islands.onLevelChange = { [levels] fill in levels.set(level: fill) }
        // With no screen there is no island to show the level on, so macOS keeps the keys.
        levels.canShow = { [islands] in islands.hasIsland }
        mediaKeys.handler = { [levels] press in levels.handle(press) }
        levels.onSwitchChange = { [mediaKeys] on in
            if on { mediaKeys.start(askForAccess: true) } else { mediaKeys.stop() }
        }
        // Before the first onboarding, nothing that needs a permission runs: it asks first.
        if settings.startsWelcomeAfresh {
            settings.prepareForOnboarding()
            for kind in LevelKind.allCases { levels.turn(kind, on: false) }
        }
        if levels.takesAnyKey { mediaKeys.start(askForAccess: false) }
        // Starts the features that are on; later changes in Settings apply at once.
        islands.onFileDrop = { [weak self] urls, position, island in self?.receiveFiles(urls, at: position, on: island) }
        islands.onFileDragEntered = { [weak self] in self?.panelSelection.holdShelfForDrag() }
        screenshots.onScreenshot = { [weak self] url in self?.receiveScreenshot(url) }
        settings.onChange = { [weak self] in self?.applySettings() }
        applySettings()
        keepAwake.checkAfterRestart()
        updater.notice.onChange = { [weak self] in self?.showLastingActivity() }
        updater.start(canShowNotice: { [islands] in islands.hasIsland })
        islands.start(panelContent: PanelView(battery: battery, timer: timer, nowPlaying: nowPlaying,
                                              calendar: calendar, selection: panelSelection,
                                              settings: settings, shelf: shelf, clipboard: clipboard,
                                              keepAwake: keepAwake,
                                              updateNotice: updater.notice,
                                              openSettings: { [weak self] page in self?.settingsWindow.show(page: page) }))
        settingsWindow.prepare()
        if settings.welcomeWaitsForClipboard {
            onboardingWindow.show()   // back from Quit & Reopen: on with the welcome, without "hello"
        } else if !settings.onboarded {
            startOnboarding()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        keepAwake.endOnQuit()
        onboardingWindow.isQuitting = true
    }

    /// Onboarding: "hello" in the island on the pointer's screen, then the window from Get
    /// Started. With no screen yet (Ember started at login before the displays), straight to
    /// the window.
    func startOnboarding() {
        guard islands.hasIsland else {
            onboardingWindow.show()
            return
        }
        islands.showWelcome(HelloView { [weak self] in
            self?.islands.endWelcome()
            self?.onboardingWindow.show()
        })
    }

    /// Ember opened again while running (from Finder, Spotlight or Launchpad): without the
    /// menu bar icon, this is the way back to Settings.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !settings.showsMenuBarIcon { settingsWindow.show() }
        return true
    }

    func showLastingActivity() {
        let update = updater.notice.version.map(UpdateLook.activity)
        let shown = LastingChoice.choose(timer: timerActivity, music: musicActivity, update: update,
                                         musicTabChosen: panelSelection.tab == .music,
                                         timerInWings: settings.timerInWings,
                                         timerIsPaused: timer.countdown.isPaused,
                                         hidesPausedTimer: settings.hidesPausedTimer,
                                         priority: settings.lastingPriority)
        islands.setOngoing(shown)
        panelSelection.opensOnUpdate = update != nil && shown == update
        panelSelection.openingTab = shown == nil || shown == update ? nil : shown == musicActivity ? .music : .timer
    }

    /// Shows the heads-up over whatever the wings show; the panel opens on the Calendar tab
    /// if it opens before the heads-up goes.
    private func showCalendarHeadsUp(_ activity: LiveActivity) {
        islands.show(activity)
        panelSelection.alertTab = .calendar
        calendarHeadsUpEnd?.cancel()
        calendarHeadsUpEnd = Task { [weak self] in
            try? await Task.sleep(for: .seconds(activity.duration ?? 0))
            guard !Task.isCancelled, let self, panelSelection.alertTab == .calendar else { return }
            panelSelection.alertTab = nil
        }
    }
}

/// The menu behind the menu bar icon: every feature's switch, then Settings and Quit.
struct PillMenu: View {
    let islands: IslandScreens
    let settingsWindow: SettingsWindow
    @Bindable var settings: AppSettings
    let levels: LevelModel
    let keepAwake: KeepAwakeModel
    let updater: Updater

    var body: some View {
        // The same switches as each feature's page in Settings, in the sidebar's order.
        Section("Features") {
            Toggle(SettingsItem.music.title, isOn: $settings.musicOn)
            Toggle(SettingsItem.timer.title, isOn: $settings.timerOn)
            Toggle(SettingsItem.calendar.title, isOn: $settings.calendarOn)
            Toggle(SettingsItem.shelf.title, isOn: $settings.shelfOn)
            Toggle(SettingsItem.clipboard.title, isOn: $settings.clipboardOn)
            Toggle(SettingsItem.batteryAlerts.title, isOn: $settings.batteryAlertsOn)
            ForEach(LevelKind.allCases, id: \.self) { kind in
                Toggle(kind.title, isOn: Binding(get: { levels.isOn(kind) }, set: { levels.turn(kind, on: $0) }))
            }
        }
        // The Glow page's switches; the three glows grey out while Glow is off, as there.
        Section(SettingsPage.glow.title) {
            Toggle(SettingsItem.glowOn.title, isOn: $settings.glowOn)
            Group {
                Toggle(SettingsItem.alwaysOnGlow.title, isOn: $settings.alwaysOnGlow)
                Toggle(SettingsItem.activityGlow.title, isOn: $settings.activityGlowOn)
                Toggle(SettingsItem.panelGlow.title, isOn: $settings.panelGlowOn)
            }
            .disabled(!settings.glowOn)
        }
        if settings.keepAwakeOn {
            Menu(SettingsItem.keepAwake.title) {
                KeepAwakeMenuItems(model: keepAwake, settings: settings)
            }
        }
        Divider()
        Button("Settings…") { settingsWindow.show() }
            .keyboardShortcut(",")
        Button(SettingsItem.checkForUpdates.title + "…") { updater.checkForUpdates() }
            .disabled(!updater.canCheck)
        Button(SettingsItem.shareFeedback.title + "…") { Feedback.open() }
        Divider()
        #if DEBUG
        Menu("Simulate Battery Alert") {
            ForEach(BatteryAlert.allCases, id: \.self) { alert in
                Button(alert.title) { islands.show(alert.exampleActivity()) }
            }
        }
        Button("Simulate Volume Change") {
            islands.showLevel(LevelLook.readout(volume: VolumeState(level: 0.62, isMuted: false)))
        }
        Button("Simulate Update Notice") {
            updater.notice.wait(version: "1.2") { [updater] in if $0 == .update { updater.checkForUpdates() } }
        }
        Divider()
        #endif
        Button("Quit Ember") {
            NSApplication.shared.terminate(nil)
        }
    }
}
