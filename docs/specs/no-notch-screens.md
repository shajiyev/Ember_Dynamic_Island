# Screens without a notch (#28)

Date: 2026-12-13. Status: built 2026-12-13 to 2026-12-16, released in 1.1 (plan:
docs/plans/no-notch-screens.md); checked on macOS 26 and in the macOS 14 and 15 VMs.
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

- A black capsule centred at the top of the screen, inside the menu bar: **two thirds of the
  menu bar's height**, the rest split above and below, because menu bars differ between
  screens (24 pt on most, 30 on some monitors). A 24 pt menu bar holds a 16 pt capsule with
  4 pt above and below; a 30 pt one a 20 pt capsule with 5 pt. (Decided after the first
  looks, 2026-12-13: a fixed 2 pt, then 4 pt gap made it too tall on a 30 pt menu bar.) Its
  ends are true half circles at any height (the corner radius is half the capsule's
  height; circular corners, not continuous ones, which look like a rounded rectangle), like
  the iPhone's island. It never reaches below the menu bar, so it never covers a window's
  title bar.
- Width at rest: **60 pt** by default (100 until 2026-12-13, 90 until 2026-12-16), 30 to 80 pt
  (70 to 130 until 2026-12-15, 50 to 100 until 2026-12-16), set by the user (see Settings →
  Displays).
- **Live activity:** the capsule grows to a fixed width of about **200 pt** (tuned on
  screen) and a little taller, to **73% of the menu bar's height** (18 pt in a 24 pt menu
  bar, 22 pt in a 30 pt one: 2 pt more than at rest), centred where it was, so the song's
  cover has 3 pt above and below it (asked 2026-12-13: at the resting height the cover
  touched the edges; 85% was then too tall). The activity's content goes **inside** it: its left part (cover, symbol) at
  the left end, its right part (equalizer, text) at the right end, like the iPhone. There is
  no dead middle as there is around a notch, so the island grows much less than on a notch
  Mac.
- **A steady activity is narrower (asked 2026-12-16):** music playing, a timer running or an
  update waiting (an ongoing activity, `PillController.showsSteadyActivity`) makes the capsule
  **96 pt** wide, not 200 (120 until 2026-12-25: the user found the middle still too empty), while no strip shows below it. Alerts keep 200: a brief
  activity (the calendar heads-up, the glow example) and one that waits to be seen (a
  finished timer); so does any strip below (volume, brightness, a new song's name), so a
  new song widens the capsule to 200 for the song's 2.5 s, then it narrows again. The
  wings' content keeps its size; only the middle shrinks.
- **Toward the ends (asked 2026-12-16):** on a capsule, the left wing's cover or symbol sits
  **5 pt** from the left end in a 30 pt menu bar and **3 pt** in a 24 pt one, in alerts too
  (half the capsule's height less 6, `PillMetrics.capsuleIconGap(inHeight:)`; 10 until
  2026-12-25). 5 in both looked too wide in the shorter capsule, where the icon has less room
  above and below. The cover's corners stay 2 pt or more clear of the outline.
  The right wing's equalizer sits **10 pt** from the right end
  (`PillMetrics.capsuleEndGap`), about as far as a timer's countdown, whose text stays
  centred in its 40 pt wing (10–13 pt from the end). Centred in the wing they were 20 pt
  in, and looked lost in the middle. Beside the notch nothing changes.
- **The open panel's top row (asked 2026-12-16):** on a capsule it starts **30 pt** in from
  the panel's edges, not 24 (`TopRowLayout.capsuleRowInset`, passed down as the
  `topRowInset` environment value). The content is laid out 460 wide over the 422 black
  body, so at 24 the Music tab's circle was 5 pt from the body's edge, against the 22 pt
  round corner; now 11, with about 5 pt to the curve. The gear moves in alike. The large
  tabs still fit beside a 60 pt capsule.
