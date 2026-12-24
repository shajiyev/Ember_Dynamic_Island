import AppKit
import SwiftUI

/// What the About page shows besides the icon: the version and where to read more.
nonisolated enum AboutInfo {
    static let website = URL(string: "https://www.getember.online")!
    /// What changed in every version.
    static let updates = URL(string: "https://www.getember.online/updates/")!
    static let github = URL(string: "https://github.com/shajiyev/Ember_Dynamic_Island")!
    static let license = URL(string: "https://github.com/shajiyev/Ember_Dynamic_Island/blob/main/LICENSE")!

    /// "Version 1.0" from a bundle's info, for the About page.
    static func releaseText(info: [String: Any]) -> String {
        (info["CFBundleShortVersionString"] as? String).map { "Version \($0)" } ?? "Version unknown"
    }

    /// "Version 1.0 (12)": the release, then the build, for the feedback email.
    static func versionText(info: [String: Any]) -> String {
        let release = releaseText(info: info)
        guard info["CFBundleShortVersionString"] is String, let build = info["CFBundleVersion"] as? String else { return release }
        return "\(release) (\(build))"
    }
}

/// Settings → About: the icon, name and version, the website, the code and the licence, and
/// the credit to the projects some code is adapted from (as in the README).
struct AboutPage: View {
    @Bindable var updater: Updater
    let showWelcome: () -> Void

    var body: some View {
        Form {
            Section {
                VStack(spacing: 6) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 96, height: 96)
                    Text("Ember")
                        .font(.title2.weight(.semibold))
                    Text(AboutInfo.releaseText(info: Bundle.main.infoDictionary ?? [:]))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                    Text("A Dynamic Island for your MacBook's notch.")
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .settingsItem(.aboutEmber)
            }
            Section {
                LabeledContent("Updates are signed, and install only when you choose.") {
                    Button(SettingsItem.checkForUpdates.title + "…", action: updater.checkForUpdates)
                        .disabled(!updater.canCheck)
                }
                .settingsItem(.checkForUpdates)
                Toggle(SettingsItem.checksForUpdates.title, isOn: $updater.checksAutomatically)
                    .settingsItem(.checksForUpdates)
            } header: {
                Text("Updates")
            } footer: {
                Text("Once a day Ember looks for a newer version on its website. The check sends nothing about your Mac.")
                    .settingsFooter()
            }
            Section {
                Link("Website", destination: AboutInfo.website)
                Link("Source code on GitHub", destination: AboutInfo.github)
                Link("License: GPL-3.0", destination: AboutInfo.license)
            } footer: {
                Text("Small portions of code are adapted from Atoll and Boring Notch (GPL-3.0).")
                    .settingsFooter()
            }
            Section {
                LabeledContent("The greeting in the notch and the first-launch questions.") {
                    Button(SettingsItem.showWelcome.title, action: showWelcome)
                }
                .settingsItem(.showWelcome)
            }
        }
    }
}
