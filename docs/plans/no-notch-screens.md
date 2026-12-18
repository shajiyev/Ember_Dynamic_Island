# Screens without a notch (#28) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development
> (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps
> use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ember shows its island on every screen: the notch on a MacBook with one, and a
capsule in the menu bar on external monitors and MacBooks without a notch, with Settings →
Displays (Show on, Island width, Hide automatically, Show live activities while hidden).

**Spec:** docs/specs/no-notch-screens.md.

**Architecture:** `NotchGeometry` gains a capsule shape next to the notch. Three small pure
rule types decide which screens get an island (`ScreenChoice`), whether a capsule is tucked
away (`IslandVisibility`), and where a level shows (`NotchGeometry.showsLevelInside`). A new
coordinator, `IslandScreens`, keeps one `PillController` per chosen screen, watches the
screens and the pointer, and hands every island the same activities, levels and settings;
the app talks to it instead of one controller.

**Tech Stack:** Swift, SwiftUI, AppKit (`NSScreen`, `NSEvent` monitors), Swift Testing.

## Global Constraints

- Minimum macOS 14.0; anything newer needs `if #available`.
- The app and test targets use `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`; pure value types
  are `nonisolated`. Every file imports each module it uses (`MEMBER_IMPORT_VISIBILITY`).
- Files under `Ember/` and `EmberTests/` are picked up by Xcode automatically.
- No secrets, personal paths or signing Team ID in any file.
- A screen with a notch looks and behaves exactly as today. Every notch test keeps passing
  unchanged.
- Changed after the first looks, 2026-12-13 (the code blocks of Tasks 1–5 show the first
  values): a level no longer shows inside an idle capsule (hovering it opened the panel);
  it grows down below as on the notch, a resting capsule widening to 200 pt for it.
  Capsule sizes: rest width 60 pt by default (100 until 2026-12-13, 90 until 2026-12-16), 30…80 pt (70…130 until 2026-12-15, 50…100 until 2026-12-16); drawn notch 185 pt by default, 125…225 pt; height two thirds of the
  menu bar's, centred in it; true half-circle ends; the glow even all round; the open
  panel's top row 32 pt on a capsule.
- Defaults: Show on = The screen with the pointer; Hide automatically off; Show live
  activities while hidden on.
- Build and test with the commands below (scratch `-derivedDataPath`: another session may be
  building). Run CLEAN before TEST after scripted edits or when a test that should fail
  passes.
- The user makes every commit. Each task ends by updating the roadmap's **In progress** line
  and giving one paste-ready command on **one physical line**:
  `git add <paths> && git commit -m "<past tense>" -m $'- first\n- second' && git push`, with
  no co-author line. Implementers never run git commands that change state.

```bash
# TEST
xcodebuild test -project Ember.xcodeproj -scheme Ember -destination 'platform=macOS' \
  -derivedDataPath DerivedData 2>&1 | grep -E "^✘|Test run with|\*\* TEST|: error:"
# BUILD (both configurations)
for c in Debug Release; do xcodebuild -project Ember.xcodeproj -scheme Ember -configuration $c \
  -destination 'platform=macOS' -derivedDataPath DerivedData build 2>&1 | grep -E "\*\* BUILD|: error:|: warning:"; done
# CLEAN
xcodebuild clean -project Ember.xcodeproj -scheme Ember -derivedDataPath DerivedData >/dev/null
```

Before Task 1, run TEST once and note the count (`Test run with N tests`).

---

### Task 1: The capsule's geometry

**Files:**
- Create: `Ember/Pill/ScreenInfo.swift`
- Modify: `Ember/Pill/NotchGeometry.swift`
- Test: `EmberTests/NotchGeometryTests.swift`, create `EmberTests/ScreenInfoTests.swift`

**Interfaces:**
- Produces: `ScreenInfo(id:frame:topLeftArea:topRightArea:menuBarHeight:)`, `.hasNotch`;
  `ScreenInfo(_ screen: NSScreen)`; `NSScreen.displayID`;
  `IslandShape` (`.notch`, `.capsule`); `NotchGeometry.shape`, `.topGap`,
  `NotchGeometry(capsuleOn:menuBarHeight:width:openSize:openSideRoom:)`,
  `NotchGeometry.island(on:openSize:openSideRoom:capsuleWidth:) -> NotchGeometry`,
  `showsLevelInside(state:) -> Bool`; `PillMetrics.capsuleGap`, `.capsuleActivityWidth`,
  `.capsuleWidthRange`, `.capsuleDefaultWidth`. `notchRect` keeps its name and means "the
  island at rest" (the notch, or the capsule).

- [x] **Step 1: Write the failing tests.** Create `EmberTests/ScreenInfoTests.swift`:

```swift
import CoreGraphics
import Testing
@testable import Ember

struct ScreenInfoTests {
    private let frame = CGRect(x: 0, y: 0, width: 1512, height: 982)

    @Test func aScreenWithBothSideAreasAndAGapBetweenThemHasANotch() {
        let screen = ScreenInfo(id: 1, frame: frame,
                                topLeftArea: CGRect(x: 0, y: 950, width: 663, height: 32),
                                topRightArea: CGRect(x: 848, y: 950, width: 664, height: 32),
                                menuBarHeight: 32)
        #expect(screen.hasNotch)
    }

    @Test func aScreenWithoutSideAreasOrWithoutAGapHasNone() {
        #expect(!ScreenInfo(id: 2, frame: frame, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24).hasNotch)
        let half = CGRect(x: 0, y: 950, width: 756, height: 32)
        #expect(!ScreenInfo(id: 3, frame: frame, topLeftArea: half, topRightArea: half, menuBarHeight: 24).hasNotch)
    }
}
```

Add to `NotchGeometryTests` (inside the struct, at the end):

```swift
    // A 2560 × 1440 monitor to the right of the 14" MacBook Pro, with a 24 pt menu bar.
    private let monitor = CGRect(x: 1512, y: 0, width: 2560, height: 1440)

    private func capsule(width: CGFloat = 130, openSideRoom: CGFloat = 0) -> NotchGeometry {
        NotchGeometry(capsuleOn: monitor, menuBarHeight: 24, width: width,
                      openSize: CGSize(width: 620, height: 200), openSideRoom: openSideRoom)
    }

    @Test func theCapsuleFloatsCentredInTheMenuBar() {
        let geometry = capsule()
        #expect(geometry.shape == .capsule)
        #expect(geometry.notchRect == CGRect(x: 2727, y: 1418, width: 130, height: 20))
        #expect(geometry.topGap == 2)
    }

    @Test func theCapsulesWidthIsHeldToItsRange() {
        #expect(capsule(width: 300).notchRect.width == 160)
        #expect(capsule(width: 50).notchRect.width == 100)
    }

    @Test func aLiveActivityWidensTheCapsuleTo200PointsOnly() {
        #expect(capsule().rect(for: .active) == CGRect(x: 2692, y: 1418, width: 200, height: 20))
    }

    @Test func thePanelGrowsDownFromTheCapsulesTop() {
        #expect(capsule().rect(for: .open) == CGRect(x: 2482, y: 1238, width: 620, height: 200))
        #expect(capsule(openSideRoom: 300).rect(for: .open).width == 730)
    }

    @Test func theCapsulesWindowReachesTheTopOfTheScreen() throws {
        #expect(capsule().windowFrame.maxY == monitor.maxY)
        #expect(try geometry().windowFrame.maxY == builtIn.maxY)
    }

    @Test func theNotchHasNoGap() throws {
        #expect(try geometry().shape == .notch)
        #expect(try geometry().topGap == 0)
    }

    @Test func aLevelShowsInsideOnlyACapsuleAtRest() throws {
        #expect(capsule().showsLevelInside(state: .rest))
        #expect(!capsule().showsLevelInside(state: .active))
        #expect(!capsule().showsLevelInside(state: .open))
        #expect(try !geometry().showsLevelInside(state: .rest))
    }

    @Test func aScreenGetsItsNotchOrElseACapsule() {
        let notched = ScreenInfo(id: 1, frame: builtIn, topLeftArea: left, topRightArea: right, menuBarHeight: 32)
        let plain = ScreenInfo(id: 2, frame: monitor, topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)
        let size = CGSize(width: 620, height: 200)
        #expect(NotchGeometry.island(on: notched, openSize: size, openSideRoom: 0, capsuleWidth: 130).shape == .notch)
        #expect(NotchGeometry.island(on: plain, openSize: size, openSideRoom: 0, capsuleWidth: 140).notchRect.width == 140)
    }
```

- [x] **Step 2: Run TEST.** Expected: build errors, `ScreenInfo` and `capsuleOn` not found.

- [x] **Step 3: Implement.** Create `Ember/Pill/ScreenInfo.swift`:

```swift
import AppKit

/// One screen, as the island needs it: where it is, its notch (the two strips macOS reports
/// beside it), and its menu bar's height.
nonisolated struct ScreenInfo: Equatable {
    let id: CGDirectDisplayID
    let frame: CGRect
    let topLeftArea: CGRect?
    let topRightArea: CGRect?
    let menuBarHeight: CGFloat

    /// Both strips are there and leave room between them: the same test as `NotchGeometry`.
    var hasNotch: Bool {
        guard let topLeftArea, let topRightArea, topLeftArea.height > 0 else { return false }
        return frame.width - topLeftArea.width - topRightArea.width > 0
    }
}

extension ScreenInfo {
    init(_ screen: NSScreen) {
        // The menu bar is what the visible frame leaves at the top; a hidden menu bar, or a
        // screen without one, leaves nothing, so the system's height stands in.
        let menuBar = screen.frame.maxY - screen.visibleFrame.maxY
        self.init(id: screen.displayID, frame: screen.frame,
                  topLeftArea: screen.auxiliaryTopLeftArea, topRightArea: screen.auxiliaryTopRightArea,
                  menuBarHeight: menuBar > 0 ? menuBar : NSStatusBar.system.thickness)
    }
}

extension NSScreen {
    /// The display's number, the same for as long as it stays connected.
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }
}
```

In `Ember/Pill/NotchGeometry.swift`, add to `PillMetrics` after `songStripHeight`:

```swift
    /// The space above and below the capsule on a screen without a notch, so it floats in
    /// the menu bar.
    static let capsuleGap: CGFloat = 2
    /// The capsule's width while a live activity shows; the activity's content goes inside.
    static let capsuleActivityWidth: CGFloat = 200
    /// The capsule's width at rest (Settings → Displays → Island width): at most 80% of the
    /// activity width, so an activity always visibly grows out of it.
    static let capsuleWidthRange: ClosedRange<CGFloat> = 100...160
    static let capsuleDefaultWidth: CGFloat = 130
```

Above `struct NotchGeometry`, add:

```swift
/// The island's outline: the real notch, or a capsule drawn in the menu bar of a screen
/// without one.
nonisolated enum IslandShape: Equatable {
    case notch
    case capsule
}
```

Change the struct's comment and stored properties to:

```swift
/// Where the island is on one screen, and the rectangle the pill fills in each state.
/// Rectangles use AppKit screen coordinates: origin at the bottom left, y pointing up.
nonisolated struct NotchGeometry: Equatable {
    /// The island at rest: the notch, or the capsule on a screen without one.
    let notchRect: CGRect
    let shape: IslandShape
    /// The open panel's size: the size handed over by the app, made wider when its content
    /// needs more room beside the island (`openSideRoom`).
    let openSize: CGSize

    /// Between the top of the screen and the island: none for the notch.
    var topGap: CGFloat { shape == .capsule ? PillMetrics.capsuleGap : 0 }
```

In the notch initializer, add `shape = .notch` after the `notchRect = …` statement. After that
initializer, add:

```swift
    /// A capsule centred at the top of a screen without a notch, inside its menu bar, with
    /// `PillMetrics.capsuleGap` above and below it. `width` is held to
    /// `PillMetrics.capsuleWidthRange`.
    init(capsuleOn screenFrame: CGRect, menuBarHeight: CGFloat, width: CGFloat, openSize: CGSize,
         openSideRoom: CGFloat = 0) {
        let range = PillMetrics.capsuleWidthRange
        let width = min(max(width, range.lowerBound), range.upperBound)
        let height = menuBarHeight - 2 * PillMetrics.capsuleGap
        notchRect = CGRect(x: screenFrame.midX - width / 2, y: screenFrame.maxY - PillMetrics.capsuleGap - height,
                           width: width, height: height)
        shape = .capsule
        self.openSize = CGSize(width: max(openSize.width, width + 2 * openSideRoom), height: openSize.height)
    }

    /// The island for a screen: its notch, or a capsule `capsuleWidth` wide when it has none.
    static func island(on screen: ScreenInfo, openSize: CGSize, openSideRoom: CGFloat,
                       capsuleWidth: CGFloat) -> NotchGeometry {
        NotchGeometry(screenFrame: screen.frame, topLeftArea: screen.topLeftArea, topRightArea: screen.topRightArea,
                      openSize: openSize, openSideRoom: openSideRoom)
            ?? NotchGeometry(capsuleOn: screen.frame, menuBarHeight: screen.menuBarHeight, width: capsuleWidth,
                             openSize: openSize, openSideRoom: openSideRoom)
    }

    /// Whether a volume or brightness level shows inside the island, as a live activity
    /// does, rather than in the strip below: only on a capsule with nothing else on it.
    func showsLevelInside(state: PillState) -> Bool {
        shape == .capsule && state == .rest
    }
```

In `shapeRect(for:)`, make `.rest` and `.active` return the capsule's rectangles first:

```swift
        case .rest:
            if shape == .capsule { return notchRect }
            let extra = PillMetrics.bottomExtension
            return CGRect(x: notchRect.minX, y: notchRect.minY - extra,
                          width: notchRect.width, height: notchRect.height + extra)
        case .active:
            if shape == .capsule {
                let width = PillMetrics.capsuleActivityWidth
                return CGRect(x: notchRect.midX - width / 2, y: notchRect.minY, width: width, height: notchRect.height)
            }
            let extra = PillMetrics.bottomExtension
            return CGRect(x: notchRect.minX - PillMetrics.wingWidth, y: notchRect.minY - extra,
                          width: notchRect.width + 2 * PillMetrics.wingWidth, height: notchRect.height + extra)
```

In `windowFrame`, reach up over the gap to the top of the screen (so a tucked capsule's hover
strip in Task 7 sits at the screen's edge):

```swift
        return CGRect(x: open.minX - margin, y: open.minY - margin,
                      width: open.width + 2 * margin, height: open.height + margin + topGap)
```

and add to its comment: "It reaches the top of the screen, over the capsule's gap."

- [x] **Step 4: Run TEST.** Expected: `** TEST SUCCEEDED **`, 10 more tests.

- [x] **Step 5: Roadmap and commit.** Roadmap **In progress**: "#28 screens without a notch:
  Task 1 of 9 done (the capsule's geometry)". Give the user:
  `git add Ember/Pill/ScreenInfo.swift Ember/Pill/NotchGeometry.swift EmberTests/ScreenInfoTests.swift EmberTests/NotchGeometryTests.swift docs/roadmap.md && git commit -m "Added the capsule's geometry for screens without a notch" -m $'- A capsule centred in the menu bar, 100 to 160 pt wide at rest and 200 pt with an activity\n- A level shows inside a capsule at rest' && git push`

---

### Task 2: Which screens get an island

**Files:**
- Create: `Ember/Pill/ScreenChoice.swift`
- Test: `EmberTests/ScreenChoiceTests.swift`

**Interfaces:**
- Consumes: `ScreenInfo` (Task 1).
- Produces: `ShowOn` (`.pointerScreen`, `.allScreens`; raw values saved in Settings);
  `ScreenChoice.screen(containing: CGPoint, among: [ScreenInfo]) -> CGDirectDisplayID?`;
  `ScreenChoice.screens(for: ShowOn, among: [ScreenInfo], pointerScreen: CGDirectDisplayID?) -> [ScreenInfo]`;
  `ScreenChoice.reuse(from: [CGDirectDisplayID], to: [CGDirectDisplayID]) -> [CGDirectDisplayID: CGDirectDisplayID]`
  (each wanted screen → the screen whose island it takes over; missing = a new island).

- [x] **Step 1: Write the failing tests.** Create `EmberTests/ScreenChoiceTests.swift`:

```swift
import CoreGraphics
import Testing
@testable import Ember

struct ScreenChoiceTests {
    // The MacBook (main, with a notch) and a monitor to its right.
    private let macBook = ScreenInfo(id: 1, frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
                                     topLeftArea: CGRect(x: 0, y: 950, width: 663, height: 32),
                                     topRightArea: CGRect(x: 848, y: 950, width: 664, height: 32),
                                     menuBarHeight: 32)
    private let monitor = ScreenInfo(id: 2, frame: CGRect(x: 1512, y: 0, width: 2560, height: 1440),
                                     topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)

    @Test func thePointersScreenIsTheOneItIsOnTopEdgeIncluded() {
        #expect(ScreenChoice.screen(containing: CGPoint(x: 100, y: 100), among: [macBook, monitor]) == 1)
        #expect(ScreenChoice.screen(containing: CGPoint(x: 2000, y: 1440), among: [macBook, monitor]) == 2)
        #expect(ScreenChoice.screen(containing: CGPoint(x: -50, y: 100), among: [macBook, monitor]) == nil)
    }

    @Test func withThePointerOneIslandIsOnThePointersScreen() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: 2) == [monitor])
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: 1) == [macBook])
    }

    @Test func withThePointerNowhereKnownTheMainScreenHasIt() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: nil) == [macBook])
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [], pointerScreen: nil).isEmpty)
    }

    @Test func withAllScreensEveryScreenHasOne() {
        #expect(ScreenChoice.screens(for: .allScreens, among: [macBook, monitor], pointerScreen: 1) == [macBook, monitor])
    }

    @Test func withTheLidClosedTheMonitorHasIt() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [monitor], pointerScreen: 2) == [monitor])
    }

    @Test func anIslandMovingToAnotherScreenIsKept() {
        #expect(ScreenChoice.reuse(from: [1], to: [2]) == [2: 1])
    }

    @Test func islandsOnScreensStillWantedStayAndNewScreensGetNewOnes() {
        #expect(ScreenChoice.reuse(from: [1], to: [1, 2]) == [1: 1])
        #expect(ScreenChoice.reuse(from: [1, 2], to: [2]) == [2: 2])
        #expect(ScreenChoice.reuse(from: [], to: [1]).isEmpty)
    }
}
```

- [x] **Step 2: Run TEST.** Expected: build error, `ScreenChoice` not found.

- [x] **Step 3: Implement.** Create `Ember/Pill/ScreenChoice.swift`:

```swift
import CoreGraphics

/// Where the island shows (Settings → Displays → Show on). Saved by its raw value.
nonisolated enum ShowOn: String, CaseIterable {
    /// One island, on the screen the pointer is on.
    case pointerScreen
    /// An island on every screen.
    case allScreens
}

/// The rules for which screens get an island. No AppKit: the screens come in as values.
nonisolated enum ScreenChoice {
    /// The screen under `point` (AppKit coordinates), its top edge included: the pointer
    /// rests there when it is pushed against the top of the screen.
    static func screen(containing point: CGPoint, among screens: [ScreenInfo]) -> CGDirectDisplayID? {
        screens.first { screen in
            let frame = screen.frame
            return (frame.minX...frame.maxX).contains(point.x) && (frame.minY...frame.maxY).contains(point.y)
        }?.id
    }

    /// The screens that get an island, in the order given (macOS lists the main screen first).
    static func screens(for mode: ShowOn, among screens: [ScreenInfo],
                        pointerScreen: CGDirectDisplayID?) -> [ScreenInfo] {
        switch mode {
        case .allScreens:
            return screens
        case .pointerScreen:
            if let chosen = screens.first(where: { $0.id == pointerScreen }) { return [chosen] }
            return Array(screens.prefix(1))
        }
    }

    /// Which island each wanted screen takes over: its own if it has one, otherwise one left
    /// over from a screen no longer wanted, in order, so a single island moving between
    /// screens keeps its activities and state. A wanted screen missing from the result gets
    /// a new island; an island not taken over goes.
    static func reuse(from current: [CGDirectDisplayID],
                      to wanted: [CGDirectDisplayID]) -> [CGDirectDisplayID: CGDirectDisplayID] {
        var result: [CGDirectDisplayID: CGDirectDisplayID] = [:]
        for id in wanted where current.contains(id) { result[id] = id }
        var spare = current.filter { !wanted.contains($0) }
        for id in wanted where result[id] == nil && !spare.isEmpty {
            result[id] = spare.removeFirst()
        }
        return result
    }
}
```

- [x] **Step 4: Run TEST.** Expected: `** TEST SUCCEEDED **`, 7 more tests.

- [x] **Step 5: Roadmap and commit.** Roadmap **In progress**: "… Task 2 of 9 done (which
  screens)". Give the user:
  `git add Ember/Pill/ScreenChoice.swift EmberTests/ScreenChoiceTests.swift docs/roadmap.md && git commit -m "Added the rules for which screens get an island" -m $'- The screen with the pointer or all screens\n- An island moving to another screen is kept, with its state' && git push`

---

### Task 3: When a capsule hides

**Files:**
- Create: `Ember/Pill/IslandVisibility.swift`
- Test: `EmberTests/IslandVisibilityTests.swift`

**Interfaces:**
- Consumes: `IslandShape` (Task 1), `PillState`.
- Produces: `AutoHide(isOn:showsActivities:)` (defaults false, true);
  `IslandVisibility.isTucked(_ autoHide: AutoHide, shape: IslandShape, state: PillState, hasLevel: Bool, isPointerNear: Bool) -> Bool`.

- [x] **Step 1: Write the failing tests.** Create `EmberTests/IslandVisibilityTests.swift`:

```swift
import Testing
@testable import Ember

struct IslandVisibilityTests {
    private let hiding = AutoHide(isOn: true, showsActivities: true)

    private func tucked(_ autoHide: AutoHide, shape: IslandShape = .capsule, state: PillState = .rest,
                        hasLevel: Bool = false, near: Bool = false) -> Bool {
        IslandVisibility.isTucked(autoHide, shape: shape, state: state, hasLevel: hasLevel, isPointerNear: near)
    }

    @Test func nothingHidesWhileHideAutomaticallyIsOff() {
        #expect(!tucked(AutoHide()))
    }

    @Test func theNotchNeverHides() {
        #expect(!tucked(hiding, shape: .notch))
    }

    @Test func aCapsuleAtRestHidesUntilThePointerComesNear() {
        #expect(tucked(hiding))
        #expect(!tucked(hiding, near: true))
    }

    @Test func theOpenPanelNeverHides() {
        #expect(!tucked(hiding, state: .open))
    }

    @Test func aLiveActivityShowsTheCapsuleOnlyWhenAllowed() {
        #expect(!tucked(hiding, state: .active))
        #expect(tucked(AutoHide(isOn: true, showsActivities: false), state: .active))
    }

    @Test func aLevelAlwaysShowsTheCapsule() {
        #expect(!tucked(AutoHide(isOn: true, showsActivities: false), hasLevel: true))
    }
}
```

- [x] **Step 2: Run TEST.** Expected: build error, `AutoHide` not found.

- [x] **Step 3: Implement.** Create `Ember/Pill/IslandVisibility.swift`:

```swift
/// Settings → Displays: Hide automatically and Show live activities while hidden.
nonisolated struct AutoHide: Equatable {
    var isOn = false
    var showsActivities = true
}

/// Whether a capsule is tucked away above the top of the screen. A notch is never tucked:
/// at rest it already is the notch.
nonisolated enum IslandVisibility {
    static func isTucked(_ autoHide: AutoHide, shape: IslandShape, state: PillState, hasLevel: Bool,
                         isPointerNear: Bool) -> Bool {
        guard autoHide.isOn, shape == .capsule else { return false }
        if isPointerNear || state == .open { return false }
        // Ember turns macOS's own volume indicator off, so a level is the key's only feedback.
        if hasLevel { return false }
        if state == .active && autoHide.showsActivities { return false }
        return true
    }
}
```

- [x] **Step 4: Run TEST.** Expected: `** TEST SUCCEEDED **`, 6 more tests.

- [x] **Step 5: Roadmap and commit.** Roadmap **In progress**: "… Task 3 of 9 done (when a
  capsule hides)". Give the user:
  `git add Ember/Pill/IslandVisibility.swift EmberTests/IslandVisibilityTests.swift docs/roadmap.md && git commit -m "Added the rules for when a capsule hides" -m $'- Hidden at rest while Hide automatically is on, until the pointer comes near\n- Live activities show it when allowed; levels always do' && git push`

---

### Task 4: Settings → Displays

**Files:**
- Create: `Ember/Settings/DisplaysPage.swift`
- Modify: `Ember/Settings/AppSettings.swift`, `Ember/Settings/SettingsPage.swift`,
  `Ember/Settings/SettingsSearch.swift`, `Ember/Settings/SettingsView.swift`,
  `Ember/Look/Palette.swift`
- Test: `EmberTests/AppSettingsTests.swift`, `EmberTests/SettingsSearchTests.swift`

**Interfaces:**
- Consumes: `ShowOn` (Task 2), `PillMetrics.capsuleWidthRange`, `.capsuleDefaultWidth` (Task 1).
- Produces: `AppSettings.showOn: ShowOn`, `.islandWidth: Double`, `.hidesAutomatically: Bool`,
  `.activitiesWhileHidden: Bool`, `.autoHide: AutoHide`; `SettingsPage.displays`;
  `SettingsItem.showOn`, `.islandWidth`, `.hidesAutomatically`, `.activitiesWhileHidden`.
  Nothing applies them to the pill yet (Tasks 5–7 do).

- [x] **Step 1: Write the failing tests.** Add to `AppSettingsTests`:

```swift
    @Test func theDisplaysSettingsHaveTheSpecsDefaultsAndSurviveARelaunch() {
        let defaults = freshDefaults()
        let settings = AppSettings(defaults: defaults)
        #expect(settings.showOn == .pointerScreen)
        #expect(settings.islandWidth == 130)
        #expect(!settings.hidesAutomatically)
        #expect(settings.activitiesWhileHidden)
        settings.showOn = .allScreens
        settings.islandWidth = 150
        settings.hidesAutomatically = true
        settings.activitiesWhileHidden = false

        let relaunched = AppSettings(defaults: defaults)
        #expect(relaunched.showOn == .allScreens)
        #expect(relaunched.islandWidth == 150)
        #expect(relaunched.autoHide == AutoHide(isOn: true, showsActivities: false))
        relaunched.reset(.displays)
        #expect(relaunched.showOn == .pointerScreen)
        #expect(relaunched.islandWidth == 130)
        #expect(relaunched.autoHide == AutoHide())
    }

    @Test func theIslandWidthIsHeldTo100To160() {
        let settings = AppSettings(defaults: freshDefaults())
        settings.islandWidth = 400
        #expect(settings.islandWidth == 160)
        settings.islandWidth = 20
        #expect(settings.islandWidth == 100)
    }
```

In `SettingsSearchTests.pagesKeepTheirSidebarOrder`, the two new rows named "Show …" are now
found too; replace its two expectations with:

```swift
        #expect(SettingsSearch.matches("show") == [.showsMenuBarIcon, .alertsInFullScreen, .lastingPriority, .showOn,
                                                   .activitiesWhileHidden, .songOnChange, .timerInWings,
                                                   .timesUpExample, .calendarEvents, .reminders, .headsUpExample,
                                                   .batteryExample, .volumeInPill, .brightnessInPill, .showWelcome])
        #expect(SettingsSearch.pages(for: "show") == [.general, .displays, .music, .timer, .calendar, .battery, .levels, .about])
```

and add to the struct:

```swift
    @Test func theDisplaysSettingsAreFound() {
        #expect(SettingsSearch.pages(for: "monitor") == [.displays])
        #expect(SettingsSearch.matches("auto-hide") == [.hidesAutomatically, .activitiesWhileHidden])
        #expect(SettingsSearch.matches("capsule") == [.islandWidth])
    }
```

- [x] **Step 2: Run TEST.** Expected: build errors, `showOn` and `.displays` not found.

- [x] **Step 3: Implement the settings.** In `AppSettings.swift`, after `alertsInFullScreen`:

```swift
    /// Where the island shows (Settings → Displays → Show on).
    var showOn: ShowOn { didSet { save(showOn.rawValue, Key.showOn) } }
    /// The capsule's width at rest on screens without a notch, held to its range.
    var islandWidth: Double {
        didSet {
            let clamped = Self.clampedIslandWidth(islandWidth)
            guard clamped == islandWidth else { islandWidth = clamped; return }
            save(islandWidth, Key.islandWidth)
        }
    }
    /// The capsule hides at rest and comes out when the pointer reaches the top centre.
    var hidesAutomatically: Bool { didSet { save(hidesAutomatically, Key.hidesAutomatically) } }
    /// While hiding automatically, live activities still bring the capsule out.
    var activitiesWhileHidden: Bool { didSet { save(activitiesWhileHidden, Key.activitiesWhileHidden) } }
```

In `enum Key`, after `alertsInFullScreen`:

```swift
        static let showOn = "showOn"
        static let islandWidth = "islandWidth"
        static let hidesAutomatically = "hidesAutomatically"
        static let activitiesWhileHidden = "activitiesWhileHidden"
```

In `init`, after `alertsInFullScreen = …`:

```swift
        showOn = defaults.string(forKey: Key.showOn).flatMap(ShowOn.init(rawValue:)) ?? .pointerScreen
        islandWidth = Self.clampedIslandWidth(defaults.object(forKey: Key.islandWidth) as? Double
                                              ?? Double(PillMetrics.capsuleDefaultWidth))
        hidesAutomatically = defaults.object(forKey: Key.hidesAutomatically) as? Bool ?? false
        activitiesWhileHidden = bool(Key.activitiesWhileHidden)
```

After `var pillTiming`:

```swift
    /// Hide automatically and its live activities switch, for the pill.
    var autoHide: AutoHide { AutoHide(isOn: hidesAutomatically, showsActivities: activitiesWhileHidden) }
```

`resettablePages` becomes `[.general, .displays, .glow, .music, .timer, .calendar, .shelf, .battery, .keepAwake]`.
In `reset(_:)`, after the `.general` case:

```swift
        case .displays:
            showOn = fresh.showOn
            islandWidth = fresh.islandWidth
            hidesAutomatically = fresh.hidesAutomatically
            activitiesWhileHidden = fresh.activitiesWhileHidden
```

In `keys(on:)`, after the `.general` case:

```swift
        case .displays: return [Key.showOn, Key.islandWidth, Key.hidesAutomatically, Key.activitiesWhileHidden]
```

After `clampedWidth`:

```swift
    private static func clampedIslandWidth(_ width: Double) -> Double {
        let range = PillMetrics.capsuleWidthRange
        return min(max(width, Double(range.lowerBound)), Double(range.upperBound))
    }
```

- [x] **Step 4: Implement the page's place in Settings.** `SettingsPage.swift`: add
  `case displays` after `case general`; title `"Displays"`; symbol `"display"`; line
  `"Where the island shows, and how it looks on screens without a notch."`; group: add
  `.displays` to `case .general, .glow: return .main`. `Palette.swift`: add
  `case .displays: return "#6E8CA6"` (slate blue; distinct from every other page, which
  `PaletteTests` checks). `SettingsSearch.swift`: add the four cases after `case panelWidth`:

```swift
    case showOn
    case islandWidth
    case hidesAutomatically
    case activitiesWhileHidden
```

  page: `case .showOn, .islandWidth, .hidesAutomatically, .activitiesWhileHidden: return .displays`;
  titles: `"Show on"`, `"Island width"`, `"Hide automatically"`,
  `"Show live activities while hidden"`; keywords:

```swift
        case .showOn: return ["screen", "monitor", "display", "external", "pointer", "all screens"]
        case .islandWidth: return ["capsule", "size", "pill"]
        case .hidesAutomatically: return ["auto-hide", "Dock", "hidden"]
        case .activitiesWhileHidden: return ["auto-hide", "song", "timer", "alert"]
```

  `SettingsView.swift` `detail(for:)`: `case .displays: DisplaysPage(settings: settings)`.

- [x] **Step 5: The page.** Create `Ember/Settings/DisplaysPage.swift`:

```swift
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
```

- [x] **Step 6: Run TEST, then BUILD.** Expected: `** TEST SUCCEEDED **`, 3 more tests; both
  builds succeed with no warnings.

- [x] **Step 7: Roadmap and commit.** Roadmap **In progress**: "… Task 4 of 9 done (Settings →
  Displays, not applied yet)". Give the user:
  `git add Ember/Settings/DisplaysPage.swift Ember/Settings/AppSettings.swift Ember/Settings/SettingsPage.swift Ember/Settings/SettingsSearch.swift Ember/Settings/SettingsView.swift Ember/Look/Palette.swift EmberTests/AppSettingsTests.swift EmberTests/SettingsSearchTests.swift docs/roadmap.md && git commit -m "Added the Displays page to Settings" -m $'- Show on, Island width, Hide automatically and Show live activities while hidden\n- Saved, reset with the page and found by search; not applied to the island yet' && git push`

