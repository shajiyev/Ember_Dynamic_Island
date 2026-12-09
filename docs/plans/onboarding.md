# Onboarding Implementation Plan

**Goal:** Greet the user with "hello" in the notch on the first launch, then ask in a short
window for the glow and for each feature that needs a permission.

**Spec:** docs/specs/onboarding.md.

**Build and test:** as in docs/plans/settings.md (clean `Build/Products` first; Debug and
Release with no warnings).

## Part 1: Onboarding

### Task 1: The rules
- [x] Tests first: the pages' order, Back and Continue (`OnboardingPage`); `onboarded` saved,
  off at first, untouched by Reset; `prepareForOnboarding()` turns Music off; Show Welcome
  Again found in search on About.
- [x] Tests first: the pill holds the panel open while the greeting shows (pointer leaving,
  the close delay and the shortcut do nothing) and a close request ends it
  (`PillModel`, `PillController.showWelcome`); the hello path stays in its box.

### Task 2: The greeting and the window
- [x] The written "hello" with its gradient and the timing; Reduce Motion.
- [x] The window and its six pages; first launch and Show Welcome Again; Volume &
  Brightness asks for Accessibility on Turn on. CLEAN, TEST, BUILD (Debug and Release, no
  warnings): 561 tests pass.
- [x] Asked after the check: the h rises into its loop without a corner.
- [x] The user checks on screen (first launch from a clean state, each page, closing early,
  Show Welcome Again). Checkpoint and commit.

## Part 2: The premium look (2026-12-09)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans to implement this part task-by-task. Steps
> use checkbox (`- [ ]`) syntax for tracking.

**Goal:** the onboarding window restyled to feel premium and Ember's own: an overview page
first, Dusk-coloured tiles, cards, frosted glass on macOS 26 with a rose glow, and Open
Settings on the last page. Behaviour is unchanged.

**Spec:** docs/specs/onboarding.md, sections 2 and 4, "The palette: Dusk", "How it is
built", Gotchas, Tests (agreed 2026-12-09).

**Architecture:** two shared pieces in a new `Ember/Look/` folder (the Dusk palette, pure;
the coloured tile view), then the onboarding's own look in `OnboardingLook.swift`
(background, glow, card and its rows), used by a restyled `OnboardingView`. The page model
(`OnboardingPage`) gains the overview page, each page's tile and its lines.

**Tech stack:** Swift 6, SwiftUI, Swift Testing; macOS 15+ (`Group(subviews:)` is macOS
15), glass behind `if #available(macOS 26.0, *)`.

### Global constraints

- Fonts unchanged: titles `.font(.title2.weight(.semibold))`, lines the body text
  (secondary). Only placement, words and colours change.
- Glass only on macOS 26 and later; macOS 15 keeps the window's standard background.
- Window 540 × 580 on every page.
- Behaviour unchanged: Turn on, Not now, closing early, Show Welcome Again (spec section 3).
- Settings' sidebar keeps its colours (`SettingsPage.color`) and `SettingsIcon` until the
  Settings redesign.
- `Ember/` is a synced folder: new files join the app with no project-file edit.
- No absolute `/Users/...` paths in code or docs. The user makes every commit.

### Build and test

Run from the repository root. Clean first (memory: an incremental run once tested a stale
bundle):

```bash
# CLEAN
rm -rf DerivedData/Build/Products

# TEST
xcodebuild test -project Ember.xcodeproj -scheme Ember -destination 'platform=macOS' \
  -derivedDataPath DerivedData 2>&1 | grep -E "^[✔✘◇]|\*\* TEST|: error:"

# BUILD (Debug, then the same with -configuration Release; no warnings in either)
xcodebuild -project Ember.xcodeproj -scheme Ember -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath DerivedData build 2>&1 | grep -E "\*\* BUILD|: error:|: warning:"
```

### Task 3: The Dusk palette and the tile

