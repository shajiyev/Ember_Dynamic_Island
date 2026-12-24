# Onboarding (#0)

Agreed with the user 2026-11-23. **Redesigned look agreed 2026-12-09** (sections 2 and 4, the
palette and "How it is built"): to build, then released together with the Settings redesign.

## What and why

The first launch greets the user in the notch, then asks, in a few short pages, for the
choices that matter before Ember is used: the glow, and each feature that needs a
permission. It keeps the website's promise that **each permission belongs to a feature the
user turns on** (decisions 2026-11-12): until the user chooses, no feature that needs a
permission runs, so no macOS prompt appears unasked. It should not tire the user before
they start: a few lines per page, one clear choice each.

## 1. "hello" in the notch

On the first launch (and from Settings → About → Show Welcome Again) the panel opens by
itself and shows:

```
      ╭──────────────[ notch ]──────────────╮
      │                                     │
      │          𝒽𝑒𝓁𝓁𝑜   ← writes itself     │
      │          Welcome to Ember           │
      │           [ Get Started ]           │
      ╰─────────────────────────────────────╯
```

- **hello** is Ember's own drawing of the word in joined handwriting: one line that writes
  itself from left to right in about 2.5 s, in a gradient of Ember rose, pink, violet and
  blue (the writing-on effect Apple's products use; the lettering is our own). Then
  "Welcome to Ember" fades in, then the button. With Reduce Motion on, all three show at
  once, the word already written.
- The panel stays open while it shows: moving the pointer away does not close it, and the
  keyboard shortcut does nothing. **Get Started** closes it and opens the onboarding window.
- If Ember quits before Get Started, the next launch greets the user again.

## 2. The onboarding window

A window of its own, centred, **540 × 580 points, the same size on every page** so nothing
jumps when the page turns (was 520 × 420 until the 2026-12-09 redesign). The look is in
section 4. Each page has, top to bottom: a large tile (the app icon on the first and last
pages), the title, one or two lines, and the page's controls in a rounded card; at the
bottom **‹ Back** (not on the first page), the page dots, and the page's buttons on the
right. **The pages follow the website's order of features** (its moment cards: Glow, Music,
File shelf, Timer, Keep awake, Calendar; agreed 2026-12-10), skipping features without a
page, with Volume & Brightness, which has no card, after them; the overview's rows too.
Pages change with a short slide: moving on, the next page comes in from the right;
Back brings the earlier one in from the left. With Reduce Motion, they fade instead.

