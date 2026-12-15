import AppKit

/// What Settings → Displays says about the screens connected now: which ones its settings
/// for screens without a notch apply to, and whether Show on has anything to choose from.
nonisolated struct DisplaysSummary: Equatable {
    struct Screen: Equatable {
        /// The name macOS gives the screen, such as "G274QPF E2".
        let name: String
        let hasNotch: Bool
        /// The Mac's own screen, not a monitor.
        let isBuiltIn: Bool
    }

    let screens: [Screen]

    /// "Now: G274QPF E2", or a line saying no screen without a notch is connected.
    var withoutNotch: String {
        let names = screens.filter { !$0.hasNotch }.map { $0.isBuiltIn ? "This Mac's screen" : $0.name }
        guard !names.isEmpty else { return "None connected: these apply when you connect a monitor." }
        return "Now: " + names.formatted(.list(type: .and).locale(Locale(identifier: "en_US")))
    }

    /// One screen leaves nothing to choose.
    var canChooseScreen: Bool { screens.count > 1 }
}

extension DisplaysSummary {
    /// The screens connected now.
    static var now: DisplaysSummary {
        DisplaysSummary(screens: NSScreen.screens.map { screen in
            Screen(name: screen.localizedName, hasNotch: ScreenInfo(screen).hasNotch,
                   isBuiltIn: CGDisplayIsBuiltin(screen.displayID) != 0)
        })
    }
}
