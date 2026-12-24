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

    private func capsule(width: CGFloat = 60, menuBarHeight: CGFloat = 24, openSideRoom: CGFloat = 0) -> NotchGeometry {
        NotchGeometry(capsuleOn: monitor, menuBarHeight: menuBarHeight, width: width,
                      openSize: CGSize(width: 620, height: 200), openSideRoom: openSideRoom)
    }

    @Test func theCapsuleFloatsCentredInTheMenuBar() {
        let geometry = capsule()
        #expect(geometry.shape == .capsule)
        #expect(geometry.notchRect == CGRect(x: 2762, y: 1420, width: 60, height: 16))
        #expect(geometry.topGap == 4)
    }

    @Test func theCapsuleIsTwoThirdsOfAnyMenuBarsHeight() {
        // A 30 pt menu bar, as on some monitors: a 20 pt capsule with 5 pt above and below.
        let geometry = capsule(menuBarHeight: 30)
        #expect(geometry.notchRect == CGRect(x: 2762, y: 1415, width: 60, height: 20))
        #expect(geometry.topGap == 5)
    }

    @Test func theCapsulesWidthIsHeldToItsRange() {
        #expect(capsule(width: 300).notchRect.width == 80)
        #expect(capsule(width: 10).notchRect.width == 30)
    }

    @Test func aLiveActivityWidensTheCapsuleTo200PointsAndMakesItALittleTaller() {
        // 73% of the menu bar's height, centred on the resting capsule: 18 pt in a 24 pt
        // menu bar (16 at rest), 22 pt in a 30 pt one (20 at rest).
        #expect(capsule().rect(for: .active) == CGRect(x: 2692, y: 1419, width: 200, height: 18))
        #expect(capsule(menuBarHeight: 30).rect(for: .active) == CGRect(x: 2692, y: 1414, width: 200, height: 22))
    }

    @Test func thePanelGrowsDownFromTheCapsulesTopAsWideAsTheNotchPanelsBlack() throws {
        // The notch's panel flares 19 pt out at each top corner, so its black body is 38 pt
        // narrower than its frame; the capsule's panel is that body, and its content is laid
        // out on the full width, 19 pt past each side, so everything sits as on the notch.
        #expect(capsule().rect(for: .open) == CGRect(x: 2501, y: 1236, width: 582, height: 200))
        #expect(capsule().panelOverhang == 19)
        #expect(capsule(openSideRoom: 300).openSize.width == 660)
        #expect(capsule(openSideRoom: 300).rect(for: .open).width == 622)
        #expect(try geometry().panelOverhang == 0)
    }

    @Test func eachStateIsDrawnItsOwnDistanceBelowTheTopOfTheScreen() throws {
        // A 30 pt menu bar: the resting capsule 5 pt down, the taller activity 4 pt, so it
        // grows up and down alike and stays inside the menu bar; the panel from the capsule's top.
        let geometry = capsule(menuBarHeight: 30)
        #expect(geometry.topInset(for: .rest) == 5)
        #expect(geometry.topInset(for: .active) == 4)
        #expect(geometry.topInset(for: .open) == 5)
        #expect(geometry.rect(for: .active).minY >= monitor.maxY - 30)
        #expect(try self.geometry().topInset(for: .active) == 0)
    }

    @Test func theCapsulesWindowReachesTheTopOfTheScreen() throws {
        #expect(capsule().windowFrame.maxY == monitor.maxY)
        #expect(try geometry().windowFrame.maxY == builtIn.maxY)
    }

    @Test func theNotchHasNoGap() throws {
        #expect(try geometry().shape == .notch)
        #expect(try geometry().topGap == 0)
    }

    @Test func theAreaThatRevealsAHiddenCapsuleIsHalfTheScreenWideAtTheVeryTop() throws {
        // From the middle of the screen's left half to the middle of its right half; 3 pt
        // tall while hidden, down to the capsule's top once out (no gap to cross).
        // It reaches 1 pt above the screen: a pointer flicked up rests on the top edge
        // (y == maxY), which a rectangle ending there does not contain.
        let island = capsule()
        let hidden = island.revealArea(isOut: false)
        #expect(hidden == CGRect(x: monitor.midX - monitor.width / 4, y: monitor.maxY - 3, width: monitor.width / 2, height: 4))
        #expect(hidden.contains(CGPoint(x: monitor.midX, y: monitor.maxY)))
        #expect(island.revealArea(isOut: true).contains(CGPoint(x: monitor.midX, y: monitor.maxY)))
        #expect(hidden.contains(CGPoint(x: monitor.midX - monitor.width / 4 + 1, y: monitor.maxY - 1)))
        #expect(!hidden.contains(CGPoint(x: monitor.midX, y: monitor.maxY - 4)))
        let out = island.revealArea(isOut: true)
        #expect(out.minY == island.notchRect.maxY - 1)
        #expect(out.maxY == monitor.maxY + 1)
        #expect(try geometry().revealArea(isOut: false) == .zero)
    }

    @Test func aStripBelowANarrowDrawnNotchWidensItTo185Points() {
        // A resting notch's strip is as wide as the notch; under 185 pt the volume bar has
        // too little room, so the strip widens a narrower drawn notch while it shows.
        let plain = ScreenInfo(id: 2, frame: monitor, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)
        let size = CGSize(width: 620, height: 200)
        func drawn(_ width: CGFloat) -> NotchGeometry {
            NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 80,
                                 drawnShape: .notch, drawnNotchWidth: width)
        }
        #expect(drawn(125).rect(for: .rest, stripHeight: 32) == CGRect(x: monitor.midX - 92.5, y: monitor.maxY - 56, width: 185, height: 56))
        #expect(drawn(125).rect(for: .rest).width == 125)
        #expect(drawn(205).rect(for: .rest, stripHeight: 32).width == 205)
    }

    @Test func aSteadyActivityMakesTheCapsuleNarrowerWhileNoStripShows() throws {
        // Music playing, a timer running or an update waiting: 96 pt, centred, as tall as any
        // activity's (120 until 2026-12-25: the middle still looked empty).
        // An alert, or a level or song strip below, keeps the 200 (the user's request,
        // 2026-12-16: no notch in between, so a steady activity needs less room).
        #expect(capsule().rect(for: .active, steady: true) == CGRect(x: 2744, y: 1419, width: 96, height: 18))
        #expect(capsule().rect(for: .active, stripHeight: 32, steady: true).width == 200)
        #expect(capsule().rect(for: .active).width == 200)
        #expect(try geometry().rect(for: .active, steady: true) == geometry().rect(for: .active))
    }

    /// The song's cover is the widest and squarest thing at the capsule's round left end: its
    /// corners keep about as far from the outline as its top and bottom do (3 pt).
    @Test func aCoverStaysClearOfTheCapsulesRoundEnd() {
        for height in stride(from: CGFloat(16), through: 26, by: 1) {   // menu bars of 22 to 36 pt
            let size = PillMetrics.coverSize(inHeight: height)
            let corner = PillMetrics.coverCornerRadius
            let end = height / 2   // the radius, and the centre, of the round end
            let across = min(PillMetrics.capsuleIconGap(inHeight: height) + corner - end, 0)
            let down = end - (height - size) / 2 - corner
            let clear = end - corner - (across * across + down * down).squareRoot()
            #expect(clear >= 2 && clear <= 3)
        }
    }

    /// In a shorter capsule the icon has less room above and below it, so it goes closer to
    /// the end too: the same gap in both looked too wide in the shorter one.
    @Test func theIconSitsCloserToTheEndInAShorterCapsule() {
        #expect(PillMetrics.capsuleIconGap(inHeight: 22) == 5)   // a 30 pt menu bar
        #expect(PillMetrics.capsuleIconGap(inHeight: 18) == 3)   // a 24 pt one
    }

    @Test func aStripBelowARestingCapsuleWidensItToTheActivityWidth() throws {
        // A level or a new song grows down below the capsule, as below the notch; at rest the
        // capsule is too narrow for the strip's symbol, bar and text, so it takes 200 pt.
        #expect(capsule().rect(for: .rest, stripHeight: 32) == CGRect(x: 2692, y: 1388, width: 200, height: 48))
        #expect(capsule().rect(for: .active, stripHeight: 32).width == 200)
        #expect(try geometry().rect(for: .rest, stripHeight: 32).width == geometry().notchRect.width)
    }

    @Test func aScreenGetsItsNotchOrElseACapsule() {
        let notched = ScreenInfo(id: 1, frame: builtIn, topLeftArea: left, topRightArea: right, menuBarHeight: 32)
        let plain = ScreenInfo(id: 2, frame: monitor, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)
        let size = CGSize(width: 620, height: 200)
        #expect(NotchGeometry.island(on: notched, openSize: size, openSideRoom: 0, capsuleWidth: 130).shape == .notch)
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 40).notchRect.width == 40)
    }

    @Test func aScreenWithoutANotchCanHaveADrawnNotchInstead() {
        // As tall as the menu bar, hanging from the top, Island width wide, with the notch's
        // states; drawn, so it hides and glows as Displays says. A real notch stays itself.
        let notched = ScreenInfo(id: 1, frame: builtIn, topLeftArea: left, topRightArea: right, menuBarHeight: 32)
        let plain = ScreenInfo(id: 2, frame: monitor, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)
        let size = CGSize(width: 620, height: 200)
        let drawn = NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 110,
                                         drawnShape: .notch, drawnNotchWidth: 195)
        #expect(drawn.shape == .notch)
        #expect(drawn.isDrawn)
        #expect(drawn.notchRect == CGRect(x: monitor.midX - 97.5, y: monitor.maxY - 24, width: 195, height: 24))
        // Held to 125–225 pt, its own range, whatever the capsule's width.
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 110,
                                     drawnShape: .notch, drawnNotchWidth: 90).notchRect.width == 125)
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 110,
                                     drawnShape: .notch, drawnNotchWidth: 400).notchRect.width == 225)
        #expect(drawn.topGap == 0)
        #expect(drawn.rect(for: .open) == CGRect(x: monitor.midX - 310, y: monitor.maxY - 200, width: 620, height: 200))
        #expect(drawn.panelOverhang == 0)
        // Out, the reveal area keeps its 3 pt at the top: the notch touches it, no gap.
        #expect(drawn.revealArea(isOut: false) == drawn.revealArea(isOut: true))
        #expect(drawn.revealArea(isOut: false).contains(CGPoint(x: monitor.midX, y: monitor.maxY)))
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 110).isDrawn)
        let real = NotchGeometry.island(on: notched, openSize: size, openSideRoom: 0, capsuleWidth: 110,
                                        drawnShape: .notch, drawnNotchWidth: 195)
        #expect(!real.isDrawn)
        #expect(real.revealArea(isOut: false) == .zero)
    }
}
