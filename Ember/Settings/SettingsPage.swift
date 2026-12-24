import SwiftUI

/// The sidebar's groups, in order. Only the feature groups have a header.
nonisolated enum SettingsGroup: CaseIterable {
    case main
    /// The panel's tabs: Music, Timer, Calendar, Shelf, Clipboard and Keep Awake.
    case tabs
    case system
    case help

    var title: String? {
        switch self {
        case .main: return nil
        case .tabs: return "Tabs"
        case .system: return "System"
        case .help: return "Help"
        }
    }
}

/// A page of the Settings window, in sidebar order, with its sidebar icon.
nonisolated enum SettingsPage: CaseIterable, Hashable {
    case general
    case displays
    case glow
    case music
    case timer
    case calendar
    case shelf
    case clipboard
    case keepAwake
    case battery
    case levels
    case permissions
    case feedback
    case about

    var title: String {
        switch self {
        case .general: return "General"
        case .displays: return "Displays"
        case .glow: return "Glow"
        case .music: return "Music"
        case .timer: return "Timer"
        case .calendar: return "Calendar"
        case .shelf: return "Shelf"
        case .clipboard: return "Clipboard"
        case .battery: return "Battery"
        case .levels: return "Volume & Brightness"
        case .keepAwake: return "Keep Awake"
        case .permissions: return "Permissions"
        case .feedback: return "Feedback"
        case .about: return "About"
        }
    }

    var symbolName: String {
        switch self {
        case .general: return "gearshape.fill"
        case .displays: return "display"
        case .glow: return "sparkles"
        case .music: return "music.note"
        case .timer: return "timer"
        case .calendar: return "calendar"
        case .shelf: return "tray.full"
        case .clipboard: return "clipboard.fill"
        case .battery: return "battery.100.bolt"
        case .levels: return "speaker.wave.2.fill"
        case .keepAwake: return "cup.and.saucer.fill"
        case .permissions: return "hand.raised.fill"
        case .feedback: return "bubble.left.fill"
        case .about: return "info.circle.fill"
        }
    }

    /// The page's tile colour: Dusk, Ember's own palette (Palette.swift).
    var color: Color { Palette.dusk(self) }

    /// The line under the page's title: what the page is for (docs/specs/settings.md, "The
    /// look").
    var line: String {
        switch self {
        case .general: return "How Ember opens, where it shows, and what the panel holds."
        case .displays: return "Where the island shows, and how it looks on screens without a notch."
        case .glow: return "The soft light around the notch when something is happening."
        case .music: return "What's playing in Apple Music or Spotify, in the wings and the Music tab."
        case .timer: return "A countdown in the wings, with presets and a sound when it ends."
        case .calendar: return "The month with your day's events and reminders, and a heads-up before each event."
        case .shelf: return "Files dropped on the notch, kept at hand, and new screenshots too."
        case .clipboard: return "The text you copied lately, to find and copy again."
        case .keepAwake: return "Keeps your Mac awake for a while, with the lid open or closed."
        case .battery: return "Alerts when you plug in or the battery runs low, and the battery in the panel."
        case .levels: return "The volume and brightness in the pill, instead of macOS's own."
        case .permissions: return "What Ember is allowed to use, and where to change it."
        case .feedback: return "Report a bug or share an idea."
        case .about: return "The version, updates, and the welcome again."
        }
    }

    var group: SettingsGroup {
        switch self {
        case .general, .displays, .glow: return .main
        case .music, .timer, .calendar, .shelf, .clipboard, .keepAwake: return .tabs
        case .battery, .levels, .permissions: return .system
        case .feedback, .about: return .help
        }
    }
}
