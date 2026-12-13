import CoreGraphics
import SwiftUI
import Testing
@testable import Ember

struct PillStyleTests {
    @Test func restGlowsByDefault() {
        let rest = PillStyle.style(for: .rest)
        #expect(rest.glowOpacity > 0 && rest.glowRadius > 0)
    }

    @Test func restEdgeLineIsTwoPointsThick() {
        #expect(PillStyle.style(for: .rest).edgeLineWidth == 2)
    }

    @Test func theSidesReachFullLightAt60PercentAtRestAndAtTheBottomOtherwise() {
        #expect(PillStyle.style(for: .rest).glowFade == 0.55)
        #expect(PillStyle.style(for: .active).glowFade == 0.55)
        #expect(PillStyle.style(for: .open).glowFade == 0.6)
    }

    @Test func restHasNoFlareSoItsBlackIsExactlyTheNotch() {
        // The flares lie inside the frame; without them the black body is the whole frame.
        #expect(PillStyle.style(for: .rest).topCornerRadius == 0)
    }

    @Test func theEdgeLineLiesWhollyOutsideTheShapeInEveryState() {
        // The line is centred on an outline half its width outside the shape, so its inner
        // edge touches the shape: no hardware covers half of it, and no gap shows.
        for state in [PillState.rest, .active, .open] {
            let style = PillStyle.style(for: state)
            #expect(style.edgeOutset == style.edgeLineWidth / 2, "\(state)")
        }
    }

    @Test func activeAndOpenEdgeLinesAreOnePointThick() {
        for state in [PillState.active, .open] {
            #expect(PillStyle.style(for: state).edgeLineWidth == 1, "\(state)")
        }
    }

    @Test func levelStripContentSitsFurtherInOnTheOpenPanel() {
        // Measured from the black body, which starts the top flare in from the frame's edge.
        #expect(PillStyle.style(for: .rest).levelStripMargin == 14)
        #expect(PillStyle.style(for: .active).levelStripMargin == 14)
        let open = PillStyle.style(for: .open)
        #expect(open.topCornerRadius + open.levelStripMargin == 48)
    }

    @Test func theLiveActivityGlowIsSofterThanAtFirst() {
        let active = PillStyle.style(for: .active)
        #expect(active.glowOpacity == 0.7)
        #expect(active.glowRadius == 6)
    }

    @Test func theRestingGlowDefaultsAreTheChosenLook() {
        let rest = PillStyle.style(for: .rest)
        #expect(rest.glowOpacity == 0.75)
        #expect(rest.glowRadius == 6)
    }

    @Test func shrinkingSettlesWithoutBouncingAndOpeningKeepsItsSpring() {
        let timing = PillTiming()
        #expect(PillStyle.animation(from: .open, to: .rest, timing: timing) == .spring(response: 0.38, dampingFraction: 1))
        #expect(PillStyle.animation(from: .rest, to: .active, timing: timing) == .spring(response: 0.38, dampingFraction: 1))
        #expect(PillStyle.animation(from: .active, to: .open, timing: timing) == .spring(response: 0.38, dampingFraction: 0.8))
    }

    @Test func theSpeedsChangeOnlyOpeningAndClosingThePanel() {
        let timing = PillTiming(openSpeed: 2, closeSpeed: 0.5)
        #expect(PillStyle.animation(from: .rest, to: .open, timing: timing) == .spring(response: 0.19, dampingFraction: 0.8))
        #expect(PillStyle.animation(from: .open, to: .active, timing: timing) == .spring(response: 0.76, dampingFraction: 1))
        #expect(PillStyle.animation(from: .rest, to: .active, timing: timing) == .spring(response: 0.38, dampingFraction: 1))
        #expect(PillStyle.animation(from: .active, to: .rest, timing: timing) == .spring(response: 0.38, dampingFraction: 1))
    }

    @Test func theGlowIsEmberRoseLikeTheLogo() {
        #expect(PillStyle.glowColor == Color(red: 0xD9 / 255, green: 0x77 / 255, blue: 0x6B / 255))
    }

    @Test func theCapsuleIsRoundAtBothEndsAndThePanelAtEveryCorner() {
        for state in [PillState.rest, .active, .open] {
            let style = PillStyle.style(for: state, shape: .capsule, capsuleHeight: 22)
            #expect(style.topCornerRadius == style.bottomCornerRadius)
        }
    }

    @Test func theCapsulesEndsAreHalfCirclesWhateverTheMenuBarsHeight() {
        // 16 pt in a 24 pt menu bar, 22 pt in a 30 pt one.
        for height in [CGFloat(16), 22] {
            #expect(PillStyle.style(for: .rest, shape: .capsule, capsuleHeight: height).topCornerRadius == height / 2)
            #expect(PillStyle.style(for: .active, shape: .capsule, capsuleHeight: height).bottomCornerRadius == height / 2)
        }
    }

    @Test func theNotchKeepsItsLook() {
        for state in [PillState.rest, .active, .open] {
            #expect(PillStyle.style(for: state, shape: .notch) == PillStyle.style(for: state))
        }
    }

    @Test func aFloatingShapeLeavesItsCornersEmpty() {
        let shape = NotchShape(topCornerRadius: 10, bottomCornerRadius: 10, flares: false)
        let path = shape.path(in: CGRect(x: 0, y: 0, width: 130, height: 20))
        #expect(!path.contains(CGPoint(x: 0.5, y: 0.5)))
        #expect(!path.contains(CGPoint(x: 129.5, y: 0.5)))
        #expect(path.contains(CGPoint(x: 65, y: 10)))
    }
}
