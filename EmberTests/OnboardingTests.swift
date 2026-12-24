import CoreGraphics
import Foundation
import Testing
@testable import Ember

struct OnboardingTests {
    /// The website's order (the moment cards: Glow, Music, File shelf, Timer, Keep awake,
    /// Calendar), skipping the features without a page; Volume & Brightness has no card.
    @Test func thePagesFollowTheWebsitesOrder() {
        #expect(OnboardingPage.allCases == [.overview, .glow, .music, .shelf, .clipboard, .keepAwake, .calendar, .levels, .howTo, .done])
        #expect(OnboardingPage.overview.next == .glow && OnboardingPage.howTo.next == .done)
        #expect(OnboardingPage.done.next == nil)
        #expect(OnboardingPage.glow.previous == .overview && OnboardingPage.overview.previous == nil)
    }

    @Test func theFirstAndLastPagesShowTheAppIconTheOthersAColouredTile() {
        #expect(OnboardingPage.allCases.filter { $0.tile == nil } == [.overview, .done])
        #expect(OnboardingPage.music.tile?.feature == .music)
        #expect(OnboardingPage.clipboard.tile?.feature == .clipboard)
        #expect(OnboardingPage.levels.tile?.feature == .levels)
        #expect(OnboardingPage.keepAwake.tile?.feature == .keepAwake)
        #expect(OnboardingPage.howTo.tile?.feature == .glow)
    }

    @Test func theFeaturesTheUserMustChooseAskTurnOnOrNotNow() {
        #expect(OnboardingPage.allCases.filter(\.asksTurnOn) == [.music, .shelf, .clipboard, .levels])
    }

    @Test func theHelloLineStaysInItsBox() {
        let box = CGRect(x: 10, y: 20, width: 300, height: 120)
        let bounds = HelloPath.path(in: box).boundingRect
        #expect(!bounds.isEmpty)
        #expect(box.insetBy(dx: -0.5, dy: -0.5).contains(bounds))
    }

    @Test func theHelloLineKeepsItsShapeInAWiderBox() {
        // Fitted, not stretched: as tall as the box allows, centred across.
        let bounds = HelloPath.path(in: CGRect(x: 0, y: 0, width: 1000, height: 100)).boundingRect
        #expect(bounds.width < 400)
        #expect(abs(bounds.midX - 500) < 1)
    }
}

private final class NoLevels: VolumeControl, BrightnessControl {
    let canSetVolume = false
    let canMute = false
    let volume = 0.0
    let isMuted = false
    let isPointedAt = false
    func setVolume(_ level: Double) {}
    func setMuted(_ muted: Bool) {}
    func brightness() -> Double? { nil }
    func setBrightness(_ level: Double) {}
}

struct OnboardingWindowTests {
    private let settings: AppSettings
    private let window: OnboardingWindow

    init() {
        let defaults = UserDefaults(suiteName: "OnboardingWindowTests")!
        defaults.removePersistentDomain(forName: "OnboardingWindowTests")
        settings = AppSettings(defaults: defaults)
        settings.welcomeWaitsForClipboard = true
        window = OnboardingWindow(settings: settings, calendar: CalendarModel(defaults: defaults),
                                  levels: LevelModel(volume: NoLevels(), brightness: NoLevels(), defaults: defaults),
                                  clipboard: ClipboardModel(),
                                  askAccessibility: {}, openSettings: {})
    }

    private func windowCloses() { window.windowWillClose(Notification(name: Notification.Name("closed"))) }

    @Test func closingTheWindowFinishesTheWelcome() {
        windowCloses()
        #expect(settings.onboarded && !settings.welcomeWaitsForClipboard)
    }

    /// Quit & Reopen: AppKit closes the window too, right after `applicationWillTerminate`.
    @Test func quittingWhileItWaitsForTheClipboardDoesNot() {
        window.isQuitting = true
        windowCloses()
        #expect(!settings.onboarded && settings.welcomeWaitsForClipboard)
    }

    @Test func quittingOnAnotherPageStillDoes() {
        settings.welcomeWaitsForClipboard = false
        window.isQuitting = true
        windowCloses()
        #expect(settings.onboarded)
    }
}
