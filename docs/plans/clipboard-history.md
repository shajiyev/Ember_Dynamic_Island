# Clipboard history (#16) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps
> use checkbox (`- [ ]`) syntax for tracking.

**Spec:** docs/specs/clipboard-history.md. For 1.2.

**Goal:** a Clipboard tab with the last 50 texts copied, newest first, with a search; a click
copies a text again. Off until turned on, and only in memory.

**Architecture:** pure rules first (`ClipboardItems.swift`), one small file that touches the
clipboard (`SystemClipboard.swift`, behind a protocol so tests use a stand-in), and a model
that looks at the clipboard's change count twice a second while the feature is on. The tab is
one more `PanelTab`. The pill gains one general ability: while the panel's content is typed
into, its window takes the keyboard and the panel stays open; the pill does not know why.

**Tech Stack:** Swift, SwiftUI, AppKit (`NSPasteboard`, `NSPanel`), Swift Testing.

## Global Constraints

- Minimum macOS 14.0; anything newer needs `if #available`.
- Every copy is a plain string. No pictures, files or formatted text, now or later.
- Off by default; off, Ember never looks at the clipboard. In memory only; never written to
  disk, sent or logged.
- At most 50 texts, each at most 1 MB (1,000,000 bytes).
- Both targets use `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`; pure value types are
  `nonisolated`. Every file imports each module it uses.
- Files under `Ember/` and `EmberTests/` are picked up by Xcode automatically.
- `Ember/Pill/` never refers to the clipboard, the panel's tabs or Settings.
- No new permission. No secrets or personal paths in any file.
- The user makes every commit; implementers never change git's state.
- Running the tests starts a copy of Ember: only with the user's yes.

```bash
# TEST
xcodebuild test -project Ember.xcodeproj -scheme Ember -destination 'platform=macOS' \
  -derivedDataPath <scratch folder> 2>&1 | grep -E "^✘|Test run with|\*\* TEST|: error:"
# BUILD (both configurations)
for c in Debug Release; do xcodebuild -project Ember.xcodeproj -scheme Ember -configuration $c \
  -destination 'platform=macOS' -derivedDataPath <scratch folder> build 2>&1 | grep -E "\*\* BUILD|: error:|: warning:"; done
```

**When the user looks:** the keyboard code comes first because the search depends on it, but
there is nothing to type into before Task 3, and Task 4 is small. So Tasks 1 to 4 share one
check by hand and one commit; Task 5 is the VMs, Apple's question and the CPU.

---

### Task 1: The panel can be typed into

**Files:** Modify `Ember/Pill/PillState.swift`, `Ember/Pill/PillWindow.swift`,
`Ember/Pill/PillController.swift`, `Ember/Pill/PillView.swift`. Test
`EmberTests/PillModelTests.swift`, `EmberTests/PillControllerTests.swift`.

**Interfaces — produces:** `PillEvent.typing(Bool)`; `PillController.isTyping: Bool`,
`PillController.setTyping(_ typing: Bool)`; `struct PanelTyping { let isOn: Bool; let set:
(Bool) -> Void }` and the environment value `\.panelTyping`.

- [x] **Step 1: Failing tests.** In `PillModelTests`:

```swift
    @Test func whileTypedIntoThePanelStaysOpenWithoutThePointer() {
        var model = openModel()
        #expect(model.handle(.typing(true)) == .cancelDelay)
        #expect(model.handle(.pointerExited) == .cancelDelay)
        model.handle(.closeDelayElapsed)   // a late timer must not close it either
        #expect(model.state == .open)
    }

    @Test func whenTypingEndsThePanelClosesOnlyIfThePointerIsGone() {
        var away = openModel()
        away.handle(.typing(true))
        away.handle(.pointerExited)
        #expect(away.handle(.typing(false)) == .startCloseDelay)
        away.handle(.closeDelayElapsed)
        #expect(away.state == .rest)

        var inside = openModel()
        inside.handle(.typing(true))
        #expect(inside.handle(.typing(false)) == nil)
        #expect(inside.state == .open)
    }

    @Test func aCloseRequestOrTheShortcutClosesThePanelWhileTypedInto() {
        for event in [PillEvent.closeRequested, .shortcutPressed] {
            var model = openModel()
            model.handle(.typing(true))
            model.handle(event)
            #expect(model.state == .rest)
            // Opened again, it closes as usual.
            model.handle(.clicked)
            #expect(model.handle(.pointerExited) == .startCloseDelay)
        }
    }
```

In `PillControllerTests`:

```swift
    @Test func typingKeepsThePanelOpenUntilItEnds() async throws {
        let controller = PillController(timing: fast)
        controller.send(.clicked)
        controller.setTyping(true)
        #expect(controller.isTyping)
        controller.send(.pointerExited)
        try await settle()
        #expect(controller.state == .open)
        controller.setTyping(false)
        try await settle()
        #expect(!controller.isTyping && controller.state == .rest)
    }

    @Test func closingThePanelEndsTyping() {
        let controller = PillController(timing: fast)
        controller.send(.clicked)
        controller.setTyping(true)
        controller.send(.closeRequested)
        #expect(!controller.isTyping && controller.state == .rest)
    }

    @Test func aClosedPanelCannotBeTypedInto() {
        let controller = PillController(timing: fast)
        controller.setTyping(true)
        #expect(!controller.isTyping)
    }
```

