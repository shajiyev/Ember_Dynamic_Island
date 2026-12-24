import Foundation

/// The onboarding window's pages, in the website's order of features (docs/specs/onboarding.md).
nonisolated enum OnboardingPage: CaseIterable {
    case overview
    case glow
    case music
    case shelf
    case clipboard
    case keepAwake
    case calendar
    case levels
    case howTo
    case done

    var next: OnboardingPage? { Self.allCases.firstIndex(of: self).flatMap { Self.allCases.dropFirst($0 + 1).first } }

    var previous: OnboardingPage? {
        Self.allCases.firstIndex(of: self).flatMap { $0 > 0 ? Self.allCases[$0 - 1] : nil }
    }

    /// The pages that end with Not now and Turn on: their feature needs a permission, or the
    /// user's word first (the clipboard).
    var asksTurnOn: Bool { self == .music || self == .shelf || self == .clipboard || self == .levels }

    var title: String {
        switch self {
        case .overview: return "Here's what Ember does"
        case .glow: return "Glow"
        case .music: return "Music"
        case .calendar: return "Calendar"
        case .shelf: return "Shelf"
        case .clipboard: return "Clipboard"
        case .keepAwake: return "Keep Awake"
        case .levels: return "Volume & Brightness"
        case .howTo: return "How to use Ember"
        case .done: return "You're all set"
        }
    }

    /// The few lines under the title.
    var lines: String {
        switch self {
        case .overview: return "The top of your screen lights up when something happens, and opens into quick tools."
        case .glow: return "A soft glow around the notch shows when something is happening. Watch the notch as you choose."
        case .music: return "Show what's playing in Apple Music or Spotify, with its controls in the panel."
        case .calendar: return "Your day's events and reminders beside the month. The month itself needs no permission."
        case .shelf: return "Drag files onto the notch to keep them at hand. Ember can also put every new screenshot there."
        case .clipboard: return "Keep the text you copy at hand, and click it to copy it again."
        case .keepAwake: return "Keep your Mac awake for a while from the cup tab, for an export, a download or a long task."
        case .levels: return "Show the volume and the screen's brightness in the pill, instead of macOS's own."
        case .howTo: return "A few things worth knowing."
        case .done: return "Ember is at the top of your screen. You can change any of this later in Settings."
        }
    }

    /// The tile at the top of the page: the feature whose Dusk colour it takes, and its
    /// symbol. Nil on the first and last pages, which show the app icon instead.
    var tile: (feature: SettingsPage, symbol: String)? {
        switch self {
        case .overview, .done: return nil
        case .glow: return (.glow, "sparkles")
        case .music: return (.music, "music.note")
        case .calendar: return (.calendar, "calendar")
        case .shelf: return (.shelf, "tray.full")
        case .clipboard: return (.clipboard, "clipboard.fill")
        case .keepAwake: return (.keepAwake, "cup.and.saucer.fill")
        case .levels: return (.levels, "speaker.wave.2.fill")
        case .howTo: return (.glow, "hand.point.up.left.fill")
        }
    }
}
