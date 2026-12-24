import Foundation
import SwiftUI
import Testing
@testable import Ember

struct PanelTabsTests {
    @Test func thePanelStartsOnMusic() {
        #expect(PanelSelection().tab == .music)
    }

    @Test func choosingATabTellsTheApp() {
        let selection = PanelSelection()
        var changes = 0
        selection.onChange = { changes += 1 }
        selection.tab = .timer
        #expect(changes == 1)
        #expect(selection.tab == .timer)
    }

    @Test func thePanelOpensOnTheTabOfWhatThePillShows() {
        let selection = PanelSelection()
        selection.tab = .timer
        selection.openingTab = .music   // the wings show the song
        selection.panelOpened()
        #expect(selection.tab == .music)
    }

    @Test func withNothingOnThePillThePanelOpensOnTheLastTab() {
        let selection = PanelSelection()
        selection.tab = .timer
        selection.openingTab = nil
        selection.panelOpened()
        #expect(selection.tab == .timer)
    }

    private let colours = PanelTabColors(song: .blue, timer: .orange, shelf: nil)

    @Test func theMusicTabGlowsInTheSongsColour() {
        #expect(PanelTab.music.glowColor(colours) == .blue)
        #expect(PanelTab.music.glowColor(PanelTabColors(song: nil, timer: .orange, shelf: nil)) == nil)   // the pill's own glow
    }

    @Test func theTimerTabGlowsInTheTimersColour() {
        #expect(PanelTab.timer.glowColor(colours) == .orange)
    }

    @Test func theCalendarTabKeepsThePillsGlow() {
        #expect(PanelTab.calendar.glowColor(colours) == nil)
    }

    @Test func theShelfTabGlowsInItsChosenColourOrThePills() {
        #expect(PanelTab.shelf.glowColor(colours) == nil)
        #expect(PanelTab.shelf.glowColor(PanelTabColors(song: nil, timer: .orange, shelf: .green)) == .green)
    }

    @Test func theChosenTabShowsWhileItIsOn() {
        let selection = PanelSelection()
        selection.tab = .timer
        #expect(selection.visibleTab(among: [.music, .timer, .calendar]) == .timer)
    }

    @Test func aTabThatIsOffGivesWayToTheFirstThatIsOn() {
        let selection = PanelSelection()
        selection.tab = .music
        #expect(selection.visibleTab(among: [.timer, .calendar]) == .timer)
    }

    @Test func withEveryTabOffNoTabShows() {
        #expect(PanelSelection().visibleTab(among: []) == nil)
    }

    private var allTabs: [PanelTab] { [.music, .shelf, .timer, .calendar] }
    private var now: Date { Date(timeIntervalSinceReferenceDate: 1_000) }

