import Foundation

/// Who may AirDrop files to this Mac, as in Control Center. macOS keeps it in
/// `com.apple.sharingd` `DiscoverableMode` and has no public way to set it, so Ember writes
/// the value and restarts macOS's sharing process, which picks it up (Handoff and Universal
/// Clipboard pause for about a second). Checked on macOS 26.6.2.
///
/// Set this way, Everyone does not end by itself as it does from Control Center, so Ember
/// turns it back to Contacts Only after 10 minutes, unless it was changed meanwhile.
nonisolated enum AirDropMode: CaseIterable {
    case off, contactsOnly, everyone

    private static let domain = "com.apple.sharingd"
    private static let key = "DiscoverableMode"
    /// How long Everyone lasts when chosen in Ember, as in Control Center.
    static let everyoneDuration: Duration = .seconds(600)
    @MainActor private static var turnBack: Task<Void, Never>?

    /// The mode for a stored value; nil for a missing or unknown one.
    init?(stored: Any?) {
        guard let mode = Self.allCases.first(where: { $0.storedValue == stored as? String }) else { return nil }
        self = mode
    }

    /// macOS's own words, which are also the names Control Center shows.
    var storedValue: String {
        switch self {
        case .off: "Off"
        case .contactsOnly: "Contacts Only"
        case .everyone: "Everyone"
        }
    }

    var menuTitle: String {
        self == .everyone ? "Everyone for 10 Minutes" : storedValue
    }

    /// What Everyone turns into once its time is up: Contacts Only, if it is still on.
    static func modeAfterEveryone(current: AirDropMode?) -> AirDropMode? {
        current == .everyone ? .contactsOnly : nil
    }

    /// The Mac's mode now; nil if macOS holds a value Ember does not know.
    static var current: AirDropMode? {
        AirDropMode(stored: UserDefaults(suiteName: domain)?.object(forKey: key))
    }

    /// Sets the Mac's mode; only when the user chooses one. Everyone ends after 10 minutes.
    @MainActor static func choose(_ mode: AirDropMode) {
        turnBack?.cancel()
        turnBack = nil
        write(mode)
        guard mode == .everyone else { return }
        turnBack = Task {
            try? await Task.sleep(for: everyoneDuration)
            guard !Task.isCancelled, let next = modeAfterEveryone(current: current) else { return }
            write(next)
        }
    }

    private static func write(_ mode: AirDropMode) {
        UserDefaults(suiteName: domain)?.set(mode.storedValue, forKey: key)
        CFPreferencesAppSynchronize(domain as CFString)
        let restart = Process()
        restart.executableURL = URL(filePath: "/usr/bin/killall")
        restart.arguments = ["sharingd"]
        try? restart.run()
    }
}