**Files:**
- Create: `Ember/Look/Palette.swift`
- Create: `Ember/Look/FeatureTile.swift`
- Create: `EmberTests/PaletteTests.swift`

**Interfaces:**
- Consumes: `SettingsPage` (`Ember/Settings/SettingsPage.swift`, all 12 cases);
  `GlowColors.color(hex:) -> Color?` (`Ember/Pill/GlowColors.swift`).
- Produces: `Palette.hex(_ feature: SettingsPage) -> String` ("#RRGGBB"),
  `Palette.dusk(_ feature: SettingsPage) -> Color`;
  `FeatureTile(symbol: String, color: Color, size: CGFloat = 26)`.

- [x] **Step 1: Write the failing tests** in `EmberTests/PaletteTests.swift`:

```swift
import Testing
@testable import Ember

struct PaletteTests {
    @Test func glowIsEmberRose() {
        #expect(Palette.hex(.glow) == "#D9776B")
    }

    @Test func everyFeatureHasItsOwnColourButFeedbackAndAboutShareOne() {
        let pages = SettingsPage.allCases.filter { $0 != .about }
        #expect(Set(pages.map(Palette.hex)).count == pages.count)
        #expect(Palette.hex(.feedback) == Palette.hex(.about))
    }

    @Test func everyColourIsAValidHexCode() {
        for page in SettingsPage.allCases {
            #expect(GlowColors.color(hex: Palette.hex(page)) != nil)
        }
    }
}
```

- [x] **Step 2: Run the tests; they fail** (CLEAN, TEST): `cannot find 'Palette' in scope`.

- [x] **Step 3: Write `Ember/Look/Palette.swift`:**

```swift
import SwiftUI

/// Dusk, Ember's own colours, one per feature (docs/specs/onboarding.md, "The palette:
/// Dusk"): the "hello" gradient's rose, pink, violet and blue with softened warm and green
/// tones. The onboarding's tiles use it; Settings' sidebar moves to it in the Settings
/// redesign.
nonisolated enum Palette {
    /// The feature's colour as "#RRGGBB".
    static func hex(_ feature: SettingsPage) -> String {
        switch feature {
        case .glow: return "#D9776B"   // Ember rose, as PillStyle.glowColor
        case .music: return "#D9587A"
        case .timer: return "#F08A3C"
        case .calendar: return "#8B6CE8"
        case .shelf: return "#B98559"
        case .levels: return "#4F7FE6"
        case .battery: return "#4FAE7A"
        case .keepAwake: return "#2FA3A0"
        case .general: return "#8C8A93"
        case .permissions: return "#A564D3"
        case .feedback, .about: return "#6B6972"
        }
    }

    /// The feature's colour. Every code above is valid (PaletteTests), so it never falls back.
    static func dusk(_ feature: SettingsPage) -> Color {
        GlowColors.color(hex: hex(feature)) ?? .gray
    }
}
```

- [x] **Step 4: Write `Ember/Look/FeatureTile.swift`** (the same drawing as Settings'
  private `SettingsIcon`, sized):

```swift
import SwiftUI

/// A white SF Symbol on a rounded square filled with a gradient of its colour, with a thin
/// light edge and a soft shadow in the same colour: 26 pt in rows, 60 pt at the top of an
/// onboarding page (docs/specs/onboarding.md, section 4). Settings' sidebar icons move to it
/// in the Settings redesign.
struct FeatureTile: View {
    let symbol: String
    let color: Color
    var size: CGFloat = 26

    var body: some View {
        let corner: CGFloat = size > 26 ? 15 : 8
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(LinearGradient(colors: [color, color.opacity(0.7)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(.white.opacity(0.2), lineWidth: 0.7)
                    .blendMode(.plusLighter)
            }
            .shadow(color: color.opacity(0.35), radius: size / 13, y: size / 26)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size / 2, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)
    }
}
```