| Page | Tile | Lines | In the card | Buttons |
|---|---|---|---|---|
| **Here's what Ember does** (new 2026-12-09) | the app icon | "The top of your screen lights up when something happens, and opens into quick tools." ("Your notch…" until 2026-12-24: not every Mac has one) | Five rows, each a small tile, a name and a line: **Music** "What's playing, with its controls." · **Shelf** "Drop files on the notch, keep them close." · **Timer & Calendar** "Focus sprints and your next event." · **Battery & Keep awake** "Charging alerts, and a Mac that stays awake." · **Volume & Brightness** "Levels that grow out of the notch." | Continue |
| **Glow** | Glow | "A soft glow around the notch shows when something is happening. Watch the notch as you choose." | Glow: Yes / No (the **Glow** switch, a sliding two-part button since 2026-12-06), and the colour circles with Custom (**Glow colour**) while Yes. The real notch glows above the window as they change. | Continue |
| **Music** | Music | "Show what's playing in Apple Music or Spotify, with its controls in the panel." | A note row with a lock: "macOS asks once to let Ember talk to each player." | Not now · **Turn on** |
| **Shelf** (added 2026-11-23) | Shelf | "Drag files onto the notch to keep them at hand. Ember can also put every new screenshot there." | A note row with a lock: "For screenshots, macOS asks once to let Ember see the folder they go to (the Desktop, unless you changed it)." Below, the **Hide macOS screenshot thumbnail** switch (on hides it; named the other way round until 2026-12-09, which read as confusing): "Screenshots then reach the shelf at once, not about 5 seconds later." Under it (added 2026-12-16, so new users learn the shelf can do it) the **Removing a file moves it to the Trash** switch, off: "Then the × and Clear all send the file itself to the Trash, not only off the shelf." It takes effect at once, whichever button is pressed (docs/specs/file-shelf.md). Turn on switches on Add screenshots to the shelf, which opens that folder once so macOS asks. | Not now · **Turn on** |
| **Clipboard** (added 2026-12-24) | Clipboard | "Keep the text you copy at hand, and click it to copy it again." | A note row with a lock: "It stays in memory, never leaves your Mac, and is gone when Ember quits. Passwords marked as secret are never kept." It asks although it needs no permission: Ember looks at the clipboard only after a yes. If macOS asks before Ember may read it (Apple's preview today), the question comes with Turn on, then a pop-up that leads to System Settings, and the page stays until it says "Allowed". | Not now · **Turn on** |
| **Keep Awake** (added 2026-12-10) | Keep awake | "Keep your Mac awake for a while from the cup tab, for an export, a download or a long task." | **Also with the lid closed** (a switch, off by default; the same setting as in Settings): "The Mac keeps working when you close it. macOS asks for your password when it starts and when you stop it." Added because the website's Keep awake card shows the lid closed, and the switch was otherwise only in Settings. | Continue |
| **Calendar** | Calendar | "Your day's events and reminders beside the month. The month itself needs no permission." | Show Calendar Events and Show Reminders as switches, each asking for its own permission when switched on (as in Settings). | Continue |
| **Volume & Brightness** | Volume & Brightness | "Show the volume and the screen's brightness in the pill, instead of macOS's own." | Show volume and Show brightness, both ticked; a note row with a lock: "Needs Accessibility, so Ember sees those keys first." After Turn on, that row shows "Waiting for Accessibility…" until it is allowed, then "Allowed". | Not now · **Turn on** |
| **How to use Ember** | Glow's colour, a pointing hand | "A few things worth knowing." | Three rows (the cup tab's tip went to the Keep Awake page, 2026-12-10), each a small tile, what to do and what happens: **Hover the notch** "The panel opens." (Glow's colour) · **Drag files onto the notch** "They wait on the shelf." (Shelf) · **The gear, or the menu bar icon** "Opens Settings." (General) | Continue |
| **You're all set** | the app icon, its rose glow fading in (none while Glow is off) | "Ember is at the top of your screen. You can change any of this later in Settings." | Start Ember when you log in (a switch, off). Under the card, **Open Settings** (new 2026-12-09): closes the window, which finishes onboarding, and opens Settings. | **Done** |

- **Turn on** switches the feature on, which brings macOS's prompt (Music: the first time
  Ember talks to a running player; Volume & Brightness: at once, with System Settings'
  Accessibility page), and moves on. **Not now** leaves it off and moves on. Settings turns
  either on later.
- Closing the window early counts as Not now for the pages not reached; onboarding is then
  done and does not come back on its own.
- **Not in the window:** demos of the features (in the notch or drawn in the window). The
  idea of 2026-12-07 was dropped on 2026-12-09 for a better-looking window instead: drawn
  demos would need updating with every change of look.

## 3. Before and after

- On the first launch, before the greeting, Music, Add screenshots to the shelf and both
  Volume & Brightness switches are turned off, so nothing asks for a permission before the user chooses. Timer, Shelf,
  Battery, Calendar's month and Keep awake work at once (they need none).
- **Quit & Reopen** (macOS can offer it when the clipboard is allowed in System Settings): the
  window opens again on the Clipboard page, without the greeting, and nothing chosen before is
  turned off again (`AppSettings.welcomeWaitsForClipboard`, 2026-12-25).
- Onboarding is done once the window closes (Done or closed); saved under `onboarded`.
  Reset to Defaults on any page leaves it alone.
- **Settings → About → Show Welcome Again** plays the greeting and the window again. On a
  replay the pages show the current choices; Turn on and Not now switch the feature on or
  off as they say.

## 4. The look (agreed 2026-12-09)

Made to feel premium and to be Ember's own, not Atoll's (whose onboarding covers much the
same). The redesign changes only placement, words and colours: **the fonts stay as they
were** (titles `.title2` semibold, 17 pt; lines the body text, 13 pt, secondary), the
user's rule.

- **Light and dark** follow the Mac's appearance, like the website.
- **Background:** frosted glass on macOS 26 and later; solid (the window's standard
  background) on macOS 15, as Settings does (`SettingsBackground`).
- **The glow:** a soft radial light in **the user's glow colour** (`settings.glowColor`,
  Ember rose `#D9776B` by default; it followed only rose until 2026-12-10, when Settings'
  redesign chose the user's colour for both windows), so it changes live on the Glow page;
  falling from the middle of the top edge, as if from the notch, fading out by about half
  the window's height. Stronger in dark mode (about 42% at the top) than in light (about
  30%). While Glow is off (the Glow page's Off) it fades away in 0.4 s, and so does the
  last page's glow around the icon, as in Settings (the user's ask, 2026-12-10).
- **Tiles:** a rounded square filled with a gradient of its colour (to 70% of it), a thin
  light edge, a soft shadow in the same colour and a white SF Symbol: 26 pt (corner 8,
  symbol 13 pt semibold) in rows, 60 pt (corner 15) at the top of a page. The same tile as
  Settings' sidebar icons, moved where both can use it.
