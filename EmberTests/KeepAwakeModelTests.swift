import Foundation
import Testing
@testable import Ember

/// The lid-closed part of a session, with stand-ins for the shells: nothing here changes the
/// Mac's sleep or asks for a password.
@MainActor
struct KeepAwakeModelTests {
    /// What the model ran, and how the stand-ins answer.
    private final class Shells {
        var asUser: [String] = []
        var asAdmin: [String] = []
        var userSucceeds = true
        var adminSucceeds = true
        var ruleInstalled = false
        var cancelsAfterInstalling = false
    }

    private let shells = Shells()

    private func makeModel() -> KeepAwakeModel {
        let shells = shells
        let defaults = UserDefaults(suiteName: "KeepAwakeModelTests")!
        defaults.removePersistentDomain(forName: "KeepAwakeModelTests")
        return KeepAwakeModel(
            defaults: defaults,
            runAsUser: { shells.asUser.append($0); return shells.userSucceeds },
            runAsAdmin: {
                shells.asAdmin.append($0)
                guard shells.adminSucceeds else { return false }
                if $0.contains("visudo") {
                    shells.ruleInstalled = true
                    shells.adminSucceeds = !shells.cancelsAfterInstalling
                }
                return true
            },
            ruleIsInstalled: { shells.ruleInstalled })
    }

    private let endsRootWatcher = "kill -9 $(cat \(KeepAwakeScript.pidFile))"

    /// A session's watcher looks at the clock every 20 s, so it can outlive the session: left
    /// alone, it would switch sleep back on in the middle of the next one.
    @Test func startingEndsAWatcherLeftFromASessionThatIsOver() throws {
        let model = makeModel()
        model.start(minutes: 60, lidClosed: true)
        let script = try #require(shells.asAdmin.first)
        let end = try #require(script.range(of: endsRootWatcher))
        let start = try #require(script.range(of: "pmset -a disablesleep 1"))
        #expect(end.lowerBound < start.lowerBound)
        model.stop()
    }

    /// The watcher of a session started with the password is root's, and Stop without a
    /// password could not end it.
    @Test func allowingWithoutAPasswordHandsTheRunningSessionToAWatcherOfTheUsers() throws {
        let model = makeModel()
        model.start(minutes: 60, lidClosed: true)
        let session = try #require(model.session)
        model.allowWithoutPassword()

        #expect(shells.asAdmin.count == 2)   // the start and the installing: no other password
        let install = try #require(shells.asAdmin.last)
        #expect(install.contains("visudo") && install.contains(endsRootWatcher))
        let start = try #require(shells.asUser.last)
        let deadline = Int(try #require(session.endsAt).timeIntervalSince1970)
        #expect(start.contains("sudo -n /usr/bin/pmset -a disablesleep 1"))
        #expect(start.contains("end=\(deadline);"))   // the same end as before
        #expect(model.session == session)
        model.stop()
        #expect(shells.asAdmin.count == 2)
    }

    @Test func cancellingThePasswordLeavesTheRunningSessionAsItWas() throws {
        let model = makeModel()
        model.start(minutes: 60, lidClosed: true)
        let session = model.session
        shells.adminSucceeds = false
        model.allowWithoutPassword()
        #expect(model.session == session)
        #expect(shells.asUser.isEmpty)
        shells.adminSucceeds = true
        model.stop()
    }

    @Test func aHandOverThatFailsLeavesTheSessionWithTheLidOpenOnly() {
        let model = makeModel()
        model.start(minutes: nil, lidClosed: true)
        // The rule is installed, then sudo refuses and the password dialog is cancelled.
        shells.userSucceeds = false
        shells.cancelsAfterInstalling = true
        model.allowWithoutPassword()
        #expect(model.session != nil)
        #expect(model.session?.lidClosed == false)
        model.stop()
    }

    @Test func allowingWithoutAPasswordWithNothingRunningOnlyInstallsTheRule() {
        let model = makeModel()
        model.allowWithoutPassword()
        #expect(shells.asAdmin == [KeepAwakeScript.installRule(user: NSUserName())])
        #expect(shells.asUser.isEmpty)
        #expect(model.allowsWithoutPassword)
    }
}
