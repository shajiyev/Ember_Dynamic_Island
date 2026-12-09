import Testing
@testable import Ember

struct PaletteTests {
    @Test func glowIsEmberRose() {
        #expect(Palette.hex(.glow) == "#D9776B")
    }

    @Test func everyFeatureHasItsOwnColourButFeedbackAndAboutShareOne() {
        let pages = SettingsPage.allCases.filter { $0 != .about }
        #expect(Set(pages.map(Palette.hex)).count == pages.count)
        #expect(Palette.hex(.feedback) == Palette.hex(.about))
    }

    @Test func everyColourIsAValidHexCode() {
        for page in SettingsPage.allCases {
            #expect(GlowColors.color(hex: Palette.hex(page)) != nil)
        }
    }
}
