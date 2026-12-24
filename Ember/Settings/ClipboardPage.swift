import SwiftUI

/// Settings → Clipboard: the switch, how many texts are kept, and the tab's colour.
struct ClipboardPage: View {
    @Bindable var settings: AppSettings
    let clipboard: ClipboardModel

    var body: some View {
        Form {
            Section {
                Toggle(SettingsItem.clipboard.title, isOn: $settings.clipboardOn)
                    .settingsItem(.clipboard)
                if clipboard.needsPermission {
                    LabeledContent {
                        Button("Open System Settings") { ClipboardPermission.openSystemSettings() }
                    } label: {
                        Text("Not allowed yet")
                        Text(ClipboardPermission.note)
                    }
                }
            } footer: {
                Text("Keeps the text you copy in a tab: click one to copy it again. The texts stay in memory, never leave your Mac, and are gone when Ember quits or you turn this off. Passwords marked as secret are never kept.")
                    .settingsFooter()
            }
            Section {
                Picker(SettingsItem.clipboardLimit.title, selection: $settings.clipboardLimit) {
                    ForEach(ClipboardList.limits, id: \.self) { limit in
                        Text("\(limit) texts").tag(limit)
                    }
                }
                .settingsItem(.clipboardLimit)
            } footer: {
                Text("A new copy takes the place of the oldest. A smaller number drops the oldest at once.")
                    .settingsFooter()
            }
            .disabled(!settings.clipboardOn)
            Section {
                FeatureColorRow(item: .clipboardColor, color: $settings.featureColors[.clipboard],
                                ownName: "The glow colour", ownColor: settings.glowColor)
            } footer: {
                Text("The Clipboard tab's glow. The first circle follows the glow colour on the Glow page.")
                    .settingsFooter()
            }
            .disabled(!settings.clipboardOn)
            ResetSection(page: .clipboard, settings: settings)
        }
    }
}