---

### Task 5: The capsule on screen

The island goes to the screen with the pointer when Ember starts and when screens change,
drawn as a capsule where there is no notch. (Task 6 makes it follow the pointer.)

**Files:**
- Modify: `Ember/Pill/NotchShape.swift`, `Ember/Pill/PillStyle.swift`, `Ember/Pill/PillView.swift`,
  `Ember/Pill/PillController.swift`, `Ember/Pill/NotchGeometry.swift` (two metrics),
  `Ember/AppDelegate+Settings.swift`
- Test: `EmberTests/PillStyleTests.swift`

**Interfaces:**
- Consumes: Tasks 1–2; `AppSettings.islandWidth` (Task 4).
- Produces: `NotchShape(topCornerRadius:bottomCornerRadius:flares:)` (`flares` defaults to
  true); `PillStyle.style(for: PillState, shape: IslandShape = .notch)`;
  `PillController.capsuleWidth: CGFloat`; `PillMetrics.capsuleWingWidth`, `.capsuleWingInset`.

- [x] **Step 1: Write the failing tests.** Add to `PillStyleTests`:

```swift
    @Test func theCapsuleIsRoundAtBothEndsAndThePanelAtEveryCorner() {
        for state in [PillState.rest, .active, .open] {
            let style = PillStyle.style(for: state, shape: .capsule)
            #expect(style.topCornerRadius == style.bottomCornerRadius)
        }
    }

    @Test func theNotchKeepsItsLook() {
        for state in [PillState.rest, .active, .open] {
            #expect(PillStyle.style(for: state, shape: .notch) == PillStyle.style(for: state))
        }
    }

    @Test func aFloatingShapeLeavesItsCornersEmpty() {
        let shape = NotchShape(topCornerRadius: 10, bottomCornerRadius: 10, flares: false)
        let path = shape.path(in: CGRect(x: 0, y: 0, width: 130, height: 20))
        #expect(!path.contains(CGPoint(x: 0.5, y: 0.5)))
        #expect(!path.contains(CGPoint(x: 129.5, y: 0.5)))
        #expect(path.contains(CGPoint(x: 65, y: 10)))
    }
```

