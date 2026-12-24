# Decisions

Append-only. Newest at the bottom.

## 2026-11-10 — Project name: Ember
App, Xcode target and bundle name are "Ember". Logo concept: black notch-shaped pill
with a warm ember glow inside.

## 2026-11-10 — Clean-room reimplementation of Atoll's feature set
Atoll (built on Boring Notch) is GPL-3.0. We study it to learn approaches, but write all
code, assets and text ourselves and never use its name or assets.
**Why:** copying GPL code would force Ember to be GPL and would not be our own portfolio work.

## 2026-11-10 — Planning docs are committed (public)
CLAUDE.md and docs/ are part of the public repo.
**Why:** shows the AI-assisted process in the portfolio; strangers can follow design history.

## 2026-11-10 — Not targeting the Mac App Store
Distribute via GitHub Releases (DMG), later Homebrew.
**Why:** notch overlays rely on non-sandboxed behaviour and, for media, private frameworks
the App Store rejects.

## 2026-11-10 — v1 scope agreed
v1 = core pill + auto-updates, Now Playing, battery, privacy indicator, Bluetooth/AirPods,
timers, calendar & reminders, file shelf, basic customization. Twelve features are
`later` (order chosen after v1 ships). Seven are dropped for good: downloads, per-app
volume, terminal, lock-screen widgets, AI assistant, LLM usage, extensions API.
**Why:** a small, polished v1 we can actually finish and ship beats a large fragile one;
dropped items rely on fragile private APIs or are niche. Full table in docs/features.md.

## 2026-11-10 — License: GPL-3.0
Ember is GPL-3.0 (full text in LICENSE). Considered MIT and Apache-2.0.
**Why:** we will study Atoll / Boring Notch (both GPL-3.0) closely. Under GPL-3.0, any
code that ends up close to theirs is legally fine as long as we credit it, so we never
have to worry about where "learning from" ends and "derived from" begins. Trade-off
accepted: anyone redistributing a modified Ember must also release it under GPL-3.0.
GPL covers code only — Atoll's name, logo and assets are still off-limits.

## 2026-11-10 — Code reuse from Atoll allowed (supersedes "clean-room" entry above)
We may copy and adapt Atoll / Boring Notch code freely. Conditions (GPL-3.0 §4–5):
copied files keep their original copyright header; README credits Atoll and Boring Notch
and states Ember is a modified work derived from them; Ember stays GPL-3.0. Atoll's name,
logo and assets are still not used as Ember branding, and their service identifiers
(bundle IDs, update feeds, keys, links) are replaced with ours.
Considered: per-file "adapted from" comments written by us (rejected — Atoll's files
already carry headers, so keeping them is enough); read-only clean room (rejected — slow).
**Why:** we expect to reuse a lot of Atoll's code; GPL-3.0 makes this legal with credit.

## 2026-11-10 — How credit works for reused code (refines the entry above)
Three levels: (1) same idea, own code → nothing; (2) partial snippets/functions in our own
files → covered by one project-wide credit in the README, no per-file headers;
(3) whole file copied mostly as-is → keep its original header.
**Why:** we expect many partial reuses and don't want every file to open with Atoll's
header. Copyright protects specific code, not what an app does, so similar behaviour
needs no credit; a single prominent project-level notice is the common, accepted way to
credit scattered GPL snippets. Per-file "adapted from" comments (option A) were rejected
because they would add more headers, not fewer.

## 2026-11-10 — Minimum macOS 15.0 (Sequoia)
Deployment target is macOS 15.0. Considered 14 (same as Atoll) and 26.
**Why:** 15 / 26 / 27 are the versions Apple currently supports, so the README can say
"any macOS Apple still supports"; almost no notch-Mac users are lost versus 14; reused
Atoll code targets 14 so it already works on 15. Known limit: day-to-day testing happens
only on macOS 26 — macOS 15 gets a smoke test before each public release (see roadmap).

## 2026-11-10 — v1 shows only on the built-in notch display
On a Mac without a notch Ember shows a friendly "needs a MacBook with a notch" message.
A floating pill for non-notch Macs and external monitors is feature #28 (later).
**Why:** every feature would otherwise need to look right in two shapes; the author
uses the built-in display. Notch geometry is kept in one place so #28 is cheap to add.

## 2026-11-10 — Bundle ID `io.github.shajiyev.Ember`; Mac-only project at the repo root
The Xcode project was created with Xcode 27.2, which starts every new project as a
multi-platform app (iPhone, iPad, Vision Pro, Mac) targeting only the newest OS. We
changed it to Mac-only with a macOS 15.0 minimum and moved it to the repo root.
**Why:** `io.github.<username>` is the usual ID form for GitHub-hosted apps without their
own domain; Ember only makes sense on a Mac; a root-level project is what people expect
when they clone. No signing team is set, so no personal Team ID is in the repo.
App Sandbox is still on (Xcode's default) — to be revisited when a feature needs it off.

## 2026-11-10 — Pill design choices (milestone 1)
Full design in docs/specs/pill.md. The choices behind it:
- **Glow only when something is happening.** At rest Ember is invisible. Considered an
  always-on faint glow and no glow at all. **Why:** the glow then carries meaning, and an
  always-on line distracts over video and bright windows.
- **Open panel uses tabs (about 620 × 200 points).** Considered a single dashboard and a
  compact one-thing-at-a-time view. **Why:** tabs absorb the twelve "later" features
  without a redesign, and Atoll's tab-based code is easier to reuse. Minimal layouts
  remain feature #26b.
- **Own small skeleton, borrowing specific pieces from Atoll.** Considered stripping down
  a copy of Atoll. **Why:** Atoll's core is a few very large files tied to features we
  dropped; untangling them is harder than building the pill fresh.
- **No pop-up on Macs without a notch display;** the menu bar menu shows a line instead.
  This replaces the "friendly message" wording in the entry above. **Why:** a pop-up
  would also fire every time a notch MacBook is used with the lid closed.
- **The logo is the app icon and the menu bar icon** (block "E"), reshaped to the macOS
  icon grid.
- **Open delay 0.2 s, close delay 0.3 s for now.** Both become user settings (0–1 s each)
  with the settings window, feature #26a.
- **Documented window APIs only** in this milestone; Atoll's undocumented Spaces call is
  not used unless the documented settings prove insufficient.

## 2026-11-10 — Free distribution only; no Apple Developer Program
Ember ships as a DMG on GitHub Releases with Sparkle auto-updates, signed without a paid
Developer ID and not notarized. Considered: joining the Apple Developer Program
($99/yr) at release time for Developer ID signing + notarization.
**Why:** the author does not want a recurring cost for a free app.
**Accepted consequences:** first launch shows the macOS "could not verify" warning, so
the README must carry clear "how to open Ember the first time" steps; permissions may
need re-granting after updates (to investigate at release: a stable self-signed
certificate); the official Homebrew catalog is out, a personal tap is still possible.
The release process should keep signing as a separate step so this can be revisited.

## 2026-11-11 — Milestone 1 results
All ten manual checks passed on a 14" MacBook Pro with an external main display, macOS 26.6.
- **Hover uses SwiftUI `onHover`.** It works on the never-active panel, so the
  pointer-monitor fallback in the plan was not needed.
- **App Sandbox stays on.** Nothing in this milestone needed it off.
- **No checks accepted as known limits.**
- **The active pill reaches 2 points below the notch height macOS reports**
  (`PillMetrics.activeBottomExtension`); rest stays exactly the notch. **Why:** the
  physical notch is about 0.5 point taller than reported, which cut the glowing bottom
  edge; 2 points keeps the edge whole and the animation smoother. At rest nothing may show,
  so rest is not extended. Glow and corner values are unchanged from the spec.
- **Menu bar managers can hide the icon.** macOS adds a new menu bar icon on the left, so
  tools like Hidden Bar hide it on first launch. Worth a README note at release.

## 2026-11-11 — Battery design (milestone 2, first feature)
Spec: docs/specs/battery.md.
- **Battery is the first feature of milestone 2.** Considered Now Playing, Timers and the
  settings window. **Why:** the simplest data source (public IOKit, no permission prompt),
  so the work goes into the two patterns every later feature reuses: live activities on
  the closed pill and the open panel's top row. Now Playing is riskier (media API
  restricted since macOS 15.4) and is better done once those patterns exist.
- **Brief alerts only:** plug in, unplug, 20% and 10%. Considered keeping the pill active
  the whole time it is charging. **Why:** a MacBook on a desk is plugged in most of the
  day; a constant glow would lose its meaning.
- **Each alert has its own glow colour** (green, orange, yellow, red), in the active state
  only. Considered an always-orange glow with a coloured icon. **Why:** easier to read out
  of the corner of the eye. The open panel stays orange for now; giving it the alert
  colours too may come later.
- **Battery is a status item in the panel's top row, not a tab.** **Why:** it does not
  fill a tab. The tab row arrives with the second feature that needs one.
- **Features hand the pill a `LiveActivity` value.** Considered letting the pill view know
  each feature directly, and a full feature protocol with a registry. **Why:** later
  features plug in without touching the pill view, and a protocol would mean designing
  tabs and settings before they exist.

## 2026-11-11 — Battery results
All eight manual checks passed on a 14" MacBook Pro, macOS 26.6.2.
- **No values were tuned.** Colours, durations, wing fonts, the edge-line white mix (0.45)
  and the panel's 32-point side padding are the planned starting values.
- **No checks accepted as known limits.**
- **IOKit power data works inside the App Sandbox.** Checked in task 1; the sandbox stays on.
- **The edge line's colour is now derived from the glow colour** (mixed 45% with white)
  instead of a fixed `#FFB86E`, so it matches every alert colour. For Ember orange the
  result is close to the old value.
- **Final review fixes:** `BatteryReading.current()` returns nil instead of crashing if
  IOKit gives nothing; a controller test now checks that an alert running out does not
  close the open panel. Left as is, with reasons in the review: the percentage is not
  clamped (IOKit already gives 0–100), the glow colour blends towards orange while it
  fades out (subtle, accepted by eye), and `start` methods assume a single call.

## 2026-11-11 — Claude Code usage limits revived (#24)
- **#24 moves from dropped to later, narrowed to Claude Code only.** It was dropped on
  2026-11-10 as "LLM usage tracking — niche". **Why:** the wanted feature is much smaller
  than tracking every LLM provider: one panel showing the plan and its usage limits, like
  the one in Claude's own menu bar app.
- **Scope:** plan name; 5-hour limit, weekly limit for all models and weekly limit per
  model, each with a percentage bar and reset time; a Refresh button with an "Updated …"
  label; a "Usage settings…" button.
- **Open question:** where the numbers come from. To be settled when the feature is designed.

## 2026-11-11 — Always-on glow planned as an option (#29)
- **A later feature adds an optional constant glow around the notch, even at rest,**
  switched on or off in the Glow section of Settings. **Why:** some users want the notch
  to stay visibly lit. It does not replace the current behaviour: the default stays "glow
  only when something is happening" (decision of 2026-11-10), so the glow keeps its meaning
  for everyone who leaves the option off.
- Not designed yet. Open points for design time: glow colour and strength at rest, and how
  it interacts with the alert colours and with the glow on/off option noted in #26b.

## 2026-11-11 — Timers design (milestone 2, second feature)
Spec: docs/specs/timers.md.
- **Timers come second.** Considered Now Playing, the camera/mic indicator and the settings
  window. **Why:** no permission and no API risk, and it adds lasting live activities that
  Now Playing will reuse.
- **One countdown, set with per-unit arrows and presets (5, 25, 45 min).** Each unit wraps
  inside itself (0 ↔ 59, 0 ↔ 23) and never changes its neighbour; holding an arrow repeats.
  Considered several timers at once and a stopwatch (later). **Why:** simplest clearly
  useful timer; precise to the second without an extra "pick a unit" step.
- **No typing a time for now.** **Why:** Ember's panel never takes keyboard focus, so typing
  goes to the app the user is working in. Typing needs its own design; kept as a later
  addition.
- **A started timer cannot be changed;** cancel and start a new one. **Why:** avoids changing
  a running timer by accident.
- **"Time's up" stays until seen, with one sound.** **Why:** a timer matters most when the
  user looked away.
- **No tab row yet;** the timer replaces the panel's placeholder. **Why:** a one-tab row looks
  odd; tabs arrive with Now Playing.
- **No glow while a timer runs, to be compared on screen.** The glow is Ember's signature
  and the brand colour, so the user wants to see both versions before deciding; it is one
  value (`TimerLook.runningGlowColor`).
- **The pill gets a second, ongoing activity slot** next to the brief one (approach A).
  Considered a prioritised list of activities. **Why:** smallest change that covers timers
  with battery alerts; revisit when two lasting activities can coexist (camera/mic).


## 2026-11-11 — Timers: changes after the on-screen check (task 4)
Checked on a 14" MacBook Pro, macOS 26.6.2.
- **Added a Reset button** next to Start, shown only while the timer is stopped. It sets
  the time back to 0:00:00. **Why:** going from, say, 37 minutes to 4 minutes with the
  arrows took many steps.