- [x] **Step 2: Run TEST.** It fails to compile: no `typing`, no `setTyping`.

- [x] **Step 3: The model** (`PillState.swift`). The event:

```swift
    /// The panel's content is being typed into (a search) or no longer: while it is, the
    /// pointer leaving does nothing.
    case typing(Bool)
```

  `private var isTyping = false` beside `isHeld`. In `handle`: `pointerExited` returns
  `isOpen && !isHeld && !isTyping ? .startCloseDelay : .cancelDelay`; `closeDelayElapsed` also
  needs `!isTyping`; `closeRequested` sets `isTyping = false`; `shortcutPressed`, when it has
  closed the panel, sets `isTyping = false`; and:

```swift
        case .typing(let typing):
            isTyping = typing
            if typing { return .cancelDelay }
            return isOpen && !isPointerInside ? .startCloseDelay : nil
```

- [x] **Step 4: The window** (`PillWindow.swift`). Replace `canBecomeKey` and the class
  comment's "never takes focus" ("takes the keyboard only while its content is typed into"):

```swift
    /// Whether the panel's content is being typed into; only then may the window have the
    /// keyboard.
    private var takesKeyboard = false
    /// Called when the keyboard went elsewhere by itself: a click in another window, ⌘Tab.
    var onKeyboardLost: (() -> Void)?

    override var canBecomeKey: Bool { takesKeyboard }
    override var canBecomeMain: Bool { false }

    /// Takes the keyboard without making Ember the active app (`.nonactivatingPanel`).
    func takeKeyboard() {
        takesKeyboard = true
        makeKey()
    }

    /// Gives the keyboard back to the app in front. macOS does that only when the window that
    /// has it goes away, so an invisible one takes it over and goes: the pill stays on screen.
    func giveKeyboardBack() {
        takesKeyboard = false
        guard isKeyWindow else { return }
        makeFirstResponder(nil)
        let relay = KeyboardRelay(at: frame.origin, level: level)
        relay.makeKeyAndOrderFront(nil)
        relay.orderOut(nil)
    }

    override func resignKey() {
        super.resignKey()
        if takesKeyboard { onKeyboardLost?() }
    }
```

```swift
/// An invisible window that takes the keyboard from the pill's and goes at once
/// (`PillWindow.giveKeyboardBack`).
private final class KeyboardRelay: NSPanel {
    init(at origin: NSPoint, level: NSWindow.Level) {
        super.init(contentRect: NSRect(origin: origin, size: NSSize(width: 1, height: 1)),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isReleasedWhenClosed = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        hidesOnDeactivate = false
        self.level = level
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    }

    override var canBecomeKey: Bool { true }
}
```

- [x] **Step 5: The controller** (`PillController.swift`).

```swift
    /// The open panel's content is being typed into (`setTyping(_:)`).
    private(set) var isTyping = false
    /// The shortcut opened the panel: Esc and a click outside close it.
    @ObservationIgnored private var openedByShortcut = false

    /// The panel's content starts or stops being typed into. Meanwhile the window has the
    /// keyboard and the panel stays open without the pointer; Esc, a click outside or the
    /// panel closing end it, and the keyboard goes back to the app in front.
    func setTyping(_ typing: Bool) {
        guard typing != isTyping, !typing || state == .open else { return }
        isTyping = typing
        if typing {
            window?.takeKeyboard()
            watchForClose()
        } else {
            window?.giveKeyboardBack()
            if !openedByShortcut { stopWatchingForClose() }
        }
        send(.typing(typing))
    }

    /// Esc or a click outside: ends typing first, otherwise closes the panel.
    private func escapeOrClickOutside() {
        if isTyping { setTyping(false) } else { send(.closeRequested) }
    }
```

  `escapeKey` and the `clickOutside` monitor call `escapeOrClickOutside()`. `watchForClose()`
  starts with `guard clickOutside == nil else { return }`. `shortcutPressed()` sets
  `openedByShortcut = true` before `watchForClose()`. In `send`, when `state != .open`:

```swift
        if state != .open {
            openedByShortcut = false
            setTyping(false)
            stopWatchingForClose()
        }
```

  `remove()` starts with `setTyping(false)`. `makeWindow()` adds
  `window.onKeyboardLost = { [weak self] in self?.setTyping(false) }`.

- [x] **Step 6: The environment** (`PillView.swift`), beside `ClosePanelAction`:

```swift
/// Whether the panel's content is being typed into, and how it asks for the keyboard and
/// gives it back (`PillController.setTyping`). The pill does not know what is typed.
struct PanelTyping {
    let isOn: Bool
    let set: (Bool) -> Void
}
```

  `@Entry var panelTyping = PanelTyping(isOn: false, set: { _ in })`, and on the panel's
  content `.environment(\.panelTyping, PanelTyping(isOn: controller.isTyping, set: { controller.setTyping($0) }))`.

- [x] **Step 7: Run TEST.** All pass.

---

### Task 2: What is kept, and the list

**Files:** Create `Ember/Clipboard/ClipboardItems.swift`, `SystemClipboard.swift`,
`ClipboardModel.swift`. Test `EmberTests/ClipboardItemsTests.swift`,
`EmberTests/ClipboardModelTests.swift`.