(If `PillStyleTests.swift` does not import `SwiftUI` and `CoreGraphics`, add both.)

- [x] **Step 2: Run TEST.** Expected: build errors, `shape:` and `flares:` not known.

- [x] **Step 3: The shape.** In `NotchShape`, add after `bottomCornerRadius`:

```swift
    /// False for the capsule on a screen without a notch: the top corners round inward like
    /// the bottom ones, so the shape floats instead of hanging from the top of the screen.
    var flares = true
```

and start `path(in:)` with:

```swift
        guard flares else {
            // Radii larger than half the shape would overlap; held to it, the ends are round.
            let limit = min(rect.width, rect.height) / 2
            let top = min(topCornerRadius, limit), bottom = min(bottomCornerRadius, limit)
            return Path(roundedRect: rect, cornerRadii: RectangleCornerRadii(
                topLeading: top, bottomLeading: bottom, bottomTrailing: bottom, topTrailing: top))
        }
```

- [x] **Step 4: The style.** In `PillStyle`, rename the current `style(for:)` to
  `private static func notchStyle(for state: PillState) -> PillStyle` (body and comments
  unchanged) and add:

```swift
    /// The look for a state, on the notch or on a capsule. The capsule's glows have the
    /// notch's defaults; its corners are round all round, the open panel's like the iPhone's.
    static func style(for state: PillState, shape: IslandShape = .notch) -> PillStyle {
        guard shape == .capsule else { return notchStyle(for: state) }
        switch state {
        case .rest:
            return PillStyle(topCornerRadius: 10, bottomCornerRadius: 10, glowOpacity: 0.75, glowRadius: 6,
                             glowFade: 0.55, edgeLineWidth: 2, levelStripMargin: 4)
        case .active:
            return PillStyle(topCornerRadius: 10, bottomCornerRadius: 10, glowOpacity: 0.7, glowRadius: 6,
                             glowFade: 0.55, levelStripMargin: 4)
        case .open:
            return PillStyle(topCornerRadius: 22, bottomCornerRadius: 22, glowOpacity: 0.8, glowRadius: 10,
                             glowFade: 0.6, levelStripMargin: 29)
        }
    }
```

  Add to `PillMetrics` (NotchGeometry.swift), after `capsuleDefaultWidth`:

```swift
    /// Each side's content inside a capsule with a live activity (cover, equalizer, text).
    static let capsuleWingWidth: CGFloat = 40
    /// How far that content lies in from the capsule's ends.
    static let capsuleWingInset: CGFloat = 6
```

- [x] **Step 5: The view.** In `PillView.body`, replace the lines from `let state = …` through
  `let notchWidth = …` with:

```swift
        let state = controller.shownState
        let island = controller.geometry?.shape ?? .notch
        let level = controller.isConcealed ? nil : controller.level
        // On a capsule at rest, a level shows inside it, as a live activity does.
        let levelInside = level != nil && controller.geometry?.showsLevelInside(state: state) == true
        // The shape's state: a level inside widens a resting capsule like an activity.
        let drawnState: PillState = levelInside ? .active : state
        let song = controller.isConcealed || level != nil ? nil : controller.song
        let stripHeight = levelInside ? 0
            : level != nil ? PillMetrics.levelStripHeight : song != nil ? PillMetrics.songStripHeight : 0
        let style = PillStyle.style(for: drawnState, shape: island)
        let size = controller.geometry?.rect(for: drawnState, stripHeight: stripHeight).size ?? .zero
        // The state's own height: the wings and the panel stay in it, the strip goes below.
        let stateHeight = controller.geometry?.rect(for: drawnState).height ?? 0
        let notchHeight = controller.geometry?.notchRect.height ?? 0
        let notchWidth = controller.geometry?.notchRect.width ?? 0
```

  Make the shape `NotchShape(topCornerRadius: style.topCornerRadius, bottomCornerRadius:
  style.bottomCornerRadius, flares: island == .notch)`. In the `ZStack`, replace the
  `ActivityWings(…)` call with:

```swift
                            ActivityWings(activity: activity,
                                          inset: island == .notch ? style.topCornerRadius : PillMetrics.capsuleWingInset,
                                          wingWidth: island == .notch ? PillMetrics.wingWidth - style.topCornerRadius
                                                                      : PillMetrics.capsuleWingWidth,
                                          height: notchHeight)
```

  and add, after the `if state == .open { … }` block, still inside the `ZStack`:

```swift
                        if levelInside, let level {
                            LevelStrip(readout: level, margin: style.topCornerRadius + style.levelStripMargin,
                                       onChange: controller.levelDragged(to:), onHold: controller.holdLevel)
                                .frame(height: notchHeight)
                                .transition(PillStyle.contentTransition)
                        }
```

  Below the `ZStack`, change `if let level {` to `if let level, !levelInside {`. After
  `.onDrop(…)`, before `.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)`,
  add `.padding(.top, controller.geometry?.topGap ?? 0)`. Add
  `.animation(PillStyle.animation, value: levelInside)` after the `stripHeight` animation.

  In `ActivityWings`, replace the properties and the first lines of `body` with:

```swift
    let activity: LiveActivity
    /// How far the wings' content lies in from the island's edges.
    let inset: CGFloat
    /// The width of each wing's content.
    let wingWidth: CGFloat
    /// The island's height at rest; the wings' content is centred within it.
    let height: CGFloat

    var body: some View {
        // The cover fits a capsule, which is shorter than the notch.
        let artworkSize = min(20, height - 4)
```

  delete the old `let wingWidth = PillMetrics.wingWidth - inset` line, and use
  `.frame(width: artworkSize, height: artworkSize)` for the artwork. Update the
  struct's comment: "…centred in each wing: beside the notch, or at the ends of a capsule."

- [x] **Step 6: The controller picks its screen.** In `PillController`, add after
  `openSideRoom`:

```swift
    /// The capsule's width at rest on a screen without a notch (Settings → Displays).
    @ObservationIgnored var capsuleWidth = PillMetrics.capsuleDefaultWidth {
        didSet {
            guard capsuleWidth != oldValue, screenObserver != nil else { return }
            refreshDisplay()
        }
    }
```

  Replace the `geometry = NSScreen.screens…first` statement in `refreshDisplay()` with:

```swift
        let screens = NSScreen.screens.map { ScreenInfo($0) }
        let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens)
        geometry = ScreenChoice.screens(for: .pointerScreen, among: screens, pointerScreen: pointer).first.map {
            NotchGeometry.island(on: $0, openSize: openSize, openSideRoom: openSideRoom, capsuleWidth: capsuleWidth)
        }
```

  Update the comments: `geometry` is "The island on the screen it lives on, or nil when there
  is no screen"; `start(panelContent:)` "Puts the pill on the screen with the pointer (its
  notch, or a capsule) and moves it there again when screens are connected, removed or
  rearranged." In `AppDelegate+Settings.swift` `applySettings()`, after
  `controller.openSideRoom = …`, add `controller.capsuleWidth = settings.islandWidth`.

- [x] **Step 7: Run TEST, then BUILD.** Expected: `** TEST SUCCEEDED **`, 3 more tests; both
  builds succeed with no warnings.

- [ ] **Step 8: First look (the user, from Xcode).** Quit Ember, put the pointer on the
  monitor, Run. The capsule shows at the top centre of the monitor's menu bar; a song widens
  it to 200 pt with the cover and equalizer inside; a volume key widens it with the level
  inside; with the song playing, the volume key shows the strip below; hovering opens the
  panel with all corners rounded; Settings → Displays → Island width changes the capsule at
  once. Quit, put the pointer on the MacBook, Run: the notch looks exactly as before. Note
  sizes that look wrong for Task 8.

- [ ] **Step 9: Roadmap and commit.** Roadmap **In progress**: "… Task 5 of 9 done (the
  capsule on screen)". Give the user:
  `git add Ember/Pill/NotchShape.swift Ember/Pill/PillStyle.swift Ember/Pill/PillView.swift Ember/Pill/PillController.swift Ember/Pill/NotchGeometry.swift Ember/AppDelegate+Settings.swift EmberTests/PillStyleTests.swift docs/roadmap.md && git commit -m "Drew the island as a capsule on screens without a notch" -m $'- A floating capsule in the menu bar, with activities and levels inside it\n- The island starts on the screen with the pointer\n- Island width applies at once' && git push`

---

### Task 6: One island per screen (`IslandScreens`)

**Files:**
- Create: `Ember/Pill/IslandScreens.swift`
- Modify: `Ember/Pill/PillController.swift`, `Ember/EmberApp.swift`,
  `Ember/AppDelegate+Settings.swift`, `Ember/AppDelegate+Shelf.swift`

**Interfaces:**
- Consumes: Tasks 1–2, 5; `AppSettings.showOn` (Task 4).
- Produces: `IslandScreens` with `showOn`, `islands`, `hasIsland`, `notchWidth`,
  `start(panelContent:)`, `configure(_:)`, `show(_:)`, `setOngoing(_:)`, `showLevel(_:)`,
  `showSong(_:)`, `shortcutPressed()`, `showWelcome(_:)`, `endWelcome()`, and the callbacks
  `onActivitySeen`, `onLevelChange`, `onFileDrop` (`([URL], CGFloat, PillController)`),
  `onFileDragEntered`. `PillController` gains `place(on: ScreenInfo?)`, `remove()`,
  `onOpen`, and loses its own screen watching and `hasNotchDisplay`.

