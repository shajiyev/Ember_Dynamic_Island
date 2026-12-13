# Screens without a notch (#28)

Date: 2026-12-13. Status: designed, not built (plan: docs/plans/no-notch-screens.md).
Part of release 1.1.

## Goal

Ember works on every Mac with macOS 14 or later, not only on MacBooks with a notch: on a
MacBook without one (an Intel MacBook, a MacBook Air M1) and on external monitors. Why: a
broader audience, the same reason as macOS 14 support.

On a screen without a notch Ember draws its own island, shaped like the iPhone's Dynamic
Island (a capsule), in the menu bar. A screen with a real notch keeps the notch look,
exactly as today.

When this is done, a user with a MacBook Pro and a monitor sees the notch island on the
MacBook; moving the pointer to the monitor, the island fades out there and a black capsule
fades in at the top centre of the monitor's menu bar. A song starts: the capsule grows a
little wider, the cover on its left and the equalizer on its right, inside the capsule.

## What the user sees

### The capsule

- A black capsule centred at the top of the screen, inside the menu bar, with a small gap
  above and below (about 2 pt each side, so a 24 pt menu bar holds a 20 pt capsule). It
  never reaches below the menu bar, so it never covers a window's title bar.
- Width at rest: about **130 pt** by default, set by the user (see Settings → Displays).
- **Live activity:** the capsule grows to a fixed width of about **200 pt** (tuned on
  screen), and the activity's content goes **inside** it: its left part (cover, symbol) at
  the left end, its right part (equalizer, text) at the right end, like the iPhone. There is
  no dead middle as there is around a notch, so the island grows much less than on a notch
  Mac.
- **Open panel:** grows out of the capsule downward as a floating panel with all four
  corners rounded, keeping the gap at the top. The panel's content is laid out as on a notch
  Mac, the capsule standing in for the notch (the top row's tabs and buttons beside it).
- **Glow:** the resting, live activity and panel glows look as they do on the notch,
  following the capsule's shape.
- The capsule covers the middle of the menu bar. macOS moves menus aside for a real notch
  but not for a drawn island, so on a small screen an app with many menus can have one
  under the capsule. Hide automatically is the answer; the README says so.

All sizes live in one place (`NotchGeometry`), next to the notch's.

### Volume and brightness on a capsule

- **The capsule is idle** (at rest, no live activity, panel closed): a level shows the way a
  live activity does, the capsule growing sideways to the activity width with the level's
  symbol, bar and percentage inside it; then it goes back to rest.
- **The capsule is busy** (a live activity shows, or the panel is open): the level shows in
  the strip that grows down below it, as on a notch Mac today.
- If an activity starts while a level shows sideways, the activity takes the capsule and the
  level moves to the strip below for the rest of its time.
- The volume shows on any screen. Brightness shows for the Mac's **built-in** screen (with or
  without a notch), while the pointer is on it, as today. A monitor's own brightness is not
  part of #28 (see Out of scope).
- The new song's strip (#42) stays as it is: below the island, on every screen.

### Which screens: Settings → Displays → Show on

- **The screen with the pointer** (default): one island, on the screen the pointer is on.
  The notch on a MacBook with a notch, the capsule on any other screen.
  - Moving to another screen: the island fades out on the old screen and fades in on the
    new one (no slide).
  - An open panel stays where it is until it closes; then the island follows the pointer.
  - A live activity, level or glow carries over to the new screen.
- **All screens:** an island on every screen.
  - Live activities, levels and glows show on all of them.
  - The panel opens only on the island hovered, clicked or dragged onto; only one panel is
    open at a time (opening one closes another).
  - The keyboard shortcut opens the panel on the pointer's screen.
- **Lid closed with a monitor:** the built-in screen is gone, so the island is on the
  monitor, in either mode.
- When screens are added, removed or rearranged, the islands follow at once.

### Hide automatically (Settings → Displays)

For capsules only: a notch island is already hidden at rest (it is the notch).