- [x] **Step 5: Run the tests; they pass** (CLEAN, TEST), then BUILD Debug: no warnings.

- [x] **Step 6: Checkpoint.** Nothing to see yet (no view uses the tile). Prepare the
  commit for the user: `Ember/Look/Palette.swift`, `Ember/Look/FeatureTile.swift`,
  `EmberTests/PaletteTests.swift`; message "Added Ember's Dusk palette and its coloured
  tile". (The user may fold it into Task 4's commit.)

### Task 4: The pages in the new look

**Files:**
- Modify: `Ember/Onboarding/OnboardingPage.swift` (whole file below)
- Create: `Ember/Onboarding/OnboardingLook.swift`
- Modify: `Ember/Onboarding/OnboardingView.swift` (whole file below)
- Modify: `Ember/Onboarding/OnboardingWindow.swift` (the size, Open Settings)
- Modify: `Ember/EmberApp.swift:38-39` (pass Open Settings)
- Modify: `Ember/Settings/GlowColorRow.swift:55` (`ColorChoices` no longer private)
- Test: `EmberTests/OnboardingTests.swift`

**Interfaces:**
- Consumes: `Palette.dusk(_:)`, `FeatureTile(symbol:color:size:)` (Task 3);
  `SlidingPicker(title:selection:options:)`; `ColorChoices(color:ringsChoice:)`;
  `CalendarLook.switchTitle(_:)`, `calendar.shows(_:)`, `calendar.turn(_:on:) async`;
  `LevelLook.switchTitle(_:)`, `levels.turn(_:on:)`, `levels.takesAnyKey`;
  `ScreenshotThumbnail.isOn`, `ScreenshotThumbnail.set(_:)`; `LaunchAtLogin.status`,
  `LaunchAtLogin.turn(on:)`; `SettingsItem.glowColor.title`; `PillStyle.glowColor`;
  `settingsWindow.show(page:)`.
- Produces: `OnboardingPage.overview`, `OnboardingPage.tile: (feature: SettingsPage,
  symbol: String)?`, `OnboardingPage.lines: String` (`symbolName` is removed);
  `OnboardingLook.windowSize`; `OnboardingBackground` (view modifier); `OnboardingCard`,
  `CardCell`, `CardRow`, `FeatureRow`, `NoteRow`; `OnboardingWindow(…, openSettings:)`.

- [x] **Step 1: Write the failing tests.** In `EmberTests/OnboardingTests.swift`, replace
  `thePagesGoGlowMusicCalendarShelfLevelsHowToDone` with these two (the rest stay):

```swift
    @Test func thePagesGoOverviewGlowMusicCalendarShelfLevelsHowToDone() {
        #expect(OnboardingPage.allCases == [.overview, .glow, .music, .calendar, .shelf, .levels, .howTo, .done])
        #expect(OnboardingPage.overview.next == .glow && OnboardingPage.howTo.next == .done)
        #expect(OnboardingPage.done.next == nil)
        #expect(OnboardingPage.glow.previous == .overview && OnboardingPage.overview.previous == nil)
    }

    @Test func theFirstAndLastPagesShowTheAppIconTheOthersAColouredTile() {
        #expect(OnboardingPage.allCases.filter { $0.tile == nil } == [.overview, .done])
        #expect(OnboardingPage.music.tile?.feature == .music)
        #expect(OnboardingPage.levels.tile?.feature == .levels)
        #expect(OnboardingPage.howTo.tile?.feature == .glow)
    }
```

- [x] **Step 2: Run the tests; they fail** (CLEAN, TEST): `type 'OnboardingPage' has no
  member 'overview'`.

- [x] **Step 3: Replace `Ember/Onboarding/OnboardingPage.swift`:**

