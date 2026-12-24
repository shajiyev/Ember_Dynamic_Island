import CoreGraphics
import Testing
@testable import Ember

struct TabPlacementTests {
    @Test func theTabsSitInTheTopRowOrTheSidebar() {
        #expect(TabPlacement.allCases == [.topRow, .sidebar])
        #expect(TabPlacement.allCases.map(\.title) == ["Top row", "Sidebar"])
    }

    @Test func theRailWidensThePanelSoTheContentKeepsItsRoom() {
        #expect(RailLayout.contentLeading == 74)
        #expect(RailLayout.panelRoom == RailLayout.contentLeading - PanelLayout.contentInset)
        #expect(RailLayout.panelRoom == 42)
    }

    @Test func theTabsNameHasTheRoomBetweenTheContentsEdgeAndTheNotch() {
        // Compact at 460 pt with the rail: 502 pt on a 185 pt notch.
        #expect(RailLayout.nameRoom(panelWidth: 502, notchWidth: 185) == 81.5)
        #expect(RailLayout.nameRoom(panelWidth: 200, notchWidth: 185) == 0)
    }

    @Test func theRailHasRoomForTheTabsBetweenItsPadding() {
        #expect(RailLayout.tabRoom(panelHeight: PanelLayout.height) == 161)
    }

    @Test func sixTabsKeepTheWidestGaps() {
        #expect(RailLayout.tabSpacing(count: 6, panelHeight: PanelLayout.height) == 4)
        #expect(RailLayout.tabSpacing(count: 1, panelHeight: PanelLayout.height) == 4)
    }

    @Test func moreTabsSitCloserTogether() {
        // The rail holds 7 at this height; 8 no longer fit and touch.
        #expect(RailLayout.tabSpacing(count: 7, panelHeight: PanelLayout.height) == CGFloat(161 - 154) / 6)
        #expect(RailLayout.tabSpacing(count: 8, panelHeight: PanelLayout.height) == 0)
    }

    @Test func theNameSitsLevelWithTheFirstTab() {
        #expect(RailLayout.firstTabCenter == 23)
    }
}