- **Hide automatically** (off by default): the capsule is hidden at rest. When the pointer
  reaches the top centre of the screen (the capsule's place, a little wider), the capsule
  slides down into view; hovering on opens the panel after the usual delay, as today. When
  the pointer leaves and nothing holds it, it slides back up.
- **Show live activities while hidden** (on by default; available only while Hide
  automatically is on): a live activity brings the capsule out for as long as it lasts (a
  song: as long as it plays). Off: live activities do not show the hidden capsule.
- **Levels always show** a hidden capsule, whatever the switch says: Ember turns off macOS's
  own volume and brightness indicator, so the island is the only feedback for the key.

### Elsewhere in the app

- The menu bar menu's "No display with a notch found" line goes: there is always a screen
  for the island.
- The welcome ("hello") shows on the pointer's screen, notch or capsule. The onboarding
  gets no new step; the Displays page covers the rest.
- Hide in full-screen apps works per screen: an island hides while the app in front is full
  screen on **its** screen.
- Hide in screenshots and screen sharing applies to every island.
- The macOS 14 and 15 VMs (no notch) show the capsule.

## Settings → Displays (new page)

A new sidebar page right after General, with a display symbol. Header line: "Where the
island shows, and how it looks on screens without a notch." Reset to Defaults as on every
page. Recorded in docs/specs/settings.md (its page list and a Displays section) when built.

| Setting | Default | What it does |
|---|---|---|
| Show on | The screen with the pointer | Two-part picker: The screen with the pointer / All screens. |
| Island width | 130 pt | Stepped slider for the capsule's width at rest, on every screen without a notch. From about 100 pt to 80% of the capsule's live-activity width (about 160 pt at 200 pt), so an activity always visibly grows out of it. The activity width does not change. |
| Hide automatically | off | Described above. |
| Show live activities while hidden | on | Described above; greyed out while Hide automatically is off. |

## Out of scope

- A monitor's own brightness (changing it over the cable, DDC). Later, as its own feature.
- A different width per screen; choosing a screen by name ("always the left monitor").
- Moving or dragging the island somewhere else on the screen.
- A floating island below the menu bar.

## Design

One island per screen, under a coordinator (chosen over one controller drawing several
windows, which would share one state and open the panel everywhere at once).

- **`NotchGeometry` gains the capsule kind.** The island's shape is a notch (from
  `auxiliaryTopLeftArea` / `auxiliaryTopRightArea`, as today) or a capsule (from the screen's
  frame, the menu bar's height and the Island width setting). It gives each state's
  rectangle for either kind, the capsule's activity width, and the open panel growing out
  of the capsule. The panel's top row (`TopRowLayout`) gets the capsule's rectangle where it
  gets the notch's today.
- **`PillController` is given its screen and shape** instead of finding the notch screen
  itself. Everything else about it (the model, delays, activities, levels, the window)
  stays.
- **`IslandScreens` (new) is the coordinator.** It watches the screens and the pointer's
  screen, keeps one controller per island, and passes every live activity, level, song
  strip, setting and panel content to each. The app delegate talks to it instead of the one
  controller.
- **Three small rule types, no UI, unit-tested:**
  - *Which screens*: from Show on, the list of screens (each with or without a notch) and the
    pointer's screen, which screens get an island and of which shape.
  - *Hidden or not*: from Hide automatically, Show live activities while hidden, the shape,
    whether the pointer is at the top centre, the island's state, and whether an activity
    or a level is showing.
  - *Where a level shows*: sideways (capsule, idle) or in the strip below (everything else).
- **The pointer's screen** comes from a mouse-moved watch (no permission needed) that does
  nothing until the pointer crosses to another screen. Its cost is measured and recorded in
  docs/performance.md.
- **A hidden capsule** keeps its window with a thin hover strip at the top centre, so the
  pointer can still find it.

## Key files
<!-- Kept current at every checkpoint: describes the feature AS BUILT. -->
Planned:
- `Ember/Pill/NotchGeometry.swift` — the notch and capsule shapes and their sizes.
- `Ember/Pill/IslandScreens.swift` — the coordinator: one controller per island.
- `Ember/Pill/PillController.swift` — given its screen and shape.
- The three rule types, in `Ember/Pill/`.
- `Ember/Settings/DisplaysPage.swift` — the new Settings page.

## Gotchas
- The menu bar's height is the screen's frame top minus its `visibleFrame` top; where that is
  0 (a menu bar set to hide automatically, or a screen without one) it falls back to
  `NSStatusBar.system.thickness`.
- On a capsule at rest, the pointer on a level shown inside it opens the panel (the capsule is
  the island), so that level cannot be dragged; the strip below the open panel can.
- With "Displays have separate Spaces" off, only the main screen has a menu bar; a capsule on
  another screen sits at the top centre all the same.
- Ember can only be checked on Intel by someone with an Intel Mac; the release DMG must be
  universal (check with `lipo -archs`).

## Tests
Planned:
- Unit tests for the capsule's sizes (rest, activity, open, the width limits) and for the
  three rule types.
- By hand on macOS 26: the MacBook alone; with the monitor in both Show on modes; lid closed;
  Hide automatically with and without activities; volume and brightness idle and busy.
- In the macOS 14 and 15 VMs (no notch): the capsule, Settings → Displays, the welcome.

## Last updated
2026-12-13 — designed in the brainstorm.