- **Open panel:** grows out of the capsule downward as a floating panel with all four
  corners rounded, keeping the gap at the top. The panel's content is laid out as on a notch
  Mac, the capsule standing in for the notch (the top row's tabs and buttons beside it). The
  top row is 32 pt tall, as beside a 14" MacBook's notch, not the capsule's height, so the
  battery and the gear sit clear of the panel's rounded top corners. The panel is as wide as
  the notch panel's black body (its frame less the 19 pt top flare on each side) and its
  content is laid out on the notch panel's full width, under the clip, so the battery, the
  gear, the tabs and the content sit as far from the edges as on the MacBook (asked
  2026-12-13).
- **Glow:** the resting, live activity and panel glows have the notch's colours and
  strengths, but go evenly all round the capsule, its bright edge line too (1 pt in every
  state; the notch's resting line is 2 pt): nothing has to
  fade in from the top of the screen as around a notch, so Settings → Glow's Fade does not
  apply to a capsule. Above it, the glow ends at the screen's top edge, 4 or 5 pt up.
  Settings → Displays → Glow turns the capsule's glow off or gives it its own strength and
  spread (see below).
- The capsule covers the middle of the menu bar. macOS moves menus aside for a real notch
  but not for a drawn island, so on a small screen an app with many menus can have one
  under the capsule. Hide automatically is the answer; the README says so.

All sizes live in one place (`NotchGeometry`), next to the notch's.

### Volume and brightness on a capsule

- A level always shows in the strip that grows down below the island, as on a notch Mac, in
  every state. The strip is not part of what opens the panel on hover, so it can be dragged.
  (Built first as "inside the capsule while idle", as designed; dropped 2026-12-13 after the
  first look: the level inside was part of the capsule, so hovering it opened the panel.)
- At rest the capsule (30–80 pt) is too narrow for the strip's symbol, bar and percentage,
  so a strip below a resting capsule widens it to the activity width (200 pt); the new
  song's strip too. With an activity or the open panel it is already wider.
- The volume shows on any screen. Brightness shows for the Mac's **built-in** screen (with or
  without a notch), while the pointer is on it, as today. A monitor's own brightness is not
  part of #28 (see Out of scope).
- The new song's strip (#42) stays as it is: below the island, on every screen (below a
  resting capsule, at the activity width).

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
  reaches the very top of the screen anywhere from the middle of its left half to the
  middle of its right half (half the screen wide, centred; widened 2026-12-13 from the
  capsule's place, which was too hard to hit), the capsule slides down into view. Hovering
  on it opens the panel after the usual delay, but **only once it is in place**: the pointer
  it passes while sliding out does not open the panel (it used to open and close at once
  when the pointer was at the top centre). When the pointer leaves and nothing holds it, it
  slides back up. Files dragged there bring it out too.
- **Show live activities while hidden** (on by default; available only while Hide
  automatically is on): a live activity brings the capsule out for as long as it lasts (a
  song: as long as it plays). Off: live activities do not show the hidden capsule.
- **Levels always show** a hidden capsule, whatever the switch says: Ember turns off macOS's
  own volume and brightness indicator, so the island is the only feedback for the key.

### A drawn notch instead of the capsule (Settings → Displays → Shape)

Added 2026-12-13 (asked by the user): on screens without a notch, the island can be a
**drawn notch** instead of the capsule, so a MacBook and a monitor can look alike.

- **Shape:** Capsule (default) or Notch, for every screen without a real notch.
- The drawn notch looks and behaves like the real one: black, hanging from the top of the
  screen, as tall as the menu bar, with the notch's flared top corners, its wings beside it,
  its panel and its glow fading in from the top. Its width at rest is its own: the Island
  width slider sets the capsule's width while Shape is Capsule and the drawn notch's while
  Shape is Notch, each kept apart (asked 2026-12-13). The drawn notch is **185 pt** by
  default, as a 14" MacBook Pro's notch, from **125 to 225 pt** (chosen 2026-12-15). A
  resting notch's strip is as wide as the notch, and at 90 pt (the capsule's width, used at
  first) the volume strip had no room for its bar; so a strip below a drawn notch narrower
  than 185 pt widens it to 185 while it shows.