```swift
import Foundation

/// The onboarding window's pages, in order (docs/specs/onboarding.md).
nonisolated enum OnboardingPage: CaseIterable {
    case overview
    case glow
    case music
    case calendar
    case shelf
    case levels
    case howTo
    case done

    var next: OnboardingPage? { Self.allCases.firstIndex(of: self).flatMap { Self.allCases.dropFirst($0 + 1).first } }

    var previous: OnboardingPage? {
        Self.allCases.firstIndex(of: self).flatMap { $0 > 0 ? Self.allCases[$0 - 1] : nil }
    }

    /// The pages that end with Not now and Turn on: their feature needs a permission.
    var asksTurnOn: Bool { self == .music || self == .shelf || self == .levels }

    var title: String {
        switch self {
        case .overview: return "Here's what Ember does"
        case .glow: return "Glow"
        case .music: return "Music"
        case .calendar: return "Calendar"
        case .shelf: return "Shelf"
        case .levels: return "Volume & Brightness"
        case .howTo: return "How to use Ember"
        case .done: return "You're all set"
        }
    }

    /// The few lines under the title.
    var lines: String {
        switch self {
        case .overview: return "Your notch lights up when something happens, and opens into quick tools."
        case .glow: return "A soft glow around the notch shows when something is happening. Watch the notch as you choose."
        case .music: return "Show what's playing in Apple Music or Spotify, with its controls in the panel."
        case .calendar: return "Your day's events and reminders beside the month. The month itself needs no permission."
        case .shelf: return "Drag files onto the notch to keep them at hand. Ember can also put every new screenshot there."
        case .levels: return "Show the volume and the screen's brightness in the pill, instead of macOS's own."
        case .howTo: return "A few things worth knowing."
        case .done: return "Ember is in your notch. You can change any of this later in Settings."
        }
    }

    /// The tile at the top of the page: the feature whose Dusk colour it takes, and its
    /// symbol. Nil on the first and last pages, which show the app icon instead.
    var tile: (feature: SettingsPage, symbol: String)? {
        switch self {
        case .overview, .done: return nil
        case .glow: return (.glow, "sparkles")
        case .music: return (.music, "music.note")
        case .calendar: return (.calendar, "calendar")
        case .shelf: return (.shelf, "tray.full")
        case .levels: return (.levels, "speaker.wave.2.fill")
        case .howTo: return (.glow, "hand.point.up.left.fill")
        }
    }
}
```

- [x] **Step 4: Create `Ember/Onboarding/OnboardingLook.swift`:**

```swift
import SwiftUI

/// The onboarding window's look (docs/specs/onboarding.md, section 4).
nonisolated enum OnboardingLook {
    /// The same on every page, so the window never resizes as the page turns; the overview,
    /// the tallest page, sets it.
    static let windowSize = CGSize(width: 540, height: 580)
}

/// Frosted glass behind the window on macOS 26 and later, with Ember rose glowing down from
/// the middle of the top edge, as if from the notch.
struct OnboardingBackground: ViewModifier {
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background { glow }
            .modifier(Glass())
    }

    private var glow: some View {
        RadialGradient(colors: [PillStyle.glowColor.opacity(colorScheme == .dark ? 0.42 : 0.30),
                                PillStyle.glowColor.opacity(0.06),
                                .clear],
                       center: .top, startRadius: 0, endRadius: OnboardingLook.windowSize.height * 0.55)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

/// Glass on macOS 26 and later; before 26 nothing of our own, so the window keeps its
/// standard background, as Settings does (a background behind Settings froze scrolling on
/// macOS 15, decisions 2026-12-03; both windows keep one rule).
private struct Glass: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.background {
                Color.clear   // only the glass shows, not a filled shape
                    .glassEffect(.regular, in: .rect(cornerRadius: 18))
                    .ignoresSafeArea()
            }
        } else {
            content
        }
    }
}

/// The rounded card under a page's lines: its rows one under another, divided by hairlines.
struct OnboardingCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    if index > 0 { Divider().padding(.leading, 12) }
                    row
                }
            }
        }
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(.white.opacity(colorScheme == .dark ? 0.06 : 0.75)))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
            .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5))
    }
}

/// A card row's padding, its content on the left.
struct CardCell<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }
}

/// A title (and a grey line under it) on the left, a control on the right.
struct CardRow<Control: View>: View {
    let title: String
    let detail: String?
    let control: Control

    init(_ title: String, detail: String? = nil, @ViewBuilder control: () -> Control) {
        self.title = title
        self.detail = detail
        self.control = control()
    }

    var body: some View {
        CardCell {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    if let detail {
                        Text(detail)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 12)
                control
            }
        }
    }
}

/// A small tile, a name in semibold and a grey line: the overview's features and How to
/// use's tips.
struct FeatureRow: View {
    let symbol: String
    let color: Color
    let title: String
    let line: String

    var body: some View {
        CardCell {
            HStack(spacing: 11) {
                FeatureTile(symbol: symbol, color: color)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).fontWeight(.semibold)
                    Text(line).font(.callout).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}

/// A note about the permission macOS will ask for, beside a lock.
struct NoteRow: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        CardCell {
            HStack(spacing: 11) {
                FeatureTile(symbol: "lock.fill", color: Palette.dusk(.general))
                Text(text)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
```

