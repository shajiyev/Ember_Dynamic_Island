import Testing
@testable import Ember

struct TabArrangementTests {
    private let standard = TabArrangement.standard

    @Test func everyTabStartsOnTheLeftTheClipboardNextToTheNotch() {
        #expect(standard.left == [.music, .shelf, .timer, .calendar, .keepAwake, .clipboard])
        #expect(standard.right.isEmpty)
        #expect(standard.all == standard.left)
    }

    /// Reset to Defaults saves the standard order too, so 1.1.3 can have left it saved.
    @Test func anArrangementSavedBeforeTheClipboardGetsItNextToTheNotchToo() {
        #expect(TabArrangement(left: ["music", "shelf", "timer", "calendar", "keepAwake"], right: []) == standard)
        let own = TabArrangement(left: ["shelf", "music", "timer"], right: ["calendar", "keepAwake"])
        #expect(own.left == [.shelf, .music, .timer, .clipboard])
        #expect(own.right == [.calendar, .keepAwake])
    }

    @Test func aTabMovesBeforeAnotherOnItsSide() {
        #expect(standard.moving(.calendar, to: .left, before: .music).left == [.calendar, .music, .shelf, .timer, .keepAwake, .clipboard])
    }

    @Test func aTabMovesToTheEndOfItsSide() {
        #expect(standard.moving(.music, to: .left, before: nil).left == [.shelf, .timer, .calendar, .keepAwake, .clipboard, .music])
    }

    @Test func aTabMovesAcrossTheNotch() {
        let moved = standard.moving(.music, to: .right, before: nil)
        #expect(moved.left == [.shelf, .timer, .calendar, .keepAwake, .clipboard])
        #expect(moved.right == [.music])
        #expect(moved.side(of: .music) == .right)
        #expect(moved.all == [.shelf, .timer, .calendar, .keepAwake, .clipboard, .music])
    }

    @Test func aTabMovesBeforeOneOnTheOtherSide() {
        let split = TabArrangement(left: ["music", "shelf", "clipboard"], right: ["timer", "calendar"])
        #expect(split.moving(.music, to: .right, before: .calendar).right == [.timer, .music, .calendar])
    }

    @Test func movingATabBeforeItselfChangesNothing() {
        #expect(standard.moving(.shelf, to: .left, before: .shelf) == standard)
    }

    @Test func readingDropsUnknownNamesAndRepeats() {
        let read = TabArrangement(left: ["music", "radio", "music"], right: ["shelf", "timer", "calendar", "shelf"])
        #expect(read.left == [.music, .keepAwake, .clipboard])
        #expect(read.right == [.shelf, .timer, .calendar])
    }

    @Test func nothingSavedGivesTheStandardArrangement() {
        #expect(TabArrangement(left: [], right: []) == standard)
    }

    @Test func missingTabsGoToTheEndOfTheLeftInTheUsualOrder() {
        #expect(TabArrangement(left: ["music", "shelf", "timer"], right: []) == standard)
        let full = TabArrangement(left: [], right: ["music", "shelf"])
        #expect(full.left == [.timer, .calendar, .keepAwake, .clipboard])
        #expect(full.right == [.music, .shelf])
    }
}

struct RailArrangementTests {
    @Test func everyTabStartsInTheUsualOrder() {
        #expect(RailArrangement.standard.tabs == [.music, .shelf, .clipboard, .timer, .calendar, .keepAwake])
        #expect(RailArrangement(saved: []) == .standard)
    }

    @Test func readingDropsUnknownNamesAndRepeatsAndAddsMissingTabsAtTheEnd() {
        let read = RailArrangement(saved: ["timer", "radio", "timer", "music"])
        #expect(read.tabs == [.timer, .music, .shelf, .clipboard, .calendar, .keepAwake])
    }

    @Test func aTabMovesBeforeAnother() {
        #expect(RailArrangement.standard.moving(.keepAwake, before: .music).tabs
                == [.keepAwake, .music, .shelf, .clipboard, .timer, .calendar])
    }

    @Test func anOrderSavedBeforeTheClipboardGetsItAtTheEnd() {
        let read = RailArrangement(saved: ["timer", "music", "shelf", "calendar", "keepAwake"])
        #expect(read.tabs == [.timer, .music, .shelf, .calendar, .keepAwake, .clipboard])
    }

    @Test func aTabMovesToTheEnd() {
        #expect(RailArrangement.standard.moving(.music, before: nil).tabs
                == [.shelf, .clipboard, .timer, .calendar, .keepAwake, .music])
    }

    @Test func movingATabBeforeItselfChangesNothing() {
        #expect(RailArrangement.standard.moving(.timer, before: .timer) == .standard)
    }
}