- Unlike a real notch it can be seen at rest (it is black over the menu bar), so everything
  that applies to the capsule applies to it too: Hide automatically, Show live activities
  while hidden, and Displays → Glow.
- It covers the middle of the menu bar, as the capsule does; macOS does not move menus
  aside for it.
- Hidden automatically, the pointer flicked to the top centre brings it out and, as on the
  MacBook, it is then under the pointer, so the panel opens once it is in place.
- Built as a notch-shaped geometry with `NotchGeometry.isDrawn` set
  (`init(drawnNotchOn:…)`); hiding, the reveal area and Displays → Glow follow `isDrawn`,
  the look follows `shape`.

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

The page names the screens its settings apply to, read again whenever a screen is added or
removed (added 2026-12-16, asked by the user, who was unsure who the page is for):
- At the top of "Screens without a notch", a grey line: "Now: G274QPF E2" (the names macOS
  gives the screens without a notch), "Now: This Mac's screen" for a MacBook without a notch,
  or "None connected: these apply when you connect a monitor." The settings are kept either
  way, so they are ready when a monitor is connected.
- With only one screen connected, Show on is greyed out and its footer starts "Only one
  screen is connected now, so the island is on it."

| Setting | Default | What it does |
|---|---|---|
| Show on | The screen with the pointer | Two-part picker: The screen with the pointer / All screens. |
| Shape | Capsule | Capsule / Notch: what the island looks like on screens without a notch (see "A drawn notch"). |
| Island width (Notch) | 185 pt | The same slider, while Shape is Notch: the drawn notch's own width, 125 to 225 pt. |
| Island width | 60 pt | Stepped slider (10 pt steps) for the capsule's width at rest, on every screen without a notch, from 30 to 80 pt (chosen 2026-12-16), well short of the 200 pt live-activity width, so an activity always visibly grows out of it. The activity width does not change. |
| Glow | Shared | Off / Shared / Custom, like a feature's Live activity glow (asked 2026-12-13). Shared: capsules glow as the notch does (the Glow page's values). Off: no glow around capsules; the notch keeps its own. Custom: the capsule's own Strength and Spread for every glow on a capsule (resting, live activity, open panel), with a Preview; no Fade, as a capsule's glow is even all round. Colours stay as they are, and a glow switched off on the Glow page or on a feature's page stays off. Greyed out while Glow is off. |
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
- **Two small rule types, no UI, unit-tested:**
  - *Which screens*: from Show on, the list of screens (each with or without a notch) and the
    pointer's screen, which screens get an island and of which shape.
  - *Hidden or not*: from Hide automatically, Show live activities while hidden, the shape,
    whether the pointer is at the top centre, the island's state, and whether an activity
    or a level is showing.
- **The pointer's screen** comes from looking where the pointer is 5 times a second (no
  permission needed), only while there is something to follow (built so after a mouse-moved
  watch cost 2–2.5% CPU; docs/performance.md).
- **A hidden island** is found the same way, 10 times a second, only while Hide
  automatically is on: nothing is put over the menu bar (see Gotchas).

## Key files
<!-- Kept current at every checkpoint: describes the feature AS BUILT. -->
- `Ember/Pill/NotchGeometry.swift` — every island's rectangles: the real notch, the capsule
  (`init(capsuleOn:…)`) and the drawn notch (`init(drawnNotchOn:…)`), chosen by
  `NotchGeometry.island(on:…)`; `isDrawn`, the reveal area, and the sizes in `PillMetrics`.
- `Ember/Pill/ScreenInfo.swift` — a screen as plain values (frame, menu bar, notch or not).
- `Ember/Pill/ScreenChoice.swift` — Show on (`ShowOn`) and which screens get an island.
- `Ember/Pill/IslandVisibility.swift` — whether a drawn island is tucked away.
- `Ember/Pill/IslandScreens.swift` — the coordinator: one `PillController` per island, the
  pointer's screen, one open panel at a time.
