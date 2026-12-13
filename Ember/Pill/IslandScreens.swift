import AppKit
import Observation
import SwiftUI

/// Keeps one island per chosen screen (Settings → Displays → Show on): watches the screens
/// and the pointer, and hands every island the same activities, levels and settings. The
/// app talks to this, never to one island.
@Observable
final class IslandScreens {
    /// The islands, in the order of their screens (macOS lists the main screen first).
    private(set) var islands: [PillController] = []
    /// Where islands show; a change moves them at once.
    @ObservationIgnored var showOn: ShowOn = .pointerScreen {
        didSet { if showOn != oldValue, screenObserver != nil { refresh() } }   // after start
    }
    @ObservationIgnored var onActivitySeen: (() -> Void)?
    @ObservationIgnored var onLevelChange: ((Double) -> Void)?
    /// Files dropped on an island's open panel, where across its width, and the island.
    @ObservationIgnored var onFileDrop: (([URL], CGFloat, PillController) -> Void)?
    @ObservationIgnored var onFileDragEntered: (() -> Void)?

    @ObservationIgnored private var screens: [ScreenInfo] = []
    /// The screen each island is on, in the same order as `islands`.
    @ObservationIgnored private var islandScreens: [CGDirectDisplayID] = []
    @ObservationIgnored private var configuration: (PillController) -> Void = { _ in }
    @ObservationIgnored private var panelContent = AnyView(EmptyView())
    /// The last ongoing activity, for an island made later (a monitor plugged in).
    @ObservationIgnored private var ongoing: LiveActivity?
    @ObservationIgnored private var welcomeIsland: PillController?
    @ObservationIgnored private var screenObserver: NSObjectProtocol?
    @ObservationIgnored private var pointerTimer: Timer?

    var hasIsland: Bool { !islands.isEmpty }
    /// The widest island at rest, for the narrowest panel Settings offers.
    var notchWidth: CGFloat? { islands.compactMap { $0.geometry?.notchRect.width }.max() }

    /// Puts the islands on their screens and keeps them there as screens and the pointer move.
    func start(panelContent: some View) {
        self.panelContent = AnyView(panelContent)
        refresh()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
    }

    /// Applies the settings to every island, now and to islands made later.
    func configure(_ apply: @escaping (PillController) -> Void) {
        configuration = apply
        islands.forEach(apply)
    }

    func show(_ activity: LiveActivity) { islands.forEach { $0.show(activity) } }

    func setOngoing(_ activity: LiveActivity?) {
        ongoing = activity
        islands.forEach { $0.setOngoing(activity) }
    }

    func showLevel(_ readout: LevelReadout) { islands.forEach { $0.showLevel(readout) } }

    func showSong(_ readout: SongReadout) { islands.forEach { $0.showSong(readout) } }

    /// Closes the open panel, wherever it is; otherwise opens the panel on the pointer's screen.
    func shortcutPressed() {
        (islands.first { $0.state == .open } ?? pointerIsland)?.shortcutPressed()
    }

    /// Onboarding's greeting, on the pointer's screen.
    func showWelcome(_ content: some View) {
        welcomeIsland = pointerIsland
        welcomeIsland?.showWelcome(content)
    }

    func endWelcome() {
        welcomeIsland?.endWelcome()
        welcomeIsland = nil
    }

    /// The island on the pointer's screen, or the first.
    private var pointerIsland: PillController? {
        let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens)
        return islandScreens.firstIndex(of: pointer ?? 0).map { islands[$0] } ?? islands.first
    }

    /// Looks where the pointer is 5 times a second, only while there is something to follow:
    /// the pointer's screen chosen and more than one screen. Watching pointer events instead
    /// cost 2–2.5% CPU while the pointer moved (every move is sent to the app); a look costs
    /// a few comparisons (docs/performance.md, 2026-12-13).
    private func watchPointer() {
        let watches = showOn == .pointerScreen && screens.count > 1
        guard watches != (pointerTimer != nil) else { return }
        pointerTimer?.invalidate()
        pointerTimer = nil
        guard watches else { return }
        let timer = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.followPointer() }
        }
        timer.tolerance = 0.05
        RunLoop.main.add(timer, forMode: .common)
        pointerTimer = timer
    }

    /// With the pointer's screen chosen, the island follows the pointer to another screen;
    /// an open panel stays where it is until it closes.
    private func followPointer() {
        guard showOn == .pointerScreen,
              let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens),
              pointer != islandScreens.first,
              !islands.contains(where: { $0.state == .open }) else { return }
        refresh()
    }

    /// Puts an island on each chosen screen, keeping the islands already there and moving
    /// the others (`ScreenChoice.reuse`), and removes the rest.
    private func refresh() {
        screens = NSScreen.screens.map { ScreenInfo($0) }
        let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens)
        let wanted = ScreenChoice.screens(for: showOn, among: screens, pointerScreen: pointer)
        let reuse = ScreenChoice.reuse(from: islandScreens, to: wanted.map(\.id))
        var current = Dictionary(uniqueKeysWithValues: zip(islandScreens, islands))
        var placed: [PillController] = []
        for screen in wanted {
            let island = reuse[screen.id].flatMap { current.removeValue(forKey: $0) } ?? makeIsland()
            island.place(on: screen)
            placed.append(island)
        }
        current.values.forEach { $0.remove() }
        islands = placed
        islandScreens = wanted.map(\.id)
        watchPointer()
    }

    private func makeIsland() -> PillController {
        let island = PillController()
        island.onActivitySeen = { [weak self] in self?.onActivitySeen?() }
        island.onLevelChange = { [weak self] fill in self?.onLevelChange?(fill) }
        island.onFileDrop = { [weak self, weak island] urls, position in
            guard let island else { return }
            self?.onFileDrop?(urls, position, island)
        }
        island.onFileDragEntered = { [weak self] in self?.onFileDragEntered?() }
        // Only one panel is open at a time.
        island.onOpen = { [weak self, weak island] in
            self?.islands.filter { $0 !== island && $0.state == .open }.forEach { $0.send(.closeRequested) }
        }
        configuration(island)
        island.setOngoing(ongoing)
        island.start(panelContent: panelContent)
        return island
    }
}