    @Test func afterADropThePanelShowsTheShelfUntilTheHoldEnds() {
        let selection = PanelSelection()
        selection.tab = .music
        selection.holdShelf(until: now.addingTimeInterval(5))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(4)) == .shelf)
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(6)) == .music)
    }

    @Test func theHoldOutranksTheTabOfWhatTheWingsShow() {
        let selection = PanelSelection()
        selection.tab = .timer
        selection.openingTab = .music   // a song in the wings
        selection.holdShelf(until: now.addingTimeInterval(5))
        selection.panelOpened()
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .shelf)
    }

    @Test func aHoldDoesNotChangeTheRememberedTab() {
        let selection = PanelSelection()
        selection.tab = .calendar
        selection.holdShelf(until: now.addingTimeInterval(5))
        #expect(selection.tab == .calendar)
    }

    @Test func choosingATabEndsTheHold() {
        let selection = PanelSelection()
        selection.holdShelf(until: now.addingTimeInterval(5))
        selection.holdShelfForDrag()
        selection.choose(.timer)
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .timer)
    }

    @Test func aDragShowsTheShelfUntilThePanelCloses() {
        let selection = PanelSelection()
        selection.tab = .music
        selection.holdShelfForDrag()
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(60)) == .shelf)
        selection.panelClosed(showing: .shelf, at: now)
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(60)) == .music)
    }

    @Test func thereIsNoHoldWhileTheShelfTabIsOff() {
        let selection = PanelSelection()
        selection.tab = .music
        selection.holdShelf(until: now.addingTimeInterval(5))
        #expect(selection.visibleTab(among: [.music, .timer], now: now.addingTimeInterval(1)) == .music)
    }

    @Test func aClosedPanelReopensOnTheSameTabDuringTheCooldown() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.tab = .calendar
        selection.panelClosed(showing: .calendar, at: now)
        selection.openingTab = .music   // a song started in the wings meanwhile
        selection.panelOpened(at: now.addingTimeInterval(3))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(3)) == .calendar)
    }

    @Test func afterTheCooldownTheWingsTabWinsAgain() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.tab = .calendar
        selection.panelClosed(showing: .calendar, at: now)
        selection.openingTab = .music
        selection.panelOpened(at: now.addingTimeInterval(6))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(6)) == .music)
    }

    @Test func aFreshDropOutranksTheLastTab() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.panelClosed(showing: .timer, at: now)
        selection.holdShelf(until: now.addingTimeInterval(5))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .shelf)
    }

    @Test func aDragThatLeftKeepsTheTabFromBeforeAsTheLastTab() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.tab = .timer
        selection.holdShelfForDrag()
        selection.panelClosed(showing: .shelf, at: now)
        selection.openingTab = .music
        selection.panelOpened(at: now.addingTimeInterval(1))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .timer)
    }

    @Test func aChosenDefaultTabOpensWhateverTheWingsShowAndWhicheverTabWasLast() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.defaultTab = .calendar
        selection.tab = .timer
        selection.panelClosed(showing: .timer, at: now)
        selection.openingTab = .music   // a song in the wings
        selection.panelOpened(at: now.addingTimeInterval(1))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .calendar)
    }

    @Test func anAlertOpensItsTabOnceOverTheDefaultTab() {
        let selection = PanelSelection()
        selection.defaultTab = .calendar
        selection.alertTab = .timer   // Time's up was just seen
        selection.panelOpened(at: now)
        #expect(selection.visibleTab(among: allTabs, now: now) == .timer)
        selection.panelClosed(showing: .timer, at: now)
        selection.panelOpened(at: now.addingTimeInterval(60))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(60)) == .calendar)
    }

    @Test func anAlertOutranksTheLastTab() {
        let selection = PanelSelection()
        selection.returnCooldown = 5
        selection.tab = .music
        selection.panelClosed(showing: .music, at: now)
        selection.alertTab = .calendar   // a calendar heads-up
        selection.panelOpened(at: now.addingTimeInterval(1))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .calendar)
    }

    @Test func aFreshDropOutranksTheDefaultTab() {
        let selection = PanelSelection()
        selection.defaultTab = .calendar
        selection.holdShelf(until: now.addingTimeInterval(5))
        selection.panelOpened(at: now.addingTimeInterval(1))
        #expect(selection.visibleTab(among: allTabs, now: now.addingTimeInterval(1)) == .shelf)
    }

    @Test func aDefaultTabThatIsOffGivesWayToTheFirstThatIsOn() {
        let selection = PanelSelection()
        selection.defaultTab = .calendar
        selection.panelOpened(at: now)
        #expect(selection.visibleTab(among: [.music, .timer], now: now) == .music)
    }
}

struct TopRowLayoutTests {
    /// The panel's narrowest width beside a notch 185 pt wide, a 14" or 16" MacBook Pro's at
    /// the default scaling; 220 with the display set to More Space.
    func minimumWidth(left: Int, right: Int = 0, battery: Bool = true, notch: CGFloat = 185) -> CGFloat {
        notch + 2 * TopRowLayout.sideRoom(left: left, right: right, showsBattery: battery)
    }

    @Test func keepAwakesCupAsAPopUpTakesOneTabsRoomOnTheRight() {
        let without = TopRowLayout.sideRoom(left: 0, right: 0, showsBattery: true)
        let with = TopRowLayout.sideRoom(left: 0, right: 0, showsBattery: true, showsKeepAwake: true)
        #expect(with - without == PanelTabLook.tabWidth)
    }

    @Test func onACapsuleTheRowStartsFurtherInClearOfThePanelsRoundCorners() {
        // The capsule's panel is laid out 460 wide over a 422 black body with 22 pt corners:
        // 6 pt more inset keeps the first tab and the gear off the corners' curve (the user,
        // 2026-12-16).
        #expect(TopRowLayout.capsuleRowInset == TopRowLayout.rowInset + 6)
    }

    @Test func theMinimumFollowsTheFullerSide() {
        #expect(minimumWidth(left: 4) == 415)
        #expect(minimumWidth(left: 5) == 459)
        #expect(minimumWidth(left: 5, right: 3) == 499)
        #expect(minimumWidth(left: 5, notch: 220) == 494)
        #expect(minimumWidth(left: 0, right: 0, battery: false) < 460)
    }

