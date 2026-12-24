# Roadmap

## Current status (2026-12-24)
- **Released:** 1.1.3 (build 8), on 2026-12-24: the notch tells you about an update until you
  choose (docs/releases/1.1.3.md; docs/plans/auto-updates.md, Part 2). Every
  Mac with macOS 14 or later, with or without a notch. All `v1` features are done
  (docs/features.md).
- **Live:** https://www.getember.online, with the Download button on. The launch post is not
  out yet.
- **Done, website (2026-12-24):** on phones the top bar hides while scrolling down and comes
  back on the way up (docs/plans/landing-page.md, Part 44).
- **Done, for 1.2 (2026-12-24):** Settings → About and the welcome screens say "Mac", not
  "MacBook's notch" (docs/releases/1.2.md); every feature's spec has its Gotchas and Tests.
- **Done, for 1.2 (2026-12-25):** Clipboard history (#16, docs/plans/clipboard-history.md): the
  tab, its search and settings, and the welcome page. With it, a Colour for the Clipboard and Keep awake tabs, and a count beside
  Clear all there and on the Shelf (the website's File shelf card too). Checked by the user on
  macOS 26.6.2 and in the macOS 14 and 15 VMs.
- **Done, for 1.2 (2026-12-25):** whoever updates is asked about the Clipboard once, tried with a
  real update from 1.1.3 to a practice 1.2 in the macOS 15 VM; and a narrower capsule for the
  song, the timer and an update, with the icon closer to its left end (docs/specs/
  no-notch-screens.md; the website's Any screen card too), checked by the user on macOS 26.6.2
  and 15.6.1. 751 app tests, 120 site tests.
- **Next:**
  1. Release 1.2; with it, the website's Soon tag on Clipboard history goes.
  2. Then the LinkedIn launch post: it waits for 1.2, a cleaner number to launch with (the
     user, 2026-12-24). The feature film for it is ready; the text is not written.
  3. When AlternativeTo approves Ember: suggest it on the NotchNook, The Boring Notch and
     Alcove pages (docs/plans/landing-page.md, Part 43).
  4. Early January 2027: Search Console's Performance → Queries, to tune the site's wording.
- **Promised on the site (Soon), not built:** Color picker (#17).
- **Not planned:** a check on macOS 27 (decisions 2026-12-22).
- **Later for the site, when the user asks:** testimonials, donations, a live GitHub star count.

What was done, day by day, is in the Log at the end of this file.

## Milestones (draft)
0. **Foundation** — docs, license, Xcode project, README skeleton (incl. credits to Atoll & Boring Notch).
1. **The pill** — notch-shaped window that sits over the notch, hover/expand/collapse,
   menu bar icon, app icon. Spec: docs/specs/pill.md.
2. **v1 features** — the `v1` table in docs/features.md.
3. **Ship it** — DMG on GitHub Releases, Sparkle auto-updates, README first-launch
   instructions for the Gatekeeper warning. Investigate a stable self-signed certificate
   so permissions survive updates.
   Before each public release: smoke-test on macOS 14 and macOS 15, each in its own virtual
   machine on its newest release (macOS 14 since 2026-12-12).
   **Before the first release: a real update** (2026-11-23): install version N on a test
   account, publish N+1 with `scripts/release.sh`, update from the app, and check that the
   permissions are kept. And the backups of the Sparkle key and the certificate exist
   (docs/specs/auto-updates.md, "Trust").
   **Before the first release: a real first run** (asked 2026-11-23): download the DMG into a
   new user account (or, on one's own, `defaults delete io.github.shajiyev.Ember` and
   `tccutil reset All io.github.shajiyev.Ember` first) and go through onboarding as a new
   user would, Gatekeeper's warning included.
   **Checkpoint before the first release: performance audit.** Go through the whole app and
   prove it does not slow the Mac down. Measure with Instruments and Activity Monitor:
   CPU and energy impact at rest (pill idle, always-on glow on), with each live activity
   running, and with the panel open; memory over a long session (no leaks, no growth);
   timers, polling and animations that keep running when nothing is visible. Write the
   numbers down and fix anything that stands out before shipping.
4. **After v1** — pick the order of the `later` features together; personal Homebrew tap.

## Log
Oldest first, each entry as it was written then. For where things stand now, see Current
status above.

- **Done:** project memory layout created (CLAUDE.md, docs/, .gitignore).
- **Done:** v1 feature scope agreed — see docs/features.md (v1 / later / dropped).
- **Done:** license chosen — GPL-3.0 (LICENSE added).
- **Done:** supported Macs — macOS 15+, notch display only in v1.
- **Done:** distribution — free only (DMG + Sparkle, no paid Apple account, not notarized).
- **Done:** Xcode project created (`Ember.xcodeproj`, Mac-only, macOS 15+); the template
  app builds from the terminal. Tested on macOS 26.6.
- **Done:** milestone 0 (foundation).
- **Done:** milestone 1 (the pill). Verified on macOS 26.6 with the manual checklist in docs/plans/pill.md.
- **Done:** milestone 2, feature 1: battery (#4), with live activities and the panel's top row. Verified on macOS 26.6.2 with the checklist in docs/plans/battery.md.
- **Done:** milestone 2's second feature chosen and designed: timers (#13), which also adds
  ongoing live activities. Spec docs/specs/timers.md.
- **Done:** always-on glow (#29), resting style, on for now; the Settings toggle comes
  later. Spec docs/specs/always-on-glow.md. Verified on macOS 26.6.2.
- **Done:** milestone 2, feature 2: timers (#13), with ongoing live activities. Verified on macOS 26.6.2 with the checklist in docs/plans/timers.md.
- **Dropped:** the camera/mic indicator (#6), designed but not built: macOS already shows
  both. See docs/decisions.md.
- **Done:** milestone 2's third feature chosen and designed: Now Playing (#1), Apple Music
  and Spotify. Spec docs/specs/now-playing.md.
- **Done:** milestone 2, feature 3: Now Playing (#1), Apple Music and Spotify. Verified on
  macOS 26.6.2 with the checklist in docs/plans/now-playing.md.
- **Done (website):** the landing page (`site/`), light mode, spec
  docs/specs/landing-page.md, plan docs/plans/landing-page.md (part 1). Checked in
  headless Chrome on macOS 26; Safari check by the user still to do.
- **Done:** new logo and app icon (Night Glow): graphite, warm-white E with a rose
  glow, one icon for light and dark mode. Spec docs/specs/logo.md.
- **Done:** Ember's glow colour is now Ember rose `#D9776B` (was ember orange `#FF7A1E`):
  the logo, the pill's glow (`PillStyle.glowColor`: the resting glow and songs without a
  cover) and the website. The timer keeps its orange (`TimerLook.color`), in the wings
  and on the Timer tab. Tests pass on macOS 26.6.2; checked on screen by the user.
- **Done:** the panel's tabs show icons only (name on hover and for VoiceOver), so more
  tabs fit.
- **Dropped:** Bluetooth audio devices (#8), designed and built but removed before
  committing: macOS already shows its own animation when AirPods connect. See
  docs/decisions.md.
- **Done (website):** the hero's pill demo opens the panel: Empire State Of Mind skips to
  Ultraviolence (the glow follows each real cover), the Timer tab sets 25 minutes, the
  charger's alert takes over from the countdown, and the timer is cancelled; 21.05 s a
  loop. Spec docs/specs/landing-page.md ("The pill demo", with the timing table), plan
  docs/plans/landing-page.md (part 2). Tests pass; checked in headless Chrome on macOS
  26.6.2, desktop and phone widths.
- **Done (website):** the hero's Mac screen is wider and true to scale: up to 1280 px, a
  menu bar with the visitor's own time, scaled to fit from 800 px up, a close-up on
  phones; the open panel now takes about half the screen, as on a real MacBook. Spec
  docs/specs/landing-page.md ("The screen"), plan docs/plans/landing-page.md (part 3). Tests pass;
  checked in headless Chrome on macOS 26.6.2 from 320 to 1440 px wide.
- **Done (website):** the features grid has a sixth card, "And many more", and below it
  the other features as chips: Already in Ember, and On the way. The browser tab's title
  is now "Ember – a Dynamic Island for your MacBook", so "Light up your notch." is only
  the closing section's heading. Checked in headless
  Chrome on macOS 26.6.2, desktop and phone widths.
- **Done (website):** dark mode (Graphite): the page follows the device's light or dark
  mode, and a sun/moon switch in the top bar overrides it (the browser remembers the
  choice). Spec
  docs/specs/landing-page.md ("Dark mode"), plan docs/plans/landing-page.md (part 4).
  Tests pass; checked in headless Chrome on macOS 26.6.2 at 320, 375, 390 and 1280 px.
- **Done (website):** every section is centred on the page like the hero (headings, intro,
  FAQ), and the footer's links sit in the centre. The feature chips under the cards were
  removed (plan part 6); the full list is in docs/features.md. Plan part 5. Measured in
  headless Chrome on macOS 26.6.2 at 1280 and 390 px.
- **Done:** milestone 2, feature 4: Calendar & reminders (#14). A plain month calendar
  that needs no permission; two menu switches add the day's events and reminders (done
  reminders stay at the end of the list); a heads-up with one sound 5 minutes before each
  timed event. Verified on macOS 26.6.2 with the checklist in docs/plans/calendar.md.
  Spec docs/specs/calendar.md.
- **Done:** volume and brightness in the pill (#11) designed and planned: the pill grows
  down by a strip at the width of its current state; the Music tab gets the same thin
  capsule bar and Spotify-style controls; App Sandbox to be turned off. Spec
  docs/specs/volume-brightness.md.
- **Done:** the Timer tab redesigned like the Music tab (design B, "Music mirror"): a
  ring tile where the cover would be, "Ends at …" and a time-gone bar while it runs, the
  white circle and plain icons, and a new +1 minute. Design A ("Light touch") is kept in
  reserve in docs/specs/timers.md and docs/mockups/timer-tab.html. Tests pass; checked on
  screen by the user on macOS 26.6.2. Plan docs/plans/timers.md, part 2.
- **Done:** in the Calendar tab, clicking the month and year or the events heading opens
  Calendar; clicking "Reminders" opens Reminders; the panel closes, as in the Music tab.
  Spec docs/specs/calendar.md. Tests pass; checked on screen by the user on macOS 26.6.2.
- **Done:** the Music and Timer tabs' controls sit in exactly the same place, so nothing
  jumps when switching tabs; the Timer's main button is a stopwatch (a crown and side
  button on the white circle, drawn a fifth smaller). Spec docs/specs/timers.md. Builds;
  checked on screen by the user on macOS 26.6.2.
- **Done:** milestone 2, feature 5: volume and brightness in the pill (#11), with dragging
  the level (Part 2), and the Music tab's capsule bar and Spotify-style controls. Verified
  on macOS 26.6.2 with the checklist in docs/plans/volume-brightness.md. Builds are now
  signed with a self-signed certificate (`scripts/make-signing-certificate.sh`), so
  permissions survive rebuilds.
- **Done:** the Settings window (#0) with the basics (#26a) designed and planned: a
  sidebar window in Atoll's style with search, a switch per feature that stops it
  entirely, the menu shortened to Settings…, Share Feedback and Quit. Spec
  docs/specs/settings.md, plan docs/plans/settings.md.
- **Done:** milestone 2, feature 6: the Settings window (#0) with the basics (#26a), and a
  Settings button at the top right of the panel. Verified on macOS 26.6.2 with the checklist in
  docs/plans/settings.md.
- **Done:** panel layouts (#38, with shuffle and repeat from #33): Compact (460 pt, the new
  default) and Wide (today's look), chosen in Settings → General; a compact Music tab with
  a clickable length/time-left; a compact Timer whose ring slides to the centre. Verified
  on macOS 26.6.2 with the checklist in docs/specs/panel-layouts.md.
- **Done:** the open and close delays now default to 0.1 s and 0.2 s (were 0.2 s and
  0.3 s), so the panel feels quicker. Tests pass on macOS 26.6.2.
- **Done:** larger tab icons (13 pt, were 11 pt), spread into the room left of the notch
  and always clear of it; the regular size stays where the notch is wider (More Space).
  Tests pass on macOS 26.6.2; checked on screen by the user.
- **Noted for later:** a lock screen player and timer (#22, brought back from dropped).
- **Done:** the file shelf (#15): a Shelf tab with an AirDrop drop area, files dropped on
  the notch kept as links while Ember runs, dragged out to Finder, apps or AirDrop, and new
  screenshots added by themselves. With it, the opening tab in Settings (#39: Last tab or a
  fixed tab) and separate times for the last tab and the Shelf tab. Tests pass on macOS
  26.6.2; checked on screen by the user. Spec docs/specs/file-shelf.md.
- **Fixed:** the pill and the Music tab no longer fall behind the player (an old song in
  the wings, the bar counting on after a rewind in the player). Once Ember had been active
  (Settings, the shelf), macOS held the players' notices until it was active again; they
  now arrive at once (the screen-lock notices too). The open Music tab also reads the
  players every 2 s, and a stale reading can no longer overwrite a newer one. Tests pass;
  checked on screen by the user on macOS 26.6.2. See docs/decisions.md.
- **Fixed:** the brightness keys sometimes showed BetterDisplay's brightness indicator
  instead of Ember's strip until Ember was reopened. Ember now takes the keys before any
  other app. Checked by the user on macOS 26.6.2 with BetterDisplay restarted after Ember;
  tests pass. See docs/decisions.md.
- **Fixed:** the level strip's symbol and percentage are centred on the bar's line, not on
  the line and its step dots. Tests pass on macOS 26.6.2.
- **Done:** Settings is now one feature with one spec and one plan, laid out like the
  Settings window, page by page (docs/specs/settings.md, docs/plans/settings.md); every
  existing setting is listed there with its default.
- **Done:** Settings → Glow: a switch per glow (resting; live activity, with one per
  feature: Music, Timer, Battery, Calendar; open panel), and a Strength, Spread and Fade
  slider for each of the three glows. Every glow is now centred (the live activity and
  open panel glows were pushed down, so the panel's looked uneven). New defaults chosen
  by the user by eye: rest 75% / 6 pt / 20%, live activity 80% / 10 pt / 10%, open
  panel 80% / 10 pt / 15%. Tests pass; checked on screen by the user on macOS 26.6.2.
  Plan docs/plans/settings.md, part 3.
- **Done:** Settings → Glow: a Glow switch that turns every glow off, and the glow colour:
  six circles (Ember rose by default, amber, mint, blue, lilac, white) and Custom, a small
  popup with a colour square, a hue bar and a hex field. The colour is for the resting
  glow, the open panel's own glow and songs without a cover. Settings → General: Open
  speed and Close speed, Slow–Fast sliders for how fast the panel grows and shrinks.
  Tests pass; checked on screen by the user on macOS 26.6.2. Plan docs/plans/settings.md,
  part 4.
- **Done:** the open panel is 184 pt tall in both layouts (was 200), the lowest that does
  not feel pressed, chosen by the user by eye.
- **Done:** Settings → General → Tabs: the top row has tabs on both sides of the notch,
  arranged by dragging in a realistic drawing of the panel's top; smaller tabs (five fit on
  a side); the battery's percentage inside its icon. The panel grows equally on both sides
  when the row needs more room, and goes back when tabs are turned off (the width rule).
  Designed for 8 tabs: Clipboard, Color picker, Webcam mirror and Claude Code usage will
  join; Keep awake and Stats go to the menu bar.
- **Done:** closing onto a live activity, the wings come in with the shrinking panel.
- **Done:** Settings → Timer → Show the countdown in the notch; Settings → Battery → Show an
  example (plays each alert); Settings → General → Live activities: which comes first when
  a timer and a song are both going (the timer, the song, or the last tab used).
  Tests pass; all checked on screen by the user on macOS 26.6.2. Plan
  docs/plans/settings.md, parts 5–7; docs/plans/panel-layouts.md, part 2.
- **Done:** Settings → General → Width: a slider under the layout cards (Compact 420–560 pt,
  Wide 560–760 pt; each layout keeps its own width), never narrower than the tabs need.
  Tests pass; every tab checked at both ends by the user on macOS 26.6.2. Plan
  docs/plans/settings.md, part 8.
- **Watching:** once, the shelf items showed their Show in Finder and remove buttons
  without the pointer on them; it went away and could not be reproduced (2026-11-18). If
  it comes back: which items, and what happened just before.
- **Done:** the menu bar menu has a Features section: Music, Timer, Calendar, Shelf, Battery
  alerts and Volume & Brightness, each ticked when on and switched like in Settings.
  Checked on screen by the user on macOS 26.6.2. Plan docs/plans/settings.md, part 9.
- **Done:** a keyboard shortcut opens and closes the panel from anywhere: ⌃⌥N by default,
  recorded or cleared in Settings → General. Shortcuts with ⌘ or used by popular apps are
  saved with a caution; keys alone, everyday shortcuts and macOS's own (read from the
  Mac's keyboard settings) are refused. Opened this way, Esc or a click elsewhere closes
  it. No permission needed. Tests pass; checked on screen by the user on macOS 26.6.2.
  Plan docs/plans/settings.md, part 10.
- **Done:** from the settings review (2026-11-18): Timer presets you choose; Reset to
  Defaults on General, Glow, Music, Timer, Shelf and Battery; an About page (version,
  website, GitHub, licence, credits); a Permissions page (each permission, what uses it,
  its status, and a button to its page in System Settings). Tests pass; checked on screen
  by the user on macOS 26.6.2. Plan docs/plans/settings.md, part 11.
- **Done:** Settings → General → Privacy and full screen: Hide in screenshots and screen
  sharing (on by default) and Hide in full-screen apps (off by default, with Still show
  alerts); Quick Look on the shelf (Space, as in Finder, and a right-click item); the glow
  defaults chosen again by eye (resting 75% / 6 pt / 55%, live activity 70% / 6 pt / 55%,
  open panel 80% / 10 pt / 60%). Tests pass; checked on screen by the user on macOS 26.6.2.
  Plans docs/plans/settings.md (tasks 35–36) and docs/plans/file-shelf.md (task 15).
- **Done:** hidden in a full-screen app, the pill is drawn as the bare notch instead of
  leaving the screen: hovering over the notch opens the panel, which grows out of the notch
  and shrinks back as usual, and alerts come out of it. Tests pass; checked on screen by
  the user on macOS 26.6.2. Plan docs/plans/settings.md, part 12.
- **Dropped:** a layout of its own for Music and for Timer (2026-11-21); see decisions.
- **Done:** each live activity's own glow (2026-11-22): Music, Timer, Battery and Calendar
  each choose Off, Shared or Custom (own Strength, Spread, Fade) on their own page, with a
  Preview that plays the feature's activity in the notch; the Glow page lost its four
  switches. The sidebar's Media and Productivity headers became one, **Tabs**. 474 tests
  pass; checked on screen by the user on macOS 26.6.2. Plan docs/plans/settings.md,
  part 13.
- **Done:** Atoll's Settings compared page by page (2026-11-22); what Ember adds, and what
  not, is in docs/specs/settings.md, "Compared with Atoll".
- **Done:** each feature's colour (2026-11-23): Music (the song's colour), Timer (orange),
  Time's up (amber), Calendar's heads-up (the calendar's colour) and Shelf (the glow
  colour) each have a Colour row on their own page, apart from the glow's strength; the
  colour paints the symbol and the glow, the Timer tab's ring, each tab's panel glow and
  the shelf's drop outline. 482 tests pass; checked on screen by the user on macOS 26.6.2.
  Plan docs/plans/settings.md, part 14.
- **Done:** Settings → Timer (2026-11-23): Time's up's sound (None, Glass or Ping, the
  alert sounds Calendar and Battery will share), Show an example, and Hide the timer when
  paused. 488 tests pass; checked on screen by the user on macOS 26.6.2. Plan
  docs/plans/settings.md, part 15.
- **Done:** Settings → Battery (2026-11-23): a switch for each of the four alerts, each with
  its own Colour row while on, and a Low battery sound (Ping by default) for Low and Very
  low; Battery in the panel moved to its own section. 496 tests pass; checked on screen by
  the user on macOS 26.6.2. Plan docs/plans/settings.md, part 16.
- **Done:** Settings → Calendar (2026-11-23): up to three heads-ups (1 minute to 1 hour
  before; one whose time has passed when the event is found is skipped), the heads-up's
  sound and example, Hide all-day events and Hide completed reminders; an hour before
  reads "1 hour". 507 tests pass; checked on screen by the user on macOS 26.6.2. Plan
  docs/plans/settings.md, part 17.
- **Done:** Settings → Volume & Brightness (2026-11-23): two switches, Show volume in the
  pill and Show brightness in the pill, both on by default; each takes only its own keys,
  and the menu bar menu has both. 513 tests pass; checked on screen by the user on macOS
  26.6.2. Plan docs/plans/settings.md, part 18.
- **Done:** Settings → General (2026-11-23): Show the menu bar icon (off: opening Ember again
  opens Settings) and Tap the trackpad when the panel opens. 516 tests pass; checked on
  screen by the user on macOS 26.6.2. Plan docs/plans/settings.md, part 19. This finishes
  the Settings parts from the Atoll comparison (14–19).
- **Done:** the song's name when it changes (#42, 2026-11-23): the pill grows down a
  44-point strip with the title and, under it, the artist, centred; skipping fast keeps it
  down; volume and brightness take its place. Settings → Music → Show the song when it
  changes, on by default. 528 tests pass; checked on screen by the user on macOS 26.6.2.
  Plan docs/plans/now-playing.md, part 2.
- **Done:** arranging the Music tab's buttons (#43, 2026-11-23): Settings → Music → Buttons,
  a preview of the row with two places on each side of play/pause and Spare below, arranged
  by dragging (a drop on a filled place swaps); it replaced Show shuffle and Show repeat.
  535 tests pass; checked on screen by the user on macOS 26.6.2. Plan
  docs/plans/now-playing.md, part 3. Everything chosen from the Atoll comparison is built.
- **Done:** Keep awake (#18, 2026-11-23): a cup in the panel's top row and an item in the
  menu bar menu keep the Mac awake for a chosen time (four times from Settings, or until
  stopped); Settings → Keep Awake's Also with the lid closed adds lid-closed keeping awake
  through `pmset disablesleep` with a watcher that turns sleep back on (end, 10% battery,
  Ember gone), asking for the password or, after Allow Without Password, not. 551 tests
  pass; checked on screen by the user on macOS 26.6.2. Spec docs/specs/keep-awake.md, plan
  docs/plans/keep-awake.md.
- **Done:** onboarding (#0, 2026-11-23): on the first launch "hello" writes itself in the
  notch (Ember's own lettering, rose to blue), then Get Started opens a six-page window:
  Glow, Music, Calendar, Volume & Brightness, How to use, You're all set (with launch at
  login). Music and Volume & Brightness stay off until chosen there, so no permission is
  asked unasked; Settings → About → Show Welcome Again replays it. 561 tests pass; checked
  on screen by the user on macOS 26.6.2 (replayed, not yet as a fresh install).
- **Done:** auto-updates (#27, 2026-11-23) with Sparkle 2.10: a daily check (once the user
  allows it) of `https://www.getember.online/appcast.xml`, Sparkle's window to install,
  Check for Updates… in the menu bar menu and Settings → About, updates signed with an
  EdDSA key kept in the release Mac's keychain, the app signed with Ember Code Signing so
  permissions survive updates, and `scripts/release.sh` (checked with a dry run). 565
  tests pass; checked on screen by the user on macOS 26.6.2. Spec
  docs/specs/auto-updates.md.
- **Done:** v1's features complete (2026-11-23): minimal mode and animation styles dropped,
  the calendar inside the Music tab dropped; back / forward 10 seconds (#46) built, and the
  Music tab's Buttons row has six places, room for every button. Settings and onboarding
  now open in front of other apps (`NSWindow.showInFront()`). 569 tests pass; checked on
  screen by the user on macOS 26.6.2.
- **Done:** Keep awake is a tab (#18, 2026-11-27): the cup and its popup became a tab like
  the others, built like the compact Timer: a ring counting down by the second (only while
  seen) that sweeps full on start and drains on Stop, "Awake · until 13:05" with Stop, and
  the four times plus ∞ in a column; the cup is filled from every tab while keeping awake.
  Settings → Keep Awake moved among the Tabs pages. The Timer's ring now also drains when a
  timer is cancelled (kept by the user). 580 tests pass; checked on screen by the user on
  macOS 26.6.2. Spec docs/specs/keep-awake.md, plan docs/plans/keep-awake.md, part 2.
- **Done:** tabs in a sidebar (#48, 2026-11-27): Settings → General → Tabs chooses Top row
  (default) or Sidebar, each with its own order dragged in a drawing; the sidebar is a rail
  down the panel's left side with the tab's name in small grey capitals beside it, level
  with the first tab; the icons get smaller when the tabs do not fit (no scrolling); the
  panel grows by the rail's room. The shelf's AirDrop / keep split follows the content's
  edge. The panel is 202 pt tall (was 184), asked so the Calendar tab fits easily. 599
  tests pass; checked on screen by the user on macOS 26.6.2. Spec docs/specs/tab-sidebar.md,
  plan docs/plans/tab-sidebar.md.
- **In progress:** "Ship it" (milestone 3), releasing 1.0 (docs/plans/release.md). Done:
  the performance audit (docs/performance.md), the README for strangers, a real update kept
  local, and a real first run in a fresh account (2026-11-24). The first run found that
  screenshots never reached the shelf outside Xcode (macOS hid the Desktop from Ember
  without asking): now the folder is opened once so macOS asks, onboarding has a Shelf
  page, Settings → Permissions lists the folder, and a switch turns macOS's screenshot
  thumbnail, which delays the shelf by about 5 s, on or off. 575 tests pass; checked by
  the user on macOS 26.6.2. Left: the macOS 15 smoke test (put off by the user on 2026-11-27 to add Keep awake as a tab and the sidebar first) and the release itself.
  2026-11-24: Settings now opens in front, ready to use, from the gear and the menu, also
  over full-screen apps (it is built at launch and kept: about 37 MB); the gear no longer
  freezes the panel; onboarding's Back slides the other way. Checked by the user, also
  in the fresh test account.
- **Noted for later (not designed):** themes (#37: Black, Liquid Glass, custom colour) and
  more layout settings (#38: the calendar in the Music tab). See docs/features.md.
- **Done (2026-11-27):** the panel layouts (Compact / Wide) gave way to one Width slider in
  General (420–760 pt, 460 by default) and a Style A / B chosen on the Music and Timer
  pages, which never changes the width. Music's Style A is the cover beside (lifted 7 pt
  toward the notch), Style B stacked; Timer's A the ring in the middle, B the ring beside.
  The panel is 187 pt tall. Spec docs/specs/panel-layouts.md (top section). Tested on
  macOS 26.6.2; checked on screen by the user.
- **Done (2026-11-28):** the tabs sit in the sidebar by default; the top row is the other
  choice in Settings → General → Tabs.
- **Decided (2026-11-28):** 1.0 ships without the Color picker (#17) and Clipboard history
  (#16); they come in the next update, which is also the first real test of updating.
- **Done (2026-12-03):** the macOS 15 smoke test (release plan, task 5) in a UTM virtual
  machine with macOS 15.6.1. Fixed from it: scrolling in Settings froze the screen (no
  background behind the sidebar layout before macOS 26), footers on the right, tiny
  arrows in the number boxes; and on every macOS, a search now scrolls to its first match.
- **Done (2026-12-03):** Settings' sidebar puts Permissions under System and Feedback and
  About under a Help header; the menu bar menu has a Glow section (Glow, Resting, Live
  activity, Open panel glow). Checked on macOS 26 by the user.
- **Done (website, 2026-12-03):** the hero's pill says hello instead of playing a scene:
  the panel (502 × 187, a fresh install's size) opens by itself, "hello" writes itself in
  the app's own line and colours, "Welcome to Ember" comes in (no Get Started), the panel
  closes; a 9.45 s loop. The pill follows the app's defaults (no flare at rest, the
  default glows, 32 pt tall). On phones the screen zooms in on the notch so the open panel
  is at least 230 px wide (64% of a 390 px iPhone's screen) instead of filling a close-up. The hero starts higher,
  so on a 14" MacBook the open panel is in view without scrolling. The old scene (songs, timer,
  charger), its script and the covers are gone. Spec docs/specs/landing-page.md ("The hero's hello"), plan
  docs/plans/landing-page.md, parts 16 to 19. 10 tests pass; checked in headless Chrome on macOS
  26.6.2 at 1440, 1280, 1024, 800 and (as phones) 430, 390, 375 and 320 px, light and
  dark, with Reduce Motion and without JavaScript.
- **Done (website, all but the Download button):** the redesign (docs/specs/landing-page.md, "Redesign after
  v1"). Agreed 2026-11-30 to 2026-12-03: every word of the page (docs/specs/content.md);
  the hero keeps the Mac screen with the hello, no feature scene; the feature cards in
  Canopy's style, one at a time with dots, each with its own scene of the real app on a
  whole Mac screen, a pointer doing what a person would. 2026-12-04: the cards' wallpaper
  (Soft waves) and the first card, **Music**, built locally (plan part 20): "See what's
  playing at a glance."; a 17 s scene at the app's defaults (the panel opens, play, the
  wings in white, the F9 key skips to a red song whose name drops down below the pill).
  Then the panel opens again and 10⟳ jumps the song 10 s (22.1 s in all, plan part 21).
  Each card goes live on `main` as it is built (the site is not shared yet). Also: the
  hero's open panel is now the app's width (464 body, flares inside the 502). Then (plan
  part 22): everything appears and starts only once the visitor gets there, loops pause
  off screen, and the rise is smoother. Then the second card, **File shelf** (plan part 23):
  three files dragged from Finder onto the notch and Slides.key from the shelf into a Mail
  draft (16.5 s), and the cards now switch: a row that scrolls sideways, the next card
  peeking, the dots as buttons, the next card at a scene's end. Then the **Glow** card,
  now first (plan part 24): "Light it your way.", Settings → Glow turns the glow blue, white
  and brighter, then Ember's menu turns it off (14.7 s; on phones the view pans to the
  menu). Then the timeline (plan part 25): the current card's bar grows and can be dragged
  to any second of its scene. Then the **Timer** card (plan part 26, 2026-12-05): "Study in
  25-minute sprints."; snowfall plays, the panel opens on Music, the Timer tab (Style A)
  sets 25m and starts; the wings show the countdown over an essay in TextEdit, "25 minutes
  later" dims the screen, Time's up in amber, the panel opens again and the pill rests
  (23 s). 44 site tests pass; checked in headless Chrome at 1440 and 390 px, with Reduce
  Motion; checked by the user. Then three website changes (2026-12-05): Vercel Web
  Analytics on the page (`/_vercel/insights/script.js` in the `<head>`); the Download
  button's link, for when it goes live, written down where the button is made and in the
  spec: GitHub's `releases/latest/download/Ember.dmg`, never a DMG on the site; the privacy
  card and the FAQ say the app has no analytics, and that it checks getember.online for
  updates and downloads them from GitHub. Then (plan part 27): with the words beside it a card
  always shows the whole screen; from 1024 to 1300 px windows it used to zoom like a
  phone. Then the **Calendar** card (plan part 28, 2026-12-06): "Five minutes before your
  next class."; at 9:55 the heads-up shows a purple calendar and `5 min`, the pointer opens
  the panel on Calendar (today's month, Biology and Maths, two reminders) and ticks a
  reminder; 11 s. Then the **Keep awake** card (plan part 29): "Close the lid, keep it
  working."; while a video exports the pointer starts Keep awake for 1 h, the screen goes
  black ("Lid closed · 50 minutes later"), the export is done and Stop ends it; 16.4 s.
  Then the pointer's waits in all six cards were halved (plan part 31; about 104 s → 75 s;
  each card's pointer ends in a place of its own; the Glow card opens the panel once more
  without a glow), Keep awake moved before Calendar (plan part 32), and the File shelf card shows one window
  at a time, Finder closed before Mail opens (plan part 33),
  and the Calendar card's words became "Alerts before your next event."
  Then, in place of a last card, **Explore everything Ember does** under the dots (plan
  part 34, 2026-12-07): the full list in four groups, Clipboard history and Color picker
  marked Soon, and an invitation to send ideas by email; the footer's Report a bug now
  opens the same email.
  Then (plan parts 35 to 37, 2026-12-07): the permissions card and the battery answer
  brought up to date; the Timer card's essay no longer grows on iPhone; the page written
  as released (1.0.1 out: get it from GitHub Releases for now), and an **Updates page**
  (`/updates/`, a new tab from the nav and footer) built from the appcast and the release
  notes by `scripts/updates-page.mjs`, which `release.sh` now runs.
  Next: the Download button live with the GitHub `Ember.dmg` link, when the user says so.
- **Done (2026-12-04, app):** back and forward 10 seconds are on by default in the Music
  tab (⟲10, previous, play/pause, next, 10⟳); saved rows stay. 604 tests pass; to check by
  hand on macOS 26 with a fresh settings domain.
- **Done (2026-12-05, app):** fixed Keep awake leaving the Mac awake all night with the lid
  closed: when a lid-closed session ends under the closed lid, the watcher now puts the
  Mac to sleep (`pmset sleepnow`). 605 tests pass; checked by hand on macOS 26 (lid
  closed 30 min on battery with the screen held on: "Software Sleep" at the end, 3 h
  asleep for 2%).
- **Done (2026-12-06, app):** in the Calendar tab, a reminder's time (or overdue date) now
  stands under its title, as an event's time does; beside it, it cut the title to a few
  letters. 606 tests pass; checked by hand on macOS 26.
- **Done (2026-12-06, app):** fixed Settings → Calendar showing one heads-up's time in all
  three heads-up rows (they shared one search id). 606 tests pass; checked by hand on
  macOS 26.
- **Done (2026-12-06, app and website):** in the Shelf, clicking the only selected file again
  unselects it, and the magnifying glass (Show in Finder) on each item is gone, in the app
  and in the website's File shelf card. 607 app and 45 site tests pass; app checked by hand
  on macOS 26.
- **Done (2026-12-06, app):** Settings: Open the panel with **Hover | Click** (was a
  switch); the two-part buttons (that one, Live activity glow's Off | Shared | Custom,
  onboarding's Glow Yes | No) slide to the part chosen; fixed four Live activity glow rows
  on the Music, Timer, Calendar and Battery pages; Permissions reads the Screenshots folder
  while screenshots go to the shelf; Settings and onboarding open on the desktop the user
  is on (over a full-screen app, on their own desktop) and closing them no longer switches
  desktops. 613 tests pass; checked by hand on macOS 26.
- **Done (2026-12-07, app):** Settings opens and closes more simply: the window always
  comes to the current desktop, and on closing Ember stays in front until the user clicks
  elsewhere; the full-screen check and the window-list reading on close are gone from it
  (review of 2026-12-07). 609 tests pass; checked by hand on macOS 26 (desktops, Xcode and
  VS Code in full screen, gear and menu bar).
- **Done (2026-12-07):** that way of opening and closing checked by the user with an
  external display, Stage Manager, the Dock hiding automatically, and on macOS 15 in the VM
  (desktops; over a full-screen app it shows on top there). A Swift 6 warning in the close
  code fixed. 609 tests pass.
- **Done (2026-12-07, app):** the Unplugged battery alert is off by default (Plugged in,
  Low and Very low stay on). 613 tests pass.
- **Done (2026-12-06, marketing):** the launch film for Ember's LinkedIn page: a 21.5 s,
  4K, 60 fps Apple-style film (a MacBook opens, the glow lights the notch, hello, end card,
  "Coming soon"), with the user's Pixabay track. Source in `marketing/launch-video/`, spec
  docs/specs/launch-video.md; the MP4 is kept in the user's Ember Assets folder, not the
  repo. Approved by the user. Next for it: the launch post's text.
- **Done (2026-12-07):** 1.0.1 released (build 3; notes docs/releases/1.0.1.md), after the
  user's macOS 15 check in the VM passed. Release plan, part 2, task 2.
- **Done (2026-12-07):** the first real update: on the user's Mac and in the VM, 1.0 offered
  1.0.1, installed it and kept settings and permissions.
- **Done (2026-12-07, website and README):** Ember shown as "coming soon" before the launch
  post: nothing on the site or in the README points to the release (Get started, install
  FAQ, Updates links, README Install); 1.0.1 stays on GitHub Releases. At launch: bring
  them back (docs/specs/landing-page.md and the comments in README.md and site/index.html
  say what), turn on the Download buttons, and show Releases in the repo's sidebar again
  (the gear beside About on the repo page → tick Releases; unticked 2026-12-07).
- **Done (2026-12-07):** the "coming soon" announcement posted on LinkedIn, on the Ember
  page, and reposted from the user's own profile.
- **Done (2026-12-08, website):** the user's Safari check on Mac and iPhone of the live
  site: the hero's hello, reveals, moment cards, the features list's and FAQ's slides, the
  light/dark switch, section links, footer links; on iPhone the layout, the hero's short
  Download, text sizes, a reload opening at the top, and Reduce Motion. All fine.
- **Done (2026-12-09):** the shelf's AirDrop area has a corner button that sets who can
  AirDrop to this Mac (Off, Contacts Only, Everyone for 10 Minutes; Ember turns Everyone
  back after 10 minutes). Spec docs/specs/file-shelf.md, "AirDrop receiving mode"; plan
  part 5. Checked on screen on macOS 26.6.2; for 1.0.2 (docs/releases/1.0.2.md).
- **Order to launch (agreed 2026-12-08, step 2 changed 2026-12-09):** 1) Safari check
  (done); 2) the next version, the onboarding and the Settings redesigned (below), built and
  checked on macOS 26 and released together as one update; 3) the macOS 27 check (release
  plan, task 7) and a macOS 15 check in the VM, both on that version; 4) launch (the
  launch-day list above). Keep the Ember page warm with a short clip or two before launch.
- **Done (2026-12-10, app, not released):** the onboarding redesigned to feel premium and
  Ember's own (Atoll's covers the same steps but looked better): a first page on what Ember
  does, Dusk-coloured tiles (Ember's own palette, `Ember/Look/`), cards, frosted glass on
  macOS 26 and the window's own background on 15, a rose glow from the top, the pages in the
  website's order, a new Keep Awake page (Also with the lid closed), Open Settings on the
  last page; the fonts as before. The screenshot-thumbnail switch is now "Hide macOS
  screenshot thumbnail", in Settings too. The demos idea of 2026-12-07 was dropped for it.
  Spec docs/specs/onboarding.md, plan docs/plans/onboarding.md (part 2). 618 tests pass;
  checked by the user on macOS 26 and on macOS 15 in the VM. Ships in 1.0.2 together
  with the Settings redesign: 1.0.2 waits for both (the user's choice 2026-12-10,
  one redesign in one release; its notes already hold the AirDrop button).
- **Done (2026-12-10, marketing):** the feature film for the launch post: 1:06.5, 4K,
  60 fps, square; an AI voice (ten lines by the user in ElevenLabs), titles and a caption
  file; the website's moment cards in the landing page's order, then Keep awake with the
  lid closing and opening as the voice says it, the music low throughout, and "Available now". Source in `marketing/feature-film/`, spec
  docs/specs/feature-film.md, plan docs/plans/feature-film.md (parts 1 and 2 built); the
  MP4 is kept in the user's Ember Assets folder. Rendered from the released 1.0.2's look
  (the redesigned Settings), with the Shelf moment dressed as trip photos and room above
  the screen. Next for it: the launch post's text.
- **Done (2026-12-10, app, not released):** Settings redesigned in Ember's own look, so it
  no longer looks like Atoll's: Dusk tiles, a header on every page (its tile, title and one
  line), a glow at the top in the user's glow colour (macOS 26 only), switches, sliders and
  buttons in the glow colour too (Ember rose for White), the selected page in rose; the
  native forms and the fonts as before. The onboarding's glow follows the user's colour now
  too. The website's Glow card draws the new window. Spec docs/specs/settings.md ("The
  look"), plan docs/plans/settings.md (part 20). 622 tests pass; checked by the user on
  macOS 26 and on macOS 15 in the VM. Ships in 1.0.2 with the onboarding and the AirDrop
  button.
- **Done (2026-12-10, release):** 1.0.2 released (build 4): the redesigned welcome window
  and Settings, with their glows going off while Glow is off, and the shelf's AirDrop
  button. Checked on macOS 26 and on macOS 15 in the VM; the update from 1.0.1 checked on
  the user's Mac and in the VM. Plan docs/plans/release.md, part 3.
- **Done, not released (2026-12-12):** for 1.1, committed without a release: macOS 14 support (minimum 14.0, seven fallbacks; checked in a new
  macOS 14.6.1 VM and the macOS 15 VM, two fixes found on 14), wing text 11 pt, Slow/Fast in
  the sliders' grey, and on the shelf: selecting without ⌘, a box that scrolls the row, the ×
  on one item at most, a dragged selection in the order it was made. Plan
  docs/plans/release.md, part 4; docs/plans/file-shelf.md, part 6. The site, README and
  download buttons still say macOS 15 until the release.
- **Done (2026-12-16):** #28 screens without a notch, for 1.1, not released yet: a capsule
  (or a drawn notch) on the pointer's screen or every screen, Hide automatically, Settings →
  Displays. Checked on macOS 26 and in the macOS 14 and 15 VMs. Spec
  docs/specs/no-notch-screens.md, plan docs/plans/no-notch-screens.md. Next for 1.1: the
  content (landing page with the capsule in its demos, README, docs, launch video), then the
  release (release plan, part 4).
- **Done (2026-12-16):** the 1.1 content. In the app: the top
  row is the default tab position again, every tab on the left; Keep awake can show as a
  tab or as a pop-up cup (Settings → Keep awake → Show in the panel). On the site (goes
  public with 1.1): words for every Mac and macOS 14, the six cards' panels in the top row,
  a new Any screen card (a monitor with the capsule); README and download buttons say
  macOS 14. Specs tab-sidebar, keep-awake, landing-page; plans tab-sidebar part 2,
  keep-awake part 3, landing-page part 39. Checked by the user 2026-12-16 (app and site).
- **Done (2026-12-16), for 1.1:** the capsule at 120 pt for a steady activity, its cover and
  equalizer near the ends (no-notch plan part 2); the shelf can move removed files to the
  Trash (Settings → Shelf, off by default; also in onboarding; file-shelf plan part 7).
  Checked by the user, with the capsule panel's top row moved clear of its corners.
- **Done (2026-12-18):** the Any screen card shows two Macs (music on a monitor, a timer on
  a MacBook without a notch, through black); the last changes passed in the macOS 14 and
  15 VMs; `scripts/release.sh 1.1` made 1.1 build 5, all its checks passed.
- **Done (2026-12-18):** 1.1 published; the update worked in the macOS 14 and 15 VMs.
- **Done (2026-12-18), website:** the cards' animations checked against the app on every
  device. On iPhones the Music card's strip jumped open at a skip (Safari drops a size
  animation that starts with a colour fade on the same element); the glow's fades moved to
  the light. Song time, shelf files and music button hovers as the app; nothing redrawn
  while nothing changes. Landing-page plan part 41. Checked by the user on the iPhone.
- **Done (2026-12-18):** the update from 1.0.2 to 1.1 on the user's Mac; macOS 14's first
  warning differs ("Ember" can't be opened · OK), the way past it the same (release plan,
  part 4, task 4).
- **Done (2026-12-18), website:** the install demo under Get started's steps (download,
  drag to Applications, the Gatekeeper prompts, Open Anyway, the password, Ember's hello),
  the fuse in step, with a timeline and pause; step 3 names macOS 14's words. README, the
  1.1 notes and the published 1.1 release corrected (the password comes after the second
  Open Anyway). Landing-page plan part 42. Checked by the user (before the timeline).
- **Done (2026-12-18), app, not released:** on a 1× monitor (a 1920 × 1080 S39C) the
  capsule's edge line was missing on its left and top: drawn on a frame grown by half a
  point, which the screen rounded to whole pixels. Now the outer half of a stroke on the
  shape's own outline; the drawn notch had the same fault. 687 tests pass; checked by the
  user on the monitor (capsule and drawn notch) and on the MacBook's notch, macOS 26.
  Shipped in 1.1 itself: 1.1 rebuilt with it on 2026-12-20 (see below).
- **Done (2026-12-19, marketing):** the feature film's 1.1 cut for the launch post, 1:18.8:
  an Any screen moment before Keep awake (a monitor beside the MacBook, held whole while
  the song arrives in its capsule), line 01 re-recorded ("Meet Ember. It adds a Dynamic
  Island to your Mac."), a new line 11, the end card's "A Dynamic Island for your Mac",
  16 bars of the track played twice, and a wider view inside the screen. Spec
  docs/specs/feature-film.md, plan part 3. In the Ember Assets folder's
  `LinkedIn/Feature film/`, with a 1080 copy for WhatsApp; the LinkedIn folder tidied
  into Feature film, Launch film, Profile and Film sources (the 1.0.2 cut deleted).
  Approved by the user.
- **Done (2026-12-19, website):** the Glow card's Settings sidebar shows the Displays row
  under General, as the app's has since 1.1. Checked by the user locally.
- **Done (2026-12-20, website):** the lines that say what Ember is say "a Dynamic Island
  for your Mac", not "MacBook": the page title, the link preview, the hero's line and the
  Updates page, as the feature film's end card does (1.1 works on every Mac). The
  README's opening line too, and the GitHub repo's description: "A free, open-source
  Dynamic Island for your Mac: media controls, live activities and quick tools, around the
  notch or in the menu bar."
- **Done (2026-12-20, website and README):** ready for the launch post: what was hidden for
  the "coming soon" post (2026-12-07) is back. The hero's Download leads to Get started,
  whose Download for macOS gets GitHub's `Ember.dmg`; the top bar's Download is gone (the
  user's choice: everyone sees the install steps first). Get started and the install
  answer say Ember is out, the top bar and footer link to Updates; the README has its download
  button, the release notes link and the install steps. Tested in `site/tests/launch.test.mjs`.
- **Done (2026-12-20, release):** 1.1 rebuilt from main with the capsule outline fix, the
  same version and build (5), instead of a 1.1.1: the user's choice, with almost no users
  yet. The release's DMG and zip replaced (their download counts restart), the appcast's
  signature and size updated, the fix added to 1.1's notes, the tag `v1.1` moved to the
  rebuilt code. Whoever already had 1.1 keeps the old build until the next update (or a
  fresh download).
- **Done (2026-12-20, GitHub):** Releases shows in the repo's sidebar again. The feature
  list's Soon tags (Clipboard history, Color picker) stay: they are still coming.
- **Done (2026-12-21, website):** a design audit of the landing page (three design skills,
  headless Chrome at four widths, light and dark, keyboard, Reduce Motion), then the user's
  picks from it: Download for macOS downloads, Get Ember back in the top bar, the headline
  "Every Mac needs a Spark.", the hello sooner, layout, focus and wording fixes (decisions
  2026-12-21). Checked in headless Chrome from 320 to 1440 px; by the user in the browser.
- **Done (2026-12-21, website): found in search** (spec landing-page.md "Found in
  search", plan landing-page.md Part 43). Done: Google Search Console set up (Domain
  property, verified at GoDaddy 2026-12-20; Google already had the homepage); Task 1,
  robots.txt, the sitemap, canonical addresses, "free" in the title and the structured
  data (site tests 107 passed); Task 2, the headline's two lines one heading and spark
  lowercase (108 passed; the hero identical to the pixel apart from the s); Task 3, the
  share card (the light page's cream, plain; 110 passed); live, then the user's steps: the
  sitemap submitted in Search Console (it first read "couldn't fetch", usual at first),
  indexing requested for both pages, the Rich Results Test passed (Ember read as an app;
  only the optional rating missing), the card shows in chats, Bing set up with the sitemap
  and both pages. Next: in a day or two, the sitemap reads Success in both; in about two
  weeks, Search Console's Performance → Queries to tune the wording.
  Listing Ember on other sites (2026-12-22, kept small): awesome-mac tried and dropped
  (decisions 2026-12-22); AlternativeTo submitted, waiting for a moderator. Next, when the
  user says it is approved: suggest Ember as an alternative on the NotchNook, The Boring
  Notch and Alcove pages (plan Part 43, "Listed on other sites").
- **Next:** the LinkedIn launch post's text (the repo is already public). Before it:
  the macOS 27 check, the user's call.
- **Next:** the macOS 27 check on 1.0.2 (release plan, task 7), then launch (the order
  above). The feature film's final review against the released app, its render and the
  launch post's text (its own session).
  Website: live at https://www.getember.online (the domain getember.online, which forwards
  to www; also https://ember-sigma-two.vercel.app; first deployed 2026-11-14; not
  announced until the coming-soon post of 2026-12-07). Checked in Safari on Mac and
  iPhone 2026-12-08. Later for the site, when the user asks: testimonials, donations, a live GitHub star count (the
  interactive Mac view was dropped 2026-12-07).
- **Released 1.1.1** (build 6, 2026-12-23): the review's two fixes, Keep awake with the lid
  closed (docs/plans/keep-awake.md, Part 4) and the app's protection (docs/specs/auto-updates.md,
  "Trust"). 693 app tests; checked by hand on macOS 26.6.2, in the macOS 14 and 15 VMs, and
  with a practice update from 1.1 (docs/plans/release.md, Part 5).
- **Done (2026-12-24, website):** on phones the top bar hides while scrolling down and comes
  back on the way up, on both pages (docs/plans/landing-page.md, Part 44). 118 site tests;
  headless Chrome, Safari in the iPhone Simulator, and the user.
- **Released 1.1.2** (build 7, 2026-12-24): Settings opens and closes like any other app's
  window (docs/plans/settings.md, Part 21). 697 app tests; checked by hand on macOS 26.6.2
  and in the macOS 14 and 15 VMs (docs/plans/release.md, Part 6).
- **Released 1.1.3** (build 8, 2026-12-24): the update notice in the notch, and no automatic
  installs (docs/plans/auto-updates.md, Part 2). 712 app tests; checked by hand on macOS
  26.6.2 and in the macOS 14 and 15 VMs (docs/plans/release.md, Part 7).
