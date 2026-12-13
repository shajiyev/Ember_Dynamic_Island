import Testing
@testable import Ember

struct IslandVisibilityTests {
    private let hiding = AutoHide(isOn: true, showsActivities: true)

    private func tucked(_ autoHide: AutoHide, shape: IslandShape = .capsule, state: PillState = .rest,
                        hasLevel: Bool = false, near: Bool = false) -> Bool {
        IslandVisibility.isTucked(autoHide, shape: shape, state: state, hasLevel: hasLevel, isPointerNear: near)
    }

    @Test func nothingHidesWhileHideAutomaticallyIsOff() {
        #expect(!tucked(AutoHide()))
    }

    @Test func theNotchNeverHides() {
        #expect(!tucked(hiding, shape: .notch))
    }

    @Test func aCapsuleAtRestHidesUntilThePointerComesNear() {
        #expect(tucked(hiding))
        #expect(!tucked(hiding, near: true))
    }

    @Test func theOpenPanelNeverHides() {
        #expect(!tucked(hiding, state: .open))
    }

    @Test func aLiveActivityShowsTheCapsuleOnlyWhenAllowed() {
        #expect(!tucked(hiding, state: .active))
        #expect(tucked(AutoHide(isOn: true, showsActivities: false), state: .active))
    }

    @Test func aLevelAlwaysShowsTheCapsule() {
        #expect(!tucked(AutoHide(isOn: true, showsActivities: false), hasLevel: true))
    }
}
