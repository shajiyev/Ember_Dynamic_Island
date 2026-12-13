import CoreGraphics
import Testing
@testable import Ember

struct NotchGeometryTests {
    // A 14" MacBook Pro: 1512 × 982 points with a 185 × 32 notch.
    // Only the sizes of the two side areas are used, never their positions.
    private let builtIn = CGRect(x: 0, y: 0, width: 1512, height: 982)
    private let left = CGRect(x: 0, y: 950, width: 663, height: 32)
    private let right = CGRect(x: 848, y: 950, width: 664, height: 32)

    private func geometry(screenFrame: CGRect? = nil, openSize: CGSize = CGSize(width: 620, height: 200)) throws -> NotchGeometry {
        try #require(NotchGeometry(screenFrame: screenFrame ?? builtIn, topLeftArea: left, topRightArea: right,
                                   openSize: openSize))
    }

    @Test func findsTheNotchOnA14InchScreen() throws {
        #expect(try geometry().notchRect == CGRect(x: 663.5, y: 950, width: 185, height: 32))
    }

    @Test func centresTheNotchOnTheScreenThoughTheSideAreasDifferByAPoint() throws {
        // macOS reports 663 points left of the notch and 664 right of it; the physical notch
        // is centred, so the reported edges would put the pill half a point to the left.
        #expect(try geometry().notchRect.midX == builtIn.midX)
    }

    @Test func screenWithoutANotchHasNoGeometry() {
        let external = CGRect(x: 0, y: 0, width: 2512, height: 1413)
        #expect(NotchGeometry(screenFrame: external, topLeftArea: nil, topRightArea: nil,
                              openSize: CGSize(width: 620, height: 200)) == nil)
    }

    @Test func sideAreasThatLeaveNoGapMeanNoNotch() {
        let half = CGRect(x: 0, y: 950, width: 756, height: 32)
        #expect(NotchGeometry(screenFrame: builtIn, topLeftArea: half, topRightArea: half,
                              openSize: CGSize(width: 620, height: 200)) == nil)
    }

    @Test func builtInScreenBesideAnExternalMainDisplayKeepsItsOffset() throws {
        // The built-in screen sits to the right of a 2512-point-wide main display, lower down.
        let frame = CGRect(x: 2512, y: -200, width: 1512, height: 982)
        #expect(try geometry(screenFrame: frame).notchRect == CGRect(x: 3175.5, y: 750, width: 185, height: 32))
    }

    @Test func restFillsTheNotchAsReported() throws {
        #expect(try geometry().rect(for: .rest) == CGRect(x: 663.5, y: 950, width: 185, height: 32))
    }

    @Test func activeAddsAWingOnEachSideAtTheNotchHeight() throws {
        #expect(try geometry().rect(for: .active) == CGRect(x: 615.5, y: 950, width: 281, height: 32))
    }

    @Test func openIsCentredOnTheNotchAndHangsFromTheTopOfTheScreen() throws {
        #expect(try geometry().rect(for: .open) == CGRect(x: 446, y: 782, width: 620, height: 200))
    }

    @Test func theOpenPanelTakesTheSizeItIsGiven() throws {
        let compact = try geometry(openSize: CGSize(width: 460, height: 200))
        #expect(compact.rect(for: .open) == CGRect(x: 526, y: 782, width: 460, height: 200))
        // The window holds the panel, its level strip and the glow margin.
        #expect(compact.windowFrame.width == 460 + 2 * PillMetrics.glowMargin)
    }

    @Test func windowCoversTheOpenPanelWithItsLevelStripPlusTheGlowMargin() throws {
        // Room for the taller strip, the song's (#42).
        #expect(try geometry().windowFrame == CGRect(x: 406, y: 698, width: 700, height: 284))
    }

    @Test func levelAddsAStripBelowRestAtTheNotchWidth() throws {
        #expect(try geometry().rect(for: .rest, stripHeight: PillMetrics.levelStripHeight) == CGRect(x: 663.5, y: 918, width: 185, height: 64))
    }

    @Test func levelAddsAStripBelowTheWings() throws {
        #expect(try geometry().rect(for: .active, stripHeight: PillMetrics.levelStripHeight) == CGRect(x: 615.5, y: 918, width: 281, height: 64))
    }

    @Test func levelAddsAStripBelowTheOpenPanel() throws {
        #expect(try geometry().rect(for: .open, stripHeight: PillMetrics.levelStripHeight) == CGRect(x: 446, y: 750, width: 620, height: 232))
    }

    @Test func theOpenPanelIsAtLeastWideEnoughForTheTopRowAndStaysCentred() throws {
        let geometry = try #require(NotchGeometry(screenFrame: builtIn, topLeftArea: left, topRightArea: right,
                                                  openSize: CGSize(width: 460, height: 184), openSideRoom: 154))
        let open = geometry.rect(for: .open)
        #expect(open.width == 493)
        #expect(open.midX == geometry.notchRect.midX)
        let roomy = try #require(NotchGeometry(screenFrame: builtIn, topLeftArea: left, topRightArea: right,
                                               openSize: CGSize(width: 620, height: 184), openSideRoom: 154))
        #expect(roomy.rect(for: .open).width == 620)
    }

    @Test func theSongsStripIsALineTallerThanTheLevels() throws {
        #expect(PillMetrics.songStripHeight == PillMetrics.levelStripHeight + 12)
        #expect(try geometry().rect(for: .active, stripHeight: PillMetrics.songStripHeight)
                == CGRect(x: 615.5, y: 906, width: 281, height: 76))
    }

    // A 2560 × 1440 monitor to the right of the 14" MacBook Pro, with a 24 pt menu bar.
    private let monitor = CGRect(x: 1512, y: 0, width: 2560, height: 1440)

    private func capsule(width: CGFloat = 130, openSideRoom: CGFloat = 0) -> NotchGeometry {
        NotchGeometry(capsuleOn: monitor, menuBarHeight: 24, width: width,
                      openSize: CGSize(width: 620, height: 200), openSideRoom: openSideRoom)
    }

    @Test func theCapsuleFloatsCentredInTheMenuBar() {
        let geometry = capsule()
        #expect(geometry.shape == .capsule)
        #expect(geometry.notchRect == CGRect(x: 2727, y: 1418, width: 130, height: 20))
        #expect(geometry.topGap == 2)
    }

    @Test func theCapsulesWidthIsHeldToItsRange() {
        #expect(capsule(width: 300).notchRect.width == 160)
        #expect(capsule(width: 50).notchRect.width == 100)
    }

    @Test func aLiveActivityWidensTheCapsuleTo200PointsOnly() {
        #expect(capsule().rect(for: .active) == CGRect(x: 2692, y: 1418, width: 200, height: 20))
    }

    @Test func thePanelGrowsDownFromTheCapsulesTop() {
        #expect(capsule().rect(for: .open) == CGRect(x: 2482, y: 1238, width: 620, height: 200))
        #expect(capsule(openSideRoom: 300).rect(for: .open).width == 730)
    }

    @Test func theCapsulesWindowReachesTheTopOfTheScreen() throws {
        #expect(capsule().windowFrame.maxY == monitor.maxY)
        #expect(try geometry().windowFrame.maxY == builtIn.maxY)
    }

    @Test func theNotchHasNoGap() throws {
        #expect(try geometry().shape == .notch)
        #expect(try geometry().topGap == 0)
    }

    @Test func aLevelShowsInsideOnlyACapsuleAtRest() throws {
        #expect(capsule().showsLevelInside(state: .rest))
        #expect(!capsule().showsLevelInside(state: .active))
        #expect(!capsule().showsLevelInside(state: .open))
        #expect(try !geometry().showsLevelInside(state: .rest))
    }

    @Test func aScreenGetsItsNotchOrElseACapsule() {
        let notched = ScreenInfo(id: 1, frame: builtIn, topLeftArea: left, topRightArea: right, menuBarHeight: 32)
        let plain = ScreenInfo(id: 2, frame: monitor, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)
        let size = CGSize(width: 620, height: 200)
        #expect(NotchGeometry.island(on: notched, openSize: size, openSideRoom: 0, capsuleWidth: 130).shape == .notch)
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 140).notchRect.width == 140)
    }
}