**Interfaces — produces:** `ClipboardItem` (`id: UUID`, `text: String`); `ClipboardList`
(`items`, `add(_ text:)`, `remove(_ id:)`, `clear()`, `moveToTop(_ id:)`,
`items(matching:) -> [ClipboardItem]`); `ClipboardRules.mayRead(types:)`, `.keeps(_:)`;
`ClipboardRowText.line(for:query:) -> String`; `protocol ClipboardAccess`;
`ClipboardModel` (`list`, `copiedItem: UUID?`, `start()`, `stop()`, `check()`, `copy(_ id:)`,
`settle()`, `remove(_ id:)`, `clear()`).

- [x] **Step 1: Failing tests.** `ClipboardItemsTests.swift`:

```swift
import Foundation
import Testing
@testable import Ember

struct ClipboardItemsTests {
    private func makeList(_ texts: String...) -> ClipboardList {
        var list = ClipboardList()
        texts.forEach { list.add($0) }
        return list
    }

    @Test func theNewestComesFirst() {
        #expect(makeList("one", "two").items.map(\.text) == ["two", "one"])
    }

    @Test func theSameTextAgainMovesToTheTop() {
        #expect(makeList("one", "two", "one").items.map(\.text) == ["one", "two"])
    }

    @Test func theFiftyFirstDropsTheOldest() {
        var list = ClipboardList()
        for number in 1...51 { list.add("\(number)") }
        #expect(list.items.count == 50)
        #expect(list.items.first?.text == "51" && list.items.last?.text == "2")
    }

    @Test func removingAndClearing() {
        var list = makeList("one", "two")
        list.remove(list.items[0].id)
        #expect(list.items.map(\.text) == ["one"])
        list.clear()
        #expect(list.items.isEmpty)
    }

    @Test func blankAndHugeTextsAreNotKept() {
        #expect(!ClipboardRules.keeps(""))
        #expect(!ClipboardRules.keeps(" \n\t "))
        #expect(ClipboardRules.keeps(" a "))
        #expect(ClipboardRules.keeps(String(repeating: "a", count: 1_000_000)))
        #expect(!ClipboardRules.keeps(String(repeating: "a", count: 1_000_001)))
    }

    @Test func secretsAndFilesAreNotReadAtAll() {
        let text = "public.utf8-plain-text"
        #expect(ClipboardRules.mayRead(types: [text]))
        #expect(ClipboardRules.mayRead(types: [text, "public.tiff", "public.rtf"]))   // text beside a picture counts
        #expect(!ClipboardRules.mayRead(types: [text, "public.file-url"]))
        #expect(!ClipboardRules.mayRead(types: [text, "NSFilenamesPboardType"]))
        for mark in ["ConcealedType", "TransientType", "AutoGeneratedType"] {
            #expect(!ClipboardRules.mayRead(types: [text, "org.nspasteboard." + mark]))
        }
    }

    @Test func theSearchFindsTextAnywhereWhateverItsCapitalsAndAccents() {
        let list = makeList("Meeting in room 204", "Café crème")
        #expect(list.items(matching: "ROOM").map(\.text) == ["Meeting in room 204"])
        #expect(list.items(matching: "cafe").map(\.text) == ["Café crème"])
        #expect(list.items(matching: "e").map(\.text) == ["Café crème", "Meeting in room 204"])   // newest first
        #expect(list.items(matching: "zebra").isEmpty)
        #expect(list.items(matching: "  ").count == 2)
    }

    @Test func aRowIsOneLineWithoutTheSpaceAtItsStart() {
        #expect(ClipboardRowText.line(for: "\n   first\n\tsecond", query: "") == "first second")
    }

    @Test func aRowStartsJustBeforeAMatchFarIntoTheText() {
        let text = String(repeating: "word ", count: 100) + "needle and more"
        #expect(ClipboardRowText.line(for: text, query: "needle") == "…d word word needle and more")
        #expect(ClipboardRowText.line(for: "a needle here", query: "needle") == "a needle here")
        #expect(ClipboardRowText.line(for: text, query: "").hasPrefix("word word"))
    }
}
```

`ClipboardModelTests.swift`:

```swift
import Foundation
import Testing
@testable import Ember

private final class FakeClipboard: ClipboardAccess {
    private(set) var changeCount = 1
    var types: Set<String> = []
    var reads = 0
    private var content: String?
    var text: String? {
        reads += 1
        return content
    }

    /// Another app copies something.
    func copy(_ text: String?, types: Set<String> = ["public.utf8-plain-text"]) {
        changeCount += 1
        content = text
        self.types = types
    }

    func write(_ text: String) { copy(text) }
}

struct ClipboardModelTests {
    private let clipboard = FakeClipboard()

    /// A model that is on, after `texts` were copied one by one.
    private func makeModel(after texts: String...) -> ClipboardModel {
        let model = ClipboardModel(clipboard: clipboard)
        model.start()
        for text in texts {
            clipboard.copy(text)
            model.check()
        }
        return model
    }

    private func texts(_ model: ClipboardModel) -> [String] { model.list.items.map(\.text) }

    @Test func turnedOnItStartsWithWhatIsOnTheClipboard() {
        clipboard.copy("before")
        let model = makeModel()
        #expect(texts(model) == ["before"])
        model.stop()
    }

    @Test func offItNeverReadsAndKeepsNothing() {
        let off = ClipboardModel(clipboard: clipboard)
        clipboard.copy("secret plans")
        off.check()
        #expect(clipboard.reads == 0 && off.list.items.isEmpty)

        let model = makeModel(after: "one")
        model.stop()
        #expect(model.list.items.isEmpty)
        let reads = clipboard.reads
        clipboard.copy("two")
        model.check()
        #expect(clipboard.reads == reads && model.list.items.isEmpty)
    }

    @Test func itReadsOnlyWhenSomethingWasCopied() {
        let model = makeModel(after: "one")
        let reads = clipboard.reads
        model.check()
        model.check()
        #expect(clipboard.reads == reads)
        model.stop()
    }

    @Test func aPasswordOrAFileIsNotEvenRead() {
        let model = makeModel()
        let reads = clipboard.reads
        clipboard.copy("hunter2", types: ["public.utf8-plain-text", "org.nspasteboard.ConcealedType"])
        model.check()
        clipboard.copy("photo.png", types: ["public.utf8-plain-text", "public.file-url"])
        model.check()
        #expect(clipboard.reads == reads && model.list.items.isEmpty)
        model.stop()
    }

    @Test func aClickCopiesTheTextAndTheRowMovesUpOnlyAtTheNextOpening() {
        let model = makeModel(after: "one", "two")
        model.copy(model.list.items[1].id)
        #expect(clipboard.text == "one")
        #expect(model.copiedItem == model.list.items[1].id)
        model.check()   // Ember's own copy is not a new one
        #expect(texts(model) == ["two", "one"])
        model.settle()
        #expect(texts(model) == ["one", "two"])
        model.stop()
    }

    @Test func aCopyAfterAClickStaysAboveTheClickedRow() {
        let model = makeModel(after: "one", "two")
        model.copy(model.list.items[1].id)
        clipboard.copy("three")
        model.check()
        model.settle()
        #expect(texts(model) == ["three", "one", "two"])
        model.stop()
    }

    @Test func removingAndClearingLeaveTheClipboardAlone() {
        let model = makeModel(after: "one", "two")
        model.remove(model.list.items[0].id)
        #expect(texts(model) == ["one"])
        model.clear()
        model.check()
        #expect(model.list.items.isEmpty && clipboard.text == "two")
        model.stop()
    }
}
```

- [x] **Step 2: Run TEST.** It fails to compile: none of the types exist.

- [x] **Step 3: `ClipboardItems.swift`.**

```swift
import Foundation

/// A text the user copied, always a plain string.
nonisolated struct ClipboardItem: Identifiable, Equatable {
    let id = UUID()
    let text: String
}

/// The texts copied lately, newest first.
nonisolated struct ClipboardList: Equatable {
    static let limit = 50
    private(set) var items: [ClipboardItem] = []

    /// Puts a text first; one already in the list moves up instead of showing twice.
    mutating func add(_ text: String) {
        if let item = items.first(where: { $0.text == text }) {
            moveToTop(item.id)
        } else {
            items.insert(ClipboardItem(text: text), at: 0)
            items = Array(items.prefix(Self.limit))
        }
    }

    mutating func moveToTop(_ id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items.insert(items.remove(at: index), at: 0)
    }

    mutating func remove(_ id: UUID) {
        items.removeAll { $0.id == id }
    }

    mutating func clear() {
        items = []
    }

    /// The texts that contain what was typed, ignoring capitals and accents; all of them when
    /// nothing was.
    func items(matching query: String) -> [ClipboardItem] {
        let query = query.trimmingCharacters(in: .whitespaces)
        return query.isEmpty ? items : items.filter { $0.text.localizedStandardContains(query) }
    }
}

/// Which copies are kept (docs/specs/clipboard-history.md, "What is kept").
nonisolated enum ClipboardRules {
    static let maxBytes = 1_000_000
    /// How apps mark a copy as secret, temporary or made by themselves (nspasteboard.org).
    private static let marks: Set<String> = ["org.nspasteboard.ConcealedType", "org.nspasteboard.TransientType",
                                             "org.nspasteboard.AutoGeneratedType"]
    /// A copied file, which carries its name as text too.
    private static let files: Set<String> = ["public.file-url", "NSFilenamesPboardType"]

    /// Decided from the names of a copy's forms, so a secret is never read.
    static func mayRead(types: Set<String>) -> Bool {
        types.isDisjoint(with: marks) && types.isDisjoint(with: files)
    }

    static func keeps(_ text: String) -> Bool {
        !text.allSatisfy(\.isWhitespace) && text.utf8.count <= maxBytes
    }
}

/// A text as its row shows it: one line, from the text's first letter, or from just before a
/// search's match when that is too far in to be seen.
nonisolated enum ClipboardRowText {
    /// A match this many characters in, or more, moves the row's start.
    private static let reach = 40
    /// How many characters show before such a match.
    private static let lead = 12
    /// More than any row can show; the rest of a long text is not looked at.
    private static let length = 300

    static func line(for text: String, query: String) -> String {
        let start = text.firstIndex { !$0.isWhitespace } ?? text.startIndex
        let query = query.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty, let match = text.localizedStandardRange(of: query),
              text.index(start, offsetBy: reach, limitedBy: match.lowerBound) != nil
        else { return oneLine(text[start...]) }
        return "…" + oneLine(text[text.index(match.lowerBound, offsetBy: -lead)...])
    }

    private static func oneLine(_ text: Substring) -> String {
        text.prefix(length).split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }
}
```

- [x] **Step 4: `SystemClipboard.swift`.**

