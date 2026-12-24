import Foundation
import Testing
@testable import Ember

/// An update found by the daily check, waiting in the notch for the user's choice.
struct UpdateNoticeTests {
    @Test func aChoiceIsAnsweredOnceAndEndsTheNotice() {
        let notice = UpdateNotice()
        var answers: [UpdateNotice.Answer] = []
        notice.wait(version: "1.1.3") { answers.append($0) }
        #expect(notice.version == "1.1.3")
        notice.choose(.later)
        notice.choose(.skip)
        #expect(answers == [.later])
        #expect(notice.version == nil)
    }

    /// Update only opens Sparkle's window, which can be closed by accident.
    @Test func updateKeepsTheNoticeUntilARealChoice() {
        let notice = UpdateNotice()
        var answers: [UpdateNotice.Answer] = []
        notice.wait(version: "1.1.3") { answers.append($0) }
        notice.choose(.update)
        #expect(notice.version == "1.1.3")
        notice.choose(.update)
        notice.choose(.later)
        #expect(answers == [.update, .update, .later])
        #expect(notice.version == nil)
    }

    @Test func theNoticeIsGoneWhenLaterOrSkipArrives() {
        for choice in [UpdateNotice.Answer.later, .skip] {
            let notice = UpdateNotice()
            var versionAtAnswer: String? = "not answered"
            notice.wait(version: "1.1.3") { [notice] _ in versionAtAnswer = notice.version }
            notice.choose(choice)
            #expect(versionAtAnswer == nil)
        }
    }

    @Test func aWithdrawnNoticeAnswersNothing() {
        let notice = UpdateNotice()
        var answers: [UpdateNotice.Answer] = []
        notice.wait(version: "1.1.3") { answers.append($0) }
        notice.withdraw()
        notice.choose(.update)
        #expect(notice.version == nil)
        #expect(answers.isEmpty)
    }

    @Test func theAppHearsOfEveryChange() {
        let notice = UpdateNotice()
        var seen: [String?] = []
        notice.onChange = { [notice] in seen.append(notice.version) }
        notice.wait(version: "1.1.3") { _ in }
        notice.choose(.later)
        #expect(seen == ["1.1.3", nil])
    }

    @Test func theWingsShowTheVersionUntilTheUserChooses() {
        let activity = UpdateLook.activity(version: "1.1.3")
        #expect(activity.text == "1.1.3")
        #expect(activity.symbolColor == UpdateLook.color)
        #expect(activity.glowColor == UpdateLook.color)
        #expect(activity.duration == nil)
        #expect(!activity.endsWhenSeen)
    }

    // The panel

    private func openedOnUpdate() -> PanelSelection {
        let selection = PanelSelection()
        selection.opensOnUpdate = true
        selection.panelOpened()
        return selection
    }

    @Test func thePanelOpensOnTheCardEveryTimeWhileTheNoticeWaits() {
        let selection = openedOnUpdate()
        #expect(selection.showsUpdate)
        selection.panelClosed(showing: nil)
        #expect(!selection.showsUpdate)
        selection.panelOpened()
        #expect(selection.showsUpdate)
    }

    @Test func withoutANoticeThePanelOpensOnItsTabs() {
        let selection = PanelSelection()
        selection.panelOpened()
        #expect(!selection.showsUpdate)
    }

    @Test func aPickedTabAFileDragOrAnAnswerTakesTheCardAway() {
        let picked = openedOnUpdate()
        picked.choose(.timer)
        #expect(!picked.showsUpdate)
        #expect(picked.tab == .timer)
        let dragged = openedOnUpdate()
        dragged.holdShelfForDrag()
        #expect(!dragged.showsUpdate)
        let answered = openedOnUpdate()
        answered.opensOnUpdate = false
        #expect(!answered.showsUpdate)
    }

    @Test func anAlertAFileDragAndAFreshDropComeBeforeTheCard() {
        let headsUp = PanelSelection()
        headsUp.opensOnUpdate = true
        headsUp.alertTab = .calendar
        headsUp.panelOpened()
        #expect(!headsUp.showsUpdate)
        #expect(headsUp.tab == .calendar)
        let drag = PanelSelection()
        drag.opensOnUpdate = true
        drag.holdShelfForDrag()
        drag.panelOpened()
        #expect(!drag.showsUpdate)
        let now = Date.now
        let drop = PanelSelection()
        drop.opensOnUpdate = true
        drop.holdShelf(until: now.addingTimeInterval(5))
        drop.panelOpened(at: now)
        #expect(!drop.showsUpdate)
        drop.panelOpened(at: now.addingTimeInterval(6))
        #expect(drop.showsUpdate)
    }
}
