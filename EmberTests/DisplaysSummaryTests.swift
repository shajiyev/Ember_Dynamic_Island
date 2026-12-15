import Testing
@testable import Ember

struct DisplaysSummaryTests {
    private let macWithNotch = DisplaysSummary.Screen(name: "Built-in Liquid Retina Display", hasNotch: true, isBuiltIn: true)
    private let macWithoutNotch = DisplaysSummary.Screen(name: "Built-in Retina Display", hasNotch: false, isBuiltIn: true)
    private let monitor = DisplaysSummary.Screen(name: "G274QPF E2", hasNotch: false, isBuiltIn: false)
    private let secondMonitor = DisplaysSummary.Screen(name: "DELL U2720Q", hasNotch: false, isBuiltIn: false)

    @Test func theNotchlessSettingsNameTheScreensTheyApplyToNow() {
        #expect(DisplaysSummary(screens: [macWithNotch, monitor]).withoutNotch == "Now: G274QPF E2")
        #expect(DisplaysSummary(screens: [monitor, secondMonitor]).withoutNotch == "Now: G274QPF E2 and DELL U2720Q")
    }

    @Test func aMacsOwnScreenWithoutANotchIsCalledThisMacsScreen() {
        #expect(DisplaysSummary(screens: [macWithoutNotch]).withoutNotch == "Now: This Mac's screen")
        #expect(DisplaysSummary(screens: [macWithoutNotch, monitor, secondMonitor]).withoutNotch
                == "Now: This Mac's screen, G274QPF E2, and DELL U2720Q")
    }

    @Test func withOnlyANotchTheyWaitForAMonitor() {
        #expect(DisplaysSummary(screens: [macWithNotch]).withoutNotch
                == "None connected: these apply when you connect a monitor.")
    }

    @Test func theScreenToShowOnIsAChoiceOnlyWithMoreThanOneScreen() {
        #expect(!DisplaysSummary(screens: [macWithNotch]).canChooseScreen)
        #expect(!DisplaysSummary(screens: [monitor]).canChooseScreen)
        #expect(DisplaysSummary(screens: [macWithNotch, monitor]).canChooseScreen)
    }
}
