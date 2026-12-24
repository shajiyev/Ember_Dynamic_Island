import ApplicationServices
import SwiftUI

/// The onboarding window's pages (docs/specs/onboarding.md): a tile, a title, a few lines and
/// the page's card, with Back, the page dots and the page's buttons at the bottom.
struct OnboardingView: View {
    @Bindable var settings: AppSettings
    let calendar: CalendarModel
    let levels: LevelModel
    let clipboard: ClipboardModel
    let askAccessibility: () -> Void
    let openSettings: () -> Void
    let finish: () -> Void
    /// The page shown; the window gives the first one.
    @State var page: OnboardingPage

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Whether the last move was Back, so the pages slide the other way.
    @State private var goingBack = false
    /// Volume & Brightness: the two choices before Turn on, and whether it was pressed.
    @State private var showsVolume = true
    @State private var showsBrightness = true
    @State private var levelsTurnedOn = false
    /// Clipboard: Turn on was pressed and macOS asks, so a pop-up says where to allow Ember.
    @State private var explainsClipboard = false
    @State private var launchesAtLogin = LaunchAtLogin.status != .off
    @State private var thumbnailOn = ScreenshotThumbnail.isOn

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 0) {
                header
                VStack(spacing: 16) { content }
                    .padding(.top, 20)
            }
            .padding(.top, 40)
            .padding(.horizontal, 48)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .id(page)
            .transition(pageTransition)
            bottomBar
        }
        .frame(width: OnboardingLook.windowSize.width, height: OnboardingLook.windowSize.height)
        .modifier(OnboardingBackground(glowColor: settings.glowColor, glowOn: settings.glowOn))
        .animation(.smooth(duration: 0.35), value: page)
        .alert("Allow Ember once in System Settings", isPresented: $explainsClipboard) {
            Button("Open System Settings") { ClipboardPermission.openSystemSettings() }
            Button("Later", role: .cancel) {}
        } message: {
            Text("Under Paste from Other Apps, change Ember to Allow, and macOS won't ask at every copy. If it offers Quit & Reopen, choose it: the welcome goes on from here.")
        }
    }

    /// Moving on, the next page comes in from the right; Back brings the earlier one in from
    /// the left. With Reduce Motion, they fade.
    private var pageTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(insertion: .move(edge: goingBack ? .leading : .trailing).combined(with: .opacity),
                           removal: .move(edge: goingBack ? .trailing : .leading).combined(with: .opacity))
    }

    @ViewBuilder private var header: some View {
        if let tile = page.tile {
            FeatureTile(symbol: tile.symbol, color: Palette.dusk(tile.feature), size: 60)
        } else {
            AppIcon(glows: page == .done && settings.glowOn)   // no glow while Glow is off
        }
        Text(page.title)
            .font(.title2.weight(.semibold))
            .padding(.top, 14)
        Text(page.lines)
            .multilineTextAlignment(.center)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 6)
    }

    @ViewBuilder private var content: some View {
        switch page {
        case .overview:
            OnboardingCard {
                FeatureRow(symbol: "music.note", color: Palette.dusk(.music),
                           title: "Music", line: "What's playing, with its controls.")
                FeatureRow(symbol: "tray.full", color: Palette.dusk(.shelf),
                           title: "Shelf", line: "Drop files on the notch, keep them close.")
                FeatureRow(symbol: "timer", color: Palette.dusk(.timer),
                           title: "Timer & Calendar", line: "Focus sprints and your next event.")
                FeatureRow(symbol: "cup.and.saucer.fill", color: Palette.dusk(.keepAwake),
                           title: "Battery & Keep awake", line: "Charging alerts, and a Mac that stays awake.")
                FeatureRow(symbol: "speaker.wave.2.fill", color: Palette.dusk(.levels),
                           title: "Volume & Brightness", line: "Levels that grow out of the notch.")
            }
        case .glow:
            OnboardingCard {
                CardRow("Glow") {
                    SlidingPicker(title: "Glow", selection: $settings.glowOn, options: [(true, "Yes"), (false, "No")])
                }
                if settings.glowOn {
                    CardRow(SettingsItem.glowColor.title) {
                        ColorChoices(color: $settings.glowColor, ringsChoice: true)
                    }
                }
            }
        case .music:
            OnboardingCard {
                NoteRow("macOS asks once to let Ember talk to each player.")
            }
        case .keepAwake:
            OnboardingCard {
                CardRow(SettingsItem.keepAwakeLidClosed.title,
                        detail: "The Mac keeps working when you close it. macOS asks for your password when it starts and when you stop it.") {
                    Toggle(SettingsItem.keepAwakeLidClosed.title, isOn: $settings.keepAwakeLidClosed)
                        .labelsHidden()
                        .toggleStyle(.switch)
                }
            }
        case .calendar:
            OnboardingCard {
                ForEach(CalendarSource.allCases, id: \.self) { source in
                    CardRow(CalendarLook.switchTitle(source)) {
                        Toggle(CalendarLook.switchTitle(source), isOn: Binding(
                            get: { calendar.shows(source) },
                            set: { on in Task { await calendar.turn(source, on: on) } }))
                            .labelsHidden()
                            .toggleStyle(.switch)
                    }
                }
            }
        case .shelf:
            OnboardingCard {
                NoteRow("For screenshots, macOS asks once to let Ember see the folder they go to (the Desktop, unless you changed it).")
                CardRow("Hide macOS screenshot thumbnail",
                        detail: "Screenshots then reach the shelf at once, not about 5 seconds later.") {
                    Toggle("Hide macOS screenshot thumbnail", isOn: Binding(
                        get: { !thumbnailOn },
                        set: { hides in
                            ScreenshotThumbnail.set(!hides)
                            thumbnailOn = ScreenshotThumbnail.isOn
                        }))
                        .labelsHidden()
                        .toggleStyle(.switch)
                }
                // So new users learn the shelf can do it (the user's request, 2026-12-16).
                CardRow(SettingsItem.shelfTrashesFiles.title,
                        detail: "Then the × and Clear all send the file itself to the Trash, not only off the shelf.") {
                    Toggle(SettingsItem.shelfTrashesFiles.title, isOn: $settings.shelfTrashesFiles)
                        .labelsHidden()
                        .toggleStyle(.switch)
                }
            }
        case .clipboard:
            OnboardingCard {
                NoteRow("It stays in memory, never leaves your Mac, and is gone when Ember quits. Passwords marked as secret are never kept.")
                if settings.welcomeWaitsForClipboard {
                    if clipboard.needsPermission {
                        CardRow("Waiting for System Settings…", detail: ClipboardPermission.note) {
                            Button("Open System Settings") { ClipboardPermission.openSystemSettings() }
                        }
                    } else {
                        CardCell {
                            Label("Allowed", systemImage: "checkmark.circle.fill")
                                .foregroundStyle(.green)
                        }
                    }
                }
            }
        case .levels:
            OnboardingCard {
                CardCell {
                    Toggle(LevelLook.switchTitle(.volume), isOn: $showsVolume)
                        .toggleStyle(.checkbox)
                        .disabled(levelsTurnedOn)
                }
                CardCell {
                    Toggle(LevelLook.switchTitle(.brightness), isOn: $showsBrightness)
                        .toggleStyle(.checkbox)
                        .disabled(levelsTurnedOn)
                }
                if levelsTurnedOn {
                    CardCell { AccessibilityStatus() }
                } else {
                    NoteRow("Needs Accessibility, so Ember sees those keys first.")
                }
            }
        case .howTo:
            OnboardingCard {
                FeatureRow(symbol: "cursorarrow", color: Palette.dusk(.glow),
                           title: "Hover the notch", line: "The panel opens.")
                FeatureRow(symbol: "tray.full", color: Palette.dusk(.shelf),
                           title: "Drag files onto the notch", line: "They wait on the shelf.")
                FeatureRow(symbol: "gearshape.fill", color: Palette.dusk(.general),
                           title: "The gear, or the menu bar icon", line: "Opens Settings.")
            }
        case .done:
            OnboardingCard {
                CardRow("Start Ember when you log in") {
                    Toggle("Start Ember when you log in", isOn: Binding(
                        get: { launchesAtLogin },
                        set: { on in
                            LaunchAtLogin.turn(on: on)
                            launchesAtLogin = LaunchAtLogin.status != .off
                        }))
                        .labelsHidden()
                        .toggleStyle(.switch)
                }
            }
            Button("Open Settings", action: openSettings)
        }
    }

    private var bottomBar: some View {
        HStack {
            Group {
                if let previous = page.previous {
                    Button("‹ Back") { go(to: previous, back: true) }
                        .buttonStyle(.borderless)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 6) {
                ForEach(OnboardingPage.allCases, id: \.self) { each in
                    Circle()
                        .fill(each == page ? Color.primary : Color.secondary.opacity(0.35))
                        .frame(width: 6, height: 6)
                }
            }
            .accessibilityHidden(true)
            HStack(spacing: 8) { buttons }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    @ViewBuilder private var buttons: some View {
        switch page {
        case .music:
            Button("Not Now") { settings.musicOn = false; moveOn() }
            Button("Turn On") { settings.musicOn = true; moveOn() }
                .modifier(MainButton())
        case .shelf:
            Button("Not Now") { settings.screenshotsToShelf = false; moveOn() }
            Button("Turn On") { settings.screenshotsToShelf = true; moveOn() }
                .modifier(MainButton())
        case .clipboard where !settings.welcomeWaitsForClipboard:
            Button("Not Now") { settings.clipboardOn = false; moveOn() }
            Button("Turn On") {
                settings.clipboardOn = true
                clipboard.start()   // looks at once, so if macOS asks, it asks here
                settings.welcomeWaitsForClipboard = clipboard.needsPermission
                explainsClipboard = clipboard.needsPermission
                if !clipboard.needsPermission { moveOn() }
            }
                .modifier(MainButton())
        case .clipboard:
            Button("Continue") { settings.welcomeWaitsForClipboard = false; moveOn() }
                .modifier(MainButton())
        case .levels where !levelsTurnedOn:
            Button("Not Now") {
                for kind in LevelKind.allCases { levels.turn(kind, on: false) }
                moveOn()
            }
            Button("Turn On") {
                levels.turn(.volume, on: showsVolume)
                levels.turn(.brightness, on: showsBrightness)
                if levels.takesAnyKey && !AXIsProcessTrusted() { askAccessibility() }
                levelsTurnedOn = levels.takesAnyKey
                if !levelsTurnedOn { moveOn() }
            }
            .modifier(MainButton())
        case .done:
            Button("Done", action: finish)
                .modifier(MainButton())
        default:
            Button("Continue", action: moveOn)
                .modifier(MainButton())
        }
    }

    private func moveOn() {
        if let next = page.next { go(to: next, back: false) } else { finish() }
    }

    /// Turns the page, sliding forward or back. The direction is set first and the page
    /// changes a moment later: the page leaving keeps the slide it was last drawn with, so it
    /// must be drawn once with the new direction before it goes.
    private func go(to newPage: OnboardingPage, back: Bool) {
        guard back != goingBack else { page = newPage; return }
        goingBack = back
        DispatchQueue.main.async { page = newPage }
    }
}

/// The page's main button (Continue, Turn On, Done): Ember rose, and the Return key.
private struct MainButton: ViewModifier {
    func body(content: Content) -> some View {
        content
            .buttonStyle(.borderedProminent)
            .tint(PillStyle.glowColor)
            .keyboardShortcut(.defaultAction)
    }
}

/// The app icon at the top of the first and last pages; on the last, its rose glow fades in.
private struct AppIcon: View {
    let glows: Bool
    @State private var lit = false

    var body: some View {
        Image(nsImage: NSApp.applicationIconImage)
            .resizable()
            .frame(width: 72, height: 72)
            .shadow(color: PillStyle.glowColor.opacity(glows && lit ? 0.6 : 0), radius: 14)
            .shadow(color: .black.opacity(0.2), radius: 6, y: 3)
            .accessibilityHidden(true)
            .onAppear {
                withAnimation(.easeOut(duration: 1.2).delay(0.3)) { lit = true }
            }
    }
}

/// "Waiting for Accessibility…" until macOS allows it, then "Allowed". Checked every second.
private struct AccessibilityStatus: View {
    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            if AXIsProcessTrusted() {
                Label("Allowed", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                Label("Waiting for Accessibility… Allow Ember in System Settings.", systemImage: "hourglass")
                    .foregroundStyle(.secondary)
            }
        }
    }
}