```swift
import AppKit

/// The Mac's clipboard. `SystemClipboard` in the app; a fake in tests.
protocol ClipboardAccess: AnyObject {
    /// Changes with every copy, in any app. Looking at it does not read what was copied.
    var changeCount: Int { get }
    /// The names of the forms the copy comes in (text, picture, file, an app's marks).
    var types: Set<String> { get }
    var text: String? { get }
    func write(_ text: String)
}

/// The only code that touches the clipboard.
final class SystemClipboard: ClipboardAccess {
    private let pasteboard = NSPasteboard.general

    var changeCount: Int { pasteboard.changeCount }
    var types: Set<String> { Set((pasteboard.types ?? []).map(\.rawValue)) }
    var text: String? { pasteboard.string(forType: .string) }

    func write(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}
```

- [x] **Step 5: `ClipboardModel.swift`.**

```swift
import Foundation
import Observation

/// Clipboard history (#16): the texts copied while it is on. They are only in memory: turning
/// it off or quitting Ember empties the list.
@Observable
final class ClipboardModel {
    private(set) var list = ClipboardList()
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
```

- [x] **Step 6: Run TEST.** All pass.

---

### Task 3: The tab and its switch

**Files:** Create `Ember/Clipboard/ClipboardPanelView.swift`,
`Ember/Settings/ClipboardPage.swift`. Modify `Ember/Panel/PanelTabs.swift`,
`TabArrangement.swift`, `PanelView.swift`, `PanelButtons.swift`,
`Ember/Shelf/ShelfPanelView.swift`, `Ember/Settings/AppSettings.swift`, `SettingsPage.swift`,
`SettingsSearch.swift`, `SettingsView.swift`, `Ember/Look/Palette.swift`,
`Ember/EmberApp.swift`, `Ember/AppDelegate+Settings.swift`. Test `TabArrangementTests`,
`AppSettingsTests`, `PanelTabsTests`, `SettingsSearchTests`.

**Interfaces — consumes:** Task 1's `\.panelTyping`, Task 2's `ClipboardModel`,
`ClipboardRowText`. **Produces:** `PanelTab.clipboard`, `SettingsPage.clipboard`,
`SettingsItem.clipboard`, `AppSettings.clipboardOn`, `PanelTextButton(title:help:action:)`.

- [x] **Step 1: Failing tests.** New ones:

```swift
    // TabArrangementTests
    @Test func theClipboardStartsRightOfTheNotch() {
        #expect(standard.left == [.music, .shelf, .timer, .calendar, .keepAwake])
        #expect(standard.right == [.clipboard])
    }

    @Test func anArrangementSavedBeforeTheClipboardGetsItOnTheRight() {
        let read = TabArrangement(left: ["shelf", "music", "timer", "calendar", "keepAwake"], right: [])
        #expect(read.right == [.clipboard])
        let rail = RailArrangement(saved: ["timer", "music", "shelf", "calendar", "keepAwake"])
        #expect(rail.tabs.last == .clipboard)
    }

    // AppSettingsTests
    @Test func theClipboardIsOffUntilTurnedOnAndResetTurnsItOffAgain() {
        let defaults = freshDefaults()
        let settings = AppSettings(defaults: defaults)
        #expect(!settings.clipboardOn && !settings.shownTabs.contains(.clipboard))
        let width = settings.openSideRoom
        settings.clipboardOn = true
        #expect(AppSettings(defaults: defaults).clipboardOn)
        #expect(settings.shownTabs(on: .right) == [.clipboard])
        #expect(settings.openSideRoom == width)   // the panel does not get wider for it
        settings.reset(.clipboard)
        #expect(!settings.clipboardOn && !AppSettings(defaults: defaults).clipboardOn)
    }

    // PanelTabsTests
    @Test func theClipboardTabKeepsThePillsOwnGlow() {
        #expect(PanelTab.clipboard.title == "Clipboard" && PanelTab.clipboard.symbolName == "clipboard")
        #expect(PanelTab.clipboard.glowColor(PanelTabColors(song: .red, timer: .orange, shelf: .blue)) == nil)
    }

    // SettingsSearchTests
    @Test func theClipboardIsFoundByWhatItDoes() {
        for word in ["clipboard", "copy", "paste", "history"] {
            #expect(SettingsSearch.pages(for: word) == [.clipboard], "\(word)")
        }
    }
```

  Changed ones, only for the new tab: `everyTabStartsOnTheLeft` becomes the first test above
  (with `all` ending in `.clipboard`); expected orders in the rail get `.clipboard` after
  `.shelf`, in saved orders at the end; `onlyTheTabsThatAreOnAreShown` stays as it is (off by
  default); `resettablePages` and the Tabs group get `.clipboard` after `.shelf`;
  `keepAwakeHasItsOwnPageAmongTheTabsAfterShelf` expects Shelf, Clipboard, Keep Awake.

- [x] **Step 2: Run TEST.** It fails to compile: no `.clipboard`.

- [x] **Step 3: The tab's place.** `PanelTab`: `case clipboard` after `shelf`, "Clipboard",
  `"clipboard"`, `glowColor` nil with Calendar and Keep awake. `TabArrangement`, with nothing
  saved:

