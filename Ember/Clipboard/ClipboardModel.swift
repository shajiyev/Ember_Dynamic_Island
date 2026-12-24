import Foundation
import Observation

/// Clipboard history (#16): the texts copied while it is on. They are only in memory: turning
/// it off or quitting Ember empties the list.
@Observable
final class ClipboardModel {
    private(set) var list = ClipboardList()
    /// How many texts are kept (Settings → Clipboard).
    var limit: Int {
        get { list.limit }
        set { if newValue != list.limit { list.limit = newValue } }
    }
    /// The row just clicked, for its ✓.
    private(set) var copiedItem: UUID?
    @ObservationIgnored private let clipboard: any ClipboardAccess
    /// Runs while the feature is on: macOS sends no notice of a copy.
    @ObservationIgnored private var timer: Timer?
    /// The change count last looked at.
    @ObservationIgnored private var seenChange: Int?
    /// Rows clicked since the panel opened, in order; they move up in `settle()`.
    @ObservationIgnored private var clicked: [UUID] = []
    @ObservationIgnored private var copiedEnd: Task<Void, Never>?

    init(clipboard: any ClipboardAccess = SystemClipboard()) {
        self.clipboard = clipboard
    }

    /// Starts with what is on the clipboard now, then looks for a new copy twice a second.
    func start() {
        guard timer == nil else { return }
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.check() }
        }
        timer.tolerance = 0.1
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        check()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        seenChange = nil
        clear()
    }

    /// Compares one number, and reads the clipboard only when it has changed.
    func check() {
        guard timer != nil else { return }
        let change = clipboard.changeCount
        guard change != seenChange else { return }
        seenChange = change
        guard ClipboardRules.mayRead(types: clipboard.types), let text = clipboard.text,
              ClipboardRules.keeps(text) else { return }
        settle()   // rows clicked before this copy stay below it
        list.add(text)
    }

    /// Copies a row's text again and shows ✓ on it for a moment. The row stays where it is
    /// until `settle()`, so nothing jumps under the pointer.
    func copy(_ id: UUID) {
        guard let item = list.items.first(where: { $0.id == id }) else { return }
        clipboard.write(item.text)
        seenChange = clipboard.changeCount   // Ember's own copy is not a new one
        clicked.append(id)
        copiedItem = id
        copiedEnd?.cancel()
        copiedEnd = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1.2))
            guard !Task.isCancelled else { return }
            self?.copiedItem = nil
        }
    }

    /// Moves the clicked rows up, the last one first: when the tab shows again.
    func settle() {
        clicked.forEach { list.moveToTop($0) }
        clicked = []
    }

    func remove(_ id: UUID) {
        list.remove(id)
    }

    func clear() {
        list.clear()
        clicked = []
    }
}
