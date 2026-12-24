import Foundation

/// Every setting, once: its page, its name (the row's own label) and extra words the search
/// also finds it by. Adding a setting to a page means adding a case here, in the sidebar's
/// page order and in the order the page shows its rows, top to bottom: a search scrolls to
/// the first one it finds (`SettingsSearch.firstMatch`).
nonisolated enum SettingsItem: CaseIterable, Hashable {
    case launchAtLogin
    case showsMenuBarIcon
    case opensOnHover
    case openDelay
    case closeDelay
    case openSpeed
    case closeSpeed
    case panelShortcut
    case opensOnTab
    case tabCooldown
    case tapsTrackpadOnOpen
    case hidesInCaptures
    case hidesInFullScreen
    case alertsInFullScreen
    case lastingPriority
    case tabPlacement
    case tabArrangement
    case panelWidth
    case showOn
    case drawnShape
    case islandWidth
    case capsuleGlow
    case hidesAutomatically
    case activitiesWhileHidden
    case glowOn
    case glowColor
    case alwaysOnGlow
    case restGlowStrength
    case restGlowSpread
    case restGlowFade
    case activityGlow
    case activityGlowStrength
    case activityGlowSpread
    case activityGlowFade
    case panelGlow
    case panelGlowStrength
    case panelGlowSpread
    case panelGlowFade
    case music
    case songOnChange
    case musicButtons
    case musicStyle
    case musicColor
    case musicGlow
    case timer
    case timerPresets
    case timerStyle
    case timerInWings
    case hidesPausedTimer
    case timerColor
    case timesUpColor
    case timesUpSound
    case timesUpExample
    case timerGlow
    case calendar
    case calendarEvents
    case hidesAllDayEvents
    case reminders
    case hidesCompletedReminders
    case headsUps
    case calendarColor
    case headsUpSound
    case headsUpExample
    case calendarGlow
    case shelf
    case screenshotsToShelf
    case shelfCooldown
    case shelfTrashesFiles
    case shelfColor
    case clipboard
    case clipboardLimit
    case clipboardColor
    case keepAwake
    case keepAwakeTimes
    case keepAwakeStyle
    case keepAwakeLidClosed
    case keepAwakeWithoutPassword
    case keepAwakeColor
    case batteryAlerts
    case batteryExample
    case pluggedInAlert
    case pluggedInColor
    case unpluggedAlert
    case unpluggedColor
    case lowAlert
    case lowColor
    case veryLowAlert
    case veryLowColor
    case lowBatterySound
    case batteryInPanel
    case batteryGlow
    case volumeInPill
    case brightnessInPill
    case permissionsList
    case shareFeedback
    case aboutEmber
    case checkForUpdates
    case checksForUpdates
    case showWelcome

    var page: SettingsPage {
        switch self {
        case .launchAtLogin, .showsMenuBarIcon, .tapsTrackpadOnOpen, .opensOnHover, .openDelay, .closeDelay, .openSpeed, .closeSpeed, .panelShortcut, .opensOnTab, .tabCooldown,
             .hidesInCaptures, .hidesInFullScreen, .alertsInFullScreen, .lastingPriority, .panelWidth, .tabArrangement, .tabPlacement:
            return .general
        case .showOn, .drawnShape, .islandWidth, .capsuleGlow, .hidesAutomatically, .activitiesWhileHidden: return .displays
        case .glowOn, .glowColor, .alwaysOnGlow, .restGlowStrength, .restGlowSpread, .restGlowFade, .activityGlow, .activityGlowStrength, .activityGlowSpread,
             .activityGlowFade, .panelGlow, .panelGlowStrength, .panelGlowSpread, .panelGlowFade:
            return .glow
        case .music, .songOnChange, .musicButtons, .musicStyle, .musicGlow, .musicColor: return .music
        case .timer, .timerPresets, .timerStyle, .timerInWings, .hidesPausedTimer, .timerGlow, .timerColor, .timesUpColor,
             .timesUpSound, .timesUpExample: return .timer
        case .calendar, .calendarEvents, .reminders, .calendarGlow, .calendarColor, .hidesAllDayEvents,
             .hidesCompletedReminders, .headsUps, .headsUpSound, .headsUpExample: return .calendar
        case .shelf, .screenshotsToShelf, .shelfCooldown, .shelfTrashesFiles, .shelfColor: return .shelf
        case .clipboard, .clipboardLimit, .clipboardColor: return .clipboard
        case .batteryAlerts, .batteryInPanel, .batteryExample, .batteryGlow, .pluggedInAlert, .unpluggedAlert,
             .lowAlert, .veryLowAlert, .lowBatterySound, .pluggedInColor, .unpluggedColor, .lowColor,
             .veryLowColor: return .battery
        case .volumeInPill, .brightnessInPill: return .levels
        case .keepAwake, .keepAwakeStyle, .keepAwakeTimes, .keepAwakeLidClosed, .keepAwakeWithoutPassword,
             .keepAwakeColor: return .keepAwake
        case .shareFeedback: return .feedback
        case .aboutEmber, .showWelcome, .checkForUpdates, .checksForUpdates: return .about
        case .permissionsList: return .permissions
        }
    }

    var title: String {
        switch self {
        case .launchAtLogin: return "Launch at login"
        case .showsMenuBarIcon: return "Show the menu bar icon"
        case .tapsTrackpadOnOpen: return "Tap the trackpad when the panel opens"
        case .opensOnHover: return "Open the panel with"
        case .openDelay: return "Open delay"
        case .closeDelay: return "Close delay"
        case .openSpeed: return "Open speed"
        case .closeSpeed: return "Close speed"
        case .panelShortcut: return "Keyboard shortcut"
        case .opensOnTab: return "Open the panel on"
        case .tabCooldown: return "Stay on the last tab for"
        case .hidesInCaptures: return "Hide in screenshots and screen sharing"
        case .hidesInFullScreen: return "Hide in full-screen apps"
        case .alertsInFullScreen: return "Still show alerts"
        case .lastingPriority: return "In the notch, show first"
        case .panelWidth: return "Width"
        case .showOn: return "Show on"
        case .drawnShape: return "Shape"
        case .islandWidth: return "Island width"
        case .capsuleGlow: return "Glow"
        case .hidesAutomatically: return "Hide automatically"
        case .activitiesWhileHidden: return "Show live activities while hidden"
        case .tabArrangement: return "Tabs"
        case .tabPlacement: return "Tab position"
        case .glowOn: return "Glow"
        case .glowColor: return "Glow colour"
        case .alwaysOnGlow: return "Resting glow"
        case .activityGlow: return "Live activity glow"
        case .restGlowStrength, .activityGlowStrength, .panelGlowStrength: return "Strength"
        case .restGlowSpread, .activityGlowSpread, .panelGlowSpread: return "Spread"
        case .restGlowFade, .activityGlowFade, .panelGlowFade: return "Fade"
        case .musicGlow, .timerGlow, .batteryGlow, .calendarGlow: return "Live activity glow"
        case .musicColor, .timerColor, .timesUpColor, .calendarColor, .shelfColor, .clipboardColor, .keepAwakeColor,
             .pluggedInColor, .unpluggedColor,
             .lowColor, .veryLowColor: return "Colour"
        case .panelGlow: return "Open panel glow"
        case .music: return "Music"
        case .songOnChange: return "Show the song when it changes"
        case .musicButtons: return "Buttons"
        case .musicStyle, .timerStyle: return "Style"
        case .timer: return "Timer"
        case .timerPresets: return "Presets"
        case .timerInWings: return "Show the countdown in the notch"
        case .hidesPausedTimer: return "Hide the timer when paused"
        case .timesUpSound: return "Sound"
        case .timesUpExample: return "Show an example"
        case .calendar: return "Calendar"
        case .calendarEvents: return CalendarLook.switchTitle(.events)
        case .reminders: return CalendarLook.switchTitle(.reminders)
        case .hidesAllDayEvents: return "Hide all-day events"
        case .hidesCompletedReminders: return "Hide completed reminders"
        case .headsUps: return "Heads-ups"
        case .headsUpSound: return "Sound"
        case .headsUpExample: return "Show an example"
        case .shelf: return "Shelf"
        case .screenshotsToShelf: return "Add screenshots to the shelf"
        case .shelfCooldown: return "Stay on the Shelf tab for"
        case .shelfTrashesFiles: return "Removing a file moves it to the Trash"
        case .clipboard: return "Clipboard"
        case .clipboardLimit: return "Keep the last"
        case .batteryAlerts: return "Battery alerts"
        case .batteryInPanel: return "Battery in the panel"
        case .batteryExample: return "Show an example"
        case .pluggedInAlert: return BatteryAlert.pluggedIn.title
        case .unpluggedAlert: return BatteryAlert.unplugged.title
        case .lowAlert: return BatteryAlert.low.title
        case .veryLowAlert: return BatteryAlert.veryLow.title
        case .lowBatterySound: return "Low battery sound"
        case .volumeInPill: return LevelLook.switchTitle(.volume)
        case .brightnessInPill: return LevelLook.switchTitle(.brightness)
        case .keepAwake: return "Keep awake"
        case .keepAwakeTimes: return "Times"
        case .keepAwakeStyle: return "Show in the panel"
        case .keepAwakeLidClosed: return "Also with the lid closed"
        case .keepAwakeWithoutPassword: return "Allow Without Password"
        case .shareFeedback: return "Share Feedback"
        case .aboutEmber: return "Ember"
        case .showWelcome: return "Show Welcome Again"
        case .checkForUpdates: return "Check for Updates"
        case .checksForUpdates: return "Check for updates automatically"
        case .permissionsList: return "Permissions"
        }
    }

    var keywords: [String] {
        switch self {
        case .launchAtLogin: return ["startup", "login item", "autostart"]
        case .showsMenuBarIcon: return ["status bar", "hide", "menu"]
        case .tapsTrackpadOnOpen: return ["haptic", "feedback", "Force Touch", "vibration"]
        case .opensOnHover: return ["hover", "click", "pointer"]
        case .openDelay: return ["hover", "wait", "speed"]
        case .closeDelay: return ["wait", "speed"]
        case .openSpeed, .closeSpeed: return ["animation", "fast", "slow", "quick"]
        case .panelShortcut: return ["hotkey", "key", "keys"]
        case .opensOnTab: return ["default tab", "last tab", "start"]
        case .tabCooldown: return ["cooldown", "seconds", "return"]
        case .hidesInCaptures: return ["privacy", "recording", "capture", "call"]
        case .hidesInFullScreen: return ["full-screen", "video", "game", "presentation"]
        case .alertsInFullScreen: return ["full-screen", "Time's up", "battery"]
        case .lastingPriority: return ["priority", "song", "both"]
        case .panelWidth: return ["wider", "narrower", "size"]
        case .showOn: return ["screen", "monitor", "display", "external", "pointer", "all screens"]
        case .drawnShape: return ["capsule", "drawn notch", "look"]
        case .islandWidth: return ["capsule", "size", "pill"]
        case .capsuleGlow: return ["light", "capsule glow", "strength", "spread"]
        case .hidesAutomatically: return ["auto-hide", "Dock", "hidden"]
        case .activitiesWhileHidden: return ["auto-hide", "song", "timer", "alert"]
        case .tabArrangement: return ["arrange", "drag", "top row", "side"]
        case .tabPlacement: return ["sidebar", "rail", "top row", "left"]
        case .glowOn: return ["no glow", "all glows", "off"]
        case .glowColor: return ["color", "tint", "rose", "amber", "mint", "blue", "lilac", "white", "custom"]
        case .alwaysOnGlow: return ["always-on", "light", "rest", "notch"]
        case .activityGlow: return ["wings", "alert"]
        case .restGlowStrength: return ["intensity", "opacity", "resting"]
        case .restGlowSpread: return ["distance", "reach", "size", "radius", "resting"]
        case .activityGlowStrength: return ["intensity", "opacity", "live activity"]
        case .musicGlow, .timerGlow, .batteryGlow, .calendarGlow: return ["strength", "spread", "fade", "custom", "wings"]
        case .panelGlow: return []
        case .musicColor: return ["color", "song", "cover"]
        case .timerColor: return ["color", "countdown"]
        case .timesUpColor: return ["color", "Time's up", "alert"]
        case .calendarColor: return ["color", "heads-up", "alert"]
        case .shelfColor: return ["color", "drop"]
        case .panelGlowStrength: return ["intensity", "opacity", "open panel"]
        case .activityGlowSpread: return ["distance", "reach", "size", "radius", "live activity"]
        case .panelGlowSpread: return ["distance", "reach", "size", "radius", "open panel"]
        case .restGlowFade: return ["sides", "top", "shadow", "gradient", "resting"]
        case .activityGlowFade: return ["sides", "top", "shadow", "gradient", "live activity"]
        case .panelGlowFade: return ["sides", "top", "shadow", "gradient", "open panel"]
        case .music: return ["Apple Music", "Spotify", "now playing", "song"]
        case .songOnChange: return ["skip", "next", "track", "title", "artist"]
        case .musicButtons: return ["shuffle", "repeat", "previous", "next", "controls", "random", "loop",
                                    "10 seconds", "rewind", "fast forward"]
        case .timer: return ["countdown", "alarm", "stopwatch"]
        case .timerPresets: return ["minutes", "5m", "25m", "45m"]
        case .musicStyle: return ["layout", "compact", "wide", "cover", "stacked"]
        case .timerStyle: return ["layout", "compact", "wide", "ring"]
        case .timerInWings: return ["wings", "hide", "running"]
        case .hidesPausedTimer: return ["wings", "pause"]
        case .timesUpSound: return ["Time's up", "alert", "Glass", "alarm"]
        case .timesUpExample: return ["demo", "try", "Time's up"]
        case .calendar: return ["heads-up", "month", "date"]
        case .calendarEvents: return ["permission", "privacy"]
        case .hidesAllDayEvents: return ["list", "holiday", "birthday"]
        case .hidesCompletedReminders: return ["done", "ticked", "list"]
        case .headsUps: return ["minutes before", "alert", "notice", "early"]
        case .headsUpSound: return ["heads-up", "alert", "Ping"]
        case .headsUpExample: return ["demo", "try", "heads-up"]
        case .reminders: return ["to-do", "permission", "privacy"]
        case .shelf: return ["files", "drop", "drag", "AirDrop"]
        case .screenshotsToShelf: return ["screen capture"]
        case .shelfCooldown: return ["cooldown", "seconds"]
        case .shelfTrashesFiles: return ["delete", "trash", "bin", "clear all"]
        case .clipboard: return ["copy", "paste", "history"]
        case .clipboardLimit: return ["how many", "copies", "number"]
        case .clipboardColor: return ["color"]
        case .batteryAlerts: return ["charging", "low battery", "plug"]
        case .batteryInPanel: return ["percentage", "charge"]
        case .batteryExample: return ["demo", "try", "preview"]
        case .pluggedInAlert: return ["charger", "charging", "alert"]
        case .unpluggedAlert: return ["charger", "alert"]
        case .lowAlert, .veryLowAlert: return ["battery", "alert", "red"]
        case .lowBatterySound: return ["alert", "Ping"]
        case .pluggedInColor: return ["color", "charger", "green"]
        case .unpluggedColor: return ["color", "charger", "yellow"]
        case .lowColor, .veryLowColor: return ["color", "low battery", "red"]
        case .volumeInPill: return ["sound", "mute", "speaker", "Accessibility"]
        case .brightnessInPill: return ["screen", "display", "Accessibility"]
        case .keepAwake: return ["caffeinate", "sleep", "awake", "cup", "agent"]
        case .keepAwakeTimes: return ["minutes", "hours", "awake"]
        case .keepAwakeStyle: return ["pop-up", "popup", "menu", "cup", "tab"]
        case .keepAwakeLidClosed: return ["clamshell", "pmset"]
        case .keepAwakeWithoutPassword: return ["sudo", "admin"]
        case .keepAwakeColor: return ["color", "ring"]
        case .shareFeedback: return ["bug", "report", "idea", "contact"]
        case .aboutEmber: return ["version", "license", "GitHub", "website", "credits"]
        case .showWelcome: return ["onboarding", "hello", "introduction", "tour", "first time"]
        case .checkForUpdates: return ["update", "new version", "Sparkle", "upgrade"]
        case .checksForUpdates: return ["update", "daily", "automatic"]
        case .permissionsList: return ["privacy", "allowed", "automation", "System Settings"]
        }
    }
}

/// The Settings window's search: which settings and pages match what the user typed,
/// ignoring case and accents.
nonisolated enum SettingsSearch {
    /// The settings whose name or extra words contain the text; none for an empty text.
    static func matches(_ text: String) -> Set<SettingsItem> {
        let query = text.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return [] }
        return Set(SettingsItem.allCases.filter { item in
            ([item.title] + item.keywords).contains { $0.localizedStandardContains(query) }
        })
    }

    /// The setting a search scrolls to on `page`: the highest one there that matches.
    static func firstMatch(on page: SettingsPage, for text: String) -> SettingsItem? {
        let found = matches(text)
        return SettingsItem.allCases.first { $0.page == page && found.contains($0) }
    }

    /// The pages the sidebar lists, in order: all of them for an empty text, otherwise
    /// those whose name, or one of whose settings, matches.
    static func pages(for text: String) -> [SettingsPage] {
        let query = text.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return SettingsPage.allCases }
        let found = matches(query)
        return SettingsPage.allCases.filter { page in
            page.title.localizedStandardContains(query) || found.contains { $0.page == page }
        }
    }
}
