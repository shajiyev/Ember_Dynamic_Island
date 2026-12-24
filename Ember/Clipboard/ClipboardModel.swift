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
    /// macOS asks before Ember may read, or refuses: nothing is read until the user allows it in
    /// System Settings, so the question does not come with every copy.
    private(set) var needsPermission = false
    /// The row just clicked, for its ✓.
    private(set) var copiedItem: UUID?
    @ObservationIgnored private let clipboard: any ClipboardAccess
    /// Runs while the feature is on: macOS sends no notice of a copy.
    @ObservationIgnored private var timer: Timer?
    /// macOS's question can be open while the text is read; the timer goes on meanwhile.
    @ObservationIgnored private var isReading = false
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
        needsPermission = false
        clear()
    }

    /// Compares one number, and reads the clipboard only when it has changed.
    func check() {
        guard timer != nil, !isReading else { return }
        let change = clipboard.changeCount
        guard change != seenChange || needsPermission else { return }
        updatePermission()
        guard !needsPermission, change != seenChange else { return }
        seenChange = change
        guard ClipboardRules.mayRead(types: clipboard.types), let text = readText(),
              ClipboardRules.keeps(text) else { return }
        settle()   // rows clicked before this copy stay below it
        list.add(text)
    }

    /// The copy's text. The first read can bring macOS's question, and waits for the answer.
    private func readText() -> String? {
        isReading = true
        defer {
            isReading = false
            updatePermission()
        }
        return clipboard.text
    }

    private func updatePermission() {
        let needsPermission = clipboard.needsPermission
        if needsPermission != self.needsPermission { self.needsPermission = needsPermission }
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