    @Test func everyTabInItsUsualPlaceFitsTheCompactPanel() {
        let standard = TabArrangement.standard
        #expect(minimumWidth(left: standard.left.count, right: standard.right.count) <= PanelLayout.defaultWidth)
    }

    @Test func fourTabsOnTheLeftFitTheNarrowestPanel() {
        #expect(minimumWidth(left: 4, right: 2, battery: false) <= PanelLayout.widthRange.lowerBound)
    }

    @Test func aRowIsAsWideAsTheRoomCountedForIt() {
        for tabs in [[PanelTab.music], [.music, .shelf, .timer, .calendar, .keepAwake, .clipboard]] {
            let row = NSHostingView(rootView: PanelTabRow(tabs: tabs, selection: .constant(.music)))
            #expect(row.fittingSize.width == CGFloat(tabs.count) * PanelTabLook.tabWidth)
        }
    }

    @Test func theIconsAre13PointsAndATabHasThreePointsEachSide() {
        #expect(PanelTabLook.symbolSize == 13)
        #expect(PanelTabLook.tabWidth == 22)
    }

    @Test func theClipboardTabGlowsInItsChosenColourOrThePills() {
        #expect(PanelTab.clipboard.title == "Clipboard" && PanelTab.clipboard.symbolName == "clipboard")
        #expect(PanelTab.clipboard.glowColor(PanelTabColors(song: .red, timer: .orange, shelf: .blue)) == nil)
        #expect(PanelTab.clipboard.glowColor(PanelTabColors(timer: .orange, clipboard: .green)) == .green)
    }

    @Test func keepAwakeIsATabWithAFilledCupWhileOnThatGlowsInItsChosenColourOrThePills() {
        #expect(PanelTab.keepAwake.title == "Keep awake")
        #expect(PanelTab.keepAwake.symbolName == "cup.and.saucer")
        #expect(PanelTab.keepAwake.activeSymbolName == "cup.and.saucer.fill")
        #expect(PanelTab.music.activeSymbolName == PanelTab.music.symbolName)
        #expect(PanelTab.keepAwake.glowColor(PanelTabColors(song: .red, timer: .orange, shelf: .blue)) == nil)
        #expect(PanelTab.keepAwake.glowColor(PanelTabColors(timer: .orange, keepAwake: .green)) == .green)
    }
}

/// The tabs' icons as they are drawn.
struct PanelTabIconTests {
    /// How far the drawing reaches above and below the middle of its frame, and its width, in points.
    private func reach(of tab: PanelTab, isActive: Bool) throws -> (above: CGFloat, below: CGFloat, width: CGFloat) {
        let points = 30, scale = 10, side = points * scale
        let renderer = ImageRenderer(content: PanelTabIcon(tab: tab, isActive: isActive)
            .foregroundStyle(.white)
            .frame(width: CGFloat(points), height: CGFloat(points))
            .background(.black))
        renderer.scale = CGFloat(scale)
        var pixels = [UInt8](repeating: 0, count: side * side)
        let context = try #require(CGContext(data: &pixels, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side,
                                             space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue))
        context.draw(try #require(renderer.cgImage), in: CGRect(x: 0, y: 0, width: side, height: side))
        context.flush()
        let drawn = (0..<side).filter { row in pixels[row * side..<(row + 1) * side].contains { $0 > 100 } }
        let middle = CGFloat(side) / 2, top = CGFloat(try #require(drawn.first)), bottom = CGFloat(try #require(drawn.last)) + 1
        let columns = (0..<side).filter { column in (0..<side).contains { pixels[$0 * side + column] > 100 } }
        let width = CGFloat(try #require(columns.last) - (try #require(columns.first)) + 1)
        return ((middle - top) / CGFloat(scale), (bottom - middle) / CGFloat(scale), width / CGFloat(scale))
    }

    @Test(arguments: PanelTab.allCases, [false, true])
    func noneStandsOutAboveOrBelowTheOthers(tab: PanelTab, isActive: Bool) throws {
        let reach = try reach(of: tab, isActive: isActive)
        #expect((5.5...7).contains(reach.above) && (5.5...7).contains(reach.below), "\(tab): \(reach)")
    }

    /// Shortened, not shrunk: Apple's clipboard is 11 pt wide at 13 pt.
    @Test func theClipboardKeepsItsFullSize() throws {
        #expect((10.8...11.2).contains(try reach(of: .clipboard, isActive: false).width))
    }
}