- [x] **Step 5: In `Ember/Settings/GlowColorRow.swift:55`,** change
  `private struct ColorChoices: View {` to `struct ColorChoices: View {` (the Glow page's
  card uses it outside a Form).

- [x] **Step 6: Replace `Ember/Onboarding/OnboardingView.swift`:**

```swift
import ApplicationServices
import SwiftUI

/// The onboarding window's pages (docs/specs/onboarding.md): a tile, a title, a few lines and
/// the page's card, with Back, the page dots and the page's buttons at the bottom.
struct OnboardingView: View {
    @Bindable var settings: AppSettings
    let calendar: CalendarModel
    let levels: LevelModel
    let askAccessibility: () -> Void
    let openSettings: () -> Void
    let finish: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = OnboardingPage.allCases[0]
    /// Whether the last move was Back, so the pages slide the other way.
    @State private var goingBack = false
    /// Volume & Brightness: the two choices before Turn on, and whether it was pressed.
    @State private var showsVolume = true
    @State private var showsBrightness = true
    @State private var levelsTurnedOn = false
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
        .modifier(OnboardingBackground())
        .animation(.smooth(duration: 0.35), value: page)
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
            AppIcon(glows: page == .done)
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
                FeatureRow(symbol: "timer", color: Palette.dusk(.timer),
                           title: "Timer & Calendar", line: "Focus sprints and your next event.")
                FeatureRow(symbol: "tray.full", color: Palette.dusk(.shelf),
                           title: "Shelf", line: "Drop files on the notch, keep them close.")
                FeatureRow(symbol: "speaker.wave.2.fill", color: Palette.dusk(.levels),
                           title: "Volume & Brightness", line: "Levels that grow out of the notch.")
                FeatureRow(symbol: "cup.and.saucer.fill", color: Palette.dusk(.keepAwake),
                           title: "Battery & Keep awake", line: "Charging alerts, and a Mac that stays awake.")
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
                CardRow("macOS screenshot thumbnail",
                        detail: "While it shows, a screenshot reaches the shelf only when it goes, after about 5 seconds.") {
                    Toggle("macOS screenshot thumbnail", isOn: Binding(
                        get: { thumbnailOn },
                        set: { on in
                            ScreenshotThumbnail.set(on)
                            thumbnailOn = ScreenshotThumbnail.isOn
                        }))
                        .labelsHidden()
                        .toggleStyle(.switch)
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
                FeatureRow(symbol: "cup.and.saucer.fill", color: Palette.dusk(.keepAwake),
                           title: "The cup tab", line: "Keeps your Mac awake for a while.")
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
```

  (The old `Lines` and `HowToRow` views are gone: the header draws the lines, and
  `FeatureRow` the tips.)

