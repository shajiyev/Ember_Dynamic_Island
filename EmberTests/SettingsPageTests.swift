import Testing
@testable import Ember

struct SettingsPageTests {
    @Test func everyPageHasAHeaderLine() {
        for page in SettingsPage.allCases {
            #expect(!page.line.isEmpty, "\(page.title) has no line")
        }
    }

    @Test func everyPageTakesItsDuskColour() {
        for page in SettingsPage.allCases {
            #expect(page.color == Palette.dusk(page), "\(page.title) is not in Dusk")
        }
    }
}
