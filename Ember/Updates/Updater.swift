import Combine
import Foundation
import Observation
import Sparkle

/// Ember's updates (#27) through Sparkle: once a day, when allowed, it reads the appcast
/// (`SUFeedURL` in `Config/Info.plist`) and offers a newer version, first in the notch
/// (`notice`), then in Sparkle's own window; nothing installs without the user's
/// click. Downloads must be signed with the key whose public half is `SUPublicEDKey`.
@Observable
final class Updater {
    /// The update the daily check found, waiting in the notch.
    let notice = UpdateNotice()
    @ObservationIgnored private let driver: NotchUserDriver
    @ObservationIgnored private let updater: SPUUpdater
    @ObservationIgnored private var canCheckSubscription: AnyCancellable?
    /// False while a check is under way, or before `start()`.
    private(set) var canCheck = false
    /// Settings → About → Check for updates automatically (Sparkle keeps the choice).
    var checksAutomatically: Bool {
        get {
            access(keyPath: \.checksAutomatically)
            return updater.automaticallyChecksForUpdates
        }
        set {
            withMutation(keyPath: \.checksAutomatically) {
                updater.automaticallyChecksForUpdates = newValue
            }
        }
    }

    init() {
        driver = NotchUserDriver(hostBundle: .main, delegate: nil)
        updater = SPUUpdater(hostBundle: .main, applicationBundle: .main, userDriver: driver, delegate: driver)
        driver.notice = notice
    }

    /// Starts the daily checks. Called once at launch by the app, never by the tests.
    /// `canShowNotice` tells whether a screen has an island for the notice.
    func start(canShowNotice: @escaping () -> Bool) {
        driver.canShowNotice = canShowNotice
        do {
            try updater.start()
        } catch {
            NSLog("Ember cannot check for updates: %@", error.localizedDescription)
        }
        canCheckSubscription = updater.publisher(for: \.canCheckForUpdates)
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.canCheck = $0 }
    }

    /// Checks now and shows the result: a newer version, or that Ember is up to date.
    func checkForUpdates() {
        updater.checkForUpdates()
    }
}