The pure rules are tested (Tasks 1–3); this task is glue and is checked by hand in Step 6.

- [x] **Step 1: The controller is placed by its owner.** In `PillController`:
  - Delete `var hasNotchDisplay` and the `screenObserver` property.
  - Add `@ObservationIgnored private(set) var screen: ScreenInfo?` under `geometry`, and
    under `onActivitySeen`:

```swift
    /// Called when the panel opens, so the owner can close the panel on other screens.
    @ObservationIgnored var onOpen: (() -> Void)?
```

  - In the `didSet` of `openSize`, `openSideRoom` and `capsuleWidth`, replace
    `screenObserver != nil` with `screen != nil`.
  - In `send(_:)`, replace `if tapsTrackpadOnOpen && model.state == .open && state != .open { tapTrackpad() }` with:

```swift
        let opened = model.state == .open && state != .open
        if tapsTrackpadOnOpen && opened { tapTrackpad() }
```

    and after `state = model.state` add `if opened { onOpen?() }`.
  - Replace `start(panelContent:)` and the start of `refreshDisplay()` with:

```swift
    /// What the open panel shows. Called once, before the first `place(on:)`.
    func start(panelContent: some View) {
        self.panelContent = AnyView(panelContent)
    }

    /// Puts the island on `screen`: its notch, or a capsule. Moving to another screen, it
    /// fades out there and in here, keeping its state and activities.
    func place(on screen: ScreenInfo?) {
        let isMoving = self.screen != nil && screen != nil && self.screen?.id != screen?.id
        self.screen = screen
        guard isMoving, let window, window.isVisible else {
            refreshDisplay()
            return
        }
        Task { [weak self] in
            await NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                window.animator().alphaValue = 0
            }
            self?.refreshDisplay()
            await NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.15
                window.animator().alphaValue = 1
            }
        }
    }

    /// Takes the island away for good: its screen is gone or no longer chosen.
    func remove() {
        screen = nil
        watchFullScreen(false)
        stopWatchingForClose()
        window?.close()
        window = nil
    }

    private func refreshDisplay() {
        geometry = screen.map {
            NotchGeometry.island(on: $0, openSize: openSize, openSideRoom: openSideRoom, capsuleWidth: capsuleWidth)
        }
```

    (the rest of `refreshDisplay()` stays: `guard let geometry else { window?.orderOut(nil); return }` …).

- [x] **Step 2: The coordinator.** Create `Ember/Pill/IslandScreens.swift`:

```swift
import AppKit
import Observation
import SwiftUI

/// Keeps one island per chosen screen (Settings → Displays → Show on): watches the screens
/// and the pointer, and hands every island the same activities, levels and settings. The
/// app talks to this, never to one island.
@Observable
final class IslandScreens {
    /// The islands, in the order of their screens (macOS lists the main screen first).
    private(set) var islands: [PillController] = []
    /// Where islands show; a change moves them at once.
    @ObservationIgnored var showOn: ShowOn = .pointerScreen {
        didSet { if showOn != oldValue, screenObserver != nil { refresh() } }   // after start
    }
    @ObservationIgnored var onActivitySeen: (() -> Void)?
    @ObservationIgnored var onLevelChange: ((Double) -> Void)?
    /// Files dropped on an island's open panel, where across its width, and the island.
    @ObservationIgnored var onFileDrop: (([URL], CGFloat, PillController) -> Void)?
    @ObservationIgnored var onFileDragEntered: (() -> Void)?

    @ObservationIgnored private var screens: [ScreenInfo] = []
    /// The screen each island is on, in the same order as `islands`.
    @ObservationIgnored private var islandScreens: [CGDirectDisplayID] = []
    @ObservationIgnored private var configuration: (PillController) -> Void = { _ in }
    @ObservationIgnored private var panelContent = AnyView(EmptyView())
    /// The last ongoing activity, for an island made later (a monitor plugged in).
    @ObservationIgnored private var ongoing: LiveActivity?
    @ObservationIgnored private var welcomeIsland: PillController?
    @ObservationIgnored private var screenObserver: NSObjectProtocol?
    @ObservationIgnored private var pointerMonitors: [Any] = []

    var hasIsland: Bool { !islands.isEmpty }
    /// The widest island at rest, for the narrowest panel Settings offers.
    var notchWidth: CGFloat? { islands.compactMap { $0.geometry?.notchRect.width }.max() }

    /// Puts the islands on their screens and keeps them there as screens and the pointer move.
    func start(panelContent: some View) {
        self.panelContent = AnyView(panelContent)
        refresh()
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        // Global: the pointer over other apps (dragging files too); local: over Ember's own
        // windows. Neither needs a permission.
        let events: NSEvent.EventTypeMask = [.mouseMoved, .leftMouseDragged]
        if let global = NSEvent.addGlobalMonitorForEvents(matching: events, handler: { [weak self] _ in
            MainActor.assumeIsolated { self?.pointerMoved() }
        }) {
            pointerMonitors.append(global)
        }
        if let local = NSEvent.addLocalMonitorForEvents(matching: events, handler: { [weak self] event in
            MainActor.assumeIsolated { self?.pointerMoved() }
            return event
        }) {
            pointerMonitors.append(local)
        }
    }

    /// Applies the settings to every island, now and to islands made later.
    func configure(_ apply: @escaping (PillController) -> Void) {
        configuration = apply
        islands.forEach(apply)
    }

    func show(_ activity: LiveActivity) { islands.forEach { $0.show(activity) } }

    func setOngoing(_ activity: LiveActivity?) {
        ongoing = activity
        islands.forEach { $0.setOngoing(activity) }
    }

    func showLevel(_ readout: LevelReadout) { islands.forEach { $0.showLevel(readout) } }

    func showSong(_ readout: SongReadout) { islands.forEach { $0.showSong(readout) } }

    /// Closes the open panel, wherever it is; otherwise opens the panel on the pointer's screen.
    func shortcutPressed() {
        (islands.first { $0.state == .open } ?? pointerIsland)?.shortcutPressed()
    }

    /// Onboarding's greeting, on the pointer's screen.
    func showWelcome(_ content: some View) {
        welcomeIsland = pointerIsland
        welcomeIsland?.showWelcome(content)
    }

    func endWelcome() {
        welcomeIsland?.endWelcome()
        welcomeIsland = nil
    }

    /// The island on the pointer's screen, or the first.
    private var pointerIsland: PillController? {
        let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens)
        return islandScreens.firstIndex(of: pointer ?? 0).map { islands[$0] } ?? islands.first
    }

    /// With the pointer's screen chosen, the island follows the pointer to another screen;
    /// an open panel stays where it is until it closes. Costs a few comparisons per move.
    private func pointerMoved() {
        guard showOn == .pointerScreen,
              let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens),
              pointer != islandScreens.first,
              !islands.contains(where: { $0.state == .open }) else { return }
        refresh()
    }

    /// Puts an island on each chosen screen, keeping the islands already there and moving
    /// the others (`ScreenChoice.reuse`), and removes the rest.
    private func refresh() {
        screens = NSScreen.screens.map { ScreenInfo($0) }
        let pointer = ScreenChoice.screen(containing: NSEvent.mouseLocation, among: screens)
        let wanted = ScreenChoice.screens(for: showOn, among: screens, pointerScreen: pointer)
        let reuse = ScreenChoice.reuse(from: islandScreens, to: wanted.map(\.id))
        var current = Dictionary(uniqueKeysWithValues: zip(islandScreens, islands))
        var placed: [PillController] = []
        for screen in wanted {
            let island = reuse[screen.id].flatMap { current.removeValue(forKey: $0) } ?? makeIsland()
            island.place(on: screen)
            placed.append(island)
        }
        current.values.forEach { $0.remove() }
        islands = placed
        islandScreens = wanted.map(\.id)
    }

    private func makeIsland() -> PillController {
        let island = PillController()
        island.onActivitySeen = { [weak self] in self?.onActivitySeen?() }
        island.onLevelChange = { [weak self] fill in self?.onLevelChange?(fill) }
        island.onFileDrop = { [weak self, weak island] urls, position in
            guard let island else { return }
            self?.onFileDrop?(urls, position, island)
        }
        island.onFileDragEntered = { [weak self] in self?.onFileDragEntered?() }
        // Only one panel is open at a time.
        island.onOpen = { [weak self, weak island] in
            self?.islands.filter { $0 !== island && $0.state == .open }.forEach { $0.send(.closeRequested) }
        }
        configuration(island)
        island.setOngoing(ongoing)
        island.start(panelContent: panelContent)
        return island
    }
}
```