```swift
    /// The tabs that start right of the notch; a sixth on the left would widen the panel.
    private static let startsOnTheRight: Set<PanelTab> = [.clipboard]
```
```swift
            self.left = PanelTab.allCases.filter { !Self.startsOnTheRight.contains($0) }
            self.right = PanelTab.allCases.filter(Self.startsOnTheRight.contains)
```

- [x] **Step 4: The switch.** `AppSettings`: `var clipboardOn: Bool { didSet { save(clipboardOn,
  Key.clipboardOn) } }`, read as `defaults.object(forKey: Key.clipboardOn) as? Bool ?? false`,
  in `isOn(_:)`, `resettablePages`, `reset(_:)` and `keys(on:)`. `SettingsPage.clipboard` after
  `shelf`: "Clipboard", `clipboard.fill`, "The text you copied lately, to find and copy again.",
  group `.tabs`. `Palette`: `#8FA24A` (moss, a hue no other page has). `SettingsItem.clipboard`
  after `shelfColor`: page `.clipboard`, "Clipboard", keywords `["copy", "paste", "history"]`.
  `ClipboardPage.swift`:

```swift
import SwiftUI

/// Settings → Clipboard: its one switch.
struct ClipboardPage: View {
    @Bindable var settings: AppSettings

    var body: some View {
        Form {
            Section {
                Toggle(SettingsItem.clipboard.title, isOn: $settings.clipboardOn)
                    .settingsItem(.clipboard)
            } footer: {
                Text("Keeps the last \(ClipboardList.limit) texts you copy in a tab: click one to copy it again. They stay in memory, never leave your Mac, and are gone when Ember quits or you turn this off. Passwords marked as secret are never kept.")
                    .settingsFooter()
            }
            ResetSection(page: .clipboard, settings: settings)
        }
    }
}
```

- [x] **Step 5: The shared small button.** `ShelfClearButton`'s look moves to
  `PanelButtons.swift` as `PanelTextButton`; the Shelf uses it with its own words.

```swift
/// A small text button in a tab's corner, such as Clear all on the Shelf and Clipboard tabs.
struct PanelTextButton: View {
    let title: String
    let help: String
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(isHovering ? 1 : 0.7))
                .padding(.horizontal, 8)
                .frame(height: 20)
                .background(Capsule().fill(.white.opacity(isHovering ? 0.2 : 0.1)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(help)
    }
}
```

- [x] **Step 6: `ClipboardPanelView.swift`.**

```swift
import SwiftUI

/// The Clipboard tab: the search and Clear all above the texts copied lately, newest first. A
/// click on a row copies its text again.
struct ClipboardPanelView: View {
    let model: ClipboardModel
    @Environment(\.panelTyping) private var typing
    @State private var query = ""
    /// One for the whole list, as on the shelf, so × shows on one row at most.
    @State private var hoveredItem: UUID?
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        Group {
            if model.list.items.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "clipboard")
                        .font(.system(size: 22))
                    Text("Things you copy from now on appear here.")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        searchBar
                        PanelTextButton(title: "Clear all", help: "Empty this list; what ⌘V pastes stays") {
                            model.clear()
                        }
                    }
                    rows
                }
                .padding(.top, 10)
            }
        }
        .onAppear { model.settle() }
        .onDisappear { typing.set(false) }
        .onChange(of: typing.isOn) { _, isOn in isSearchFocused = isOn }
        // The search went with the list; the next copy brings it back empty.
        .onChange(of: model.list.items.isEmpty) { _, isEmpty in
            guard isEmpty else { return }
            query = ""
            typing.set(false)
        }
    }

    /// Before a click it only looks like a field: the panel has no keyboard to give it yet.
    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
            TextField("Search", text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .focused($isSearchFocused)
                .allowsHitTesting(typing.isOn)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Empty the search")
            }
        }
        .padding(.horizontal, 9)
        .frame(height: 24)
        .background(Capsule().fill(.white.opacity(typing.isOn ? 0.16 : 0.1)))
        .contentShape(Capsule())
        .onTapGesture { typing.set(true) }
    }

    @ViewBuilder private var rows: some View {
        let shown = model.list.items(matching: query)
        if shown.isEmpty {
            Text("No matches")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 5) {
                    ForEach(shown) { item in
                        ClipboardRow(line: ClipboardRowText.line(for: item.text, query: query),
                                     isCopied: model.copiedItem == item.id,
                                     isHovered: hoveredItem == item.id,
                                     copy: {
                                         model.copy(item.id)
                                         typing.set(false)   // ⌘V goes to the app from before
                                     },
                                     remove: { model.remove(item.id) })
                            .onHover { inside in
                                if inside {
                                    hoveredItem = item.id
                                } else if hoveredItem == item.id {
                                    hoveredItem = nil
                                }
                            }
                    }
                }
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
        }
    }
}

/// One text on a faint strip: brighter under the pointer, with ×; ✓ just after a click.
private struct ClipboardRow: View {
    let line: String
    let isCopied: Bool
    let isHovered: Bool
    let copy: () -> Void
    let remove: () -> Void

    var body: some View {
        Button(action: copy) {
            HStack(spacing: 9) {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
                Text(line)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.leading, 10)
            .padding(.trailing, 30)   // × and ✓
            .frame(height: 28)
            .background(RoundedRectangle(cornerRadius: 8).fill(.white.opacity(isHovered ? 0.14 : 0.07)))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Copies it again")
        .accessibilityAction(named: "Remove", remove)
        .overlay(alignment: .trailing) {
            if isCopied {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .accessibilityLabel("Copied")
            } else if isHovered {
                Button(action: remove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Remove from this list")
            }
        }
    }
}
```