- **The active pill now reaches 1 point below the reported notch height, not 2**
  (`PillMetrics.activeBottomExtension`). **Why:** a running timer has no glow, and the bare
  black edge 2 points down covered window content. 1 point lines up with the bottom of
  the physical notch (about 0.5 point taller than reported), so the no-glow pill is clean,
  which the planned glow on/off option (#26b) needs as well.

## 2026-11-11 — Always-on glow, resting style (#29)
Spec: docs/specs/always-on-glow.md. Checked on a 14" MacBook Pro, macOS 26.6.2.
- **The resting glow is on for now,** until the Settings toggle exists
  (`PillStyle.alwaysOnGlow`). This sets aside, for now, the 2026-11-10 default of "glow
  only when something is happening". **Why:** the user wants the notch lit; turning it
  off becomes a setting.
- **At rest the edge line is drawn on an outline outside the notch:** 6 points at each
  side; at the bottom it stays on the shape's edge, already 1 point below the notch. **Why:** the resting shape is the notch, so its sides and rounded
  corners lie inside the physical cut-out, where nothing can be seen. A thicker line or a
  stronger haze could not fix that.
- **Values chosen by eye with temporary sliders and menu items**, removed afterwards:
  glow 0.6, spread 8, centred (not pushed down); line 2 points, fully bright 60% of the
  way down.
- **The notch is centred on the screen** instead of placed from the menu bar areas beside
  it. **Why:** those areas are whole points (663 left, 664 right), which put the pill half
  a point left of the physical notch, so one side of the line looked further out.
- **Rest reaches 1 point below the reported notch height,** like active
  (`PillMetrics.bottomExtension`). **Why:** otherwise the physical notch hides the glowing
  bottom edge; with the glow off the extra point is invisible.
- **The fade mask now reaches past the shape,** so the line's outer half shows in every
  state. **Why:** it was cut off at the shape's edge; active and open now show their full
  1-point line.

## 2026-11-11 — Timers results
All nine manual checks passed on a 14" MacBook Pro, macOS 26.6.2.
- **A running or paused timer glows Ember orange.** **Why:** with the always-on glow the
  notch would otherwise go dark during a countdown; orange matches the resting glow.
- **"Time's up" is amber, #FFA826** (glow and bell), picked from three candidates on
  screen. **Why:** it had the same orange as the resting and running glow; amber is
  brighter and sits between Ember orange and the low-battery yellow (#FFD60A).
- **The sound repeats every 2 seconds until "Time's up" is seen, for at most 1 minute.**
  **Why:** one sound was easy to miss. It rings once if nobody can be watching: the screen
  is locked or off, or the Mac slept through the end; locking or sleeping stops repeats.
- **Screen locking is detected with `com.apple.screenIsLocked` / `screenIsUnlocked`**,
  distributed notifications whose names Apple does not document: a deliberate exception
  to "documented APIs only", agreed with the user. **Why:** there is no documented lock
  notification. If they stop arriving, the sound keeps repeating while locked until the
  displays turn off or the minute is up: harmless.
- **Hover stops the sound at once, but "Time's up" stays in the wings until the panel
  opens.** **Why:** clearing it on hover made the pill shrink to rest before opening;
  now it grows straight from the wings into the panel, like a battery alert.
- **Fixed after the first on-screen check:** the time showed a wrong number for a frame
  right after Start or Resume (the panel used the time of the last update).
- **Values tuned by eye:** the active pill reaches 1 point below the notch instead of 2;
  the timer panel's fonts and spacing are unchanged.
- No checks accepted as known limits.
- **Paused timers show `pause.fill`** in the wings with the time left frozen (decided while
  planning; the spec did not cover pausing on the pill).

## 2026-11-12 — Camera/mic indicator design (milestone 2, third feature)
Spec: docs/specs/camera-mic.md.
- **Brief alerts only, on switching on and off.** Considered a lasting indicator while
  in use (alone or after the alert). **Why:** it would compete with the running timer and
  later features for the wings; an off alert removes doubt that something really stopped.
- **One colour pair for both devices: green on, yellow off,** the plugged-in and unplugged
  colours, moved into shared `AlertColors`. Considered macOS's green camera and orange
  microphone. **Why:** orange is Ember's resting and timer glow; "green started, yellow
  ended" now means the same everywhere.
- **Changes within half a second count as one.** **Why:** macOS reports the camera and the
  microphone separately, milliseconds apart; without it, ending a call would flash two
  alerts.
- **An off and an on at the same moment: two alerts, off then on, 2 seconds each.**
  Considered one combined alert. **Why:** both changes matter; ending on the "on" leaves
  the user with what is active now; 4 seconds instead of 6.
- **Nothing already on at launch alerts.**

## 2026-11-12 — Camera/mic indicator dropped (#6)
The design above (commit ebcf102) was not built.
- **Dropped before building.** **Why:** macOS already shows both: the green camera light
  beside the notch and the orange microphone dot in the menu bar. A second signal at the
  notch would only repeat them. It also keeps Ember away from CoreAudio and CoreMediaIO.
- **Found while checking:** the App Sandbox hides cameras from Ember (0 found inside it;
  the same code finds 3 outside), while microphones are visible (2 found). Worth knowing
  if a camera feature (for example the webcam mirror, #19) comes back.

## 2026-11-12 — Website: site/ in this repo, Vercel, plain HTML/CSS/JS
- **In a `site/` folder on `main`.** Considered a separate repo and a long-lived branch.
  **Why:** one repo keeps stars, issues and releases together, and the site's main button
  asks for a star; a branch would drift from `main`, which Vercel deploys. A folder is
  enough separation: Xcode builds only `Ember/`, and commits stay separate by path.
- **Vercel.** Considered GitHub Pages. **Why:** the user wants a custom domain and Vercel's
  setup for it; Vercel skips deploys when `site/` has not changed.
- **Plain HTML, CSS and a little JavaScript.** Considered Astro and Next.js. **Why:** one
  page needs no build step or dependencies.
- **`.gitattributes` hides `site/` from GitHub's language bar,** so the repo still shows as
  a Swift project.

## 2026-11-12 — Privacy commitment
Nothing leaves the Mac except the update check, and each permission belongs to a feature
the user turns on, during onboarding or later in Settings.
**Why:** the website promises this to users, so the app must keep it true. It affects
onboarding (#0) and any feature that might call a server (for example #24).


## 2026-11-12 — Now Playing design (milestone 2, third feature)
Spec: docs/specs/now-playing.md.
- **Apple Music and Spotify only, through Apple Events.** Considered mediaremote-adapter
  (every player, used by Boring Notch). **Why:** it relies on an undocumented exception
  (Apple's own `/usr/bin/perl` reaching the private MediaRemote framework, blocked for
  apps since macOS 15.4) that Apple could close, and most likely needs the App Sandbox
  off. Apple Events are documented and work inside the sandbox; both players publish
  scripting access groups, so Ember declares precise scripting targets.
- **New permission: Automation,** asked once per player by macOS; documented in the README.
  Outgoing network access is added for Spotify's artwork.
- **Lasting music wings while playing; the timer wins.** Order: "Time's up" > timer >
  music; the music returns after the timer. **Why:** the user started the timer on
  purpose and it is about time; the music is audible and one hover away.
- **Glow in the cover's colour,** Ember orange for dark, grey or missing covers.
- **Tabs Music | Timer;** the panel opens on Timer while the timer is active, otherwise
  on Music.
- **Ember never launches a player by itself;** only the Open buttons do.
- **Shuffle, repeat and back / forward 10 seconds come later** as Settings options (#33).

## 2026-11-12 — Credit wording: other notch projects are inspiration
Credit is given only where code was used. The website names no other notch project. The
README's "Credits" section became one line under License naming Atoll and Boring Notch,
because that line is what covers copied snippets without per-file headers (refines the
2026-11-10 credit decision).
**Why:** Ember's pages are about Ember; GPL credit is still kept wherever code was used.

## 2026-11-12 — Landing page follows a reference site's structure, not its content
The page's structure and approach (nav with a Download button, text-first hero, features
grid, FAQ, closing get-started block, scroll motion) follow boringnotch.com. Its words,
look, palette, motion character and pill demo are Ember's own; nothing is copied.
Testimonials, donations, a live star count and an interactive Mac view are left for
later. **Why:** the user liked that site's approach; copying its content would make Ember
look like a clone and is not covered by the app's GPL licence.


## 2026-11-12 — Now Playing: changes after the on-screen checks (task 5)
Checked on a 14" MacBook Pro, macOS 26.6.2.
- **The cover's dominant colour, not its average.** Averaging mixes a cover's colours into
  beige or grey (a half-blue, half-yellow test cover averaged to 0.55 0.53 0.45), so many
  colourful covers fell back to orange. Now black, white and grey pixels are left out and
  the hue covering the most area wins, vivid pixels counting more; a colour needs about 5%
  of the cover. **Why:** the glow should carry the song's mood (the user's words).
- **Black-and-white covers glow soft white;** only songs without a cover glow Ember orange.
- **The open panel glows in the song's colour** while the Music tab shows a song, through
  a general `PanelGlowColorKey`, so the pill still knows nothing about music.
- **Only the pill's shape glows.** The glow was a shadow on the whole pill, so the panel's
  artwork, icons and text each cast an orange halo.
- **The tab the panel was closed on decides the wings** (replaces "the timer always
  wins"): closed on Music with a song playing, the song; otherwise the timer; "Time's up"
  always. **Why:** the user chooses what to see.
- **The panel opens on the tab of what the wings show,** otherwise on the last tab (#32).
  Hovering over "Time's up" opens Timer. **Why:** it opened on Music, because seeing
  "Time's up" made the timer inactive 0.2 s before the panel opened.
- **Shrinking settles without bouncing** (spring damping 1.0); opening keeps 0.8. **Why:**
  at 0.8 the closing panel overshot about 2.5 points up into the notch before settling.
- **Fixed in task 4:** pausing Apple Music left the wings showing. Music announces a pause
  two or three times; reads ran in parallel and a stale "playing" answer won. Reads now
  wait 0.3 s for announcements to settle and drop late answers.

## 2026-11-12 — New logo: Night Glow
The block E stays; the orange square around it is replaced by a graphite ground, a
warm-white E at 66% of the icon height and a tight ember glow (#FF7A1E, the pill's glow
colour). Values in docs/specs/logo.md; the old logo is in git history.
- **Why:** the old background looked cheap (a centred spotlight gradient, brown seams from
  the dark shadow, burnt corners), and an orange square said nothing about a black pill
  that lights up.
- **One icon for light and dark mode.** A light version (white E on white) disappeared at
  32 px and smaller, and macOS 15 shows only one icon anyway.
- **An SVG master** (`assets/Ember_logo.svg`) is now the source; the PNG is exported from
  it with headless Chrome. `make-app-icon.swift` adds a thin light edge so the icon stands
  out on a dark Dock.
- Considered: Clean Ember (orange, cleaned up), Paper (cream with an ember-red E) and six
  other directions, compared in browser mock-ups.

## 2026-11-12 — Now Playing results
All ten manual checks passed on a 14" MacBook Pro, macOS 26.6.2.
- **Apple Events in the sandbox:** both players are read and controlled from inside the
  App Sandbox with the scripting-targets entitlement. macOS asks once per player; the
  answer survives rebuilds (Ember is signed to run locally). Turning the permission off
  in System Settings breaks nothing: that player's song simply does not show.
- **Values tuned by eye:** none in the wings or the panel; the pill's closing spring went
  from 0.8 to 1.0 damping (see the entry above).
- No checks accepted as known limits.

## 2026-11-12 — Ember's glow colour: rose instead of orange
The brand glow is now Ember rose, `#D9776B` (`PillStyle.glowColor`), with a paler
`#F2A496` for the logo's close edge. It replaces ember orange `#FF7A1E` everywhere the
brand glow appears: the logo and app icon, the pill at rest, songs without a cover, and
the website's pill demo. The name stays Ember.
- **Why:** the user likes the landing page's clay rose (`#A8524A`) and wanted the app
  and logo to match it. Clay rose itself is too dark to glow on black, so the glow uses
  lighter roses based on it ("Rose, lit"), chosen over plain clay rose and over "Spark"
  (the site's gold-to-rose glow) in a browser comparison.
- **The timer stays orange** (`TimerLook.color`, `#FF7A1E`): its symbol, its glow while
  running or paused, and the open panel's Timer tab. **Why:** people know timers as orange
  from Apple's Clock app (the user's call).
- **Unchanged:** the warning colours keep their own hues: battery green, yellow and red,
  and the amber "Time's up" (`#FFA826`).
- **To check on screen:** rose is darker than orange, so the pill's glow may look weaker
  at the same opacity; tune `PillStyle`'s glow opacity by eye if it does.

## 2026-11-12 — Panel tabs show icons only
The tab row shows each tab's symbol without its name; the name appears as a tooltip on
hover and is the VoiceOver label. **Why:** more tabs are coming (Calendar, file shelf,
Bluetooth…), and names would not fit in the panel's top row next to the battery.

## 2026-11-13 — Bluetooth audio devices dropped (#8)
The design (commit cf97f59) was built up to its last task and then removed before
committing; nothing of it is in the app.
- **Dropped.** **Why:** macOS already shows its own animation with the battery when
  AirPods and other Apple headphones connect, so an alert at the notch would only repeat
  it (the user's call, the same reasoning as the camera/mic indicator, #6).
- **Found while building, worth knowing if it comes back:**
  - Inside the App Sandbox, with the `com.apple.security.device.bluetooth` entitlement
    and `NSBluetoothAlwaysUsageDescription`, `IOBluetooth` sees paired devices and their
    connect notices; the sandbox would not need to be turned off.
  - AirPods battery levels have no public API; the undocumented `IOBluetoothDevice`
    properties `batteryPercentLeft`, `batteryPercentRight`, `batteryPercentCase` and
    `batteryPercentSingle` return them (0 = unknown), checked on macOS 26.6.2.
  - An AirPod resting in the case keeps reporting its battery, and the undocumented
    "in ear" flags (`inEar`, `primaryInEar`, `secondaryInEar`) read 0 even while worn, so
    Ember cannot tell which earbuds are worn.

## 2026-11-13 — The website's pill demo opens the panel, with real songs
- **The demo opens the panel** and presses its buttons (no cursor drawn): it skips from
  song A to song B on the Music tab, switches to the Timer tab, sets 25 minutes and starts
  it, lets the charger's alert take over the wings from the countdown, then opens the
  panel again and cancels the timer. **Why:** one song with one glow colour read as "the
  music glow is blue"; skipping to a different cover shows the glow follows the artwork,
  and the panel shows the controls the demo never did. The order and timings are the
  user's (table in docs/specs/landing-demo-song-skip.md).
- **Real songs, real covers, real names:** "Empire State Of Mind" (JAŸ-Z) and
  "Ultraviolence" (Lana Del Rey). **Why:** the user's call; it shows Ember as it really
  looks. This reverses "real album art can't be used" (landing-page spec). The covers
  belong to their owners and are not under the GPL (noted in the README); if an owner
  objects, the abstract drawings come back.
- **The glows come from the app's own code:** the covers were cropped from screenshots of
  the app's panel and run through `CoverColor` (red `#FF4C53`; soft white `#E6E6E6` for
  the black-and-white cover), so the demo matches the app. Abstract covers with pale blue,
  coral and sunset-orange glows were tried first and replaced.
- **The open panel is drawn at the app's size** (620 × 200), so on desktop it fills most of
  the mock screen; on narrow screens it is scaled down to fit.

## 2026-11-13 — Dropped the audio visualizer, swipe gestures and the volume/brightness HUD
- **Audio visualizer (#2) dropped.** **Why:** Ember already shows equalizer bars in the
  wings while music plays (#1). They move to a set pattern rather than the real sound,
  which is enough and needs no audio-capture permission.
- **Swipe gestures (#3) dropped.** **Why:** they add complexity for little gain. Hover
  and click already open the pill, and the panel's buttons skip and seek.
- **Click to open stays.** **Why:** it is the only way to open the pill for someone who
  turns hover-to-open off (#26a), and it opens at once without the hover delay.
- **Volume / brightness / keyboard-backlight HUD (#11) dropped.** **Why:** macOS already
  shows its own indicator; Ember does not replace what the Mac already does well (same
  reasoning as #6 and #8). It would also have needed Accessibility permission.
- **Keep your Mac awake (#18) stays** on the "later" list.

## 2026-11-13 — The hero's Mac screen is wider and true to scale
- **Up to 1280 px wide with a menu bar, the pill and panel at the app's size** (option A;
  B, a whole MacBook drawn at about 60%, was shown and not chosen). **Why:** on the 736 px
  strip the 620-wide open panel filled 84% of the screen, as if it opened across the whole
  top of the Mac; on a real 14" MacBook it fills 41%, and now about 48%. A whole MacBook
  would have shrunk the panel's text to about 9 px.
- **Scaled as one from 800 px up, a close-up below.** **Why:** scaling keeps the
  proportions on laptops and tablets; on phones everything would be tiny, so they keep the
  close-up around the notch.
- **No Apple logo in the menu bar** ("Finder File Edit…" instead): it is Apple's
  trademark, and the site uses none of Apple's assets. The clock shows the visitor's own
  time.

## 2026-11-13 — One spec and one plan for the landing page
- **The three landing-page specs became one, `docs/specs/landing-page.md`,** and the three
  plans one, `docs/plans/landing-page.md`. **Why:** the user's call: one feature, one spec,
  one plan, so there is a single place to read how the site should be. The demo's scene,
  songs and timings and the true-scale screen are now sections of "The pill demo"; the
  plans are kept as they were run, as parts 1–3. Earlier entries that point to
  `docs/specs/landing-demo-song-skip.md` or `landing-hero-screen.md` mean those sections.
- **From now on, changes to the site update that spec in place, and their work is the
  plan's next part,** instead of a new spec and plan per change.

## 2026-11-13 — Calendar & reminders design (milestone 2, fourth feature)
Spec: docs/specs/calendar.md. Plan: docs/plans/calendar.md.
- **A plain calendar that needs no permission is the heart of the feature.** Two switches,
  "Show Calendar Events" and "Show Reminders", both off by default, each ask for their own
  permission when turned on. **Why:** the user's key wish: other notch apps show a calendar
  only as a list of events behind a permission prompt; Ember is useful without granting
  anything, and keeps the privacy promise (each permission belongs to a feature the user
  turns on). Considered one mode switch (no events without reminders) and "plain until
  allowed" (no way back but revoking the permission).
- **Month grid with the selected day, large; clicking a day selects it.** Considered a week
  strip and big date + week; both are kept for a Calendar style option in Settings (#34).
- **Switches in the menu bar menu until the Settings window exists.** **Why:** the plain tab
  stays clean, and building Settings first would be a large detour.
- **One heads-up 5 minutes before each timed event,** never for all-day or started events.
  Considered following each event's own alarms (macOS already shows those as
  notifications) and a second alert at the start; the lead time and a second heads-up
  become Settings options (#35).
- **Reminders: due on the day, plus overdue on today, tickable.** Reminders without a due
  date are not shown.
- **One timer for the next heads-up,** recalculated on calendar changes, wake, clock and
  time zone changes and midnight. **Why:** Ember does no work between alerts; checking
  every minute would wake the app all day.
- **Full access for both permissions.** **Why:** macOS has no read-only access to events,
  and completing reminders needs write access.

## 2026-11-13 — Dark mode for the website
- **Graphite** (`#121214` page, `#1C1C20` cards, warm-white `#FFF1E2` text, `#E38A7E`
  headings, pale rose links), chosen over Warm night and Deep clay. **Why:** it is the
  logo's own ground, calm and Mac-like, and the rose glow stands out most on it. The
  orange second palette planned earlier was dropped with the move to Ember rose.
- **The page follows the system's light or dark mode; the switch overrides it and the
  choice is remembered.** (First agreed as "always light first", changed the same day.)
  **Why:** most people choose their device's mode on purpose, so following it feels native,
  and in CSS it works without JavaScript too. The dark values are written twice (system
  dark, and dark chosen) rather than with `light-dark()`, which breaks colours before
  iOS 17.5.
- **A sun/moon switch** (both icons shown, a clay rose dot slides to the one on) before
  Download, chosen over a round icon button and a bare icon. **Why:** clearest about the
  current mode. On phones up to 400 px the top bar tightens (smaller logo, slimmer
  padding) so it fits.

## 2026-11-14 — The repo went public and the site was first deployed
- **The GitHub repo is public.** **Why:** Ember is open source, and the site's GitHub
  buttons, "Report a bug" and link-preview image all point at it (they returned 404 while
  it was private). Its full history is public with it, including the sharp album covers
  from earlier commits; rewriting history to remove them was not worth a force-push.
- **The demo's album covers are blurred in the files** (not with CSS), so the site never
  serves the sharp artwork. **Why:** the artwork belongs to its owners; the blur keeps the
  colours and the glow.
- **Deployed now, before Ember ships,** to see how the site looks and performs live. The
  reminders for testimonials, donations, a live star count and the interactive Mac view
  wait until the project is declared ready to ship.

## 2026-11-14 — First fixes from the live site
- **On phones the hero's second button reads just "Download"** (with "Coming soon"), not
  "Download for macOS". **Why:** the user wanted the two buttons side by side, and with
  the full label they don't fit a phone; the fact chips right below say macOS.
- **The pill demo starts when it is in view**, not when the page opens. **Why:** on phones
  it sits below the first screenful, so its first steps played unseen.
- **Section links don't keep their `#section` in the address.** **Why:** a reload jumped
  back to that section (on iPhone, to "Light up your notch") instead of staying put.
- **Every push deploys the site, app-only and docs-only pushes too.** The "skip unchanged
  deploys" switch doesn't work for a plain-HTML folder, and an Ignored Build Step command
  was not added. **Why:** the extra deploys are free, take seconds and change nothing for
  visitors, while a skip rule that misjudged a push could keep a real site change from
  going live. Worth revisiting if the site gets a slow build step.

## 2026-11-14 — Done reminders stay in the Calendar tab
- **A ticked reminder moves to the end of the list instead of leaving it.** The list ends
  with the reminders completed on the selected day, in the order they were done, dimmed and
  struck through; clicking one again marks it not done. **Why:** the user wants to still see
  what they ticked off.
- **They are read from Reminders (completed that day), not remembered by Ember.** **Why:**
  they stay after the panel closes or Ember quits, ones ticked in Reminders.app appear too,
  and past days become a small log. Considered: keeping only the ones ticked in Ember until
  the panel closes (simpler, but they vanish too soon).

## 2026-11-14 — Themes and layout settings (ideas, not designed yet)
- **Customization is what sets Ember apart,** now written into docs/vision.md as a goal.
  **Why:** the user sees "make it yours" as Ember's main difference from other notch apps.
- **Themes are whole looks** (#37): each one sets the pill, wings, panel, glow and text
  colours together, instead of the user mixing parts. **Why:** every combination stays
  one that was designed and checked.
- **No white or light panel.** **Why:** the notch is black hardware; a light panel growing
  out of it looks like a bite was taken out of its top. Black stays the default.
- **Liquid Glass instead, only on macOS 26 and later** (hidden on older macOS). **Why:** it
  is Apple's own look on macOS 26, so Ember fits the system, and few notch apps offer it.
  Glass still shows the black notch over a light wallpaper, so it needs a mock-up first
  (likely a black cap fading into the glass below the notch).
- **Layout settings are a separate feature** (#38): panel size, the calendar inside the
  Music tab, and more as features are built. **Why:** themes change how things look;
  layouts change where they sit and touch every tab, so they get their own spec.

## 2026-11-14 — Volume and brightness in the pill are back in v1 (#11)
- **Revived for v1:** the pill shows volume and brightness changes itself, and Ember turns
  off macOS's own indicator while it does. Reverses the 2026-11-13 drop. **Why:** the user
  wants the change shown in the notch, in Ember's look, rather than macOS's indicator.
  Designed after Calendar & reminders (#14). The permission it needs and whether keyboard
  backlight is included are settled then.

## 2026-11-14 — The calendar heads-up plays one sound
- **One "Ping" as the heads-up appears, never repeated.** **Why:** the user asked for an
  alarm like the timer's, but a heads-up 5 minutes ahead is not urgent enough to repeat
  until seen. "Ping", not the timer's "Glass", so the two can be told apart by ear.

## 2026-11-14 — Calendar & reminders results
All nine manual checks passed on a MacBook Pro 14-inch (Mac15,6), macOS 26.6.2.
- **EventKit in the sandbox:** the `ENABLE_RESOURCE_ACCESS_CALENDARS` build setting put
  the Calendars entitlement into the app by itself; `Ember.entitlements` was not edited.
  Reminders needed nothing more: its own prompt appeared and access worked.
- **Revoking access** makes System Settings offer to quit and reopen Ember; that is macOS's
  standard behaviour. Ember also turns the switch off on its next check while it runs.
- No values were tuned: the heads-up stays 6 s.
- **Known limits, accepted for v1:**
  - Done reminders are grouped by the day they were completed: one ticked while a future
    day is selected moves to today's list, and unticking one with no due date (or due on
    another day) removes it from the day shown rather than moving it back up.
  - Hovering a heads-up opens the Calendar tab, which counts as the last tab chosen: with a
    timer and music both running, the countdown then gets the wings, as the existing rule
    for the last tab says.
  - The Ping plays even without a notch display (v1 is notch-only).
  - The month arrows have a small click area (about 11 points).
  - Thinner tests than the spec listed: months starting on Sunday and Monday only, and the
    events heading tested for "Today" only.

## 2026-11-14 — Volume and brightness in the pill: design
- **A strip below the pill, not the wings.** The pill grows down by a strip about the
  notch's height and keeps the width of its current state (rest, activity, open panel).
  Whatever the wings show stays. **Why:** the user's idea; nothing on the pill is
  interrupted, and the bar gets real width instead of a 42-point wing.
- **Ember takes the keys** (event tap, Accessibility) instead of watching for changes and
  switching off macOS's indicator. **Why:** stopping the system process that draws it is
  fragile and breaks with macOS updates; taking the keys never fights macOS, and without
  the permission the keys simply work as before.
- **Switch off by default**, like the calendar switches, so nobody gets a permission prompt
  they did not ask for.
- **No keyboard backlight** (the user's choice).
- **One capsule bar for the strip and the Music tab**, thin like Spotify's (the user's
  screenshots), with step dots only in the strip. The Music tab's controls follow Spotify
  too. **Why:** the two bars always look alike; dots mean something only where keys move
  in steps.

## 2026-11-14 — Music tab restyle (with #11, task 1)
Tried on screen with the user, step by step:
- **Bar:** 4 pt, as thick as Spotify's (tried 4 → 2 → 4). **No knob:** a knob on hover
  was tried, at the playing position, and the user preferred the bar without it. Kept from
  Spotify: a time label above the pointer and a light grey preview up to the pointer.
- **No jump-back after a seek:** the model takes the new position at once
  (`Track.seeked`) instead of waiting about 0.5 s for the player's next reading.
- **The player's icon** by the title, read from the installed app at run time. **Why:**
  Ember ships no Spotify or Apple logos (their trademarks, and not ours to put in a GPL
  repo); the app's own icon is what Finder and the Dock show anyway.
- **Clicking the cover, title, artist or icon** brings the player to the front and closes
  the panel (also Open Music / Open Spotify). The panel's content asks the pill through a
  `closePanel` environment action, so the pill still knows nothing about music.
- **Favourite star held back** (#40): Spotify cannot do it without its Web API, and the
  user wants it for both players or not yet. **Lyrics** logged as #41.


## 2026-11-14 — App Sandbox turned off
Ember no longer runs in the App Sandbox (`ENABLE_APP_SANDBOX` = NO), for volume and
brightness in the pill (#11).
**Why:** checked on macOS 26.6.2: inside the sandbox, reading the built-in screen's
brightness through DisplayServices fails (error 1000) and setting it silently does
nothing; outside, both work. Taking the media keys needs Accessibility, which is also on
solid ground only outside the sandbox. Ember is not headed for the Mac App Store, the only
place the sandbox is required.
- Removed the sandbox-only settings: outgoing network connections, the Calendars resource
  access, user-selected files, and the Apple Events scripting targets. Kept
  `com.apple.security.automation.apple-events`, which the hardened runtime needs.
- Settings saved by sandboxed builds stay in the old container: the calendar switches and
  the remembered tab reset once.
- Key check (terminal, built-in keyboard, macOS 26.6.2): the five keys arrive as
  system-defined events of subtype 8 with codes 0 (volume up), 1 (volume down), 7 (mute),
  2 (brightness up) and 3 (brightness down), state 0x0A on press and 0x0B on release.
  Taking volume up hid macOS's indicator and left the volume unchanged. The repeat bit and
  Shift-Option were not observed yet; they are checked in Task 6.

## 2026-11-15 — The level strip at rest is as wide as the notch
Found in the Task 4 check of #11, on a 14" MacBook Pro, macOS 26.6.2: below the notch the
strip's black was narrower than the notch, with the glow line a few points outside it.
**Why:** the resting shape's top flares lie inside its frame, so its black body is 6
points narrower than the notch on each side, and its edge line is drawn 6 points outside
the shape to land on the notch's edges (2026-11-11). Both were hidden inside the notch
until the strip showed the shape below it.
- While the strip shows at rest, the frame widens by the flare on each side
  (`PillMetrics.restFlare`), so the body is the notch's width, and the edge line is drawn
  on the shape's own edge. The line stays on the notch's edges; the black now meets it.
- Two 6-point flares then show at the top of the screen beside the notch, like the ones
  the active pill has. Rest without the strip is unchanged.
- **The strip's content is padded 14 points from the black body, not the frame**
  (`LevelStrip`'s `inset`, the state's top flare, as the wings do). **Why:** in the open
  panel the body starts 19 points in, so the symbol and the number were cut off by the
  panel's flared and rounded corners. At rest and with an activity the bar is 12 points
  shorter than before.

## 2026-11-15 — Timer tab redesigned like the Music tab (design B)
Three mockups were compared at real size against the first version (grey macOS buttons):
A "Light touch" (same layout, Music's buttons), B "Music mirror", C "Wide". **B was
built**: a ring tile where the cover would be, the time as the title, "Ends at …" as the
artist line, a time-gone bar, and the Music tab's control row.
**Why:** the two tabs now feel like one design, and "Ends at" answers what people want to
know while a timer runs. The user liked A too, so it is **kept in reserve**: described in
docs/specs/timers.md, mockups in docs/mockups/timer-tab.html. Switching means rewriting
only `TimerPanelView.swift`.
- **+1 minute lets a started timer's run grow.** This replaces "a started timer's time
  cannot be changed". The time set stays, so Cancel and "Time's up" still return to it.
  **Why:** it fills the Music tab's "next" slot with something useful, and adding a
  minute to a running timer is the common case.
- **The white circle and plain icons are shared** (`Ember/Panel/PanelButtons.swift`), as
  `CapsuleBar` already is, so the two tabs cannot drift apart.

## 2026-11-15 — The Calendar tab's month and headings open Calendar and Reminders
Clicking the month and year, or the events heading ("Today" or the date), brings
Calendar.app to the front (or launches it); clicking the "Reminders" heading does the same
for Reminders.app. The panel closes, through the `closePanel` action the Music tab uses.
**Why:** the user asked for the Music tab's "open the app" in the other tab, on the
labels only. Event rows, reminder titles and the big date keep their behaviour.
- **Only the app opens, not the event or the reminder.** Apple's deep links to one event
  or reminder are undocumented, and jumping Calendar to a day needs AppleScript and a new
  Automation prompt; neither was wanted.
- `CalendarSource` names each app's bundle ID (`com.apple.iCal`, `com.apple.reminders`); a
  test checks they resolve to Calendar.app and Reminders.app.

## 2026-11-15 — Builds are signed with a self-signed certificate
Found in the #11 checks on macOS 26.6.2: after a rebuild, the volume and brightness keys
stayed with macOS although Ember was ticked in Accessibility.
**Why:** "Sign to Run Locally" signs each build ad hoc, and macOS ties a permission to
that exact signature. Every rebuild, and every other copy of Ember on the Mac (each
build folder registers one), had a different signature, so the stored permission never
matched. macOS's privacy log said "Failed to match existing code requirement". Removing
Ember in System Settings and adding it back did not replace the stored signature;
`tccutil reset Accessibility io.github.shajiyev.Ember` did.
- The Ember target is signed with "Ember Code Signing" (`CODE_SIGN_STYLE` Manual), a
  self-signed certificate that `scripts/make-signing-certificate.sh` adds to the login
  keychain once per Mac. macOS then knows Ember by its bundle ID and that certificate, so
  a permission granted once survives rebuilds. Checked by building with it: Xcode accepts
  the certificate without marking it trusted.
- Considered: an explicit designated requirement of only the bundle ID on ad-hoc Debug
  builds (no setup, but any app claiming Ember's bundle ID would match its permissions),
  and a free Apple ID team (its Team ID would have to stay out of the repository).
- Building Ember now needs the script run once, documented in the README. The test target
  stays signed ad hoc.
- Still open for release: which certificate signs releases, and keeping its key safe, so
  users' permissions survive updates.

## 2026-11-15 — The black is exactly the notch at rest, and the edge line lies outside it
Found in the #11 checks on a 14" MacBook Pro, macOS 26.6.2: the resting edge line was
thinner beside the notch than below it, with a step where the notch ends.
**Why:** the line was centred on the notch's edge, so the hardware covered its inner half
beside the notch but not below it. And the resting shape's top flares made its black 12
points narrower than the notch, made up for by drawing the line 6 points out: that only
works where the notch hides the gap, and would show on a screen without a notch (#28).
- **Rest has no top flare** (`topCornerRadius` 0), so its black is exactly the notch. The
  active pill and the open panel keep theirs; the shape grows them as it opens.
- **In every state the edge line lies wholly outside the shape, touching it**
  (`PillStyle.edgeOutset`, half the line's width). This replaces the per-state outsets and
  the earlier widening of the rest shape with the level strip (`PillMetrics.restFlare`,
  both removed), so the strip at rest no longer shows flares at the top of the screen.

## 2026-11-15 — Brightness keys go to the screen the pointer is on
Found in the #11 checks on macOS 26.6.2: with Ember on, the brightness keys no longer
changed an external monitor.
**Why:** BetterDisplay also takes the media keys, to set external monitors' brightness,
and Ember's event tap comes first. Ember took every brightness key while the built-in
screen was on, so BetterDisplay never saw one.
- Ember now takes a brightness key only while the pointer is on the built-in screen
  (`BrightnessControl.isPointedAt`); otherwise the key goes on to macOS and any other tool.
  Volume keys are unchanged: they follow the sound output, not a screen.

## 2026-11-15 — The Music and Timer controls sit in one place; the Timer's main button is a stopwatch
Asked by the user: switching between the Music and Timer tabs made the play/start button
jump a little, and the two tabs' main buttons looked the same.
**Why it jumped:** the side buttons had different widths (⏮/⏭ against ↺, ✕ and "+1"), so
the circle between them was centred differently, and the timer's column was taller than
the song's, so the centred row sat lower.
- **Plain buttons all take a 24-point slot**, and in both tabs the column beside the tile
  is as tall as the tile and ends with the controls. The timer's taller time reaches up
  past its ring instead of pushing the controls down.
- **The Timer's Start, Pause and Resume button is a stopwatch** (`StopwatchButton`): the
  white circle with a crown and a side button, from a stopwatch-with-play picture the user
  gave, so it reads as the timer's. It is drawn a fifth smaller (user's choice) with
  `scaleEffect`, which keeps its layout slot, so its centre still matches the Music
  tab's circle.

## 2026-11-15 — The level strip's bar shows a macOS-style knob
Asked for after trying the draggable strip (#11, Part 2) on macOS 26.6.2: hovering showed
Spotify's light grey preview from the fill to the pointer.
- On the level strip, a white knob (18 × 12 pt) appears at the current level while the
  pointer is anywhere on the bar or dragging it, and moves with the level, like macOS's
  own sliders; there is no grey preview. **Why:** the user preferred macOS's look for
  setting a level.
- The Music tab keeps the Spotify style (no knob; time label and grey preview), chosen
  earlier the same week. `CapsuleBar.showsKnob` picks the style.

## 2026-11-15 — Volume and brightness in the pill results
All checks passed on a 14" MacBook Pro, macOS 26.6.2: the strip in each state, dragging
and the knob, mute, quarter steps, holding a key, brightness on the built-in screen and
on an external monitor, the switch, quitting, the hardware checks and the earlier
features' checklists.
- **No volume click:** macOS's "Play feedback when volume is changed" sound is not played,
  because Ember takes the key. Accepted for v1; can be added later.
- Values tuned by eye: the Music bar's track 4 pt with no knob (a 2 pt track with a knob
  was tried first); the player icon 19 pt on the title's line; the strip's content 14 pt in
  from the black, 48 pt from the open panel's edges (was 33); the strip's knob 18 × 12 pt.
- Found and fixed during the checks, each logged above the same day: the strip's black
  narrower than the notch at rest; the strip cut off in the open panel; permissions lost
  on rebuilds (signing certificate); the edge line half hidden by the notch; external
  monitors' brightness keys taken from BetterDisplay.
- No checks accepted as known limits.
- **Final review fixes:**
  - The mute key goes to macOS when the output cannot mute.
  - A key's press decides where its repeats and release go (a release missed while macOS
    paused the tap is forgotten on the next press).
  - Command, Control and Option without Shift leave a key to macOS, so Option-Volume and
    Option-Brightness still open their settings.
  - A cancelled drag still ends with a final call, so the strip cannot stay stuck.
  - The tap's port is invalidated on stop.
- **Left for later:** handling the tap's first slow event (0.4 s measured; macOS also acts
  on the key if a tap is too slow); noticing Accessibility being revoked while Ember runs;
  VoiceOver value and adjust actions on the capsule bar, which the Music tab's old slider
  had, to be done before release.

## 2026-11-15 — The rest and active pills stop at the reported notch height
Asked for on a 14" MacBook Pro, macOS 26.6.2, so the glowing edge line covers as little of
the screen as possible.
- **`PillMetrics.bottomExtension` is now 0 (was 1):** the rest and active pills, and the
  level strip below them, sit 1 point higher. The physical notch is about 0.5 point taller
  than reported, so the black now ends inside it. 0.5 was tried first. **Why:** the user
  preferred the line tucked as high as possible.
- **Accepted trade-off:** the notch now hides the top half point of the line below it, so
  that line can look slightly thinner than the line beside the notch (about 1.5 against
  2 points). Checked on screen by the user.

## 2026-11-15 — The Settings window (#0) designed, with the basics (#26a)
Spec docs/specs/settings.md, plan docs/plans/settings.md.
- **One feature covers everything v1 needs from Settings:** the window, launch at login,
  #26a's hover and delays, a switch per feature, the always-on glow (#29), and the three
  switches that were in the menu. **Why:** several finished features were waiting on it,
  and onboarding (later) sends users to Settings.
- **A feature that is off is fully off:** its tab and wings go, and it stops all work (no
  Apple Events, observers or timers). **Why:** the privacy promise, and the user asked for
  what affects the Mac's performance least. Turning Timer off cancels a running timer.
- **With every tab off, the panel still opens** and says "Turn on a feature in Settings",
  with an Open Settings button. **Why:** an empty or dead pill would look broken.
- **Battery has two switches:** alerts, and the percentage in the panel.
- **The menu becomes Settings…, Share Feedback, Quit.** Share Feedback is greyed out until
  the destination is chosen (also on the Feedback page).
- **Launch at login is off by default;** onboarding will ask. **Why:** nothing changes on
  the user's Mac without their choice.
- **Our own AppKit window, made on open and dropped on close,** over SwiftUI's `Settings`
  or `Window` scene. **Why:** it costs nothing while closed, and it controls the two things
  menu bar apps get wrong: opening behind other apps, and the Dock icon.
- **The Dock icon shows while Settings is open,** so the window can be found again.
- **Sidebar layout in Atoll's style** (grouped sidebar, gradient icon squares, grouped
  forms with footers, glass on macOS 26), chosen over toolbar tabs and one long page.
  **Why:** room for the later per-page options (#30, #33–#39).
- **Search in the sidebar from the start.** **Why:** the user expects many more options
  soon; each setting is listed once in an index with extra words.

## 2026-11-15 — Settings window results
All checks in docs/plans/settings.md passed on the user's MacBook, macOS 26.6.2.
- **Fixed during review, beyond the plan:** a song's cover read finishing after Music was
  turned off no longer brings the song back; the battery's alert rules start fresh after a
  stop, so turning alerts back on gives no stale alert; the heads-up timer cannot be set
  while Calendar is off; Launch at login shows on while macOS waits for approval, so it
  can be turned off; the macOS 26 glass is drawn on a clear view (the plan's filled shape
  would have shown as a solid slab).
- **Added after the checks: a Settings button (gear) at the far right of the panel's top
  row,** always shown. It opens Settings on General, as the menu does. Considered opening
  the page of the current tab. **Why:** the user preferred one predictable place.
- No values were tuned. No checks accepted as known limits.

## 2026-11-16 — Panel layouts: Compact and Wide (#38, with #33's shuffle and repeat)
Spec docs/specs/panel-layouts.md, plan docs/plans/panel-layouts.md. Designed 2026-11-15
from a stacked music player seen in another notch app (only the idea is borrowed).
- **Compact (460 × 200) is the default; Wide (today's 620 × 200) stays as a choice,** with
  clickable preview cards in Settings → General. Considered dropping Wide. **Why:** the
  user wanted both, and one shared size per layout means no tab changes the panel's shape.
- **The Timer's compact layout has no bar.** Stopped: the ring on the left, the presets on
  the right, the setter between them. Started: the ring slides to the centre with the time
  left inside it, "Set" and the run's full length on its left (so the user can still see
  what they aimed at), "Ends at" on its right. Considered shrinking the ring to the top
  left with a bar, as in Music. **Why:** the ring already shows the time gone; centred,
  the panel stays symmetric once the presets fade.
- **Shuffle and repeat are switched on in Settings → Music, off by default.** Repeat is off
  or repeat all, because Spotify's scripting has no "repeat one".
- **The bar's right end shows the song's length; a click switches it to the time left**,
  remembered between launches.
- **Results:** all checks passed on the user's MacBook, macOS 26.6.2. Tuned by eye after
  the checks: the compact Music content centred between the tab row and the buttons; the
  presets centred in a ring-wide column; shuffle and repeat switching at once with a 0.2 s
  fade and no press dimming; the bar's length kept when the time left is shown. The final
  review moved reading shuffle and repeat into its own `try`, so a player that cannot report
  them still shows its song.

## 2026-11-16 — Landing page redesign kept for after v1
- **Decision:** the landing page will be reworked after v1 ships: a hero with the pill
  playing live activities and a "Good to know" strip, the main features as highlights
  with their own demos, and an "Explore everything Ember does" list. All demos will be
  rebuilt from scratch then, to match the real app. Idea recorded in
  docs/specs/landing-page.md ("Redesign after v1").
- **Why:** the hero must say what Ember is at once, and the current demo's animations are
  not true enough to the app; rebuilding once the app's look is settled avoids redoing
  them for every change before v1.

## 2026-11-16 — Quicker default open and close delays
- **Decision:** the open delay now defaults to 0.1 s and the close delay to 0.2 s (were
  0.2 s and 0.3 s). Both are still set in Settings → General (0–1 s); a value the user
  already chose is kept.
- **Why:** the user wanted the panel to open and close faster out of the box.

## 2026-11-16 — Lock screen player and timer brought back for later (#22)
- **Decision:** #22 moves from dropped to later, narrowed from "Lock-screen widgets" to the
  playing song (with its controls) and a running countdown on the lock screen.
- **Why:** the user wants them. The reason it was dropped still stands (drawing over the
  lock screen needs private window APIs that break across macOS releases), so whether a
  supported way exists on macOS 15 and 26, or the risk is accepted, is settled at design
  time.

## 2026-11-16 — Larger tab icons, sized to the room left of the notch
- **Decision:** the tab row uses 13 pt icons (were 11 pt) when all of them fit left of the
  notch with at least 2 pt between tabs; the spare room widens the gaps (up to 6 pt), and
  the row starts 26 pt in from the panel's edge (was 24). The row always ends at least
  4 pt before the notch. Where the notch is wider in points (the display set to More
  Space), the four tabs keep the 11 pt size.
- **Why:** the user wanted larger icons without any going behind the notch. The notch's
  width in points depends on the Mac and its display scaling (185 pt on a 14" MacBook Pro
  by default, about 220 pt with More Space), so the size is worked out from the real
  notch rather than fixed. The gear on the right keeps its 11 pt size.

## 2026-11-16 — File shelf (#15) and the opening tab (#39)
- **Decision:** a Shelf tab (second in the row) that keeps **links** to files (bookmarks,
  which follow moved files), never copies; files and folders only. One view: an AirDrop
  drop area on the left fifth (AirDrop blue) beside the shelf; the area under dragged
  files lights up. Dragging files to the notch opens the panel on Shelf even with hover
  off. Dragging an item out lets Finder or the receiving app decide (move, copy, attach);
  letting it go anywhere but back on the shelf closes the panel. New screenshots go onto
  the shelf (a switch, on by default). After a drop or a screenshot the panel opens on
  Shelf for a while (Settings → Shelf, 1–20 s, default 5). On by default.
- **Decision:** the shelf is **not saved**: it starts empty at each launch (first built to
  last across restarts, changed after the checks).
- **Why:** the user wants a place for the work at hand, not a second file store. Links cost
  no disk space and keep large files instant. Finder already knows what a drop should do.
  The first design's two big targets replacing the shelf during a drag was swapped for one
  view during the checks, so the shelf never jumps away under the pointer.
- **Decision (#39):** Settings → General → **Open the panel on**: Last tab (Recommended,
  the default; with "Stay on the last tab for", 1–20 s, default 5, shown only for it) or a
  fixed tab. Alerts (Time's up, a calendar heads-up) open their tab once whatever the
  choice; a fresh drop or screenshot shows Shelf.
- **Why:** the user wanted the choice the idea #39 described, with the last tab kept as the
  recommended default, and the shelf's time set apart from the last tab's.
- **Results:** no Files & Folders prompt appeared on macOS 26.6.2, so no new permission.
  macOS's "Drag windows to top of screen to enter Mission Control" can get in the way of
  dropping on the notch; Settings → Shelf and the README explain how to turn it off. Two
  fixes found in the checks: SwiftUI sends one more drag update about 0.3 s after a drop
  (the pill ignores updates outside a drag), and a tap gesture around the items emptied a
  ⌘-click selection (it now sits behind them).

## 2026-11-16 — Players' notices heard at once, and the Music tab re-checks
- **Decision:** Ember listens to other apps' notices (Music, Spotify, the screen lock) with
  `.deliverImmediately` (`addImmediateObserver`).
- **Why:** the pill and the Music tab sometimes kept an old song, or counted on after a
  rewind in the player. AppKit suspends other apps' notices for an app that is not active,
  once it has been active (Ember is, while Settings or the shelf has focus): they wait until
  it is active again and only the last of each name is kept. A test app proved it, and
  Ember's tests now do too. It explains why it failed only sometimes: a freshly launched
  Ember had never been active.
- **Decision:** the open Music tab reads the players again every 2 s; a read under way is
  left to finish. No reading in the background while the panel is closed.
- **Why:** a player may not announce everything (a seek in the player). The bar is only on
  screen while the tab shows, the read is one short Apple Event and the cover is cached;
  while closed, the notices are enough for the wings. Skipping players with a read under
  way keeps a slow cover download from starting over every 2 s.
- **Decision:** a read replaced by a newer one is dropped even after its cover loaded, and
  a command (seek, skip, shuffle, repeat) cancels a read under way.
- **Why:** both let an older answer land last: an old song in the wings, or the bar jumping
  back for a moment after a seek. Both were reproduced in tests before the fix.

## 2026-11-17 — Ember takes the media keys at the HID level
Found on macOS 26.6.2: now and then the brightness keys showed BetterDisplay's own
indicator ("Built-in Display 81% • 317 nits", which looks like macOS's) instead of Ember's
strip, until Ember was reopened.
**Why:** Ember and BetterDisplay both had a session event tap, and macOS hands an event to
the tap created last first. When BetterDisplay re-created its tap (it restarts, updates,
or re-registers), it came first, took each brightness press and passed on only the
release. Reproduced by restarting BetterDisplay after Ember; the tap list
(`CGGetEventTapList`) showed BetterDisplay ahead, and Ember's log showed releases only.
- **Decision:** `MediaKeyTap` creates its tap at the HID level (`.cghidEventTap`), where
  input enters the window server, before every session tap. Checked by restarting
  BetterDisplay after Ember: Ember got every press and showed its strip.
- Keys Ember does not take (brightness with the pointer on an external monitor, shortcuts)
  still go on to BetterDisplay and macOS, as before (2026-11-15).
- Considered: re-creating the session tap when a release arrives without its press. It
  would fight any tool that does the same, and still miss the first press.
- Not yet checked with an external monitor attached (none at hand).

## 2026-11-17 — Keep awake (#18) moves to v1
- **Decision:** #18, renamed from "Caffeinate (keep Mac awake)" to **Keep awake**, joins
  the v1 list (on 2026-11-13 it stayed "later").
- **Why:** the user's own need: while an agent works, the Mac must stay awake with the lid
  closed or the user away, without changing the sleep time in System Settings each time.
- Open, to settle at design time: how the lid-closed case works. macOS sleeps on lid close
  unless a display, power and keyboard are attached; only `pmset disablesleep` (admin)
  stops that, and it stays on after a crash until switched back.

## 2026-11-17 — Settings is one feature; the glow settings
- **Decision:** Settings is one feature with one spec (docs/specs/settings.md) and one plan
  (docs/plans/settings.md), both laid out like the Settings window: the window, then one
  section per page in sidebar order. Every setting, existing or new, is recorded there;
  a change to a setting updates its page's section. Earlier feature specs keep their
  history but are no longer where settings are kept. The plan's finished parts 1 and 2
  stay as they were; a map at the top finds each page's work, and new parts are named
  after their page. **Why:** the user wants to grow Settings section by section without
  hunting through feature specs.
- **Decision:** Settings → Glow has a switch per glow (resting; live activity, with one per
  feature; open panel) and, for each of the three glows, Strength (opacity, 10–100%),
  Spread (radius, 4–30 pt) and Fade (how far down the sides the light reaches full
  strength, 0–100%). **Why:** the user asked to turn each glow off and to tune each one.
  Spread stops at 30 pt so the open panel's glow fits in the window's 40 pt margin.
- **Decision:** every glow is centred on the pill; nothing pushes it down any more
  (`PillStyle.glowOffset` removed). **Why:** pushed down (live activity 5 pt, open panel
  8 pt), the bottom edge got most of the light and the sides and top corners little; the
  user saw the open panel's glow uneven.
- **Decision:** Fade masks the whole light on the sides, the glow and the edge line
  together; the light is drawn behind the black shape so the black is never faded.
  **Why:** the user means the soft fade at the top of the sides; before, only the line
  faded and the glow looked faded only because it was pushed down.
- **Decision:** no preview on the Glow page. A preview of three small pills was built,
  then removed the same day. **Why:** the real notch shows every change at once.
- **Values chosen by the user by eye** with the new sliders, 14" MacBook Pro, macOS 26.6.2:
  rest 75% / 6 pt / 20% (was 60% / 8 pt, line faded to 60%); live activity 80% / 10 pt /
  10% (was 85% / 10 pt, pushed down 5); open panel 80% / 10 pt / 15% (was 55% / 16 pt,
  pushed down 8). Users who moved a slider keep their own value.

## 2026-11-17 — The Glow switch, the glow colour and the panel's speeds
- **Decision:** a **Glow** switch at the top of Settings → Glow turns every glow off; the
  glows' own settings stay as they were and come back with it. **Why:** the user wants a
  way to have no glow at all, and onboarding will ask the same yes/no question.
- **Decision:** one **glow colour**, Ember rose by default: six circles (Ember rose, amber,
  mint, blue, lilac, white) and **Custom**. It colours the resting glow, the open panel's
  own glow and songs without a cover. Timer, battery and calendar alerts, songs with a
  cover, and the app's accents keep their colours. **Why:** the user chose "glows only";
  a whole-app colour belongs to themes (#37). Saved as a hex code, so an unreadable value
  falls back to Ember rose.
- **Decision:** Custom opens Ember's own small popup (colour square, hue bar, hex field),
  not macOS's colour window. **Why:** SwiftUI's colour well did nothing when clicked in the
  Settings window (not investigated further once replaced), and the user preferred a popup
  that stays with the page. No transparency, saved colours or eyedropper: each glow has
  its Strength, and the six circles are the saved colours.
- **Decision:** Settings → General gets **Open speed** and **Close speed**, Slow–Fast
  sliders with today's speed (a 0.38 s spring) in the middle, half to twice as quick,
  saved as multiples. They change only opening and closing the panel (the spring and the
  content's fade), not the wings or glow changes. **Why:** asked by the user; numbers in
  seconds would read backwards (smaller is faster).
- **Noted for later:** a custom panel size (the two layouts are not a good enough choice),
  and onboarding's Glow step (glow or not, and its colour, with the notch changing live).

## 2026-11-17/18 — The panel's height, the tabs on both sides, and three small settings
- **Decision:** the open panel is 184 pt tall in both layouts (was 200), chosen by the user
  by eye with a temporary slider; users do not set the height. **Why:** lower felt
  pressed; a user-set height would need every tab to work at any height.
- **Decision:** the panel will hold 8 tabs (Music, Shelf, Timer, Calendar; later Clipboard,
  Color picker, Webcam mirror, Claude Code usage). Keep awake and Stats go to the menu bar.
  **Why:** the top row beside the notch is the real limit on the panel's size.
- **Decision:** tabs sit on both sides of the notch, arranged by dragging in a drawing of
  the panel's top in Settings → General → Tabs; the drawing uses the panel's own layout
  rules, so a tab sits where it will in the panel. Tabs are smaller (icon + 3 pt each
  side, so five fit on a side at 460 pt), and the battery's percentage sits inside its
  icon (about 34 pt instead of 54).
- **Decision (the width rule):** the panel is at least as wide as the top row needs on the
  real notch (the fuller side decides) and grows equally on both sides when tabs are
  turned on; turning them off brings back the user's width. Nothing is blocked or hidden
  for lack of room. **Why:** the user's idea; simpler than blocking switches or hiding the
  battery, which were considered. The worst case (8 tabs, the battery, More Space) is
  about 530 pt. The pill knows only the room needed beside the notch
  (`PillController.openSideRoom`), not the tabs.
- **Decision:** closing onto a live activity, the wings come in with the shrinking panel
  (same spring, fading in) instead of appearing in place. **Why:** asked by the user.
- **Decision:** Settings → Timer → Show the countdown in the notch (on): off, a running
  timer is seen only in its tab; Time's up still shows, as the alert. Settings → Battery →
  Show an example plays each of the four alerts. Settings → General → Live activities:
  which lasting activity comes first when a timer and a song are both going — the timer,
  the song, or the last tab used (the default, the behaviour before). Alerts always come
  first. **Why:** asked by the user; a list ordered by dragging can replace the choice if
  more lasting activities come.

## 2026-11-18 — The Width slider
- **Decision:** Settings → General → Width, a slider under the layout cards: Compact
  420–560 pt, Wide 560–760 pt, in 10 pt steps, each layout keeping its own width (saved
  as `compactWidth`, `wideWidth`). Its lowest point is the layout's or the top row's
  minimum, whichever is larger; the real width shows beside it. The cards' lines lose
  their sizes ("Stacked", "Cover beside"). **Why:** the two fixed sizes were not enough;
  the ranges keep every tab's content intact (checked by the user at both ends).

## 2026-11-18 — Feature switches back in the menu
- **Decision:** the menu bar menu gets a Features section with each feature's on/off switch
  (Music, Timer, Calendar, Shelf, Battery alerts, Volume & Brightness), bound to the same
  values as Settings. This reverses part of 2026-11-15, when the menu kept only Settings…,
  Share Feedback and Quit. **Why:** the user wants the switches at hand; display options
  stay in Settings only.

## 2026-11-18 — The keyboard shortcut
- **Decision:** ⌃⌥N opens and closes the panel by default (N for notch). **Why:** neither
  macOS nor Rectangle and Magnet use it, and without ⌘ it takes nothing from apps.
  Avoided: ⌥Space (ChatGPT, Raycast, Alfred), ⌃⌥Space (next keyboard language), ⌘Space,
  ⌃⌘Space, ⌃⌥E (Rectangle).
- **Decision:** three kinds of shortcut. Not recommended (saved, with a caution sign and
  why): any with ⌘, ones popular apps use, and one macOS refuses to Ember because another
  app holds it. Refused (not saved; the box shakes): no ⌘, ⌃ or ⌥, everyday shortcuts
  (⌘C, ⌘Q, ⌘Tab…), and macOS's own as switched on on this Mac. **Why:** the user asked to
  refuse what clashes with the system and to warn about what is not recommended.
- **Decision:** macOS's shortcuts are its defaults, kept in Ember, corrected by
  `com.apple.symbolichotkeys`, which lists only the ones the user changed. **Why:** the
  file alone misses Spotlight, screenshots and the rest until someone edits them.
- **Decision:** Carbon's `RegisterEventHotKey`, not an event tap. **Why:** it needs no
  permission and says when another app holds the shortcut. Opened by the shortcut, the
  panel closes on Esc (a hot key held only while it is open) or a click elsewhere (a
  global mouse monitor, which needs no permission either).
- **Known limit:** apps' own shortcuts are unknown unless macOS refuses Ember the
  shortcut; the ⌘ caution covers the most likely clashes.

## 2026-11-18 — The website's domain is recorded
- **Fact:** the site's own domain is **getember.online**; it forwards to
  **https://www.getember.online**, which serves the site (checked 2026-11-18). The domain
  was set up in Vercel earlier but never written into the docs, which still said "a custom
  domain once bought". Settings → About links to it.

## 2026-11-18 — From the settings review: presets, Reset, About, Permissions
- **Decision:** after a review of every Settings page, the user picked six additions; four
  are built: Timer presets (three, 1–180 minutes), Reset to Defaults per page (it leaves
  out Launch at login and the permission-tied switches), an About page, and a Permissions
  page. The other two (hiding in screenshots and in full-screen apps) follow on their own.
- **Why a reset per page and not one for everything:** the Glow page alone has nine
  sliders; resetting one page keeps the rest of someone's tuning.
- **Why Permissions reads without asking:** the page must never trigger a macOS prompt;
  Automation can only be read while the player is open, which the row says.
- The other ideas from the review stay unrecorded until the user picks them.

## 2026-11-20 — Hiding in screenshots and in full-screen apps; Quick Look on the shelf
- **Decision:** Hide in screenshots and screen sharing is **on** by default. **Why:** the
  pill shows songs, events and file names; someone who wants Ember in a capture can turn
  it off.
- **Decision:** Hide in full-screen apps is **off** by default, with Still show alerts on.
  **Why:** most people expect the notch to keep working; those who watch films or play
  games choose to hide it, and still get Time's up and battery alerts.
- **Decision:** full screen is found from the window list, once a second: a window spans
  the notch's screen and the Dock's screen-sized window is gone from it. **Why:** recorded
  on the user's Mac, on a notched screen the full-screen app starts below the notch, the
  menu bar stays and only the Dock's window goes; macOS sent no notice (no app switch, no
  space change). Two simpler rules failed on screen first. Reading window positions needs
  no permission.
- **Decision:** the glow defaults were chosen again by eye: resting 75% / 6 pt / 55%,
  live activity 70% / 6 pt / 55%, open panel 80% / 10 pt / 60%; Ember rose stays the
  default colour.
- **Decision:** Space opens Quick Look on the shelf's selection, as in Finder, through a
  hot key held only while the Shelf tab shows a selection. **Why:** the panel does not take
  keyboard focus, and holding Space any longer would take it from every other app.

## 2026-11-21 — Hidden in full screen means drawn as the bare notch
- **Decision:** with Hide in full-screen apps on, the pill is drawn as the bare notch (no
  glow, wings or level) instead of its window leaving the screen. **Why:** the user asked
  for hovering to still open the panel. A window off the screen gets no pointer events and
  does not draw: the first version followed the pointer with a global monitor, but the
  window came back showing the resting pill before growing, and skipping that lost the
  opening and closing animations. In full screen the strip around the notch is black, so
  the bare notch cannot be seen, and everything else works as usual.
- **Dropped:** a layout of its own for Music and for Timer. **Why:** the layout also sets
  the panel's width, so different layouts per tab would mean either a panel that changes
  width between tabs (and a third width for Calendar and Shelf) or a compact tab sitting in
  a wide panel. The user dropped it.

## 2026-11-22 — Each live activity's glow on its own page; Atoll's Settings compared
- **Decision:** Music, Timer, Battery and Calendar each set their live activity glow on
  their own page: Off, Shared (the Glow page's values) or Custom (own Strength, Spread,
  Fade, starting from the shared ones), with a Preview. **Why:** the user found the General
  and Glow pages too full; someone who finds the song's glow too strong looks on the Music
  page. The old per-feature switches are not carried over (Ember is not released).
- **Decision:** one sidebar header, **Tabs**, for Music, Timer, Calendar and Shelf (were
  Media and Productivity). **Why:** these are the panel's tabs, and Media held one page.
- **Decision:** after comparing Atoll's 21 Settings pages, Ember adds each feature's colour
  (independent of the glow's strength), alert sounds and examples, a switch per battery
  alert, up to three heads-ups, separate volume and brightness switches, hiding the menu
  bar icon and a trackpad tap. **Not added:** a fully charged alert, choosing the low
  battery percentages (20% and 10% stay, as on Apple's devices), named or extra timer
  presets, a pause timeout for music, a larger hover area, Shelf's drag-out options.
  **Why:** the user chose each one; most of Atoll's other pages belong to features Ember
  does not have.
- **Decision:** a heads-up whose time passed before the event was found is not shown.
  **Why:** the user expects only heads-ups still to come (today's code shows a late one
  at once; that changes with the heads-ups list).
- **Back on the later list:** a two-finger swipe between tabs (#3, only that gesture) and
  downloads landing on the shelf (#9). **Still dropped:** a visualizer that moves with the
  real sound (#2): it needs the Screen & System Audio Recording permission.

## 2026-11-23 — Each feature's colour
- **Decision:** a feature's chosen colour paints both its symbol and its glow (the
  equalizer, the countdown, Time's up, the heads-up), and also the Timer tab's ring, each
  tab's panel glow and the shelf's drop outline. With none chosen, each keeps its own: the
  song's cover, Timer orange, amber, the calendar's colour, the Glow page's colour.
  **Why:** the user asked for a colour separate from Off/Shared/Custom and from Strength,
  Spread and Fade; one colour per feature keeps the wings and the panel matching.

## 2026-11-23 — Time's up's sound and example
- **Decision:** Time's up's example leaves after 5 s like the other examples, not when
  hovered. **Why:** hovering opens the panel over it anyway; ending a brief activity on
  hover would need a new kind of activity in the pill, for a button in Settings.
- **Decision:** with the sound set to None, Time's up rings nothing and nothing repeats;
  Glass and Ping repeat as Glass did. **Why:** None means a silent alert.

## 2026-11-23 — A switch, a colour and a sound for the battery alerts
- **Decision:** each battery alert has its own switch, and its own Colour row shown only
  while it is on (asked by the user after the switches were built). With Very low off, a
  drop past 20% and 10% at once gives Low. **Why:** someone who turns off Very low still
  expects to hear about a low battery.
- **Decision:** the low alerts now ring Ping by default (before: silent). **Why:** the
  user chose a low battery sound; None keeps them silent.

## 2026-11-23 — Up to three calendar heads-ups
- **Decision:** a heads-up whose moment passed before Ember found the event (just added,
  or the Mac woke after it) is skipped, even the only one; before, a late event got its
  heads-up at once. "+ Add a heads-up" adds the next time after the longest. **Why:** the
  user wants only heads-ups still to come; the next time up is the likeliest second one.
- **Decision:** Hide completed reminders stops Ember reading them at all. **Why:** nothing
  shows them then.

## 2026-11-23 — Volume and brightness: two switches, on by default
- **Decision:** Show volume in the pill and Show brightness in the pill replace the one
  switch; each takes only its own keys. Both are on by default. **Why:** the user wants
  them separate and on from the start. Without Accessibility, Ember does not ask at launch:
  it takes the keys once the permission is allowed (onboarding, #0, will ask), and until
  then macOS keeps the keys.

## 2026-11-23 — The menu bar icon and the trackpad tap
- **Decision:** with the menu bar icon hidden, opening Ember again (Finder, Spotlight,
  Launchpad) opens Settings; with it shown, reopening does nothing, as before. **Why:** it
  is the only way back to Settings besides the panel's gear.
- **Decision:** the trackpad tap is macOS's "alignment" feel, once per opening, off by
  default. **Why:** the lightest tap macOS offers; some people dislike haptics.

## 2026-11-23 — The song's name when it changes
- **Decision:** the strip shows only the title and the artist, centred, without a symbol,
  44 points tall (the level strip's 32 plus a line). **Why:** the user found the music
  note on the left unneeded; the wings above already show the song.
- **Decision:** a song counts as new when another song plays (player, title, artist or
  album differ); not when the music starts, resumes, or Music is turned back on. Opening
  the panel takes the strip away. **Why:** the strip is for a change the user did not
  look at; the panel already shows the song.

## 2026-11-23 — Arranging the Music tab's buttons
- **Decision:** four places around play/pause (two a side, the outer ones at the panel's
  edges); a button dropped on a filled place swaps with it; the preview in Settings looks
  like the Music tab. Previous and Next can be taken out too. **Why:** the user chose each
  one; fixed places keep play/pause and the inner buttons from moving. Show shuffle and
  Show repeat are gone and not carried over (Ember is not released).

## 2026-11-23 — Keep awake (#18)
- **Decision:** lid open is a power assertion (no permission); lid closed uses
  `pmset -a disablesleep`, the only switch macOS has, with a watcher started in the same
  step that turns sleep back on at the end, at 10% battery, or when Ember is gone. **Why:**
  sleep must never stay off by mistake, even after a crash.
- **Decision:** the cup sits in the panel's top row (on the right of the tabs) as well as in
  the menu bar menu (2026-11-17 said menu bar only). Also with the lid closed is set in
  Settings only, not in the menu. **Why:** the user chose both after the first look; the
  panel keeps it reachable with the menu bar icon hidden.
- **Decision:** Allow Without Password installs a sudoers rule for exactly the two
  `pmset disablesleep` commands, for this account, checked by `visudo` before it goes in;
  Remove deletes it. **Why:** asking for the password at every start and stop was too much;
  a helper daemon would need a paid developer account. The cost: any app running as this
  account could switch lid-closed sleep without a password, and nothing else.

## 2026-11-23 — Quick Look over full-screen apps
- **Fixed:** the shelf's Quick Look did not show over a full-screen app. macOS's preview
  window, unlike the pill's, could not join a full-screen app's space, so it opened on the
  desktop's. It now gets the same behaviour (`canJoinAllSpaces`, `fullScreenAuxiliary`)
  before opening. Checked on screen by the user on macOS 26.6.2 (Space and the right-click
  menu).

## 2026-11-23 — Onboarding (#0)
- **Decision:** the first launch greets the user in the notch: "hello" written on in
  Ember's own joined lettering (rose to blue), "Welcome to Ember", Get Started. Get
  Started closes the panel and opens a window with six short pages (Glow, Music, Calendar,
  Volume & Brightness, How to use, You're all set with launch at login). **Why:** the user
  chose the greeting in the notch and the steps in a window; pages are short so onboarding
  does not tire the user before they start.
- **Decision:** Music and Volume & Brightness stay off until onboarding or Settings turns
  them on; closing the window early leaves the pages not reached off. **Why:** keeps the
  website's promise that each permission belongs to a feature the user turns on.
- **Noted:** a real first run (fresh account or reset settings and permissions) is on the
  release checklist; replaying onboarding on a used Mac cannot show macOS's first prompts.

## 2026-11-23 — Auto-updates with Sparkle (#27)
- **Decision:** Sparkle 2 (MIT), the appcast on Ember's own website
  (`www.getember.online/appcast.xml`), the update files on GitHub Releases, a daily check
  that asks before installing, and no system profile. **Why:** the user chose the
  recommended options: one-click signed updates, an address Ember controls, and no
  surprise restarts; the check stays the one network call the website promises.
- **Decision:** releases are signed with the same self-made certificate as every build
  (Ember Code Signing), so macOS keeps users' permissions across updates; the update files
  are signed with an EdDSA key in the release Mac's keychain. Both are backed up outside
  the repository. Releases are made on that Mac with `scripts/release.sh`, never on
  GitHub's servers (the keys would have to go there).
- **Decision:** release builds are universal (Apple silicon and Intel), although every
  Mac with a notch has Apple silicon. **Why:** the floating pill for other screens (#28)
  will reach Intel Macs; the cost is a slightly larger download.

## 2026-11-23 — v1's features are complete; two ideas dropped
- **Decision:** minimal mode and animation styles (parts of #26b) are dropped (#44, #45).
  **Why:** the user found both useless for Ember: its purpose is several features
  together, and turning features off in Settings already makes it smaller; the open and
  close speeds can be set, and more motion styles would mostly add settings.
- **Decision:** #26b, #33 and #38 are done for v1; their leftovers become their own later
  features: back / forward 10 seconds (#46) and the calendar inside the Music tab (#47).
  Every v1 feature is now done; what remains for v1 is the release ("Ship it").

## 2026-11-23 — No calendar inside the Music tab; back / forward 10 seconds join v1
- **Dropped:** the calendar inside the Music tab (#47). **Why:** the user wants the Music
  tab kept clean; in the Wide layout the whole calendar would also have made the panel
  about 1,000 points wide.
- **Decision:** back / forward 10 seconds (#46) are built for v1 as two more buttons of the
  Buttons row, starting in Spare like Shuffle and Repeat.

## 2026-11-23 — Every button in the Music row; Settings opens in front
- **Decision:** the Buttons row has six places, three on each side of play/pause, spread
  evenly, so Previous, Next, Shuffle, Repeat and the 10-second jumps can all be in it at
  once, wherever the user puts them (was four places that morning). **Why:** the user wants
  every button available, not a choice between them.
- **Fixed:** Settings (and onboarding) opened behind the app in front, since Ember's first
  version. Ember has no Dock icon until a window opens, and since macOS 14 `NSApp.activate()`
  is only a request the app in front can refuse. Windows now order themselves in front of
  every app and ask to activate a moment later, once the menu or panel has closed.
  Checked by the user from the menu, the panel's gear and a reopen.

## 2026-11-23 — Performance audit before the 0.9 beta
- **Fixed:** the equalizer now runs on Core Animation (6.5 % CPU while music played, now
  0 %), and the glow is an equatable view that is not redrawn when the wings' content
  changes (5.7 % under a running timer, now 0.2 %). Measured with `top`; see
  docs/performance.md.
- **Kept for after the beta:** the glow's blur redrawn during size animations (about 10 %
  while pressing the volume keys) and the Music tab compiling its AppleScript at every
  2-second read (2.9 % while the tab shows). **Why:** both last only seconds at a time; the
  lasting states (rest, a song, a timer, Keep awake) are all near zero.

## 2026-11-23 — The first release is 1.0, not a 0.9 beta
- **Decision:** Ember's first public release is 1.0 (a 0.9 public beta was chosen earlier
  the same day). Released through GitHub Releases before the landing page's rework, as
  agreed for the beta. **Why:** the user's choice; nothing had been published yet, so only
  the docs and the release notes change.

## 2026-11-23 — Share Feedback goes to Ember's own email address
- **Decision:** Share Feedback opens a new email in the user's mail app to
  ember.share.feedback@gmail.com, with the subject and the Ember and macOS versions filled
  in. **Why:** the user wants feedback by email; the address is one made for Ember, so the
  author's personal address does not end up in the public code (the repository's rule on
  personal data), and spam reaches only this inbox. A `mailto:` link works with any mail
  app, where a Gmail web link would need the user to have Gmail.
- **Decision:** the README's building-from-source section is marked as for developers only
  and moved to the end. **Why:** users download the DMG and need nothing else; the section
  read as if everyone needed Xcode.

## 2026-11-23 — Screenshots on the shelf ask for the screenshot folder; the stopwatch's parts
- **Fixed:** new screenshots did not reach the shelf unless Ember was run from Xcode (found
  in the first-run test and on the author's account). Screenshots go to the Desktop, a
  folder macOS protects, and Spotlight (`NSMetadataQuery`) leaves its files out for an app
  without access, without asking anything; run from Xcode it worked because macOS counts
  Xcode, which may see the Desktop, as responsible. Ember now opens the screenshot folder
  once before watching (`ScreenshotFolder.requestAccess()`), which brings macOS's question.
- **Decision:** onboarding has a Shelf page (Not now / Turn on for screenshots), and Add
  screenshots to the shelf stays off until it is answered, like Music and Volume &
  Brightness. **Why:** the user expects the shelf to ask at the start; it keeps the promise
  that a permission belongs to a feature the user turns on.
- **Fixed:** the Timer tab's Start button (a stopwatch) showed its crown and side button
  inside the circle: they now start exactly at the rim, and the whole button fades as one
  shape when dimmed.

## 2026-11-23 — macOS's screenshot thumbnail delays the shelf; a switch for it
- **Found** in the first-run test: with macOS's floating thumbnail on (its default), a
  screenshot reaches the shelf only after the thumbnail slides away, because macOS writes
  the file then. Catching it earlier would mean reading macOS's private temporary files.
- **Decision:** while the thumbnail is on, Settings → Shelf and onboarding's Shelf page say
  so and offer Turn Off Thumbnail, which writes macOS's own setting (as ⇧⌘5 → Options
  would). **Why:** the user asked for the button; it changes nothing unless pressed, since
  some people use the thumbnail to mark up screenshots.
- **Changed 2026-11-24:** the button became a switch, **macOS screenshot thumbnail**, always
  shown there (on or off, read from macOS each time it appears). **Why:** the user found
  that the button vanished once pressed, leaving no way back inside Ember.

## 2026-11-24 — Settings kept built, so it opens in front at once
- **Found:** opened from the panel's gear, Settings often stayed behind the app in front
  (logged: 5 of 13 gear openings), floated over full-screen apps instead of taking the
  user to a desktop, and the gear froze the panel's closing for about 0.2 s.
- **Measured (logged and timed):**
  - macOS lets Ember come forward only if it asks while handling the user's click; asked
    later (even 0.4 s after), it was refused, even over Chrome.
  - over a full-screen app, macOS switches to the window's desktop only if the window
    already exists when Ember asks;
  - building the window holds the main thread about 0.2 s, mostly the General page (about
    15 controls and three drawings; Feedback alone about 60 ms), so building it during the
    click stuttered the panel.
  Each half-fix (a stronger request, waiting for the panel to close, asking before or after
  showing) solved one of these and broke another.
- **Decision:** build the Settings window once, just after launch, and hide it on close
  instead of dropping it (`SettingsWindow.prepare()`, `windowShouldClose`). The gear and the
  menu then show it and ask to come forward during the click (3 ms). It reopens on General
  with an empty search; General re-reads Start at login whenever Ember becomes active.
  **Why:** the only way to meet all three; checked by the user on their account and in a
  fresh account from the DMG, including from full-screen apps.
- **Cost:** about 37 MB more memory at rest (Release, just after launch: 60 MB instead of
  23 MB; docs/performance.md), accepted by the user. This replaces "made on open and
  dropped on close" (2026-11-15).
- **Seen only under Xcode:** while Xcode runs Ember under its debugger, Xcode in front still
  refuses every request; run on its own, Ember came forward every time.

## 2026-11-18 — The website's words: written for newcomers, moments, and "Make it yours"
- **Decision:** the redesigned page's words get their own spec, docs/specs/content.md,
  which the page, README, "What's new" and later promo videos all draw from. It is written
  for people new to notch apps, many not technical (the first wide release is through the
  author's university). The page follows three beats: your notch can do things → what it
  does in your day → it is yours. Main features get cards titled by a moment from someone's
  day ("Study in 25-minute sprints."); small features share one "little things" card. A
  "Make it yours" section after the cards says every feature and the glow can be turned
  off. The headline stays "Every notch needs a spark." with its spark animation.
  **Why:** the user wants the page to say what each feature adds, not list features, and
  to make Ember's freedom (docs/vision.md) visible; non-technical visitors recognise a
  moment before they recognise a feature name.
- **Decision:** release notes live on our own site, `getember.online/updates`, opened in a
  new tab from a "What's new" section (hidden until 1.0), and the in-app update window
  shows the same page. **Why:** GitHub Releases looks technical to non-technical
  visitors; one page means each release is written once.
- 2026-11-27: paused while the app's design and tabs change; resumed in a later session.

## 2026-11-27 — Keep awake is a tab; a sidebar for the tabs is designed
- **Decision:** Keep awake's cup and its popup menu became a panel tab, placed, ordered and
  turned off like the others, built like the compact Timer: a ring with the time left, the
  status and Stop, and the four times plus ∞ in a column. The menu bar menu keeps its Keep
  awake items; Also with the lid closed stays in Settings only. This replaces "menu bar
  only" (2026-11-17) and the cup in the top row (2026-11-23). **Why:** the user wants Keep
  awake, and later the color picker and clipboard, as tabs rather than separate popups.
- **Decision:** the ring counts down by the second, and starting, stopping and another time
  sweep it; "until I turn it off" sits still. The ticking runs only while the tab is on
  screen. **Why:** asked at the first look ("make it more alive"); a still ∞ costs no CPU.
  The Timer tab shares the ring, so cancelling a timer now drains its ring too; the user
  kept that.
- **Decision:** Settings → Keep Awake moved from System to the Tabs pages, after Shelf.
  **Why:** it is a tab now.
- **Decision:** tabs in a sidebar (#48) as an option beside the top row (the default), a
  rail from the panel's top edge with the tab's name in small grey capitals beside it, the
  panel wider by the rail's room, each placement with its own order, and a rail that scrolls
  with every tab on. Designed and planned, not built. **Why:** the user likes the look; an
  option keeps the tabs by the notch, where the pointer already is, as the default.
- **Note:** the macOS 15 smoke test (release plan, task 5) was put off by the user to add
  these first.

## 2026-11-27 — The sidebar as built: no scrolling, the name by the first tab, a taller panel
- **Decision:** the rail does not scroll; like the top row, its icons get smaller when the
  tabs do not fit (large while they fit, then regular; 8 fit). **Why:** the user found
  scrolling unneeded; a scrolling rail with edge fades was built first and removed.
- **Decision:** the tab's name sits level with the rail's first tab, not the notch's middle.
  **Why:** asked by the user at the first look.
- **Decision:** the panel is 202 pt tall (was 184), in every layout and placement. **Why:**
  the Calendar tab looked pressed.
- **Decision:** the shelf's AirDrop / keep split is worked out from where the content
  starts, not a fixed share of the panel. **Why:** in Sidebar mode part of the AirDrop box
  kept files instead of sending them (found in the final review).

## 2026-11-27 — One width, a style per tab, a lower panel
- **Decision:** the panel layouts (Compact / Wide) are gone. One Width slider in General
  (420–760 pt, 460 by default) sets the panel for every tab; Music and Timer each have a
  Style A / B on their own page that never changes the width, and each style fits every
  width. **Why:** the layouts changed only those two tabs yet chose the whole panel's width;
  the user wants the width set once and each tab's look chosen on its own.
- **Decision:** Music's Style A (the default) is the cover beside the title, bar and
  buttons, lifted 7 pt above the middle; Style B is stacked. Timer's Style A is the ring in
  the middle, B the ring beside. **Why:** the user prefers the cover beside for Music; it sat
  so low that a pointer fitted between the notch and the title (10 pt was tried, 7 kept).
- **Decision:** the panel is 187 pt tall (202 − 10 − 5). The rail then shows 6 tabs with
  large icons and 7 with regular ones. **Why:** asked by the user at the first looks.
- **Decision:** in Sidebar mode the content stays where it is: the panel's outline is
  centred on the notch, and the content sits about 21 pt right of the notch's centre
  because the rail takes the left side. **Why:** the user wanted only the outline even on
  both sides, which it already is.

## 2026-11-28 — The sidebar by default; two tabs wait for 1.1
- **Decision:** the open panel's tabs sit in the sidebar by default; the top row stays a
  choice in Settings → General → Tabs. A saved choice is kept. **Why:** asked by the user
  before 1.0.
- **Decision:** the Color picker (#17) and Clipboard history (#16) tabs are not in 1.0;
  they come in the next update. **Why:** the user wants 1.0 out first, and that update
  will also be the first real check of how updates reach users.

## 2026-12-02 — AirPods alert (#8) stays dropped: macOS's own card cannot be hidden
- **Decision:** #8 stays dropped. **Why:** the user asked for it back only if Ember could
  replace macOS's AirPods card the way it replaces the volume and brightness indicators;
  showing both would be two alerts for one event.
- **What was found (macOS 26.6.2), worth knowing if it comes up again:**
  - Volume and brightness can be replaced because Ember catches the key press before
    macOS sees it (an event tap). AirPods connecting has no key press, so there is
    nothing to catch.
  - Control Center draws the card itself, as one of its "system banners"
    (`HEADPHONES_CONNECTED`, through the private `SystemBanner.framework`). Its settings
    (`com.apple.controlcenter`) have no switch to turn banners off.
  - The only candidate is an undocumented `EnableSystemBanners` key read by
    `OSD.framework`, likely choosing between the macOS 26 banners and the old centred
    indicators. Not tested (the user chose to stop); it is a hidden setting of another
    app, which a sandboxed Ember may not be allowed to write and an update could remove.
  - AirBuddy, an app built for AirPods, says it cannot hide the system indicators on
    macOS 26.3 and later.

## 2026-12-03 — The macOS 15 test: Settings fixes
- **Decision:** before macOS 26 the Settings window has no background of its own (it had a
  thin material); macOS 26 keeps its glass. **Why:** in a macOS 15 virtual machine every
  scroll in Settings froze the screen for 10–15 s. A recording showed WindowServer checking
  the window layer by layer on each scroll event while its memory grew; by elimination
  (test builds that removed one part at a time) any background behind the sidebar layout
  caused it, even a clear one, and nothing else did. The standard macOS look is what
  System Settings uses there.
- **Decision:** footers start at the left edge on every macOS, and the number boxes get
  larger arrows of Ember's own before macOS 26. **Why:** macOS 15 put footers against the
  right edge and draws a tiny stepper; the user wanted it to look as on macOS 26.
- **Decision:** a search scrolls the page to its first match, and the search index
  (`SettingsItem`) lists the settings page by page, top to bottom. **Why:** the user found
  that a search only chose the page; the order is what picks the first match.
- **Note:** the Automation question could not be tested in the virtual machine (Ember
  talks to Music only for a playing song or the open Music tab, and there is no pill
  there); it was checked on macOS 26 at the first run (release plan, task 4) and uses the
  same macOS calls on 15.

## 2026-12-03 — Sidebar groups, glow switches in the menu, macOS 27
- **Decision:** Permissions moves under System; Feedback and About get a Help header.
  **Why:** asked by the user; the last pages had no header, and Permissions is about the
  Mac.
- **Decision:** the menu bar menu gets a Glow section with the Glow page's four switches
  (not strengths, colours or each tab's own glow). **Why:** asked by the user, to turn the
  glows on and off without opening Settings.
- **Decision:** 1.0 is checked on macOS 27 on the real Mac before it is released, by
  updating the Mac after a Time Machine backup. **Why:** macOS 27 (27.2.1) is out, and the
  parts a new macOS is most likely to break (the pill at the notch, the glow, the panel)
  need a real notch. A second volume did not fit on the disk; other user accounts share
  the same macOS, so they cannot hold a different version. macOS 26 stays covered by the
  checks already done.

## 2026-12-03 — The website's hero says hello; feature scenes go in the cards
- **Decision:** the hero's pill no longer plays a scene of features. It opens and says
  hello, exactly as Ember's first launch does (the app's `HelloPath` line, colours and
  times), then closes, in a loop on the same Mac screen. **Why:** the old scene felt
  unrealistic (the panel opened and buttons pressed by themselves, a timer was set and
  cancelled seconds later) and showed the old panel; any feature scene in the hero repeats
  what the feature cards below will show. The hello is Ember introducing itself, true to
  the app, and the "spark" under the headline. Built ahead of the rest of the redesign.
- **Decision:** the hero's hello leaves out the app's Get Started button, and phones show
  the whole Mac screen scaled down (the panel at its true share) instead of a close-up the
  panel filled. **Why:** the user's call: a button in a picture invites a click that does
  nothing, and the panel should open like on an actual screen. The cost, accepted: on a
  phone "Welcome to Ember" is about 4 px tall.
- **Decision:** every demo on the website (the hero now, the cards' scenes later) is built
  from the app's default settings, read from the code: the panel's size, the glows'
  strength, spread and fade, the speeds, the layout. **Why:** the user's rule: that is what
  visitors will see once they install Ember. The hero's pill was brought in line the same
  day (it still had the November look: a flare and a lower glow at rest, an offset glow
  when open, 33 pt tall).
- **Decision:** the hero starts higher (24 px instead of 72 above the headline, 96 instead
  of 120 above the screen). **Why:** on a 14" MacBook the open panel must be seen whole
  without scrolling.
- **Decision:** on phones the screen zooms in on the notch so the open panel is at least
  230 px wide (64% of a 390 px iPhone's screen), the sides cropped, the menus hidden and
  the bezel drawn again down the sides.
  **Why:** the user found both ends wrong: the old close-up, where the panel filled the
  screen, and the whole strip shrunk to fit (the panel 40% of a 358 px box, "very small").
- **Decision:** the redesign's feature cards follow Canopy's highlights: one large card at
  a time, words on the left, a whole Mac screen on the right, dots and a pause button
  below; each card has its own scene with a pointer doing what a person would. A window of
  someone's work on the screen was mocked up and not chosen (cleaner without). **Why:** the
  user likes how Canopy shows each feature; the pointer gives every change a visible cause.
- **Decision:** the page's words (docs/specs/content.md) are all agreed, including a
  fourth Good to know fact, "Light on battery", backed by docs/performance.md. **Why:**
  checked against the app as it is now (Keep awake as a tab, the shortcut, the sidebar,
  one Width slider).

## 2026-12-04 — Website: the Music card, and the cards ship as they are built
- **Decision:** the moment cards' Mac screen uses wallpaper B, Soft waves (three graphite
  curves), over plain graphite, Ember dusk and Night hills. **Why:** plain graphite looked
  empty; the waves give the screen shape without adding colour, so the glow stays the
  only colour.
- **Decision:** the Music card says "See what's playing at a glance." (was "Pause the song
  without leaving your work."). **Why:** the keyboard already pauses; the feature is for
  seeing the song, its changes and jumping in it.
- **Decision:** its scene: the panel opens, play is clicked, the panel closes onto the
  wings; then the F9 key (drawn) skips, and the pill grows to show the new song's name.
  **Why:** the user wanted the second change made from the keyboard, to show the live
  activity and the song's name without opening the panel.
- **Decision:** every value in a scene is read from the app's code (sizes, glows from
  `CoverColor` on the real covers, delays, the sidebar panel, Style A). Reading it found
  that the open panel's flares lie inside its 502 width, so the hero's panel was 38 too
  wide; fixed to a 464 body.
- **Decision:** the cards replace the features grid and go live on `main` one by one, as
  each is built. First chosen: ship only once all five were built, on a branch; changed
  the same day. **Why:** the user's choice; the site is not shared with anyone yet, so a
  half-done section costs nothing and a branch only adds work.
- **Decision:** back and forward 10 seconds are on by default in the app: the standard row
  is ⟲10, previous, play/pause, next, 10⟳ (Shuffle and Repeat spare). Rows people already
  saved stay. The Music scene ends by opening the panel and jumping 10 s forward. **Why:**
  the user's own setup; jumping is part of what the Music card promises ("Open it to jump
  to any second").

## 2026-12-04 — Website: things happen when the visitor gets there
- **Decision:** something appears, and its loops start, once its top is above the
  window's bottom fifth (was: 15% of it on screen). **Why:** the user saw sections
  animating before they got there; a heading's first pixels at the bottom edge counted
  as seen, so it had finished appearing before the eye arrived.
- **Decision:** loops pause when their part leaves the screen and carry on from there
  when the visitor comes back, rather than starting over. **Why:** the user's choice; no
  restart flicker on a quick scroll past. The hello finishes its round and waits, then
  starts fresh.
- **Decision:** a softer rise: 32 px over 0.8 s, slowing gently to a stop, 100 ms apart
  (was 24 px, 0.5 s, 80 ms). Chosen over adding a blur that sharpens. **Why:** the user
  asked for smoother; a blur costs more on older phones.

## 2026-12-04 — 1.0 ships before the macOS 27 check
- **Decision:** 1.0 is released as tested on macOS 26 and 15; the check on macOS 27 comes
  after, when the user updates the Mac (or on someone else's MacBook with a notch), and
  what it finds ships as 1.0.1. Replaces the 2026-12-03 plan of updating the Mac first.
  **Why:** the user cannot spare the backup and the hour of updating now. A fix reaches
  every copy through the updater, and that 1.0.1 is also the first real update. A macOS 27
  virtual machine is no way round it: this Mac runs 26.6, and a VM has no notch.
- **Decision:** each release's notes live in `docs/releases/<version>.md` and go to the
  GitHub Release with `gh release create … --notes-file`. **Why:** Sparkle's update window
  links to the GitHub Release page, so the notes are what an updater reads; kept in the
  repository, they are reviewed like the rest and ready for the next release.

## 2026-12-04 — Website: the File shelf card, and switching cards
- **Decision:** the File shelf scene drags three project files from Finder onto the notch,
  then drags Slides.key from the shelf into a Mail draft. Chosen over a screenshot landing
  on the shelf and over AirDrop. **Why:** the user's choice; it shows the shelf's main job
  from start to finish.
- **Decision:** the cards switch as a row that scrolls sideways and snaps, not as slides
  moved by script. **Why:** a swipe on phones and the trackpad work for free, and with
  Reduce Motion or without JavaScript the cards can still be reached by scrolling.
- **Decision:** a scene's end slides to the next card; after the last, back to the first.
  **Why:** like Canopy's highlights; a visitor who only watches still sees every card.
- **Decision:** the first card will be about the glow: a demo of choosing its look and of
  turning it off; Music moves to second once it is built. **Why:** the user's choice; the
  glow is Ember's own idea, and many visitors never get past the first card.
- **Decision:** the Glow card's scene: in Settings → Glow, Blue then White (the user's
  picks; Mint first, changed to Blue the same day) and Strength to 100%, then Glow unchecked in Ember's menu bar menu. Words "Light
  it your way." **Why:** chosen by the user; it shows both halves of the promise, making it
  yours and turning it off, and that the menu does it without Settings.
- **Decision:** on phones the Glow card's view pans to the menu bar's right end for the
  menu, and back. **Why:** the user's choice over turning it off in Settings or not zooming;
  the zoom keeps the notch big, the pan keeps the menu in the story.
- **Decision:** "Make it yours" drops its glow example. **Why:** the user's choice; the Glow
  card shows it.

## 2026-12-04 — Website: a draggable timeline for the cards
- **Decision:** the current card's bar is a timeline the visitor can drag (it grows to be
  held), with the arrow keys too. **Why:** the user's idea; a visitor who missed a moment
  can go back to it instead of waiting for the row to come round.
- **Decision:** seeking replays the scene's steps up to the second at once, with the
  screen's animations held, rather than working out every in-between frame. **Why:** the
  scenes are lists of timed steps, so this costs little; the trade-off is that a step's own
  half-second animation shows from before or after it while dragging, which is hard to see.

## 2026-12-05 — Website: the Timer card
- **Decision:** the Timer card's 25 minutes are skipped: the screen dims with "25 minutes
  later" and the timer and the clock jump on behind it. **Why:** the user's choice; a real
  25 minutes cannot be shown, and a timer that ran fast would look like a different app.
- **Decision:** the person's work is an essay in TextEdit, which has grown after the skip;
  no typing is shown. **Why:** the user's choice; it fits "Study in 25-minute sprints." and
  keeps the eye on the notch.
- **Decision:** the Timer tab is shown in Style A, with the presets 5m, 25m and 45m.
  **Why:** it is the app's default (memory rule: demos use the app's defaults).
- **Decision:** a song (snowfall by Øneheart, from the user's screenshots) plays from the
  start, so the panel opens on Music and the Timer tab is chosen; at the end the pill rests.
  **Why:** the user's choice; it shows that the timer takes the wings over the song once
  the panel closes on Timer (LastingChoice's default), and after 25 minutes the 2:04 song
  has long ended, so nothing is left to show.
- **Decision:** no drawn sound rings at Time's up. **Why:** the user's choice: as in the
  app, only without the sound.
- **Decision:** whenever the app's look changes, in any part, the website demos that show
  that part are updated in the same work (CLAUDE.md, Hard rules). **Why:** the user's rule;
  the demos are the app's promise and must look like it.

## 2026-12-05 — Website: visitor analytics, the download link, the privacy wording
- **Decision:** the site counts its visits with Vercel Web Analytics; the privacy card now
  says "The Ember app has no account, no analytics and no tracking". **Why:** the user's
  choice; the promise is about the app, and it must stay true now that the site counts
  visits.
- **Decision:** the Download button, once live, links to GitHub's
  `releases/latest/download/Ember.dmg`, the README's file; the DMG is never hosted on the
  site. **Why:** GitHub then counts every download in one number.
- **Decision:** the site says Ember checks getember.online for updates (the appcast) and
  downloads them from GitHub, not that it "checks GitHub". **Why:** that is what the app
  does since the update feed moved to the site.

## 2026-12-05 — Website: the whole screen on computers
- **Decision:** a moment card zooms in on the notch only when its words are above the
  screen (up to 900 px); beside the words it always shows the whole screen, however small.
  **Why:** the user's choice over stacking the words earlier or keeping the zoom; from 1024
  to 1300 px windows the cards looked like phones, with the menu bar cut off.
- **Decision:** the Timer card's words are "Work in sprints." **Why:** the user's change,
  made before committing the card.

## 2026-12-05 — Keep awake: sleep the Mac when a lid-closed session ends
- **Decision:** when the watcher switches sleep back on and the lid is still closed, it
  also runs `pmset sleepnow`, unless closing the lid would not sleep the Mac
  (`AppleClamshellCausesSleep` off: a display and power attached). **Why:** macOS sleeps
  only at the moment the lid closes; sleep switched back on under a closed lid changed
  nothing, and with an app keeping the screen on (WhatsApp) the Mac stayed awake 8 hours,
  83% to 10% on battery. `sleepnow` needs no admin rights, so it works through the
  password-free rule too.
- **Decision:** only the watcher does it, not Stop. **Why:** Stop is pressed by someone at
  the Mac, who may be using it with the lid closed.

## 2026-12-06 — Calendar: a reminder's time under its title
- **Decision:** a reminder's time or overdue date goes on a second line under its title;
  titles stay on one line, cut with "…". **Why:** the user's choice; beside the title the
  time cut it to a few letters in the narrow column and wrapped itself in two. One-line
  titles match the events list and keep rows even; the full title is one click away in
  Reminders.

## 2026-12-06 — Release notes are written as changes land
- **Decision:** every change a user would notice adds one plain-words line to the next
  release's notes (`docs/releases/<next version>.md`, under Fixed, Improved or New) at its
  checkpoint (CLAUDE.md, project checkpoint items). The next release is 1.0.1; its file
  starts with the two changes made since 1.0. **Why:** the user's request; small fixes are
  easy to forget by release time, and the same notes feed the update window and, later,
  the site's "What's new" page.

## 2026-12-06 — Shelf: click again to unselect; no Show in Finder button on items
- **Decision:** a plain click on the only selected item unselects it; with several
  selected, a click keeps only the clicked one, as before. **Why:** the user's choice over
  unselecting the clicked one from a larger selection, which ⌘-click already does.
- **Decision:** the magnifying glass (Show in Finder) in an item's top-left corner is
  removed, in the app and the website's File shelf card; Show in Finder stays in the
  right-click menu and for VoiceOver. **Why:** the user's choice.

## 2026-12-06 — Website: the Calendar card
- **Decision:** the Calendar card's screen has nothing open, only the wallpaper and the
  menu bar. **Why:** the user's choice; the eye stays on the notch.
- **Decision:** the scene opens the panel during the heads-up and ticks a reminder.
  **Why:** the user's choice; it shows the words' "today's events and reminders are one
  hover away", and the app opens the Calendar tab when the pill is hovered during a
  heads-up.
- **Decision:** the card's clock reads 9:55 (9:54 before the heads-up), not the visitor's
  time, with a 10:00 class in a purple calendar. **Why:** a class on the hour is
  believable; purple is a colour no other card uses.

## 2026-12-06 — Website: the Keep awake card
- **Decision:** the long job is a video exporting, and the lid closing is the screen going
  black with "Lid closed · 50 minutes later". **Why:** the user's choices; an export reads
  at a glance for everyone, and the black screen matches the Timer card's skip.
- **Decision:** "Also with the lid closed" is taken as already on. **Why:** the user's
  choice; the words say where to turn it on, and showing Settings and the password would
  double the scene.
- **Decision:** 50 minutes, not an hour, and the person stops Keep awake at the end.
  **Why:** after the hour the session would end and the closed Mac sleep, a muddier story;
  stopping it shows the Stop button.

## 2026-12-06 — Website: the timeline held from the bar only
- **Decision:** the cards' timeline grows only when the mouse comes onto the current bar,
  and stays grown until the mouse leaves the dots' box. **Why:** the user's request;
  growing on any dot surprised them, while shrinking under the pointer when moving off the
  bar (the reason for the whole-box hover) must still not happen.

## 2026-12-06 — Website: the cards' pointer waits halved
- **Decision:** every wait or still moment of the pointer in the six cards is half what it
  was; its moves, the app's own times and the drawn effects are unchanged. **Why:** the
  user's request: the cards took too long (about 104 s for all six, now 75 with Glow's second opening and Finder's closing).
- **Decision:** the pointer moves at a card's end only to leave the open panel, and each
  card ends it in a place of its own, never back at its starting corner. **Why:** the
  user's requests: the move back had no reason, and the same end every time looked
  repetitive.
- **Decision:** the Glow card opens the panel once more after Glow is turned off, on Music
  with "Nothing playing". **Why:** the user asked to show the open panel without a glow;
  "Nothing playing" is what the app shows there at launch (chosen over a paused song,
  which nothing in the card set up).
- **Decision:** the Calendar card keeps its panel open until the heads-up's 6 s are over.
  **Why:** a heads-up runs its time even when seen; closing sooner, the demo would have to
  show it come back in the wings for a moment, a flicker the app really does.

## 2026-12-06 — Website: Keep awake before Calendar
- **Decision:** the cards go Glow, Music, File shelf, Timer, Keep awake, Calendar. **Why:**
  the user's choice.

## 2026-12-06 — Website: the File shelf card, one window at a time
- **Decision:** the File shelf card shows Finder alone; once its files are on the shelf it
  is closed, and only then does a new Mail message open, which gets Slides.key from the
  shelf. **Why:** the user's request: with both windows open the files could go straight
  into the email, so the scene showed no reason for the shelf. Closing Finder (chosen over
  swiping to another desktop or Mail covering Finder) is short and plain.

## 2026-12-06 — Marketing: the launch film
- **Decision:** an Apple-style film of one moment (a MacBook opens, the camera finds the
  notch, the glow lights, Ember says hello), not a feature tour. **Why:** the user asked
  for an "apple like video"; one moment, done well, reads in a muted LinkedIn feed.
- **Decision:** drawn in a web page and rendered frame by frame in headless Chrome, then
  joined with ffmpeg; not a 3D model or screen recordings. **Why:** every frame exact and
  repeatable, the app's real sizes and timings, no new tools beyond ffmpeg.
- **Decision:** the music is the user's Pixabay track (612872), started so its hit lands
  on the glow. **Why:** the user's pick; Pixabay's licence allows promotional use with no
  credit.
- **Decision:** the MacBook shows the Apple logo on its lid, as the system font's own
  character, not a drawing. **Why:** the user's choice, so viewers see at once it is for
  Mac; made after being told that Apple's trademark rules restrict the logo in other
  companies' adverts and that it may get a post reported.
- **Decision:** our own wallpaper in the style of macOS 26's dark ones, black, grey and
  white, not a copy of Apple's. **Why:** Apple's wallpapers are its artwork; neutral
  colours keep Ember's rose glow the only warm colour on screen.
- **Decision:** the end card says "Coming soon", then the film ends on black. **Why:**
  Ember is not released yet.

## 2026-12-06 — Settings: two-part buttons, the Screenshots folder, where the window opens
- **Decision:** Open the panel on hover became Open the panel with: **Hover | Click**; the
  saved value is the same. **Why:** the user's request; both choices are named, so Click
  no longer reads as "hover off".
- **Decision:** Ember draws its own two-part button (`SlidingPicker`) instead of macOS's
  segmented control, everywhere one was used. **Why:** the user asked for the selection to
  slide, as other toggles do; macOS's control cannot animate. VoiceOver and the keyboard
  still get a plain picker.
- **Decision:** the Permissions page reads the Screenshots folder only while screenshots go
  to the shelf. **Why:** it said "macOS asks when you turn it on" even with Full Disk
  Access; reading the folder while the feature is off could bring macOS's question, while
  on, macOS has asked already.
- **Decision:** Settings and onboarding come to the desktop the user is on, except over a
  full-screen app, where macOS takes the user to the window's desktop; on closing, Ember
  hands the front to the frontmost app on this desktop, or keeps it until the user clicks
  elsewhere when the desktop is empty. **Why:** the user found the window opening on
  another desktop and closing it switching to Desktop 1. Ember's own log showed the
  full-screen check worked for Xcode and VS Code; the switch came from giving up the front
  with nothing to hand it to.

## 2026-12-07 — The landing page: a full list instead of a last card
- **Decision:** the sixth card, "And the little things", is dropped; under the cards'
  dots, **Explore everything Ember does** opens the full list in place, as Canopy does.
  **Why:** the user's choice; a card with words only would have no scene to play beside
  six live ones, and the list says more.
- **Decision:** the list marks Soon only what the next update brings (Clipboard history,
  Color picker). **Why:** the user wanted the coming features shown; ones "later" without
  a date would turn Soon into a promise.
- **Decision:** the list ends with an invitation to send ideas, and the footer's Report a
  bug opens a new email; both go to Ember's feedback address, as the app's Share Feedback.
  **Why:** the user wants ideas and suggestions; most visitors have no GitHub account,
  and one inbox gathers it all.

## 2026-12-07 — Battery: Unplugged off by default
- **Decision:** the Unplugged alert starts off; Plugged in, Low and Very low stay on.
  **Why:** the user's choice, and how they use Ember: they have just pulled the cable, so
  the alert tells them nothing new. Plugged in stays, as it confirms that charging began.
  Anyone who switched an alert before keeps their choice; only unchanged settings follow
  the new default.

## 2026-12-07 — Settings opens and closes like a normal app's window
- **Found (review asked by the user):** the Settings desktop bugs did not come from how the
  window is drawn but from Ember changing kind: a menu bar app that becomes a normal app
  (with a Dock icon) while Settings is open, and back on close. Each fix of 2026-12-06 sat
  at one of those two moments and read other apps' windows: a full-screen check on opening,
  and choosing the next app on closing. Both depended on one Mac's screen layout.
- **Decision:** on opening, the window always moves to the active desktop; Ember does not
  check for full screen (macOS takes the user to a desktop over a full-screen app). On
  closing, Ember changes nothing until the user clicks elsewhere, as any app does after
  closing its last window, and only then gives up its Dock icon. Kept: the window built at
  launch and the request to come forward during the click (decisions 2026-11-24).
  **Why:** the user does not want fixes that may need redoing for other Macs; this leaves
  only what macOS documents. Checked by the user: desktops, Xcode and VS Code in full
  screen, the gear and the menu bar.
- **Considered:** staying a menu bar app the whole time (no Dock icon even with Settings
  open; a hidden window could not be found in ⌘-Tab, and Ember's menu bar would go); and
  SwiftUI's own Settings window (for a menu bar app it needs the same steps, and would lose
  the instant opening).

## 2026-12-07 — Settings over full-screen apps differs by macOS version; kept
- **Found:** with the simpler opening, macOS 26 takes the user to a desktop with Settings
  when a full-screen app is in front, while macOS 15 (the VM) shows Settings on top of the
  full-screen app. With an external display set as the main display, Settings opens there.
- **Decision:** keep both as macOS does them. **Why:** the user likes Settings over the
  full-screen app on macOS 15, and making the two alike would bring back the full-screen
  check that was just removed.

## 2026-12-07 — The landing page: no interactive Mac view
- **Decision:** the interactive Mac view in the hero (hovering the notch to see what Ember
  offers) is dropped for good; testimonials, donations and a live star count stay for
  later, raised only when the user asks. **Why:** the user's choice; the hero's hello and
  the moment cards already show what Ember does.

## 2026-12-07 — The website: an Updates page, and written as released
- **Decision:** every version and its changes go on a page of their own,
  `getember.online/updates/`, opened in a new tab from the nav and the footer, not on the
  landing page. **Why:** the user's choice; the landing page stays about what Ember does.
- **Decision:** the page is built by `scripts/updates-page.mjs` from the appcast and
  `docs/releases/<version>.md`, run by `release.sh`; the notes' Requirements, Install and
  Feedback stay on GitHub. **Why:** the notes are written once for GitHub and the update
  window; built from them, the page cannot drift or be forgotten at a release. Built when
  releasing (not fetched in the visitor's browser), it needs no JavaScript and nothing
  from GitHub to show.
- **Decision:** with 1.0.1 out, the landing page says Ember is out and points to GitHub
  Releases for the download; the site's own Download buttons stay off ("Coming soon").
  **Why:** the user's choice: the app is released, the site's download is not live yet.

## 2026-12-07 — Feedback before the footer; the README's download button off for now
- **Decision:** the footer's Report a bug became **Send feedback** (subject "Ember
  feedback"), and a "Missing something? … Send feedback" line shows under the features'
  "Explore everything Ember does" button and in the Updates page's opening line; no
  feedback link in the top bar. **Why:** the user wanted feedback seen before the footer
  and one wording for bugs and ideas; the top bar stays for moving around the site.
- **Decision:** the README's download button is smaller (184 × 64, was 244 × 84) and, for
  now, a "Coming soon" picture that is not a link; the DMG stays on the Releases page.
  **Why:** the user's choice, matching the website's Download buttons, which are off too.

## 2026-12-07 — Ember shown as "coming soon" until the launch post
- **Decision:** until launch, the website and the README say Ember is coming soon and do not
  point to the released app: the site's Get started and install FAQ go back to their
  pre-release words, its nav and footer lose the Updates link, and the README's Install
  steps and "Release notes and all versions" link are hidden in comments, to bring back at
  launch. 1.0.1 stays on GitHub Releases (for the user's own Macs and the download count),
  and the Updates page is still built and served, just not linked. **Why:** the user is
  posting a "coming soon" announcement and wants visitors to see the app as not out yet;
  anyone who finds the Releases page on their own can still download it, which the user
  accepted. This replaces the earlier decision the same day that the landing page says
  Ember is out.

## 2026-12-08 — Launch after the onboarding version
- **Decision:** Ember launches after the next version (onboarding with demos), not with
  1.0.1. Order: Safari check, then the onboarding version, then the macOS 27 and macOS 15
  checks on it, then launch. **Why:** the user's choice: onboarding is every new user's first
  look, and almost no one has installed Ember yet, so the launch crowd gets the better one;
  checking the final version on 27 and 15 once avoids checking twice. The cost is time after
  the coming-soon post, so the version stays to its agreed scope and the Ember page gets a
  clip or two meanwhile.

## 2026-12-09 — AirDrop's receiving mode from the shelf
- **Decision:** the shelf's AirDrop area gets a small round button in its top-left corner
  that sets who can AirDrop to this Mac: Off, Contacts Only, Everyone for 10 Minutes. Ember
  writes macOS's `com.apple.sharingd` `DiscoverableMode` and restarts `sharingd`. **Why:**
  the user saw a settings button on Atoll's share area and wanted the receiving mode (Atoll's
  picks the sharing service instead). macOS has no public way to set it; this way was
  checked on macOS 26.6.2 (all three modes showed in Control Center) and could break in a
  later macOS.
- **Decision:** Everyone lasts 10 minutes: Ember turns it back to Contacts Only, and the
  menu says why. **Why:** set this way, macOS keeps Everyone with no end (still on after 13
  minutes), unlike Control Center; the user chose to match Control Center so strangers
  can't keep sending files. If Ember quits within the 10 minutes, Everyone stays.
- **Decision:** a corner button whose icon shows the mode, not a grey line under "AirDrop".
  **Why:** built first as a line; the user found "Contacts Only" filled the area's width.


## 2026-12-09 — Marketing: the feature film for the launch post
- **Decision:** the launch post gets a new film showing what Ember does (Music, Volume,
  Shelf, Timer, Calendar, Glow, then Keep awake), not the "Coming soon" film with a new
  ending. **Why:** the user's choice; followers have seen the hello, so the launch answers
  "what does it do?". Tabs in a sidebar and the charger alert were left out by the user.
- **Decision:** an AI voice (ElevenLabs, Starter plan) tells it, from a script of ten lines
  recorded by the user; short titles on screen and a caption file for muted viewers.
  **Why:** the user asked for a real-sounding voice; LinkedIn plays videos muted, and the
  paid plan is the one whose audio may be used in a promo.
- **Decision:** the music plays from the first frame and cuts to silence when the lid
  closes for Keep awake ("50 minutes later"), coming back further into the track when it
  opens. **Why:** the user's idea for the scene; coming back further on shows time passed
  rather than the Mac sleeping. The song shown in the Music card is made up for the film,
  so it is not taken for the soundtrack or a real song.
- **Decision:** the film's middle plays the website's own moment cards, on a clock of the
  film's own (`marketing/feature-film/film-clock.js`) that holds their CSS animations at
  film time. **Why:** the film then shows the cards exactly as the site does, for little new
  drawing; proved exact on the Shelf card on 2026-12-10 (the same frames on every render).

## 2026-12-10 — Onboarding: a premium look instead of demos
- **Decision:** the onboarding gets a better-looking window, not demos of each feature in
  the notch (the idea of 2026-12-07, dropped). **Why:** the user found Atoll's onboarding
  looked much better while covering the same steps; demos drawn in the window would need
  updating with every change of look.
- **Decision:** Ember's own palette, Dusk (the "hello" gradient's rose, pink, violet and blue
  with softened warm and green tones), for the onboarding now and for Settings in its
  redesign. **Why:** Settings' sidebar colours were Atoll's (Apple's stock colours), part of
  why it looks like Atoll's.
- **Decision:** frosted glass on macOS 26 and later, the window's own background on macOS
  15; light and dark follow the Mac. **Why:** the user's choice, and Settings' rule
  (decisions 2026-12-03).
- **Decision:** only placement, words and colours change; the fonts stay. **Why:** the user
  found a changed title font strange in the mockups.
- **Decision:** the onboarding and the Settings redesign are released together, in 1.0.2
  (with the AirDrop button), before the launch; 1.0.2 waits for both. **Why:** the launch is when strangers first compare Ember with
  Atoll; one release keeps the two windows from looking mismatched.
- **Decision:** the pages follow the website's order of features, and Keep awake gets a page
  for Also with the lid closed. **Why:** the user's choice; the website's Keep awake card
  shows the lid closed, and the switch was otherwise only in Settings.
- **Decision:** the screenshot-thumbnail switch is "Hide macOS screenshot thumbnail" (on
  hides it), in the onboarding and in Settings. **Why:** the user found "macOS screenshot
  thumbnail", on when it shows, confusing.

## 2026-12-10 — Marketing: the feature film follows the landing page's order
- **Decision:** the film's moments play in the order of the landing page's features
  section (Glow, Music, Shelf, Timer, Calendar), with Volume right after Music and Keep
  awake last. **Why:** the user's choice; the film and the page then tell the same story,
  and the lid's silence still closes it.
- **Decision:** each moment card plays in its own page (an `iframe`) on the film's MacBook
  screen. **Why:** the website's cards and the launch film share class names (`.mac`,
  `.screen`, `.pill`); in one page their styles clash.
- **Decision:** line 07 re-recorded by the user as "Your notch, your colour." (was "Even
  the glow is your colour."); the title stays "Make it yours.". **Why:** with Glow now the
  first feature, "Even…" no longer followed anything.
- **Decision:** the opening's glow blooms bigger than the app's (a spread of 40 pt at its
  peak, fading over about a second), its light's margin widened for it in the film's own
  `card.css`. **Why:** the user approved a bigger, brighter bloom so the glow reads in the
  wide shot; the app's 40 pt margin cut it off in a box.
- **Decision:** inside the screen the frame keeps room above it (100 of 1080: the bezel and
  the lid's edge), and the views are a little wider (zoom 1.32 / 1.55 / 2.35). **Why:** the
  user found the frame too tight at the top: a platform that trims or rounds the edges
  could cut the notch.

## 2026-12-10 — Settings: Ember's own look
- **Decision:** Settings keeps its structure (sidebar, groups, search, native grouped forms)
  and takes the onboarding's language: Dusk tiles, a header on every page with one line
  saying what it is for, a glow at the top. **Why:** the user found it looked too much like
  Atoll's; restyling the forms into custom cards would be three to four times the work,
  with more layout risk.
- **Decision:** the glow at the top of Settings and the onboarding follows the user's glow
  colour, not always rose. **Why:** the user's choice; it changes live on the Glow page.
- **Decision:** the glow is drawn on macOS 26 only. **Why:** before 26 any background
  behind Settings' layout froze scrolling (2026-12-03); the user preferred no glow there
  to the risk.
- **Decision:** switches, sliders and buttons take the glow colour too, except very light
  colours (White, pale custom ones), which take Ember rose; the sidebar's selection stays
  rose. **Why:** the user's ask; on a white tint a switch that is on looks off and a white
  label disappears; macOS draws the sidebar's selection in the app's fixed accent colour,
  which cannot change while Ember runs.
- **Decision:** on macOS 15 the stepped sliders show no tick marks and snap to their steps
  themselves. **Why:** found in the VM: macOS 15 fills no slider that has tick marks, so the
  user could not see the chosen part.
- **Decision:** the film's Shelf moment shows three made-up trip photos in a "Lisbon trip"
  Finder window with a sidebar, not the website's group project. **Why:** the user found it
  identical to the landing page's card; same actions, different files and window.
- **Decision (later the same day):** the glow at the top of Settings, and the onboarding's
  glows, fade away while Glow is off. **Why:** the user's ask: with every glow off, a glow
  in Settings or the welcome window contradicted the switch.
- **Decision:** line 05 re-recorded by the user as "Set a timer right from the notch. The
  countdown stays in sight." (was "Start a timer in two clicks…"). **Why:** the film shows
  three clicks (the Timer tab, 25 min, Start), so "two clicks" was untrue.
- **Decision:** the music stays at one low level for the whole film, through the lid too;
  the lid's thud and the silence are gone; line 09 is cut at its pause, "Close the lid,
  walk away." as the lid closes and "When you're back, it's done." as it opens. **Why:**
  the user's choice after watching: the music swelling between lines and stopping for the
  lid drew attention away from the voice; the time jump still shows in "50 minutes later".
  This replaces the 2026-12-09 decision's silence.
- **Decision:** the opening is one push from the first frame into the screen; the end card
  comes a second after the camera is back in the screen (the film is 1:06.5); the pointer
  stops beside the notch's camera, never on it. **Why:** the user's notes after watching:
  the push paused between its two parts, the last shot lingered, and the pointer sat on
  the camera.
- **Decision:** the film's song is "Late Summer Drive" by Arden Vale (made up; checked to
  be no known song or artist), with a cover drawn to look like a real record (a city at
  dusk through a car window), in place of "Afterlight" by Juno Vale and its abstract cover.
  **Why:** the user found the song looked missing; a real song was ruled out because its
  cover is a label's artwork and a real artist would seem to endorse Ember.
- **Decision:** the Glow moment ends by picking Ember rose again, and the glow's swell is
  quieter (0.35). **Why:** the user's notes: ending on white, the rose glow in the next
  moment looked like the choice undone; the swell was too loud over the low music.
- **Decision:** the film's song is a real one after all: "Attention" by Charlie Puth, the
  user's choice, shown as the app showed it (sharp cover, red glow `#EA3E43`), replacing
  "Late Summer Drive". Its cover stays out of the repo (in the user's Ember Assets folder,
  copied in at render time, `.gitignore`d). **Why:** the user found the made-up song did
  not look right; a real record shows Ember as people will use it. The cover belongs to
  its owner; the repo keeps serving only blurred covers, as the website does.

## 2026-12-12 — Website: Keep awake after Calendar
- **Decision:** the cards go Glow, Music, File shelf, Timer, Calendar, Keep awake (reverses
  the 2026-12-06 order). **Why:** the user's choice: in the panel's tabs Keep awake comes
  after Calendar, so the cards follow the same order.

## 2026-12-12 — Minimum macOS 14.0 (Sonoma)
- **Decision:** Ember's minimum is macOS 14.0, down from 15.0 (replaces the 2026-11-10
  decision). **Why:** people the user asked to test Ember were still on macOS 14. The 15.0
  minimum was a choice, not a limit: seven places needed something macOS 14 has, each with
  a fallback that looks the same or nearly so (the song time's hand pointer and the AirDrop
  "Everyone" second line only where macOS has them; the edge line's colour mixed in RGB on
  14; the Music buttons spaced by a layout of Ember's own on every macOS; the welcome cards'
  rows and the Settings title the older way on 14).
- **Decision:** each macOS version is checked once per release, on its newest release:
  14 and 15 in their own UTM VMs, 26 on the user's Mac, 27 on the real Mac. **Why:** the
  compiler refuses anything newer than the minimum without a fallback, so nothing Ember
  uses is missing on earlier releases; a bug Apple fixed in a later update could still
  show there, which is rare and fixed when reported.
- **Fixed (found in the macOS 14 VM):** the Timer presets and Keep awake times cut off
  three-digit numbers (macOS 14 keeps room for a number field's empty label in a form);
  Settings and the welcome window opened behind the app in front (on 14 they now order
  themselves in front of every app). **Also, on every macOS:** Settings → General's Slow
  and Fast are the grey of the other sliders' values, beside the slider instead of its
  end labels, which took another colour (the user's request).
- **Note:** the appcast entries for 1.0–1.0.2 keep `minimumSystemVersion` 15.0, as those
  builds need 15; macOS 14 users start with the first release built for 14.

## 2026-12-12 — Shelf: selecting without ⌘, with a box
- **Decision:** a click switches a shelf item in or out of the selection; ⌘ no longer
  matters. **Why:** the user's ask: selecting several files should need no keyboard.
- **Decision:** a box drawn on the shelf's empty space adds the items it touches to the
  selection from before, stays inside the shelf, and scrolls the row near its edges (as in
  Finder). **Why:** the user's choices: the box should add, not replace, to fit the click
  rule; and one box should reach every file, "as real as possible".
- **Decision:** the × shows on one item at most, kept by the shelf, not by each item.
  **Why:** macOS skips some pointer exits, which left × on several items; each item checking
  the pointer's position itself showed × on all of them.
- **Decision:** a dragged selection is handed over last-selected first. **Why:** handed over
  first-selected first, the files landed last-selected first in the user's check; reversed,
  they land as selected. The user kept it after trying it.

## 2026-12-12 — 1.1 also brings Macs without a notch and external displays
- **Decision:** 1.1 waits for #28 (Ember on Macs without a notch and on external displays);
  the macOS 14 and shelf work is committed now without a release. **Why:** the user's
  choice, for the same reason as macOS 14: a broader audience. The release run's version
  change, appcast entry and Updates page, and the public "macOS 14 or later" wording, were
  put back, so nothing public promises what the download cannot do yet.

## 2026-12-16 — Settings → Displays stays one page and names its screens
- **Decision:** one Displays page for every screen without a notch, external monitor or
  MacBook without a notch alike, with a line naming the screens it applies to now ("Now:
  G274QPF E2", "This Mac's screen", or none connected); Show on is greyed out with one
  screen. **Why:** the user was unsure who the page is for; naming the screens answers that
  without a second set of settings. Settings per screen stay out of scope until asked for.

## 2026-12-13 — Screens without a notch (#28): how it is built
- **Decision:** one coordinator (`IslandScreens`) with one `PillController` per screen that
  has an island. **Why:** one controller drawing several windows would share one state, so
  the panel would open on every screen at once.
- **Decision:** on a screen without a notch the island is a black capsule in the menu bar,
  like the iPhone's island (two thirds of the menu bar tall, half-circle ends), with the
  activity inside it. **Why:** there is no notch to grow around; the iPhone's look is the
  one people know. A drawn notch is the other choice (Shape), so a MacBook and a monitor can
  look alike (asked by the user).
- **Decision:** a volume or brightness level always brings out a hidden island. **Why:**
  Ember turns off macOS's own indicator, so the island is the only feedback for the key.
- **Decision:** Displays is its own Settings page, after General. **Why:** Show on and the
  look of the screens without a notch are six settings; General was already long.
- **Decision:** the pointer is found by looking where it is (5 times a second to follow it
  across screens, 10 while Hide automatically is on), not by watching pointer events or
  putting a strip over the menu bar. **Why:** watching events cost 2–2.5% CPU while the
  pointer moved; a strip took the menu bar's clicks (docs/performance.md).

## 2026-12-16 — For 1.1: the top row by default, Keep awake as tab or pop-up, the site for every Mac
- **Decision:** the panel's tabs are in the top row by default again (the sidebar from
  2026-11-28), with every tab on the left of the notch, Keep awake too. **Why:** the user's
  choice: the tab's content sits centred under the notch. Nobody used 1.0 yet, so nothing
  is carried over.
- **Decision:** Keep awake shows in the panel as a tab (default) or a pop-up (the cup and
  its menu, as before 2026-11-27). **Why:** asked by the user; some prefer it out of the tabs.
- **Decision:** the site shows every Mac in words and one new card on a monitor, a short
  scene; its panels follow the top row. Published with 1.1. **Why:** the user's choice, a
  monitor so visitors see it works on screens connected to a Mac; the words name MacBooks
  without a notch.

## 2026-12-16 — The capsule's steady activity at 120 pt; the shelf can trash removed files

- **Capsule:** music playing or a timer running makes the capsule 120 pt wide, not 200,
  while nothing shows below it; alerts and strips keep 200. Its cover, symbol and equalizer
  sit 10 pt from the ends, about where a timer's countdown text sits (that text stays
  centred). Why: with no notch between the wings, a steady activity needs less room, and
  centred in their wings the small items looked lost in the middle (the user, on screen;
  134, a third narrower, was tried first).
- **Shelf:** a setting, off by default, makes removing a file (×, Remove, Clear all) move
  it to the Trash. The Trash, not deleted for good, so a slip can be undone; the buttons
  say Move to Trash and Trash all while it is on, so the shelf itself shows the setting is
  on. Quitting never trashes. Onboarding's Shelf page shows the switch, so new users find it.

## 2026-12-18 — The site's glow fades on the light, not on the pill

- **Decision:** in the moment cards, the glow's colour, strength and spread fade on the
  pill's light (`.mac .pill .light`), which works out the edge colour itself; the pill
  animates only its size, corners and flare.
- **Why:** on the user's iPhone the Music card's strip jumped open at a skip. Found in their
  screen recording and reproduced in the iOS Simulator: Safari drops the pill's height
  animation when a colour fading on the pill itself starts with it. A box-shadow glow
  (cheaper to draw) was tried first and taken back: it did not help.

## 2026-12-18 — An install demo on the site, the real prompts in the real order

- **Decision:** Get started shows the whole install on a drawn Mac under its steps, with the
  fuse in step: macOS 15 and 26's prompts (most visitors), with a line in step 3 for macOS
  14's different first warning; the password and the second Open Anyway included. The
  screen is shown closer than the cards (1000 points across, 560 on phones) so the prompts
  can be read; the prompts' words are macOS's, their icons our own.
- **Why:** the first opening of an app that isn't notarized is where people give up; seeing
  the exact clicks helps more than words. The order was taken from the user's screenshots
  in the macOS 15 VM, which also showed the README had the password and the second Open
  Anyway the wrong way round.

## 2026-12-19 — The feature film's 1.1 cut: a monitor held whole, a wider view, 16 bars twice

- **Decision:** the film shows 1.1's new screens with one moment, Any screen, before Keep
  awake: a monitor of the film's own drawing beside the MacBook, the camera holding the
  whole monitor while the song arrives in its capsule (no pointer, no panel). Every view
  inside the MacBook's screen is wider than in the 1.0.2 cut (the panels 982 points
  across, 150 px above the screen). The track jumps back 16 bars in its loud middle so it
  lasts the longer film.
- **Why:** the user chose just the song and the monitor beside the MacBook; after watching
  the first render they found the close-up on the capsule too close and the notch too
  high in every view, and chose the wider framing from three shown as stills. A jump of 16
  bars, not 8, because the music either side of it matches far better a phrase apart, so
  it cannot be heard; a new track or an early ending would have changed the film's sound.

## 2026-12-20 — Ember shown as out, ready for the launch post; one way in to the download
- **Decision:** the site and the README say Ember is out before the launch post goes up:
  Get started's Download for macOS links to GitHub's `Ember.dmg`, the Updates links and the
  README's install steps are back. This ends the "coming soon" decision of 2026-12-07. The
  hero's button reads just **Download** and jumps to Get started instead of downloading,
  and the top bar's Download is gone (the Updates page keeps its own, to get back).
- **Why:** the user wants everything ready before the film is posted. Sending everyone
  through Get started means they see the install steps and demo before macOS's first
  warning, where people who don't know it give up (the user's idea). The cost: no Download
  stays on screen while scrolling the features; Get started is where they should go anyway.

## 2026-12-20 — The outline fix shipped inside 1.1, not as 1.1.1
- **Decision:** 1.1 was rebuilt from main with the capsule outline fix (the only app change
  since its release) and its files on GitHub replaced, keeping version 1.1 and build 5. The
  appcast entry got the new zip's signature and size; the tag `v1.1` moved to the rebuilt
  code. A one-off exception to never replacing release files (the download count restarts
  for them: 5 and 3 downloads, the user's and testers').
- **Why:** the user's choice: Ember has almost no users before the launch post, so a version
  for one cosmetic fix was not worth it. The one person on 1.1 keeps the old build until the
  next update, which carries the fix; the updater never offers the same build twice.

## 2026-12-21 — After the site audit: Download downloads, Get Ember back, "Every Mac needs a Spark."
- **Decision:** the hero's button reads **Download for macOS** again and downloads GitHub's
  `Ember.dmg`; the top bar gets back a button, **Get Ember** with no icon, that jumps to the
  install steps (both pages). The hero's two buttons are each their own width again, as in
  Get started. The headline is **"Every Mac needs a Spark."**; "A Dynamic Island for your
  Mac." with the sheen on "Dynamic Island" was tried and dropped. From the audit the user
  also took: the hello opens after 2 s (not 2.5), even line breaks, the Privacy cards never
  two-and-one, wider tap areas for the card dots, one 3 px clay rose focus ring everywhere,
  no hover on Explore everything, the install timeline growing like the cards' (not on
  touch screens, where it is wider instead), and wording that says what waits for the user's
  permission. A second review the same day found the top bar cramped from 601 to 760 px
  once Get Ember was back: its section links now hide up to 760 px (600 before). Skipped:
  removing the small section labels, the FAQ and Privacy wording, a
  version line by the button, settling the loops after a few rounds.
- **Why:** a button that says Download should download; Get Ember keeps a way to the steps
  on screen while scrolling, as the 2026-12-20 decision wanted, without promising a file.
  "Notch" left out every Mac without one since 1.1; the user kept the line and its spark
  for its voice. The loops already pause off screen, which is what the user wants, so
  they keep playing while seen. On touch screens the growing timeline moved under the
  finger as a drag began.

## 2026-12-21 — Found in search: robots, sitemap, canonical, "free" in the title, structured data
- **Decision:** the site gets `robots.txt` (everything may be crawled), a `sitemap.xml` of
  its two pages without dates, a canonical address on both pages, the title "Ember – a
  free Dynamic Island for your Mac", and one JSON-LD block: `WebSite` (name Ember) and
  `SoftwareApplication` (free, macOS 14 or later, Utilities, the DMG, GPL-3.0, the repo),
  with no ratings, reviews or version. Google Search Console was set up the day before
  (Domain property, verified by a TXT record at GoDaddy).
- **Why:** the user wants Ember near the top of searches for it. The seo-audit skill found
  Google had the homepage but none of these. "Free" is a common search word and the
  best-known rivals are paid. Google shows an app's rich result only with real ratings,
  which Ember does not have, and invented ones break its rules; a version number would go
  stale each release. Sitemap dates would need changing by hand, and Google ignores wrong
  ones. Ranking itself depends mostly on other sites linking to Ember: listing it on
  directories comes next, after the headline (Task 2) and the share card (Task 3).

## 2026-12-21 — The headline's spark lowercase again; its two lines one heading
- **Decision:** the headline reads "Every Mac needs a spark." and the shared title "Ember:
  every Mac needs a spark" (capitalised earlier the same day). In the code, the headline
  and the line under it ("A free, open-source Dynamic Island for your Mac.") are one
  `<h1>`, each line a block `<span>` with its own class and reveal; the page looks the same.
- **Why:** a capital S read like a product name, and Spark is Readdle's well-known Mac mail
  app. The line under the headline holds the words people search for ("free", "Dynamic
  Island", "Mac"), and search engines weigh the `<h1>` most; showing it as the headline
  instead (tried the same day) was not wanted. Checked: headless Chrome shots before and
  after the change, 1440 and 600 px, light and dark, were identical to the pixel.

## 2026-12-21 — A wide share card on the site's own address: cream, no glow
- **Decision:** link previews show `site/assets/share-card.png` (1200 × 630, shown wide:
  `summary_large_image`), served from https://www.getember.online, in place of the app
  icon loaded from GitHub. The card is the app icon beside "Ember" and "A free Dynamic
  Island for your Mac" on the light page's cream, with no glow; it is drawn from
  `scripts/share-card.html` with headless Chrome. The preview also names the site (Ember)
  and its address.
- **Why:** a wide picture is what Reddit, X, iMessage and Slack show large, so posted
  links get noticed; words and the logo stay true when the page's demos change, where a
  screenshot would not. The look is the user's pick after seeing the dark page's
  graphite, white, a rose glow from the top or the centre, and the light hero drawn as a
  card; plain cream reads like the site in light mode and lets the icon's own glowing E
  carry the light.

## 2026-12-22 — Ember listed on other sites, kept small: AlternativeTo, not awesome-mac
- **Decision:** Ember is listed on AlternativeTo (submitted 2026-12-22), then suggested
  there as an alternative to NotchNook, The Boring Notch and Alcove. No awesome-mac entry:
  its pull request (#6406) was closed and the copy of the list on the user's GitHub
  deleted. No screenshots, Product Hunt, Reddit or Hacker News for now.
- **Why:** links from other sites are what help Ember rank most, and AlternativeTo is
  where people look for "NotchNook alternative". A pull request to awesome-mac needs a
  public copy of the list on the user's GitHub page, which the user did not want, and the
  list merges few notch apps (about 4 of some 30 tried; about 1 in 5 of last month's pull
  requests merged). The bigger launch sites all want real screenshots and a launch day,
  more than the user wants now.

## 2026-12-22 — No macOS 27 check
- **Decision:** Ember is not checked on macOS 27 before the launch, and the check planned for
  after 1.0 (release plan, Task 7) is dropped. The user's choice. The release notes keep
  saying that Ember is not tested there.

## 2026-12-22 — Keep awake: every start ends the watcher before it
- **Decision:** a lid-closed start always ends an older watcher first, and Allow Without
  Password hands a running session from root's watcher to one of the user's in the same
  password step.
- **Why:** a watcher looks at the clock every 20 s, so it could still be running when the next
  session began, and then switched sleep back on in the middle of it. The other way for Allow
  Without Password, asking for the password once more on Stop, would break what it promises.

## 2026-12-22 — The roadmap's status is short again
- **Decision:** `docs/roadmap.md` opens with a short Current status (released, not released,
  next); everything that was in it, word for word, is under "Log" at the end of the file.
- **Why:** it had grown to over 500 lines, so it no longer showed where the project stands.

## 2026-12-23 — Ember is hardened, with Sparkle let through
- **Decision:** the hardened runtime is on in every build, Debug too, and
  `scripts/release.sh` leaves out Xcode's debugging permission (`get-task-allow`) and stops
  if the app is not protected. `Ember.entitlements` gains `disable-library-validation` and
  `personal-information.calendars`.
- **Why:** 1.1 shipped with neither protection, so a program already running on the Mac could
  load its code into Ember and might use the permissions the user gave it. Tried on both: the
  same injected library ran inside 1.1 and did not run inside the new build.
- **Why the exception:** macOS lets a hardened app load only libraries with its own Team ID,
  and a self-made certificate has none, so without it Sparkle is refused and Ember does not
  open. It is the weaker spot that stays, until Ember has an Apple Developer ID.
- **Why Debug too:** the build used every day then has the released app's limits, so a
  missing entitlement shows up before a release. The debugging permission is left out by the
  script, not the project, so Instruments still works on a Release build.

## 2026-12-23 — Keep awake: Stop ends the watcher with kill -9
- **Decision:** the watcher is ended with `kill -9`, not a plain `kill`.
- **Why:** the user's check on 2026-12-23 left a trace in the Mac's log: a watcher started
  with the password went on every 20 s after Stop, until Ember quit. macOS's password helper
  starts it with the ordinary signal blocked (worked out from the log and from a copy started
  that way, which survived `kill` and not `kill -9`). It has nothing to tidy up: `stop`
  removes its file and switches sleep back on itself.

## 2026-12-23 — Settings opens and closes as BetterDisplay's does
- **Found (the user: "our settings open so strangely"; BetterDisplay's feel like a regular
  app's):** both apps recorded with real clicks on two displays and several desktops. After
  closing Settings, Ember stayed the active app with no window, and its Dock icon did nothing;
  BetterDisplay was gone within 0.2 s and the app before was back. With Settings on another
  desktop, Ember's Dock icon pulled the window over; BetterDisplay's went to it.
- **Decision:** the Dock icon goes as the window closes, while it is still on screen; every
  opening gets a new window, which macOS puts on the desktop in use; Ember asks firmly
  to come to the front (`activate(ignoringOtherApps:)`), raises the window 0.1 s later and
  asks again; Settings opens where it was left, on the display in use.
- **Why:** this replaces the waiting of 2026-12-07 ("changes nothing until the user clicks
  elsewhere"), which was there because giving up the icon at once had switched desktops. Done
  while the window is still on screen, it did not: on an empty desktop, Finder comes to the
  front and the desktop stays.
- **Full-screen apps (the user: "exactly like in BetterDisplay"):** Settings no longer shows
  on top of one; it opens on the desktop beside it, and closing goes back. This replaces
  "kept as is, the user likes it" of 2026-12-07.
- **Tried:** one kept window. Moved to the active desktop (`.moveToActiveSpace`) it went to
  the other display from a full-screen app; without that it opened on the desktop it was last
  on. A new window does neither.
- **Kept:** the window built ahead, now after each closing too, and no reading of other apps'
  windows.

## 2026-12-24 — Settings over a full-screen Xcode: test a packaged copy, not Xcode's Run
- **Found (the user):** over a full-screen Xcode, Settings opened on the desktop but macOS did
  not go there; over other apps it did. BetterDisplay's steps, added in full, did not change
  it. The same code, packaged and opened from Applications, works over Xcode.
- **Decision:** nothing more to fix; people never run Ember from Xcode. How a window comes to
  the front over Xcode is checked with a packaged copy.
- **Why:** the copy started by Run is the only one that fails. Xcode being attached to it as
  its debugger is the likely reason, not proven.

## 2026-12-24 — On phones the site's top bar hides on the way down and comes back on the way up
- **Decision (the user's request):** on the landing page and the Updates page, at 760 px and
  narrower. Wider windows keep the bar pinned (docs/specs/landing-page.md, section 0).
- **Get Ember:** brought back on 2026-12-21 so a way to the steps stays on screen; on phones
  it now goes with the bar. Fine, the user's call: one small scroll up shows it again.
- **How:** each scroll is measured from where the page last turned round, not from the scroll
  event before, so slow scrolls count and a resting thumb does not. A small script, because
  the CSS that can do this was not expected to work in Safari. A file of its own, so the
  Updates page does not load all of `motion.js`.

## 2026-12-24 — The update window is a card in Ember's look; the notch will announce updates
- **Decision:** Sparkle's window no longer shows all the release notes, but a small card: the
  glow, the version, its one-line summary and See all the changes, which opens
  getember.online/updates (the user's ask; first a plain line and link, live the same day).
  **Why:** whoever wants to see the changes goes to the page, which has every version,
  newest first; the plain text left the box empty and the link was blue.
- **How:** in the update feed only (`scripts/update-window.html`), so every installed version
  since 1.0 gets it.
- **Decision:** later, the daily check announces an update in the notch, and Update opens
  that window (docs/specs/auto-updates.md). The notice stays until the user chooses, and has
  no link to the website: following it closed the panel and lost the update (the user).
- **Not chosen:** installing from the notch or from a window of Ember's own. A fault in that
  part could leave people on a version that cannot update itself.

## 2026-12-24 — A waiting update comes before everything but alerts, in a blue of its own
- **Decision (the user, after trying it):** the update notice stays in front of a running
  timer too, not only the song, until one of its three buttons is clicked.
- **Kept over it:** "Time's up", because it rings until it is seen and would ring with
  nothing on the screen to explain it, and the few seconds of a battery or calendar alert.
- **Its colour:** blue (#2E8FFF), without a setting. Not Ember rose (the user), and not the
  timer's orange or the battery's green, yellow and red.

## 2026-12-24 — No automatic installs, and a link to the changes on the update card
- **Decision (the user):** Sparkle's "Automatically download and install updates" goes, also
  for those who had ticked it. **Why:** with it on, an update installs quietly when Ember
  quits and the notice seldom shows; nothing should install without a click.
- **Decision (the user):** the card has See all the changes after all, to the Updates page. It
  was left out earlier the same day because following it lost the update; now the notice
  stays until one of the three choices, so the link cannot lose it.

## 2026-12-24 — Opening the update window does not end the notice
- **Decision (the user, after trying it):** the notice goes only with Install Update, Skip This
  Version or Remind Me Later. Until then it went as soon as Update opened Sparkle's window, so
  closing that window by accident lost the update until the next day.
- **Esc counts as closing,** although it is the shortcut of Remind Me Later in that window: it
  is as easy to press by accident.

## 2026-12-24 — docs/architecture.md stays one file
- **Decision (the user):** no split, although it is almost 500 lines. **Why:** Ember is one
  app with no separately built parts; most of the file is the list of modules, which is
  easier to search in one place.

## 2026-12-24 — Clipboard history (#16): text only, in memory only, asked in the welcome
- **Decision (the user):** rows of what was copied, a click copies it again, with a search
  beside Clear all. Every copy is a plain string: links count as text; pictures, files and
  formatted text are left out for good, not for a later version.
- **Decision (the user):** the list is gone when Ember quits, so nothing copied is ever written
  to disk. It is off until turned on, and the welcome asks.
- **Decision (the user):** its tab sits right of the notch, beside the battery. **Why:** a sixth
  tab on the left would make the panel about 40 pt wider.
- **Not chosen:** pasting straight away on a click, which needs Accessibility and can land in the
  wrong place.
- **Decision:** while the search is in use the pill's window takes the keyboard, and an invisible
  window hands it back. **Why:** macOS returns the keyboard only when a window goes away, and
  hiding the pill for that would flicker.
- **Decision (the user):** the list keeps 50 texts, or 10, 25, 100 or 200 as chosen. Not added:
  emptying it after some time, skipping chosen apps. **Why:** few people would use them.

## 2026-12-24 — A Colour for the Clipboard and Keep awake tabs
- **Decision (the user):** both get the Colour row the Shelf has: the glow colour until another is
  chosen. Keep awake's ring follows it, as the timer's does.

## 2026-12-24 — If macOS asks before Ember reads the clipboard
- **Decision (the user):** it is asked once, when Clipboard is turned on, in the welcome where
  possible; whoever turned it on another way is told in the tab and in Settings. Until Ember is
  allowed in System Settings it reads nothing. **Why:** tried with Apple's preview switch, the
  question came again after Allow Paste, and a refusal would have left an empty tab with no reason.

## 2026-12-25 — The Clipboard tab starts left of the notch
- **Decision (the user, after using it):** last on the left, next to the notch, instead of on the
  right beside the battery (2026-12-24). The panel is then about 41 pt wider while Clipboard is on.

## 2026-12-25 — Whoever updates is asked about the Clipboard once
- **Decision (the user):** the first launch after an update from before 1.2 opens the welcome
  window with the Clipboard page alone. Not the whole welcome, not nothing.
- **Why:** a practice update from 1.1.3 worked, but showed nothing new: Clipboard is off, so it
  has no tab, and only the update window's line named it.

## 2026-12-25 — A new tab always joins the left
- **Decision:** a tab missing from a saved order goes to the end of the left side, next to the
  notch, no longer to the side with more room.
- **Why:** the same practice update put Clipboard on the right, against the standard place, for
  someone whose saved order was the standard one (any move, or Reset to Defaults, saves it).

## 2026-12-25 — A narrower capsule for the song, the timer and an update
- **Decision (the user):** 96 pt wide instead of 120, the same for all three, with the icon 5 pt
  from the left end instead of 10 in a 30 pt menu bar, and 3 pt in a 24 pt one. Alerts and strips keep 200 pt; their icon moves too.
- **Why:** without a notch between them, the icon and the countdown or equalizer stood too far
  apart. The icon keeps one place in the round end, whatever the capsule's height: with 5 pt in
  both, the shorter capsule in the VM still looked off (the user). Measured for every icon in
  both menu bars: none comes nearer than 2 pt to the outline.

## 2026-12-25 — No way to System Settings for the clipboard
- **Decision (the user):** what was built on 2026-12-24 for the case that macOS asks before Ember
  reads the clipboard is taken out. Clipboard is Turn on or Not now, nothing more.
- **Why:** it works without any permission on macOS 14, 15 and 26 (tried), and on 27.2.1 by another
  developer's tests; asking users for permissions they do not need tires them. If macOS starts
  asking, look at it again (docs/specs/clipboard-history.md, Risks).

## 2026-12-25 — The tab icons are 13 pt, always, with no gaps
- **Decision (the user):** the icons at the top of the panel never get smaller than 13 pt (since
  2026-11-16 they were 11 pt where 13 did not fit), and stand side by side. When they do not fit,
  the panel grows. **Why no gaps:** they went up to 6 pt with the room left over, so they changed
  with the width and could differ left and right of the notch. Each icon keeps its own 3 pt on
  each side.
- **What it costs:** little. A 13 pt icon with no gap takes the room of an 11 pt one with 2 pt, so
  the narrowest panel is still 420 pt and the standard one still 460. Fuller rows need up to 6 pt more (six on the left: 503 pt, was 501). The row may come 1 pt
  nearer to the notch, 3 pt instead of 4: that is what lets five tabs on one side fit in 460.
- **The clipboard is cut shorter, not made smaller:** Apple draws it 15.6 pt tall at 13 pt, the
  others 11 to 14, and it hung below them (the user). At 11 pt it was as tall as they are but
  looked small, so 2.5 pt is cut out of its straight sides instead.

## 2026-12-25 — Battery in the panel comes first on its page
- **Decision (the user):** above the alerts, in its own section.

## 2026-12-25 — Clipboard and Keep awake start on the right
- **Decision (the user, as on their own Mac):** right of the notch: Clipboard, Keep awake, the
  battery, the gear. Music, Shelf, Timer and Calendar stay on the left. This replaces "The
  Clipboard tab starts left of the notch" of the same day, and Keep awake's place of 2026-12-16.
- **What follows:** the standard panel stays 460 pt wide with the Clipboard on (503 with six tabs
  on the left). Whoever never moved a tab sees Keep awake move over after the update; a saved
  order stays, and gets the Clipboard on the right.

## 2026-12-25 — Clipboard gets a card on the website
- **Decision (the user agreed; the scene was left to Claude):** a card after File shelf, as every
  main feature has one. The story is the wrong paste: what was copied last comes out, and the text
  that is needed is one click away in the notch.
- **An exception to "demos use the app's defaults":** Clipboard is off until it is turned on, so
  only its own card shows the tab, and the words say where to turn it on.
