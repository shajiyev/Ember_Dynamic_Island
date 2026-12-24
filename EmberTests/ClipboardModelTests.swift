import Foundation
import Testing
@testable import Ember

private final class FakeClipboard: ClipboardAccess {
    private(set) var changeCount = 1
    var types: Set<String> = []
    var needsPermission = false
    var reads = 0
    /// What happens while the text is read: macOS's question, waiting for its answer.
    var onRead: () -> Void = {}
    private var content: String?
    var text: String? {
        reads += 1
        onRead()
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

    @Test func onceMacOSAsksItStopsReadingUntilItIsAllowed() {
        let model = makeModel()
        clipboard.onRead = { [clipboard] in clipboard.needsPermission = true }   // the first question
        clipboard.copy("one")
        model.check()
        #expect(texts(model) == ["one"] && model.needsPermission)
        let reads = clipboard.reads
        clipboard.copy("two")
        model.check()
        #expect(clipboard.reads == reads)   // no second question
        clipboard.onRead = {}
        clipboard.needsPermission = false   // allowed in System Settings
        model.check()
        #expect(texts(model) == ["two", "one"] && !model.needsPermission)
        model.stop()
    }

    @Test func refusedItNeverReadsAndOffItNeedsNothing() {
        clipboard.needsPermission = true
        let model = makeModel(after: "one")
        #expect(model.needsPermission && clipboard.reads == 0)
        model.stop()
        #expect(!model.needsPermission)
    }

    @Test func aCopyMadeWhileMacOSAsksBringsNoSecondQuestion() {
        let model = makeModel()
        let reads = clipboard.reads
        clipboard.onRead = { [clipboard] in
            clipboard.onRead = {}
            clipboard.copy("two")
            model.check()   // the timer goes on while the question is open
            #expect(clipboard.reads == reads + 1)
        }
        clipboard.copy("one")
        model.check()
        model.check()
        #expect(texts(model).first == "two" && clipboard.reads == reads + 2)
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

    @Test func theLimitChosenHoldsAlsoAfterTheListWasEmptied() {
        let model = ClipboardModel(clipboard: clipboard)
        model.limit = 10
        model.start()
        model.clear()
        for number in 1...12 {
            clipboard.copy("\(number)")
            model.check()
        }
        #expect(model.list.items.count == 10)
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