- [x] **Step 7: Wiring.** `AppDelegate`: `let clipboard = ClipboardModel()`, handed to
  `PanelView(clipboard:)`, which shows `ClipboardPanelView(model: clipboard)` for
  `.clipboard`. `applySettings()`: `if settings.clipboardOn { clipboard.start() } else {
  clipboard.stop() }`. `PillMenu`: `Toggle(SettingsItem.clipboard.title, isOn:
  $settings.clipboardOn)` after Shelf. `SettingsView`: `case .clipboard:
  ClipboardPage(settings: settings)`.

- [x] **Step 8: Run TEST and BUILD.** All pass, no warnings.

---

### Task 4: The welcome, the README, the release notes

**Files:** Modify `Ember/Onboarding/OnboardingPage.swift`, `OnboardingView.swift`,
`README.md`, `docs/releases/1.2.md`. Test `EmberTests/OnboardingTests.swift`.

- [x] **Step 1: Failing tests.** `thePagesFollowTheWebsitesOrder` expects `.clipboard` after
  `.shelf`; `theFeaturesNeedingAPermissionAskTurnOnOrNotNow` becomes
  `theFeaturesTheUserMustChooseAskTurnOnOrNotNow` and expects `[.music, .shelf, .clipboard,
  .levels]`; `#expect(OnboardingPage.clipboard.tile?.feature == .clipboard)`. Run TEST: fails.

- [x] **Step 2: The page.** `OnboardingPage.clipboard`: "Clipboard", "Keep the text you copy
  at hand, and click it to copy it again.", tile `(.clipboard, "clipboard.fill")`, in
  `asksTurnOn` (comment: "their feature needs a permission, or is off until chosen").
  `OnboardingView`:

```swift
        case .clipboard:
            OnboardingCard {
                NoteRow("It stays in memory, never leaves your Mac, and is gone when Ember quits. Passwords marked as secret are never kept.")
            }
```
```swift
        case .clipboard:
            Button("Not Now") { settings.clipboardOn = false; moveOn() }
            Button("Turn On") { settings.clipboardOn = true; moveOn() }
                .modifier(MainButton())
```

- [x] **Step 3: README.** After File shelf:

```markdown
- **Clipboard history**: the last 50 texts you copied, in a tab with a search; click one to
  copy it again. Off until you turn it on.
```
  Under Privacy:
```markdown
Clipboard history, if you turn it on, stays in memory: it is never written to disk or sent
anywhere, and it is gone when Ember quits. Copies marked as secret, as password managers do,
are not read.
```

- [x] **Step 4: Release notes**, a New section above Fixed:

```markdown
## New

- **Clipboard history:** a new tab with the last 50 texts you copied. Click one to copy it
  again, or search for it. It is off until you turn it on in Settings → Clipboard. The list
  stays in memory only and is gone when Ember quits; passwords marked as secret are never
  kept.
```

- [x] **Step 5: Run TEST and BUILD.** All pass, no warnings.

**So far (2026-12-24):** Tasks 1 to 4 are built; 739 tests pass (712 before), Debug and Release
build without warnings. A search over 50 ordinary texts takes about 4 ms a letter, over 50
texts of almost 1 MB 0.2 s. An order saved before Keep awake existed now gets the Clipboard on
the right and Keep awake on the left. Checked by the user on
macOS 26 the same day: "all good".

- [x] **Step 6: The user checks by hand** (Run from Xcode, macOS 26):
  1. Settings → Clipboard → on. The tab shows right of the notch; the panel is as wide as
     before. What was on the clipboard is its first row.
  2. Copy from a browser, Notes, Terminal: newest first. Copy a file in Finder, take a
     picture to the clipboard (⌃⇧⌘4), copy a password from the Passwords app (and from a
     password manager, if there is one): none shows.
  3. Copy bold, coloured text, click its row, paste in Notes: plain.
  4. Click a row: ✓, nothing moves; close and open: it is first. × and Clear all; ⌘V still
     pastes the last copy.
  5. **The search:** put the cursor in a Notes note, open the panel, click Search, type; the
     letters land in the search, not in Notes. The pointer leaves: the panel stays. Then each
     of: click a row, Esc, a click in Notes. After each, without a click, ⌘V must paste in
     Notes. ⌘A and ⌘V work inside the search too. The pill must not flicker.
  6. The same with the panel opened by ⌃⌥N, and with the tabs in the Sidebar.
  7. Settings → About → Show Welcome Again: the Clipboard page, Not Now, Turn On.
  8. Turn it off: the tab goes; on again: only the current copy is there.

- [x] **Step 7: Checkpoint and commit**, together with Tasks 4b and 4c (the global checkpoint: roadmap, features,
  architecture, the spec as built, docs/specs/settings.md and onboarding.md, decisions).

---

### Task 4b: A colour for Clipboard and Keep awake, and how many texts

Asked by the user 2026-12-24, after checking Tasks 1 to 4 by hand ("all good").

