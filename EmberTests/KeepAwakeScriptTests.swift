import Foundation
import Testing
@testable import Ember

struct KeepAwakeScriptTests {
    @Test func startingTurnsSleepOffAndLeavesAWatcherThatTurnsItBackOn() {
        let script = KeepAwakeScript.start(deadline: 1_800_000_000, emberPID: 4242)
        #expect(script.hasPrefix("pmset -a disablesleep 1"))
        #expect(script.contains("end=1800000000"))        // the chosen time
        #expect(script.contains("kill -0 4242"))            // Ember quit or crashed
        #expect(script.contains("-le 10"))                  // 10% on battery
        #expect(script.contains("Battery Power"))
        #expect(script.contains("echo $$ > \(KeepAwakeScript.pidFile)"))
        #expect(script.contains("pmset -a disablesleep 0"))
        #expect(script.hasSuffix("> /dev/null 2>&1 &"))     // returns at once
        #expect(script.filter { $0 == "'" }.count == 2)   // the watcher is one single-quoted text
    }

    /// macOS sleeps only when the lid closes: sleep switched back on under a closed lid
    /// changes nothing, so the watcher puts the Mac to sleep itself.
    @Test func theWatcherPutsTheMacToSleepWhenItEndsWithTheLidClosed() {
        let check = KeepAwakeScript.sleepIfLidClosed
        #expect(check.contains("ioreg -r -k AppleClamshellState"))
        #expect(check.contains("ClamshellState. = Yes"))         // the lid is closed
        #expect(check.contains("ClamshellCausesSleep. = Yes"))   // not a closed lid with a display and power
        #expect(check.hasSuffix("pmset sleepnow"))
        #expect(!check.contains("'"))                             // fits in the single-quoted watcher
        let script = KeepAwakeScript.start(deadline: 1, emberPID: 1)
        #expect(script.contains("pmset -a disablesleep 0; rm -f \(KeepAwakeScript.pidFile); \(check)'"))
    }

    @Test func untilStoppedHasNoDeadline() {
        #expect(KeepAwakeScript.start(deadline: nil, emberPID: 1).contains("end=0"))
    }

    @Test func stoppingEndsTheWatcherAndTurnsSleepBackOn() {
        let script = KeepAwakeScript.stop()
        #expect(script.contains("kill -9 $(cat \(KeepAwakeScript.pidFile))"))
        #expect(script.hasSuffix("pmset -a disablesleep 0"))
    }

    /// macOS's password helper starts root's watcher with SIGTERM blocked, so a plain `kill`
    /// left it running after Stop. The real shell, with `echo` in place of `pmset`.
    @Test func stoppingEndsAWatcherThatWasStartedWithSignalsBlocked() async throws {
        let pidFile = FileManager.default.temporaryDirectory.appending(path: "ember-test-\(UUID().uuidString).pid").path
        let ember = ProcessInfo.processInfo.processIdentifier
        try run("/usr/bin/perl", ["-MPOSIX", "-e", "sigprocmask(SIG_BLOCK, POSIX::SigSet->new(SIGTERM)); exec @ARGV",
                                  "/bin/sh", "-c", KeepAwakeScript.start(deadline: nil, emberPID: ember, pmset: "echo", pidFile: pidFile)])
        var watcher: pid_t?
        for _ in 0..<50 where watcher == nil {
            try await Task.sleep(for: .milliseconds(50))
            watcher = (try? String(contentsOfFile: pidFile, encoding: .utf8)).flatMap { pid_t($0.trimmingCharacters(in: .whitespacesAndNewlines)) }
        }
        let pid = try #require(watcher)
        defer { kill(pid, SIGKILL) }
        #expect(kill(pid, 0) == 0)   // it runs

        try run("/bin/sh", ["-c", KeepAwakeScript.stop(pmset: "echo", pidFile: pidFile)])
        for _ in 0..<20 where kill(pid, 0) == 0 { try await Task.sleep(for: .milliseconds(50)) }
        #expect(kill(pid, 0) != 0)
        #expect(!FileManager.default.fileExists(atPath: pidFile))
    }

    private func run(_ path: String, _ arguments: [String]) throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        process.standardOutput = FileHandle.nullDevice
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
    }

    @Test func theShellRunsWithAdminRightsAndItsQuotesEscaped() {
        #expect(KeepAwakeScript.appleScript(running: #"echo "a\b""#)
                == #"do shell script "echo \"a\\b\"" with administrator privileges"#)
    }

    @Test func sleepDisabledIsReadFromPmset() {
        #expect(KeepAwakeScript.isSleepDisabled(pmsetOutput: "System-wide power settings:\n SleepDisabled\t\t1\n"))
        #expect(!KeepAwakeScript.isSleepDisabled(pmsetOutput: " SleepDisabled\t\t0\n"))
        #expect(!KeepAwakeScript.isSleepDisabled(pmsetOutput: "Currently in use:\n sleep 1\n"))
    }

    @Test func withoutAPasswordThePmsetCallsGoThroughSudoAndTheWatcherRunsAsTheUser() {
        let script = KeepAwakeScript.start(deadline: 1, emberPID: 7, pmset: KeepAwakeScript.sudoPmset, pidFile: "/tmp/e.pid")
        #expect(script.hasPrefix("sudo -n /usr/bin/pmset -a disablesleep 1 || exit 1; "))   // no sleep change, no watcher
        #expect(script.contains("sudo -n /usr/bin/pmset -a disablesleep 0"))
        #expect(script.contains("echo $$ > /tmp/e.pid"))
        let stop = KeepAwakeScript.stop(pmset: KeepAwakeScript.sudoPmset, pidFile: "/tmp/e.pid")
        #expect(stop.contains("kill -9 $(cat /tmp/e.pid)") && stop.hasSuffix("sudo -n /usr/bin/pmset -a disablesleep 0"))
    }

    @Test func theRuleAllowsOnlyTheTwoSleepCommandsForThisUser() {
        #expect(KeepAwakeScript.sudoersRule(user: "alex")
                == "alex ALL=(root) NOPASSWD: /usr/bin/pmset -a disablesleep 1, /usr/bin/pmset -a disablesleep 0")
        // A name sudoers could misread falls back to the Mac's admins.
        #expect(KeepAwakeScript.sudoersRule(user: "a b,c").hasPrefix("%admin ALL="))
    }

    @Test func theRuleIsCheckedBeforeItIsInstalledAndCanBeRemoved() {
        let install = KeepAwakeScript.installRule(user: "alex")
        #expect(install.contains("/usr/sbin/visudo -cf \"$t\" && /usr/bin/install -m 0440 -o root -g wheel \"$t\" \(KeepAwakeScript.ruleFile)"))
        #expect(install.contains("alex ALL=(root) NOPASSWD:"))
        #expect(KeepAwakeScript.removeRule == "rm -f \(KeepAwakeScript.ruleFile)")
    }
}