- [x] **Step 3: The app talks to the islands.** In `Ember/EmberApp.swift`:
  - `let controller = PillController()` → `let islands = IslandScreens()`.
  - Replace every other `controller` with `islands` (the battery alert, song change,
    `onActivitySeen`, `levels.onReadout`, `onLevelChange`, the hot key, `notchWidth:` →
    `{ [weak self] in self?.islands.notchWidth }`, `showExample`, `showWelcome`,
    `endWelcome`, `setOngoing`, `showCalendarHeadsUp`, `start(panelContent:)`).
  - `levels.canShow = { [islands] in islands.hasIsland }`, with the comment "With no screen
    there is no island to show the level on, so macOS keeps the keys."
  - `islands.onFileDrop = { [weak self] urls, position, island in self?.receiveFiles(urls, at: position, on: island) }`.
  - `startOnboarding()`: `guard islands.hasIsland else {…}`; its comment: "Onboarding: "hello"
    in the island on the pointer's screen, then the window from Get Started. With no screen
    yet (Ember started at login before the displays), straight to the window."
  - `PillMenu`: `let controller: PillController` → `let islands: IslandScreens` (and in
    `EmberApp.body`, `islands: appDelegate.islands`); delete the
    `if !controller.hasNotchDisplay { Text("No display with a notch found"); Divider() }`
    block; the DEBUG buttons call `islands.show(…)` and `islands.showLevel(…)`.

  In `AppDelegate+Settings.swift`, replace the `controller.…` lines with one call, placed
  where `controller.timing` was:

```swift
        islands.showOn = settings.showOn
        islands.configure { [settings] island in
            island.timing = settings.pillTiming
            island.opensOnHover = settings.opensOnHover
            island.tapsTrackpadOnOpen = settings.tapsTrackpadOnOpen
            island.glow = settings.glow
            island.openSize = settings.panelSize
            island.openSideRoom = settings.openSideRoom
            island.capsuleWidth = settings.islandWidth
            island.hidesInCaptures = settings.hidesInCaptures
            island.hidesInFullScreen = settings.hidesInFullScreen
            island.alertsInFullScreen = settings.alertsInFullScreen
            island.acceptsFileDrags = settings.shelfOn
        }
```

  In `AppDelegate+Shelf.swift`, `receiveFiles(_:at:)` becomes
  `receiveFiles(_ urls: [URL], at position: CGFloat, on island: PillController)`, using
  `island.geometry?.openSize.width` and `island.send(.closeRequested)`; its comment adds "on
  the island they were dropped on".

- [x] **Step 4: Run CLEAN, TEST, then BUILD.** Expected: `** TEST SUCCEEDED **` with the same
  count as after Task 5; both builds succeed with no warnings. A compile error naming
  `controller` means a use was missed in Step 3.

- [x] **Step 5: Measure the pointer watch.** Run the Release build, Show on = The screen with
  the pointer, and move the pointer in circles over one screen for 20 s while Activity
  Monitor shows Ember's % CPU; do the same with Ember quit (the baseline). Add the numbers
  to docs/performance.md under a new dated entry "The pointer watch (#28)". If Ember adds
  more than about 1% while the pointer moves, stop and report before going on.

- [ ] **Step 6: Check by hand (the user, from Xcode, MacBook + monitor).**
  - The screen with the pointer: the island fades from the MacBook to the monitor and back as
    the pointer crosses; a playing song is on it on both; an open panel stays until it
    closes, then the island follows the pointer.
  - All screens: a notch and a capsule at once; a song on both; the panel opens only where
    hovered; opening it on the other screen closes the first; ⌃⌥N opens it on the pointer's
    screen; a file dragged to the monitor's capsule lands on the shelf.
  - Unplugging the monitor and plugging it back; the lid closed with the monitor: the island
    is on the monitor.
  - The menu bar menu no longer says "No display with a notch found" in the VMs.

- [ ] **Step 7: Roadmap and commit.** Roadmap **In progress**: "… Task 6 of 9 done (one
  island per screen)". Give the user:
  `git add Ember/Pill/IslandScreens.swift Ember/Pill/PillController.swift Ember/EmberApp.swift Ember/AppDelegate+Settings.swift Ember/AppDelegate+Shelf.swift docs/roadmap.md docs/performance.md && git commit -m "Put an island on the pointer's screen or on every screen" -m $'- One island per chosen screen, fed the same activities, levels and settings\n- The island follows the pointer between screens; one panel open at a time\n- Removed the "needs a notch" line from the menu' && git push`

---

### Task 7: Hide automatically

**Files:**
- Modify: `Ember/Pill/PillController.swift`, `Ember/Pill/PillView.swift`,
  `Ember/Pill/NotchGeometry.swift` (two metrics), `Ember/AppDelegate+Settings.swift`
- Test: `EmberTests/PillControllerTests.swift`

**Interfaces:**
- Consumes: `AutoHide`, `IslandVisibility` (Task 3); `AppSettings.autoHide` (Task 4).
- Produces: `PillController.autoHide: AutoHide`, `.isPointerNear: Bool`,
  `pointerNear(_ near: Bool)`, `.isTucked: Bool`; `PillMetrics.revealHeight`, `.revealMargin`.

- [x] **Step 1: Write the failing test.** Add to `PillControllerTests`:

```swift
    @Test func withoutAScreenTheIslandIsNeverTucked() {
        // Tucking is for capsules; with no geometry the controller treats the island as a notch.
        let controller = PillController(timing: fast)
        controller.autoHide = AutoHide(isOn: true, showsActivities: true)
        #expect(!controller.isTucked)
        controller.pointerNear(true)
        #expect(controller.isPointerNear)
    }
```

- [x] **Step 2: Run TEST.** Expected: build error, `autoHide` not found.

- [x] **Step 3: The controller.** Add to `PillController`, after `isConcealed`/`shownState`:

```swift
    /// Hide automatically (Settings → Displays); only a capsule hides.
    var autoHide = AutoHide()
    /// The pointer, or dragged files, are on the island or at the top centre where it hides.
    private(set) var isPointerNear = false
    /// Slid up above the top of the screen (`IslandVisibility`).
    var isTucked: Bool {
        IslandVisibility.isTucked(autoHide, shape: geometry?.shape ?? .notch, state: state,
                                  hasLevel: level != nil, isPointerNear: isPointerNear)
    }

    /// `PillView` reports the pointer or a file drag coming near the island and leaving.
    func pointerNear(_ near: Bool) {
        if near != isPointerNear { isPointerNear = near }
    }
```

  Add to `PillMetrics` after `capsuleWingInset`:

```swift
    /// The strip at the top centre of the screen that brings a hidden capsule out: this tall,
    /// and this much wider than the capsule on each side.
    static let revealHeight: CGFloat = 3
    static let revealMargin: CGFloat = 20
```

  In `AppDelegate+Settings.swift`, inside `islands.configure { … }`, add
  `island.autoHide = settings.autoHide`.

- [x] **Step 4: The view.** In `PillView`, add the state

```swift
    /// The pointer is on the shape, on the strip that reveals a hidden capsule, or files are
    /// dragged over that strip: together, whether it is near (`PillController.pointerNear`).
    @State private var isOnShape = false
    @State private var isOnRevealStrip = false
    @State private var isDragOnRevealStrip = false
```

  In the `.onContinuousHover` handler, first line inside the closure:
  `if case .active = phase { isOnShape = true } else { isOnShape = false }`.
  Right after `.padding(.top, controller.geometry?.topInset(for: state) ?? 0)`, add the tuck and the reveal
  strip:

```swift
            // Hidden automatically, the capsule slides up past the top of the screen, glow
            // and all; the window ends there, so nothing of it shows.
            .offset(y: controller.isTucked ? -(size.height + (controller.geometry?.topGap ?? 0) + PillMetrics.glowMargin) : 0)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(alignment: .top) {
                if controller.geometry?.shape == .capsule && controller.autoHide.isOn {
                    Color.clear
                        .frame(width: notchWidth + 2 * PillMetrics.revealMargin, height: PillMetrics.revealHeight)
                        .contentShape(Rectangle())
                        .onHover { isOnRevealStrip = $0 }
                        .onDrop(of: [.fileURL], isTargeted: $isDragOnRevealStrip) { _ in false }
                }
            }
            .onChange(of: isOnShape || isOnRevealStrip || isDragOnRevealStrip) { _, near in
                controller.pointerNear(near)
            }
```

  and delete the `.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)` that
  followed `.onDrop(…)` (the line above replaces it, after the offset). Add
  `.animation(PillStyle.animation, value: controller.isTucked)` after the `levelInside`
  animation.

- [x] **Step 5: Run TEST, then BUILD.** Expected: `** TEST SUCCEEDED **`, 1 more test; both
  builds succeed with no warnings.

- Changed after the first look (2026-12-13), in place of the strip in Step 4: the area
  that brings the capsule out is half the screen wide (`NotchGeometry.revealArea`), found by
  a 10-a-second look in `PillController` instead of a strip that would take menu bar clicks;
  the panel does not open while the capsule slides out (`PillView.isSlidingOut`).