- **The card:** rounded (corner 10), white at about 75% in light mode and white at about 6%
  in dark mode, a hairline edge, rows divided by hairlines. The switches, checkboxes and
  the Glow controls are the standard ones.
- **Buttons:** the main one (Continue, Turn on, Done) in Ember rose; Not now and Open
  Settings plain; ‹ Back a borderless link.

### The palette: Dusk

Ember's own colours, one per feature, built from the "hello" gradient (rose, pink,
violet, blue) with softened warm and green tones. Calmer than Apple's stock colours, which
Settings' sidebar uses today (taken from Atoll). The onboarding uses Dusk from this
redesign; **Settings' sidebar moves to Dusk in the Settings redesign** (not before: the
website's Glow card shows the Settings window, and its demo would have to change twice).

| Feature | Colour |
|---|---|
| Glow | `#D9776B` (Ember rose) |
| Music | `#D9587A` |
| Timer | `#F08A3C` |
| Calendar | `#8B6CE8` |
| Shelf | `#B98559` |
| Clipboard | `#8FA24A` (moss, since 2026-12-24) |
| Volume & Brightness | `#4F7FE6` |
| Battery | `#4FAE7A` |
| Keep awake | `#2FA3A0` |
| General | `#8C8A93` |
| Permissions | `#A564D3` |
| Feedback, About | `#6B6972` |

The lock rows' small tile uses General's grey.

## Not in this feature

- Choosing the panel layout, the tabs or other settings (Settings has them).
- A page per feature with neither a permission nor a choice (Timer, Battery): the overview
  shows them. Keep awake has a page for its lid-closed choice (2026-12-10).
- Demos of the features (see section 2).

## How it is built

| Unit | File | What it does |
|---|---|---|
| Pages | `Ember/Onboarding/OnboardingPage.swift` | The pages in order (the overview first), Back and Continue, each page's tile colour and symbol. Pure. |
| hello | `Ember/Onboarding/HelloPath.swift` | The word as one line of curves in a unit box. Pure. |
| Greeting | `Ember/Onboarding/HelloView.swift` | The written word, the line under it and Get Started, in the panel. |
| Window | `Ember/Onboarding/OnboardingWindow.swift`, `OnboardingView.swift` | The window (540 × 580) and its pages; Open Settings. |
| Look | `Ember/Onboarding/OnboardingLook.swift` (new) | The background (glass on 26, solid on 15), the rose glow and the card. |
| Palette | `Ember/Look/Palette.swift` (new) | The Dusk colours, one per feature. Pure. |
| Tile | `Ember/Look/FeatureTile.swift` (new) | The coloured square with a white symbol, in any size; Settings' `SettingsIcon` moves to it in the Settings redesign. |
| Pill | `PillController.showWelcome(_:)`, `endWelcome()`; `PillModel` holds the panel open | The panel opened by itself with the greeting instead of the tabs. |
| Settings | `AppSettings.onboarded`, `prepareForOnboarding()`; About → Show Welcome Again | |

## Gotchas

- **Glass only on macOS 26 and later.** On macOS 15 any background behind Settings' sidebar
  layout froze scrolling (decisions 2026-12-03). The onboarding does not scroll, but it
  keeps the same rule, so both windows look alike on each macOS.
- **Quitting closes the window too:** AppKit does it right after `applicationWillTerminate`, so
  `windowWillClose` comes although nobody closed it. While the welcome waits for the clipboard
  that must not count as finishing it (`isQuitting`).
- **One window size for every page,** so the window never resizes as the page turns; the
  overview is the tallest page and sets it.
- **Turning a page:** the direction is set first and the page changes a moment later
  (`OnboardingView.go(to:back:)`): the page leaving keeps the slide it was last drawn with.
- **Fonts are not part of the redesign:** a change of type was tried in the mockups and
  rejected.

## Tests

`EmberTests/OnboardingTests.swift`: the page order (the website's, the overview first with
no Back, Done last), which pages ask Turn on or Not now, the first and last pages showing
the app icon and the others a tile in their feature's colour, and the hello line staying in
its box; closing the window finishes the welcome, quitting while it waits for the clipboard
does not. `EmberTests/PaletteTests.swift`: Glow is Ember rose, every feature has its own
colour (Feedback and About share one), every code is valid. By hand:
macOS 26 in light and dark mode, and macOS 15 in the VM (solid background), from a fresh
settings domain and from Show Welcome Again. Passed 2026-12-10 (macOS 26.6.2, and 15.6.1 in
the VM).
