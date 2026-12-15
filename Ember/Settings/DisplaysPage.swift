import SwiftUI

/// Settings → Displays: which screens get the island, and the capsule on screens without a
/// notch.
struct DisplaysPage: View {
    @Bindable var settings: AppSettings
    /// Plays an activity on the island (the glow's Preview).
    let showExample: (LiveActivity) -> Void
    /// The screens connected now, read again whenever one is added or removed.
    @State private var screens = DisplaysSummary.now

    var body: some View {
        Form {
            Section {
                LabeledContent(SettingsItem.showOn.title) {
                    SlidingPicker(title: SettingsItem.showOn.title, selection: $settings.showOn,
                                  options: [(.pointerScreen, "The screen with the pointer"), (.allScreens, "All screens")])
                }
                .settingsItem(.showOn)
                .disabled(!screens.canChooseScreen)
            } footer: {
                Text((screens.canChooseScreen ? "" : "Only one screen is connected now, so the island is on it. ")
                     + "With the pointer, one island moves to the screen the pointer is on. With all screens, every screen has one; the panel opens on the one you use, and the keyboard shortcut opens it on the screen with the pointer.")
                    .settingsFooter()
            }
            Section {
                Text(screens.withoutNotch)
                    .foregroundStyle(.secondary)
                LabeledContent(SettingsItem.drawnShape.title) {
                    SlidingPicker(title: SettingsItem.drawnShape.title, selection: $settings.drawnShape,
                                  options: [(.capsule, "Capsule"), (.notch, "Notch")])
                }
                .settingsItem(.drawnShape)
                // One slider, each shape's own width.
                if settings.drawnShape == .capsule {
                    IslandWidthRow(width: $settings.islandWidth, range: PillMetrics.capsuleWidthRange)
                } else {
                    IslandWidthRow(width: $settings.drawnNotchWidth, range: PillMetrics.drawnNotchWidthRange)
                }
                CapsuleGlowRows(settings: settings, showExample: showExample)
                Toggle(SettingsItem.hidesAutomatically.title, isOn: $settings.hidesAutomatically)
                    .settingsItem(.hidesAutomatically)
                Toggle(SettingsItem.activitiesWhileHidden.title, isOn: $settings.activitiesWhileHidden)
                    .settingsItem(.activitiesWhileHidden)
                    .disabled(!settings.hidesAutomatically)
            } header: {
                Text("Screens without a notch")
            } footer: {
                Text("On an external monitor or a MacBook without a notch, the island is a capsule in the menu bar, or a notch drawn at the top of the screen. Its glow is Shared with the notch (the Glow page), Off, or its own (Custom); every glow switched off on the Glow page stays off. Hidden automatically, it comes out when the pointer reaches the top of the screen near its centre. Volume and brightness always bring it out.")
                    .settingsFooter()
            }
            ResetSection(page: .displays, settings: settings)
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didChangeScreenParametersNotification)) { _ in
            screens = DisplaysSummary.now
        }
    }
}

/// Displays → Island width: the chosen shape's width at rest, in 10 pt steps, with the
/// width beside it.
private struct IslandWidthRow: View {
    @Binding var width: Double
    let range: ClosedRange<CGFloat>

    var body: some View {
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

/// Displays → Glow: Off, Shared (as around the notch) or Custom, with the capsule's own
/// Strength and Spread, like a feature's Live activity glow. No Fade: a capsule's glow is
/// even all round.
private struct CapsuleGlowRows: View {
    @Bindable var settings: AppSettings
    let showExample: (LiveActivity) -> Void

    var body: some View {
        Group {
            LabeledContent(SettingsItem.capsuleGlow.title) {
                SlidingPicker(title: SettingsItem.capsuleGlow.title,
                              selection: Binding(get: { settings.capsuleGlow.mode }, set: { settings.chooseCapsuleGlow($0) }),
                              options: FeatureGlowMode.allCases.map { ($0, $0.title) })
            }
            .settingsItem(.capsuleGlow)
            if settings.capsuleGlow.mode == .custom {
                StrengthRow(item: nil, strength: value(\.strength), title: "Strength")
                SpreadRow(item: nil, spread: value(\.spread), title: "Spread")
                LabeledContent("See this glow on a capsule, with the pointer on its screen.") {
                    Button("Preview") {
                        showExample(GlowFeature.music.exampleActivity(now: Date(), color: settings.featureColors[.music]))
                    }
                }
            }
        }
        .disabled(!settings.glowOn)
    }

    /// One of the capsule's own values, for a slider.
    private func value(_ path: WritableKeyPath<GlowValues, Double>) -> Binding<Double> {
        Binding(get: { settings.capsuleGlow.custom?[keyPath: path] ?? settings.glow.activityValues[keyPath: path] },
                set: { newValue in
                    var glow = settings.capsuleGlow.choosing(.custom, shared: settings.glow.activityValues)
                    glow.custom?[keyPath: path] = newValue
                    settings.capsuleGlow = glow
                })
    }
}
