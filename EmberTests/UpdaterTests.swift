import AppKit
import Testing
@testable import Ember

struct UpdaterTests {
    /// The built app's Info.plist (the tests run inside Ember.app).
    private let info = Bundle.main.infoDictionary ?? [:]

    @Test func updatesComeFromEmbersOwnWebsite() {
        #expect(info["SUFeedURL"] as? String == "https://www.getember.online/appcast.xml")
    }

    @Test func updatesMustBeSignedWithEmbersKey() {
        #expect((info["SUPublicEDKey"] as? String)?.count == 44)   // an EdDSA public key, base64
    }

    @Test func theCheckSendsNothingAboutTheMac() {
        #expect(info["SUEnableSystemProfiling"] as? Bool == false)
    }

    /// Sparkle's windows offer no "Automatically download and install updates", and a choice
    /// made in an earlier version no longer counts.
    @Test func nothingInstallsWithoutAClick() {
        #expect(info["SUAllowsAutomaticUpdates"] as? Bool == false)
    }

    /// `NotchUserDriver` tells Remind Me Later from closing the window by this button. If a
    /// new Sparkle fails this, closing the window counts as Remind Me Later again.
    @Test func sparklesWindowStillHasItsRemindMeLaterAction() throws {
        let window: AnyClass = try #require(NSClassFromString("SUUpdateAlert"))
        #expect(window.instancesRespond(to: NotchUserDriver.remindMeLater))
    }

    @Test func checkingForUpdatesIsFoundOnAbout() {
        #expect(SettingsSearch.matches("update") == [.checkForUpdates, .checksForUpdates])
        #expect(SettingsItem.checkForUpdates.page == .about)
    }
}