- `Ember/Pill/PillController.swift` — placed on its screen (`place(on:)`); Hide
  automatically and the reveal look.
- `Ember/Pill/PillStyle.swift`, `NotchShape.swift` (`flares`), `PillView.swift` — the
  capsule's look, sliding in and out.
- `Ember/Pill/GlowSettings.swift` — Displays → Glow for drawn islands (`isDrawn`).
- `Ember/Settings/DisplaysPage.swift` — the Settings page.
- `Ember/Settings/DisplaysSummary.swift` — the screens the page names, and whether Show on
  has a choice (`DisplaysSummaryTests`).

## Gotchas
- The menu bar's height is the screen's frame top minus its `visibleFrame` top; where that is
  0 (a menu bar set to hide automatically, or a screen without one) it falls back to
  `NSStatusBar.system.thickness`.
- With "Displays have separate Spaces" off, only the main screen has a menu bar; a capsule on
  another screen sits at the top centre all the same.
- Hide automatically finds the pointer by looking where it is 10 times a second
  (`NotchGeometry.revealArea`), only while the setting is on and the island is a capsule.
  Nothing is put over the menu bar to catch the pointer: an invisible strip there (built
  first) also took the clicks meant for the menu bar, which across half the screen would
  break flicking the pointer up to a menu. A clear strip would not even see the pointer:
  macOS sends it through fully clear pixels to the window below. Hidden, the area is the
  top 3 pt; out, it reaches down to the capsule's top, so moving onto it crosses no gap.
  It also reaches 1 pt above the screen: a pointer flicked up rests exactly on the top edge
  (y == the screen's maxY), which a rectangle ending there does not contain (found
  2026-12-13: the capsule hid but never came out).
- Moving to another screen is never animated (`PillController.refreshDisplay`): the shape
  changes from the notch to a capsule at the same moment as it hides, and the tuck's
  animation used to morph the notch's shape at the monitor's centre on its way up.
  Cost with both looks running: 0.2–0.25% CPU (docs/performance.md).
- The island follows the pointer by looking where it is 5 times a second, only with "The
  screen with the pointer" and more than one screen. Watching pointer events instead cost
  2–2.5% CPU while the pointer moved: macOS sends every movement to the app
  (docs/performance.md).
- On a 1× screen (most 1080p and 1440p monitors) half a point is half a pixel. The glow's
  1 pt edge line was drawn on a frame grown by half a point; macOS rounded that frame to
  whole pixels, so the line slid half under the black on the left and top and looked
  missing there (seen 2026-12-18 on a 1920 × 1080 monitor; Retina screens were fine). The
  line is now the outer half of a stroke twice as wide on the shape's own outline, the
  black in front hiding the inner half (`PillLight`): never draw it on a half-point frame.
- Ember can only be checked on Intel by someone with an Intel Mac; the release DMG must be
  universal (check with `lipo -archs`).

## Tests
- `NotchGeometryTests`: the capsule and the drawn notch at rest, with an activity (the
  steady one narrower), open, with a strip, their width limits, the reveal area.
  `PillControllerTests`: which activity counts as steady. `ScreenInfoTests`, `ScreenChoiceTests`,
  `IslandVisibilityTests`, `PillStyleTests` (the capsule's look), `GlowSettingsTests`
  (Displays → Glow), `AppSettingsTests` (the Displays settings, saved and reset),
  `SettingsSearchTests`, `DisplaysSummaryTests`, `PillControllerTests`. `PillLightTests`:
  rendered at 1×, the capsule's edge line is the same left and right and top and bottom,
  the drawn notch's left and right.
- By hand on macOS 26: the MacBook alone; with the monitor in both Show on modes; lid closed;
  Hide automatically with and without activities; volume and brightness at rest and with a song.
- In the macOS 14 and 15 VMs (no notch): the capsule, Settings → Displays, the welcome.

## Last updated
2026-12-16 — as built: the drawn notch, a width per shape, the page naming its screens.
