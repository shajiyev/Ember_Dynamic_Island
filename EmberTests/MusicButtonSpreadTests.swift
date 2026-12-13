import CoreGraphics
import Testing
@testable import Ember

/// The Music row spreads its buttons across the width: each at its own width, the free
/// width split evenly between them, never closer than 8 points.
struct MusicButtonSpreadTests {
    @Test func theFreeWidthIsSplitEvenlyBetweenTheButtons() {
        // 3 buttons of 24 in 172: 100 free, two gaps of 50.
        #expect(MusicButtonSpread.starts(of: [24, 24, 24], across: 172) == [0, 74, 148])
    }

    @Test func buttonsOfDifferentWidthsKeepTheirOwnWidth() {
        // 24 + 32 + 24 = 80 in 120: two gaps of 20.
        #expect(MusicButtonSpread.starts(of: [24, 32, 24], across: 120) == [0, 44, 96])
    }

    @Test func buttonsStayAtLeastEightPointsApart() {
        // 3 × 24 = 72 in 80 would leave gaps of 4; they stay 8 and the row runs over.
        #expect(MusicButtonSpread.starts(of: [24, 24, 24], across: 80) == [0, 32, 64])
    }

    @Test func aSingleButtonSitsInTheMiddle() {
        #expect(MusicButtonSpread.starts(of: [24], across: 100) == [38])
    }

    @Test func theNarrowestWidthHoldsTheButtonsEightPointsApart() {
        #expect(MusicButtonSpread.narrowestWidth(of: [24, 32, 24]) == 96)
        #expect(MusicButtonSpread.narrowestWidth(of: []) == 0)
    }
}