- [x] **Step 7: The window.** In `Ember/Onboarding/OnboardingWindow.swift`:
  - add `/// Opens Settings (the last page's Open Settings).` and
    `private let openSettings: () -> Void` after `askAccessibility`;
  - change the initialiser to
    `init(settings: AppSettings, calendar: CalendarModel, levels: LevelModel, askAccessibility: @escaping () -> Void, openSettings: @escaping () -> Void)`
    and set `self.openSettings = openSettings` before `super.init()`;
  - in `makeWindow()`, build the view as

```swift
        let view = OnboardingView(settings: settings, calendar: calendar, levels: levels,
                                  askAccessibility: askAccessibility,
                                  openSettings: { [weak self] in
                                      self?.window?.close()   // finishes onboarding, as Done does
                                      self?.openSettings()
                                  },
                                  finish: { [weak self] in self?.window?.close() })
```

  - replace `window.setContentSize(NSSize(width: 520, height: 420))` with
    `window.setContentSize(OnboardingLook.windowSize)`.

  In `Ember/EmberApp.swift:38-39`, pass Open Settings:

```swift
    lazy var onboardingWindow = OnboardingWindow(settings: settings, calendar: calendar, levels: levels,
                                                 askAccessibility: { [weak self] in self?.mediaKeys.start(askForAccess: true) },
                                                 openSettings: { [weak self] in self?.settingsWindow.show() })
```

  (Closing calls `NSApp.stepBack()`, which waits for Ember to leave the front, so the
  Settings window shown right after keeps Ember in front.)

- [x] **Step 8: Run the tests; they pass** (CLEAN, TEST). BUILD Debug and Release: no
  warnings.

- [x] **Step 9: Look at it.** Run Ember, Settings → About → Show Welcome Again, and go
  through every page in light mode and in dark mode on macOS 26: the frosted window with
  the rose glow, the tiles in Dusk, nothing cut off on the overview, the page dots centred,
  the rose main buttons, Back and the slide both ways, Reduce Motion (pages fade), the Glow
  page changing the real notch, Volume & Brightness's Turn on showing the waiting line,
  Open Settings closing the window and opening Settings. Tune by eye only what the spec
  leaves loose (the glow's reach, paddings) and write any change into the spec.

### Task 5: Checks by hand, release note and checkpoint

- [x] **Step 1: The user checks on macOS 26** (light and dark), from a fresh settings
  domain (`defaults delete io.github.shajiyev.Ember` with Ember quit, then a first launch)
  and from Show Welcome Again: each page, closing early, Open Settings.
- [x] **Step 2: The user checks on macOS 15 in the VM** (a new build under a new file name
  in the shared folder, memory "macOS 15 VM testing"): the solid background, the glow, the
  card, the slide.
- [x] **Step 3: Release note.** In the next release's notes (`docs/releases/1.0.2.md`
  today; the user names the version at release), under **Improved**: "**Welcome:** a new
  look for the setup window, with a page on what Ember does and Open Settings at the end."
- [x] **Step 4: Checkpoint** (global protocol): roadmap Current status, features.md #0,
  the spec's Key files / Gotchas / Tests as built, decisions.md (2026-12-09: demos dropped
  for a premium look; the Dusk palette; frosted on 26, solid on 15; the fonts kept; released
  together with the Settings redesign). Check the diff for secrets and personal paths.
  Prepare the file list and the commit message for the user.

**Done 2026-12-10.** Asked while checking, and built: the thumbnail switch renamed "Hide
macOS screenshot thumbnail" (onboarding and Settings), the pages put in the website's
order, and a Keep Awake page added (nine pages; the cup tip left How to use). 618 tests
pass; Debug and Release with no warnings; checked by the user on macOS 26 and in the macOS
15 VM.