- [ ] **Step 6: Check by hand (the user, from Xcode, on the monitor).** Hide automatically
  on: the capsule slides up; the pointer at the top centre brings it down and hovering on
  opens the panel; leaving, it slides up again. A song brings it out and keeps it out while
  playing; Show live activities while hidden off: the song leaves it hidden. A volume key
  always brings it out. A file dragged to the top centre brings it out and opens the shelf.
  The MacBook's notch is unchanged with the setting on. Clicks on the menu bar right under
  the 3 pt strip at the top centre go to the strip, not the menu bar: note it in the spec's
  Gotchas in Task 8.

- [ ] **Step 7: Roadmap and commit.** Roadmap **In progress**: "… Task 7 of 9 done (Hide
  automatically)". Give the user:
  `git add Ember/Pill/PillController.swift Ember/Pill/PillView.swift Ember/Pill/NotchGeometry.swift Ember/AppDelegate+Settings.swift EmberTests/PillControllerTests.swift docs/roadmap.md && git commit -m "Added Hide automatically for the capsule" -m $'- The capsule hides at rest and comes out at the top centre of the screen\n- Live activities bring it out unless turned off; levels and file drags always do' && git push`

---

### Task 8: A drawn notch (Settings → Displays → Shape)

Added 2026-12-13. Spec: "A drawn notch instead of the capsule". Written in full when Task 7
is done (it builds on Task 7's `isTucked`), as the same steps: tests first, then code.

**Files:** `Ember/Pill/NotchGeometry.swift`, `Ember/Pill/IslandVisibility.swift`,
`Ember/Pill/GlowSettings.swift`, `Ember/Pill/PillView.swift`, `Ember/Pill/PillController.swift`,
`Ember/Settings/AppSettings.swift`, `Ember/Settings/DisplaysPage.swift`,
`Ember/Settings/SettingsSearch.swift`, `Ember/AppDelegate+Settings.swift`; tests in
`NotchGeometryTests`, `IslandVisibilityTests`, `GlowSettingsTests`, `AppSettingsTests`,
`SettingsSearchTests`.

- [x] Tests first: a drawn notch on a screen without one hangs from the top of the screen, as
  tall as the menu bar and Island width wide, with the notch's states (wings beside it, the
  panel from the top); `NotchGeometry.isDrawn` is true for a capsule and a drawn notch, false
  for a real notch; tucking and the Displays glow apply to every drawn island (rules keyed on
  `isDrawn`, not on the capsule); Settings keeps Shape (Capsule by default), resets it with
  Displays and finds it by search.
- [x] Code: `IslandShape` gains nothing; the geometry gets `isDrawn`, and
  `NotchGeometry.island(on:…)` takes the chosen shape; `IslandVisibility` and
  `GlowSettings.glow(…shape:)` take `isDrawn`; Displays gets the Shape picker above Island
  width.
- [x] Width per shape (asked 2026-12-15): capsule 50–100 pt, drawn notch 125–225 pt (185 by
  default); a strip under a drawn notch narrower than 185 pt widens it to 185.
- [x] Displays names its screens (asked 2026-12-16): `DisplaysSummary` (tests first in
  `DisplaysSummaryTests`) gives the "Now: …" line and whether Show on has a choice; the page
  reads it again on `didChangeScreenParametersNotification`.
- [ ] The user looks (MacBook and monitor, All screens): the monitor's drawn notch next to
  the real one. Roadmap, commit.

### Task 9: Tuning, the VMs, and the docs

**Files:**
- Modify: `Ember/Pill/NotchGeometry.swift`, `Ember/Pill/PillStyle.swift` (values only, if the
  user asks), docs listed below, `docs/releases/1.1.md`, `README.md`
- Test: `EmberTests/NotchGeometryTests.swift` (if a size changes, its expected rectangles change
  with it, in the same step)

- [x] **Step 1: Tune with the user.** (2026-12-16: the capsule 60 pt by default, 30–80 pt;
  the level strip's bar runs 8 pt from the number; the rest kept as it was.) On the monitor, go through the capsule's width at rest,
  its gap, the activity width, the wing content, the open panel's corners and top row, and
  the glow; change the values in `PillMetrics` and `PillStyle.style(for:shape:)` as the user
  says, updating the expected rectangles in `NotchGeometryTests` to match. Run TEST and BUILD
  after each round.
- [x] **Step 2: The VMs.** (2026-12-16: `ember-no-notch-a.dmg`, `x86_64 arm64`. In the
  macOS 14 and 15 VMs the capsule, the welcome and Settings → Displays work. Volume cannot
  be checked in a VM: its keys go to the host Mac; checked on the user's monitor instead.) Build a DMG with `scripts/release.sh`'s build step only (no version
  bump or appcast) as `ember-no-notch-a.dmg`, a new name (never overwrite a file a VM has
  seen), into the shared folder. In the macOS 14 and 15 VMs: the capsule shows; the welcome
  plays on it; Settings → Displays works; volume shows sideways at rest. Check the DMG holds
  both architectures: `lipo -archs` on the app's binary prints `x86_64 arm64`; if not, stop and
  report.
- [x] **Step 3: The docs.** (Done 2026-12-16, except the README: by the 2026-12-12
  decision nothing public promises what the download cannot do yet, so the README's
  requirements change with the 1.1 content work. #28 is "built" in features.md until the VMs
  and the tuning are done; the DDC row is #52.) docs/specs/no-notch-screens.md: status "built", Key files, Gotchas
  and Tests as built, the tuned sizes. docs/specs/settings.md: Displays in the page table and a
  `## Displays` section with the four settings (as in the spec's table). docs/architecture.md:
  `IslandScreens`, `ScreenInfo`, `ScreenChoice`, `IslandVisibility` in Modules; Data flow's
  "Display changes make the controller recompute…" becomes "Screen changes and pointer moves
  make `IslandScreens` place an island on each chosen screen". docs/features.md: #28 done, and a
  new "later" row "Brightness of external monitors (DDC)". docs/decisions.md: 2026-12-13, one
  coordinator with one controller per screen (why), the capsule's look, levels always show a
  hidden capsule (why), Displays as its own page (why). README: Ember runs on any Mac with
  macOS 14 or later; a line that the capsule can cover a menu in the middle of a small
  screen's menu bar, and Hide automatically. docs/releases/1.1.md: under New, "**Every Mac:**
  Ember now works on Macs without a notch and on external monitors, as a capsule in the menu
  bar. Settings → Displays chooses the screen with the pointer or all screens, the capsule's
  width, and hiding it automatically."; under Requirements, replace the "A MacBook with a
  notch…" item with "Any Mac with macOS 14 (Sonoma) or later."
- [x] **Step 4: Checkpoint.** (2026-12-16) Roadmap Current status: #28 done, not released; next, the content
  work for 1.1 (landing page, README, docs, launch video: the website demos must show the
  capsule too, CLAUDE.md hard rule) and the 1.1 release. Give the user the commit command
  for the tuning and the docs.

---

## Self-review notes

- Spec coverage: capsule look and sizes (T1, T5, T8), activities inside (T5), levels sideways
  or below (T1, T5), Show on both modes, moving, open panel stays, one panel, shortcut, lid
  closed, screens changing (T2, T6), Hide automatically and its switch, levels always show,
  file drags (T3, T7), Displays page and Island width (T4), the menu line, the welcome on the
  pointer's screen, full screen per screen (each island's window checks its own screen,
  unchanged), captures on every island (`configure`), the VMs (T8), Intel check (T8),
  performance (T6), docs and release notes (T8).
- Not in this plan (out of scope in the spec): a monitor's brightness, a width per screen,
  choosing a screen by name, moving the island.

# Part 2: A narrower capsule for a steady activity

Asked 2026-12-16; spec docs/specs/no-notch-screens.md, "A steady activity is narrower" and
"Toward the ends".

- [x] **Tests first:** `NotchGeometryTests.aSteadyActivityMakesTheCapsuleNarrowerWhileNoStripShows`,
  `PillControllerTests.onlyAnOngoingActivityWithNoAlertIsSteady`.
- [x] **Code:** `PillMetrics.capsuleSteadyActivityWidth` (120) and `capsuleEndGap` (10);
  `NotchGeometry.rect(for:stripHeight:steady:)`; `PillController.showsSteadyActivity`;
  `PillView` passes it and gives `ActivityWings` the end gap on a capsule. 680 tests passed;
  Debug and Release built without warnings.
- [x] **The user looks** (Xcode Run, a screen without a notch): music playing and a running
  timer at 120 with the cover and equalizer near the ends; volume, a new song, the
  calendar heads-up and a finished timer at 200.
- [x] **The open panel's top row further in on a capsule** (asked 2026-12-16: the Music tab's
  circle almost touched the panel's edge): `TopRowLayout.capsuleRowInset` (30),
  `fitting(rowInset:)`, the `topRowInset` environment value set by `PillView` and read by
  `PanelView`; test `onACapsuleTheRowStartsFurtherInClearOfThePanelsRoundCorners`. The
  site's Any screen card moved its row alike. 685 tests passed; both builds clean.
- [x] **The user looks** at the capsule's open panel.