**Files:** `Ember/Settings/FeatureColor.swift`, `AppSettings.swift`, `SettingsSearch.swift`,
`ClipboardPage.swift`, `KeepAwakePage.swift`, `GlowColorRow.swift`, `Ember/Panel/PanelTabs.swift`,
`PanelView.swift`, `Ember/KeepAwake/KeepAwakePanelView.swift`, `Ember/Clipboard/ClipboardItems.swift`,
`ClipboardModel.swift`, `Ember/AppDelegate+Settings.swift`, and their tests.

- [x] **Tests first:** each tab glows in its chosen colour or the pill's; each page's Reset
  forgets its colour; the limit is 50 until chosen, saved, back to 50 for an unknown number; a
  smaller limit drops the oldest at once and holds after Clear all; the search finds all three.
- [x] **Code:** `FeatureColor.clipboard` and `.keepAwake` (nil is the glow colour), through
  `PanelTabColors`; Keep awake's ring uses the same colour. `ClipboardList.limits`
  (10, 25, 50, 100, 200) and `limit`; `AppSettings.clipboardLimit`, handed to
  `ClipboardModel.limit` by `applySettings()`.
- [x] Release notes (Improved: Keep awake's colour), README, specs.
- [x] **The user checks by hand:** both Colour rows change the open tab's glow (and Keep awake's
  ring); the first circle follows the Glow page; Keep the last 10 shortens a longer list at once.

---

### Task 4c: How many items, beside Clear all

Asked by the user 2026-12-24, for Clipboard (between the search and Clear all) and Shelf.

**Files:** `Ember/Panel/PanelButtons.swift` (`PanelCount`), `Ember/Clipboard/ClipboardPanelView.swift`,
`Ember/Shelf/ShelfPanelView.swift`, `EmberTests/PanelLayoutTests.swift`; the website's File shelf
card: `site/index.html`, `site/cards.css`, `site/tests/shelf-scene.test.mjs`.

- [x] **Tests first:** VoiceOver's words ("1 item", "12 items"); the card's number is its files'.
- [x] **Code**, release notes (Improved: Shelf), specs.
- [x] **The user checks by hand:** the number follows copies, ×, drops and Clear all.

---

### Task 5: The older macOS versions, Apple's question, the cost

- [x] **Step 1: macOS 14 and 15 VMs** (with the user): a test DMG under a new name in the
  shared folder; steps 1, 3, 4 and 5 above in each.
- [x] **Step 2: Apple's clipboard question** (macOS 15.4+; the results are in the spec, "Risks
  to check first"), with the user's yes: turn on the
  preview for Ember with
  `defaults write ~/Library/Preferences/io.github.shajiyev.Ember EnablePasteboardPrivacyDeveloperPreview -bool yes`
  (the full path: Ember is not sandboxed, and the bare name can reach an old container),
  start Ember, copy twice. Write down when macOS asks, and whether looking at the change count
  or the types asks too. Turn it off again (`defaults delete` the same key, then `tccutil reset
  Pasteboard io.github.shajiyev.Ember`).
- [x] **Step 2b: If macOS asks** (the user's choice: once, when it is turned on).
  `ClipboardAccess.needsPermission` (`accessBehavior` is Ask or always deny), `ClipboardPermission`
  (the words, the way to System Settings), `ClipboardModel.needsPermission` (nothing is read
  until allowed; no second question while one is open). Shown in the tab, Settings → Clipboard
  and the welcome's page. Tests first, built.
- [x] **Step 2c: After the user's first try** (2026-12-25): macOS offered Quit & Reopen, which lost
  the welcome and opened the installed Ember, not Xcode's. A pop-up after macOS's question now
  leads to System Settings, and the welcome goes on after a restart
  (`welcomeWaitsForClipboard`). Such a check belongs in a VM, with only one Ember: `clip.sh` and
  `clip-end.sh` in the shared folder, with `ember-clipboard-a.dmg`. There (macOS 15.6.1) the
  question, the pop-up and System Settings worked, but the welcome did not come back: quitting
  closes the window too, which counted as finishing it. Fixed (`OnboardingWindow.isQuitting`),
  and checked by the user there with `clip-b.sh`: it works.
- [x] **Step 3: CPU** (with the user's yes): the Release build, Clipboard on, nothing copied,
  Ember's CPU time over 20 s, twice, against Clipboard off. Into docs/performance.md.
- [x] **Step 3b: The tab's place** (the user, 2026-12-25): last on the left by default, not on the
  right (`TabArrangement.standard`).
- [x] **Step 4: Checkpoint and commit.** #16 is done in docs/features.md. At the release, the
  website's Soon tag on Clipboard history goes.
- [x] **Step 5: The update from 1.1.3** (the user's ask, 2026-12-25), in the macOS 15 VM: the real
  1.1.3 updates itself to a practice 1.2 that only the VM offers (`update-a.sh` in the shared
  folder). First run: the update, the settings and the tabs were fine, but nothing showed the
  Clipboard, and with a saved order its tab would have gone right of the notch. Now its page opens
  once after the update (`AppSettings.offersClipboard`) and a new tab always joins the left; 755
  app tests. Second run (`update-c.sh`,
  2026-12-25): the page opened by itself. macOS asked nothing, as for users today: the script
  switches Apple's preview off.
- [x] **Step 6: Without the way to System Settings** (the user, 2026-12-25). Steps 2b and 2c are
  taken out again: `needsPermission`, `ClipboardPermission`, the pop-up, the row in Settings, the
  note in the tab, and going on after Quit & Reopen. No macOS we know of asks. The page after an
  update stays. 751 app tests.
