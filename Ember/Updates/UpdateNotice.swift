import SwiftUI

/// An update the daily check found, waiting in the notch until the user chooses what to do
/// with it (docs/specs/auto-updates.md, "The notice in the notch"). It knows nothing about
/// Sparkle: `NotchUserDriver` fills it and acts on the answer.
@Observable
final class UpdateNotice {
    enum Answer {
        /// Open Sparkle's window, where the update is read about and installed. The notice
        /// stays: the window can be closed without choosing.
        case update
        /// Say it again at the next daily check.
        case later
        /// Say nothing more until a newer version.
        case skip
    }

    /// The waiting update's version, such as "1.1.3"; nil when nothing waits.
    private(set) var version: String?
    @ObservationIgnored var onChange: (() -> Void)?
    @ObservationIgnored private var answer: ((Answer) -> Void)?

    func wait(version: String, answer: @escaping (Answer) -> Void) {
        self.answer = answer
        self.version = version
        onChange?()
    }

    /// The user's choice. Later and skip end the notice, then the answer is given.
    func choose(_ choice: Answer) {
        guard let answer else { return }
        if choice != .update { withdraw() }
        answer(choice)
    }

    /// Takes the notice away without an answer.
    func withdraw() {
        guard version != nil else { return }
        answer = nil
        version = nil
        onChange?()
    }
}

/// How a waiting update looks on the closed pill, and its colour in the panel.
nonisolated enum UpdateLook {
    /// An update's own colour, which users cannot change: blue, #2E8FFF, taken by none of
    /// Ember's other activities.
    static let color = Color(red: 0x2E / 255, green: 0x8F / 255, blue: 0xFF / 255)

    static func activity(version: String) -> LiveActivity {
        LiveActivity(symbolName: "arrow.down.circle.fill", symbolColor: color, text: version, glowColor: color)
    }
}
