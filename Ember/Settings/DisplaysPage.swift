import SwiftUI

/// Settings → Displays: which screens get the island, and the capsule on screens without a
/// notch.
struct DisplaysPage: View {
    @Bindable var settings: AppSettings

    var body: some View {
        Form {
            Section {
                LabeledContent(SettingsItem.showOn.title) {
                    SlidingPicker(title: SettingsItem.showOn.title, selection: $settings.showOn,
                                  options: [(.pointerScreen, "The screen with the pointer"), (.allScreens, "All screens")])
                }
                .settingsItem(.showOn)
            } footer: {
                Text("With the pointer, one island moves to the screen the pointer is on. With all screens, every screen has one; the panel opens on the one you use, and the keyboard shortcut opens it on the screen with the pointer.")
                    .settingsFooter()
            }
            Section {
                IslandWidthRow(width: $settings.islandWidth)
                Toggle(SettingsItem.hidesAutomatically.title, isOn: $settings.hidesAutomatically)
                    .settingsItem(.hidesAutomatically)
                Toggle(SettingsItem.activitiesWhileHidden.title, isOn: $settings.activitiesWhileHidden)
                    .settingsItem(.activitiesWhileHidden)
                    .disabled(!settings.hidesAutomatically)
            } header: {
                Text("Screens without a notch")
            } footer: {
                Text("On an external monitor or a MacBook without a notch, the island is a capsule in the menu bar. Hidden automatically, it comes out when the pointer reaches the top centre of the screen. Volume and brightness always bring it out.")
                    .settingsFooter()
            }
            ResetSection(page: .displays, settings: settings)
        }
    }
}

/// Displays → Island width: the capsule's width at rest, in 10 pt steps, with the width
/// beside it.
private struct IslandWidthRow: View {
    @Binding var width: Double

    var body: some View {
        let range = PillMetrics.capsuleWidthRange
        LabeledContent(SettingsItem.islandWidth.title) {
            HStack(spacing: 8) {
                SteppedSlider(value: $width, range: Double(range.lowerBound)...Double(range.upperBound), step: 10)
                    .frame(width: 160)
                Text("\(Int(width)) pt")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 48, alignment: .trailing)
            }
        }
        .settingsItem(.islandWidth)
    }
}
