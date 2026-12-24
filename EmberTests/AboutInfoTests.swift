import Foundation
import Testing
@testable import Ember

struct AboutInfoTests {
    @Test func theVersionShowsTheReleaseAndTheBuild() {
        #expect(AboutInfo.versionText(info: ["CFBundleShortVersionString": "1.0", "CFBundleVersion": "12"]) == "Version 1.0 (12)")
        #expect(AboutInfo.versionText(info: ["CFBundleShortVersionString": "1.0"]) == "Version 1.0")
        #expect(AboutInfo.versionText(info: [:]) == "Version unknown")
    }

    @Test func aboutShowsOnlyTheRelease() {
        #expect(AboutInfo.releaseText(info: ["CFBundleShortVersionString": "1.1.3", "CFBundleVersion": "8"]) == "Version 1.1.3")
        #expect(AboutInfo.releaseText(info: [:]) == "Version unknown")
    }

    @Test func theLinksGoToTheWebsiteTheCodeAndTheLicence() {
        #expect(AboutInfo.website.absoluteString == "https://www.getember.online")
        #expect(AboutInfo.updates.absoluteString == "https://www.getember.online/updates/")
        #expect(AboutInfo.github.absoluteString == "https://github.com/shajiyev/Ember_Dynamic_Island")
        #expect(AboutInfo.license.absoluteString == "https://github.com/shajiyev/Ember_Dynamic_Island/blob/main/LICENSE")
    }
}
