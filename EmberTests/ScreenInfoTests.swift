import CoreGraphics
import Testing
@testable import Ember

struct ScreenInfoTests {
    private let frame = CGRect(x: 0, y: 0, width: 1512, height: 982)

    @Test func aScreenWithBothSideAreasAndAGapBetweenThemHasANotch() {
        let screen = ScreenInfo(id: 1, frame: frame,
                                topLeftArea: CGRect(x: 0, y: 950, width: 663, height: 32),
                                topRightArea: CGRect(x: 848, y: 950, width: 664, height: 32),
                                menuBarHeight: 32)
        #expect(screen.hasNotch)
    }

    @Test func aScreenWithoutSideAreasOrWithoutAGapHasNone() {
        #expect(!ScreenInfo(id: 2, frame: frame, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24).hasNotch)
        let half = CGRect(x: 0, y: 950, width: 756, height: 32)
        #expect(!ScreenInfo(id: 3, frame: frame, topLeftArea: half, topRightArea: half, menuBarHeight: 24).hasNotch)
    }
}
