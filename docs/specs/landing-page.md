# Design: landing page

Date: 2026-11-12. Status: built 2026-11-12 (light mode; the "Later" list still to come).
Later rounds, each agreed with the user and built: the pill demo opens the panel, with real
songs (2026-11-13); a wider, true-scale Mac screen in the hero (2026-11-13); the "And many
more" card (2026-11-13); dark mode with a sun/moon switch (2026-11-13); the hero's pill
says hello instead of playing a scene (2026-12-03).
This is the one spec for the site: later changes
are made here, and the work for each round is a part of docs/plans/landing-page.md.

## Goal

A one-page website for Ember that shows what it does and sends visitors to the GitHub
repo. Nothing can be downloaded yet, so the main action is starring the repo; a download
button is already in place but switched off until v1 ships.

The site is developed alongside the app without touching it: it lives in its own folder
and deploys on its own.

## Where it lives and how it deploys

- **Folder:** `site/` in this repo, on `main`. Xcode only builds `Ember/`, so the site never
  enters the app; app and site changes go into separate commits.
- **Host:** Vercel, connected to the GitHub repo, with Root Directory set to `site`.
  Every push to `main` deploys, including app-only and docs-only pushes (an identical
  copy of the site; see docs/architecture.md, "Deploying"). Live since 2026-11-14 at
  https://www.getember.online (project `ember`; getember.online forwards to www, and
  https://ember-sigma-two.vercel.app still works).
- **Built with:** plain HTML, CSS and a little JavaScript. No build step, no dependencies.
- **Visitor analytics (2026-12-05):** Vercel Web Analytics, switched on in the Vercel
  dashboard; every page loads `<script defer src="/_vercel/insights/script.js"></script>`
  in its `<head>` (without it nothing is collected). Vercel serves the script, so it is
  missing (a 404) when the site is served locally. The privacy text speaks of the app,
  which has no analytics.
- **GitHub language bar:** `.gitattributes` marks `site/` so its HTML/CSS/JS is not counted;
  the repo keeps showing as a Swift project.

## Reference and what is ours

The page follows the **structure and approach** of the Boring Notch website
(boringnotch.com, studied 2026-11-12): nav with section links and a Download button; a
text-first hero with two buttons, a badge row and a menu-bar visual below; a features
grid; an FAQ that opens per question; a closing "get started" block with the first-launch
steps; motion that reveals sections as you scroll. **Everything else is Ember's own:** the
words, the palette, the pill demo, the look and the motion's character (glow, warmth,
sparks). No text, images, code or assets come from that site, and the site never names it.

## Page sections, top to bottom

0. **Navigation bar:** sized like the reference site's: 76 px tall and up to 1280 px wide
   (wider than the page's 960 px content), pinned to the top; cream, slightly see-through
   and blurred, like macOS menus. Left: the app icon (52 px) and "Ember" (23 px). Links
   16 px, 40 px apart; Download button 40 px tall.
   Middle: links to Features, Privacy, FAQ and Updates (the Updates page, in a new tab;
   added 2026-12-07, hidden for the "coming soon" weeks, back at launch 2026-12-20); on
   hover or keyboard focus the text turns
   clay rose (a touch deeper, `#9A4C44`, 4.8:1) and a short glowing clay rose line grows from the centre beneath it, like the
   pill's edge line. Right: the light/dark switch and **Get Ember**, a small button with no
   icon (it doesn't download) that jumps to Get started and its install steps; the Updates
   page's top bar has the same one, to the landing page's Get started. (It was a Download
   button until 2026-12-20, when the user took it out at launch; brought back as Get Ember
   on 2026-12-21, so a way to the steps stays on screen while scrolling.) Get Ember is
   **clay rose** `#A8524A` with the label in the logo E's warm white `#FFF1E2` (4.8:1),
   like the reference site's one distinct Download colour. At rest it has the pill's
   resting glow, always on: a soft Ember rose light around it and a thin pale-rose line on
   its lower edge, fading out towards the top. On hover it holds the bright peak of its
   blink (see Motion item 9): brighter, a touch more colour and a rose glow, eased in over
   0.25 s, and rises 2 px (not with Reduce Motion); the blinking pauses while hovered.
   Pressing sets it back down and dims it slightly. The
   light/dark switch sits just before it (see Dark mode). A thin line under the bar
   fades in once the page scrolls. At 760 px and narrower the section links are hidden
   (600 until 2026-12-21: with Get Ember back, from 601 to 760 px the links touched the
   switch and Get Ember broke onto two lines); from 961 px down they are 24 px apart, not 40.
   Get Ember never breaks. The brand glow sits on the page background, so it shows through the bar.

   **On phones it makes room** (2026-12-24, the user's request; both pages, at 760 px and
   narrower): scrolling down slides the bar up out of view (0.2 s), scrolling up brings it
   back from anywhere (0.3 s). A scroll counts once it has gone 8 px one way, measured from
   where the page last turned round, so a slow scroll works and a resting thumb does
   nothing. Within 76 px of the top it always shows, and the iPhone's bounce at either end
   changes nothing. It stays while the keyboard is on it; with Reduce Motion it comes and
   goes without the slide; without JavaScript it stays. Section links still land 76 px
   down, so the bar never covers a heading when it comes back. A script and not CSS alone:
   the CSS for it was not expected to work in Safari.
1. **Hero**, text first, then the visual:
   - Headline: **"Every Mac needs a spark."** A warm sheen passes across "spark" every
     few seconds. ("Every notch needs a spark." until 2026-12-21: since 1.1 Ember works on
     any Mac. "A Dynamic Island for your Mac." was tried the same day, with the sheen on
     "Dynamic Island", and dropped by the user. "Spark" was capitalised that day and made
     lowercase again the same day, for search: see "Found in search".) In the code, the
     headline and the line below are one `<h1>`.
   - Below it: "A free, open-source Dynamic Island for your Mac." ("…for your MacBook" until
     2026-12-20: since 1.1 Ember works on every Mac; the page title, the link preview and
     the updates page say "Mac" too, as the feature film's end card does.)
   - Two buttons side by side:
     - **GitHub:** a small piece of the logo: the logo's graphite ground (`#26262A` →
       `#111114`), warm-white text and mark (`#FFF1E2`, about 16:1), a thin pale-rose edge
       and a soft rose glow, always at full graphite with its edge and glow at full
       strength; hover lifts it 2 px (not with Reduce Motion) and brightens the edge and
       glow a little. Until 2026-12-20 it was darker at rest (40% deeper, softer edge and
       glow), brightening on hover; beside the bright Download that made it look smaller,
       though the two are one size, so the user chose the full look always. Chosen so it
       stands apart from the fact chips (it was a see-through ghost button that looked
       like them). Opens the repo in a new tab. (Same in Get started.)
     - **Download for macOS:** clay rose with a warm-white label and the resting glow
       (`button-ember`, as Get Ember; it does not blink). It downloads, as its label says
       (the user's choice, 2026-12-21); Get Ember in the top bar leads to the install steps.
       From 2026-12-20 to 2026-12-21 it read just "Download" and jumped to Get started.
     - Each button is its own width, GitHub the narrower, as in Get started (the user's
       choice, 2026-12-21; from 2026-12-20 they were one width, which broke "Download for
       macOS" onto two lines on phones).
     - **Both Download for macOS buttons** (the hero's and Get started's) get GitHub's
       `Ember.dmg` in the latest release (`releases/latest/download/Ember.dmg`), as the
       README's button, so GitHub counts every download in one number; never a DMG on this
       site. Until launch (2026-12-20) both were outlined and faded, not links, with a
       pulsing "Coming soon" badge.
   - On phones (480 px and narrower) both pairs' second button still reads **"Download
     for macOS"**: both buttons' text and padding shrink with the screen (15 px text at
     420 px, 13 px at 360 px, never below 12 px), and the Get started card slims its
     sides to 16 px, so the two stay side by side from 360 px up (the user found them
     stacked on top of each other). Only on a 320 px phone does the Get started pair wrap.
   - A row of three small badges: "Free & open source", "macOS 14 or later", "Any Mac,
     notch or not", each with a small clay rose icon (code, a laptop, a screen with a
     notch). (This replaces the separate Requirements section. Until 1.1: "macOS 15 or
     later", "MacBooks with a notch".)
   - The visual, well below the badges (120 px) so the glow doesn't sit behind them: the
     pill saying hello (see "The hero's hello") at the top of a MacBook screen. The glow
     behind it breathes slowly, and a few sparks drift up from the notch.
2. **Features** (`#features`): small label "Features", heading **"It glows when it
   matters."**, the line "At rest, Ember is a black pill that blends into the notch. When
   something happens, it glows. Hover, and it opens.", then five cards: Now Playing;
   battery and charging; timers; calendar and reminders; file shelf. Features not yet built carry a "Planned" tag, on its own line under the title. Built today: Now Playing, battery
   and timers (updated to the roadmap 2026-11-12).
   The grid follows the v1 table in `docs/features.md`; when a feature is dropped or
   finished there, the grid changes too (Bluetooth and AirPods removed 2026-11-13, when #8
   was dropped).
   A sixth card, **"And many more"**, fills the grid to 3 × 2 (added 2026-11-13). (A list
   of the other features as chips, "Already in Ember" and "On the way", sat below the grid
   for a day; removed 2026-11-13 at the user's request: the full list lives in
   `docs/features.md`.)
3. **Safe to open. Private by design.** (`#privacy`): text below. Placed after Features,
   where someone who is interested is deciding whether to install. Its three cards sit in a
   row from 861 px, one under another below (2026-12-21: at tablet widths two sat in a row
   with the third alone under them).
4. **FAQ** (`#faq`): small label "FAQ", heading "Questions, answered", six questions that
   open one at a time when clicked (text below).
5. **Get started** (`#download`): a plain cream card with a glow around it (a thin clay
   rose edge, a soft pale-rose light close to the card, fading out through clay rose).
   Centred: heading **"Light up your notch."**, one line, the same two buttons as the hero.
   Below them, **"Light the fuse"**: the three install steps in a row, joined by a fuse line
   (1 Download · 2 Drag to Applications · 3 Open Anyway). Redesigned so it no longer
   matches the reference site's centred note box; the user chose this over a split card
   with the logo. On phones the steps stack and the fuse line is hidden.
   Under the steps, a centred closing line (added 2026-11-14, the user's idea): "Then turn
   on the features you want, give each one the permission it asks for, and enjoy your
   notch." Ember asks for a permission only when a feature that needs one is turned on.
6. **Footer**, one row like the reference site's (stacked and centred at 760 px and
   narrower): left, the app icon (44 px) and "Ember" (back to the top); middle, quiet links that
   darken on hover: GitHub (with its mark, new tab), Send feedback (a new email to
   ember.share.feedback@gmail.com, subject "Ember feedback"; it was Report a bug, to
   GitHub Issues, until 2026-12-07: most visitors have no GitHub account, and the user
   wanted one link for bugs and ideas alike),
   Privacy, FAQ (Updates, in a new tab, between GitHub and Send feedback comes back at
   launch); right, "© 2026 Ember contributors. GPL-3.0 licence." and "Not
   affiliated with Apple.", each kept on one line. On phones the links wrap three and two
   (a 300 px row), never one alone (2026-12-21).

Removed after the user saw them: a "Built in the open" section, and the logo, name and
tagline ("Your notch, glowing.") in the hero; the GitHub icon in the nav.

**Later, not now** (since 2026-12-07 only when the user asks; no reminders):
- **Testimonials**, once real users exist. Never invented quotes.
- **Support / donations** (for example GitHub Sponsors).
- **Live GitHub star count** in the hero, like the reference site's stars counter.

Dropped 2026-12-07 (the user's choice): an interactive Mac view in the hero (hovering the
notch to see what Ember offers, like the reference site). The hero's hello stays.

Not on the page: a changelog (it has a page of its own, "The Updates page"), screenshots, and any mention of other notch projects (see
"Credit" below).

## FAQ text

> **What is Ember?** A free Mac app that turns the notch, or the top of any screen, into a small, living status
> area. At rest it's a black pill that blends in. When something happens, like plugging
> in your charger or a timer running, it glows and shows it. Hover, and it opens into
> controls.
>
> **Which Macs does it work on?** Any Mac with macOS 14 Sonoma or later. On a MacBook with
> a notch, Ember lives around the notch; on a Mac without one and on external monitors, it
> draws its own island in the menu bar.

(Until 1.1 it said: MacBooks with a notch, macOS 15 Sequoia or later; external displays
and Macs without a notch not supported yet.)
>
> **How do I install it?** Download Ember.dmg, drag it into Applications, and
> open it. The first time, macOS asks you to confirm: the three steps under Light up your
> notch show how.

("Ember.dmg" links to the DMG (the link read "here" until 2026-12-21), "Light up your notch" to the section. Until launch, 2026-12-20,
it said Ember wasn't out yet.)
>
> **Does it cost anything?** No. Ember is free and open source under the GPL-3.0 licence:
> no ads, no account, no in-app purchases.
>
> **Will it slow down my Mac or drain the battery?** Barely. Measured on a MacBook Pro,
> Ember uses no CPU at rest or while a song plays in the wings, and about 0.2% with a
> timer running. It only redraws when something changes. (Brought up to date 2026-12-07
> from docs/performance.md; it said it would be measured before the first release.)
>
> **How does it update?** Ember checks getember.online for new versions and asks before
> installing one, which it then downloads from GitHub. Apart from fetching Spotify's song
> covers, that is the only time it goes online.

## Get started text

> **Light up your notch.** Ember is out. Download it free for any Mac with macOS 14 or
> later, then follow the three steps below.
>
> 1. **Download**: Get Ember.dmg with the button above.

(Until launch, 2026-12-20: "Ember is almost ready. Star it on GitHub to follow along, and
download it here the day it ships.", the Download buttons off with a "Coming soon" badge.)
> 2. **Drag to Applications**: Like any Mac app.
> 3. **Open Anyway**: The first time only: macOS stops apps that aren't notarized. In
>    System Settings → Privacy & Security, scroll down and click **Open Anyway**. On macOS
>    14 it says Ember can't be opened: click OK, then do the same.

## Motion

Everything is plain CSS plus one small script; no animation library. With Reduce Motion
on, everything is shown in place without movement, the demo is still, and there are no
sparks. Without JavaScript, all content is visible.

The page is marked for the reveals (`html.js`) by a one-line script in `<head>`, before
anything is drawn, and the mark comes off if `motion.js` fails to load. (It used to be set
by `motion.js` itself: on the live site the scripts arrive a few hundred milliseconds after
the first paint, so on desktop the page was drawn fully visible and nothing animated.)

Section links (Download, Features, FAQ…) scroll to their section but leave the address
without its `#section`, so a reload stays where the visitor is. (On iPhone, a reload after
tapping Download went back to "Light up your notch" every time.) A link that already ends
in a `#section` (shared, or suggested by the browser's history) still opens at that
section, and then the address drops it too, once the page has loaded.

**A reload always opens at the top, on the hero** (`history.scrollRestoration =
'manual'`): the browser doesn't put the visitor back where they were. Asked for by the
user after the address fix alone didn't stop Safari on their iPhone from going back to
"Light up your notch".

**Things happen when the visitor gets there** (2026-12-04, the user's request: sections
were animating before they were reached). Something is *reached* once its top is above
the window's bottom fifth: far enough up to be looked at, not just peeking in at the
bottom edge (it used to be 15% of it on screen, which for a heading was its first few
pixels, so it had finished appearing before the eye got there). Reveals happen then, and
**loops start then**: the hero's glow, sparks and "spark"; the fire on "Light
up your notch."; the fuse (each part marked `data-loops`). A loop
waits at its start until reached, pauses when its part leaves the screen, and carries on
from there when the visitor comes back (the user's choice over starting again). The nav's
Download blink is always on screen and always runs. The hero's hello finishes its round
off screen, then waits and says hello again from the start when the screen is back in
view; the moment card's scene plays only while most (60%) of its Mac screen is in view.

1. **Sections ignite as they appear:** headings and cards rise about 32 px into place once
   reached (0.8 s, slowing gently to a stop; the fade 0.6 s; was 24 px over 0.5 s, made
   smoother at the user's request). Ones that arrive together (the hero on opening, a row
   of cards) come one after another, 100 ms apart, in page order; each card warms with a
   brief ember glow as it settles.
2. **Cards catch the light:** on hover (mouse or trackpad only), a soft rose glow, 39 px
   across (made smaller twice at the user's request: 260 → 130 → 39 px), follows the pointer inside the card.
3. **The hero breathes:** the glow behind the screen slowly brightens and dims (about 6 s
   per breath).
4. **Sparks:** up to 6 tiny rose sparks drift up from the notch and fade out.
5. **"spark" comes alive:** a warm sheen sweeps across it every 3 seconds, a soft rose glow
   around the letters breathes (4 s), and every 3 seconds (was 5, made more frequent at the
   user's request) three tiny rose sparks pop off the top of the "k" and fade. (A one-time flare when the page opened was moved to the
   nav's Download button, at the user's request.)
6. *(The "Coming soon" badge's soft pulse, until launch, 2026-12-20.)*
7. **FAQ answers open smoothly** when clicked (instantly where the browser can't animate
   it).
8. **Light the fuse:** when the steps are reached, a spark appears at step 1 and
   stops there, runs to step 2 (which lights up) and stops again, then runs to step 3,
   which flares bright rose; the line burns from clay rose to pale rose behind it. Each stop swells the
   spark a little. It loops every 6 s: the run takes 3.6 s, everything stays lit until
   5.4 s, then fades back to unlit and the spark starts again (the user asked for it to
   repeat). Without motion, the steps are shown fully lit.
9. **The top bar's Get Ember blinks softly** (on both pages; a Download until 2026-12-20,
   none on the landing page until 2026-12-21): every 4 seconds it brightens and flares with a
   rose glow (to 112% with a 14 px rose glow), then settles, on top of its resting glow.
   It only blinks towards brightness, never darker (the user removed the dim step). Based
   on the flare "spark" once had when the page opened; a fifth of its strength was tried
   first and was too faint.
10. **"Light up your notch." is on fire** (chosen 2026-11-14 from several rounds in the
    visual companion: reveals and calm, steady glows were turned down; the user wanted
    something as lively as "spark" but not the same). The heading always has a soft rose
    glow. Once the heading is reached, the glow breathes (5 s) and 12 small embers
    keep rising from all of the heading, fading (3.4–4.6 s each, at staggered times): 4 px,
    with a rose glow (Ember rose in light mode, pale rose in dark). They fan out like a
    real fire (the user's request): each leans towards its own side as it rises, the
    ones at the edges about 34 px, the middle ones almost straight up, with a small sway
    (2–4 px) that doesn't hide the lean. **Hot spots:** where each ember lifts off, the
    letters under it flash brighter for a moment (a pale light about 0.8em across: pale
    rose in light mode, a paler warm pink in dark), so the embers are born from the text;
    it runs on each ember's own timing, so it adds no rhythm of its own (chosen over
    smouldering letters and a heat wave; a softer version on "Light up" only was tried and
    the user kept the full one). The light falls on the letters only, never the page
    around them: each hot spot is a copy of the heading's text, added by `motion.js` and
    hidden from screen readers, filled only at that spot. Four in
    each third of the heading, all starting near the top of the letters, so the centre
    shows as many as the sides (the user's request: when the centre ones started lower,
    inside the letters, half as many showed there). The middle four are placed from the
    bottom line and the others from the top line, so if the heading wraps to two lines on
    a small phone they rise from both lines, not just from "notch" (also the user's
    request). (A flint strike on "notch" every 5 s, with sparks flying off the "n", was
    built first and removed the same day at the user's request, with more embers instead:
    9 → 14 → 15, then 12 at the user's request.) Without motion: the heading with its soft glow, no embers.

## Safe to open. Private by design.

Text, as agreed:

> **Why macOS warns you the first time.** Ember is free and made independently, so it
> isn't notarized by Apple (that needs a paid developer account). macOS will say it can't
> verify the developer. That's expected, and the steps to open it are under Light up your
> notch. (2026-12-07: it said "under Get started", the section's old name. "Light up your
> notch" links to the section: semibold in the link colour, no quotes, underlined only on
> hover, `.section-link`.)
> Ember's code is public, so anyone can check exactly what it does.
>
> **Why it asks for permissions.** Some features need macOS's permission. Ember asks
> only when you turn on the feature that needs it, during setup or later in Settings. Say
> no, and only that feature stays off. You can change your mind any time in System
> Settings → Privacy & Security. (2026-12-07, the user's choice: which
> features need which permission is left out; the list was one more thing to keep up to
> date, and Ember asks at the moment it matters. The README keeps the full list.)
>
> **What stays on your Mac: everything.** The Ember app has no account, no analytics and
> no tracking. Your music, calendar and files are read on your Mac, shown in the notch,
> and never sent anywhere. The app only goes online to check getember.online for updates,
> to download them from GitHub, and to fetch the cover of the song Spotify is playing.

(2026-12-05: "The Ember app" and "the app", because the site now counts its visits; the
update check reads the appcast on getember.online and the update comes from GitHub.)

- **Every claim must be true of the app.** "Not supported by Apple" is avoided on purpose:
  the warning comes from not being notarized, and permissions are a separate matter. The
  site does not claim Ember "can't access" anything or "stores nothing": it reads what the
  user allows and saves its settings and shelf locally.
- **The permission list names only real features.** Before release, check it against the
  permissions the app actually requests. Today: Automation for Music and Spotify (Now
  Playing); battery and timers need none.
- **These promises bind the app** (logged in `docs/decisions.md`): nothing leaves the Mac
  except the update check and Spotify's cover downloads (Now Playing fetches the cover
  from Spotify's artwork link; Music hands it over directly); each permission belongs to
  a feature the user turns on. Note: Now Playing currently asks for Automation the first
  time it talks to a player, not through onboarding; onboarding (#0) must make the
  "only when you turn on the feature" promise true before release. (Done 2026-11-23: Music
  and Volume & Brightness stay off until onboarding or Settings turns them on.)

## The hero's hello

The hero's visual: the pill on a mock MacBook screen. It opens by itself and says hello,
exactly as on Ember's first launch (docs/specs/onboarding.md, section 1), then closes, in
a loop. Agreed 2026-12-03: the hero says what Ember *is*; each feature gets its own scene
in the feature cards of the redesign, so the hero shows none.

Until 2026-12-03 the hero played a 23 s scene (two songs, the panel skipping between them,
a 25-minute timer set and cancelled, a charger plugged in). The user found it unrealistic
(the panel opened and buttons pressed by themselves, a timer was cancelled seconds after
it was set) and it showed the old panel (tabs in a top row, 620 × 200). The feature
scenes will be rebuilt for the cards, with a pointer doing what a person would.

**Matches the app's defaults** (`Ember/Onboarding/HelloView.swift`, `HelloPath.swift`,
`PillStyle.swift`, `GlowSettings`, `PillTiming`, `AppSettings.panelSize`), drawn at the app's
size, 1 CSS px = 1 point. Rule (the user's, 2026-12-03): every demo on the site shows what
a fresh install shows, so sizes, glow, speeds and layout are the app's default settings,
read from the code; when those defaults change, the site follows.

- **At rest:** 185 × 32 (the notch height macOS reports; `bottomExtension` 0), no flared
  corners, bottom corners 14, a 2 pt edge line wholly outside the black; the resting glow at
  its defaults: strength 75%, spread 6, fade 55%, centred, in Ember rose `#D9776B`.
- **The light** is drawn like the app's `PillLight`: behind the black, the edge line and the
  glow, clear at the top of the shape and full strength `fade` of its height down, so the
  glow never covers the top of the screen.

- **The panel** is the size it has on a fresh install: 460 × 187 (the default width with
  the tabs in the top row, `AppSettings.panelSize`; 502 with the sidebar's 42 until
  2026-12-16). It opens with the app's spring (a slight
  overshoot, damping 0.8) and closes without one (damping 1), at the default speeds; top
  flares 19, bottom corners 24, a 1 pt edge line; the open panel's glow at its defaults:
  strength 80%, spread 10, fade 60%, centred, in Ember rose. The flares lie inside the
  460 (`NotchShape`), so the black body is 422 wide; until 2026-12-04 the site drew them
  outside a 502 body, 38 too wide.
- **"hello"** is the app's own line (`HelloPath`: 23 curves in a 100 × 40 box), 190 × 66,
  a 5 pt round line in a left-to-right gradient of Ember rose `#D9786B`, pink `#ED739E`,
  violet `#A87AF2` and blue `#6B9EFF`.
- **Under it**, 8 apart: "Welcome to Ember" (14 pt medium, white at 65%). The two are
  sit where they do in the app: "hello" 44 pt from the panel's top.
- **No Get Started** (the user's choice, 2026-12-03): the app's button is left out, since in
  a picture it would only invite a click that does nothing; visitors meet it once they
  install Ember. The whole screen is a picture. Its room (4 + 8 + a 28 pt button) is kept
  as padding below: the app centres all three together, so without it the greeting sat
  20 pt lower than in the app and looked stuck to the panel's bottom.

### The loop (8.95 s)

| Time | What happens |
|---|---|
| 0 s | Rest: the pill around the notch with its resting glow |
| 2.0 s | The panel opens; its content sharpens out of a blur (0.3 s, after 0.1 s) |
| 2.3 s | "hello" writes itself, left to right, 2.5 s, ease in and out |
| 4.5 s | "Welcome to Ember" fades in (0.5 s) |
| 8.5 s | The panel closes; its content leaves quickly (0.15 s) |
| 8.95 s | Rest again, and the loop starts over |

The times after opening are the app's (`HelloView.play()`); the hold before closing (3.5 s
after "Welcome to Ember") and the rest before opening are the site's, so it can be read.
The rest is 2 s (2.5 s until 2026-12-21: the user wanted the hello to come sooner).

**Starts when seen:** the loop starts once half of the screen is in view, so on phones,
where the screen begins below the first screenful, it is seen from the start. Off screen
it finishes its round and waits; it says hello again once half the screen is back in view
(2026-12-04).

### The screen

Agreed 2026-11-13 (option A of two shown side by side; B, a whole MacBook drawn at about
60%, was not chosen). On the old 736 px strip the 620-wide open panel filled 84% of the
screen, as if it opened across the whole top of the Mac; on a real 14" MacBook (1512
points wide) the 460-wide welcome panel fills 30%.

- **Up to 1280 px wide**, the nav bar's width, so wider than the page's 960 px text column.
  It sits in its own wide container below the hero's text. At full width the open panel
  fills about 39% of the screen, close to the real 33%.
- **Wallpaper 300 px tall**, so the open panel (187) and its glow fit inside.
- **A menu bar** gives the eye a scale: on the left "Finder File Edit View Go Window Help"
  (Finder in bold), on the right our own Wi-Fi and battery icons and a clock. No Apple
  logo: it is Apple's trademark, and the site uses none of Apple's assets. The open panel
  covers the menus near the notch, as on a real Mac.
- **The clock shows the visitor's real time**, in their own format (for example
  "Fri 13 Nov 14:52" or "Fri Nov 13 2:52 PM"), and keeps up with it.
- **The notch** is in the menu bar's middle; the pill sits around it as in the app. The
  brand glow and sparks behind the screen are centred on the notch.
- **Look:** black bezel, neutral graphite wallpaper (`#232326` → `#141416`), shadow. The
  wallpaper was warm orange-brown until 2026-11-14; the user chose neutral so the only
  colour on the screen is Ember's own glow (four warmth levels were compared side by side).
- **Computers:** the strip of the screen (1280 × 312: bezel, menu bar, pill, panel) is
  drawn and scaled down together to fit, so the panel keeps its true share of the width
  (about 40%), as on a real MacBook. At a 1024 px window it is drawn at about 77%; at 800 px
  about 60%.
- **Phones: zoomed in on the notch.** The same drawing, but never so small that the open
  panel is under 230 px wide (`site/screen-scale.js`): about 46%, so the panel is 64% of
  a 390 px iPhone's screen (58% at 430, 80% at 320), with wallpaper and glow on both sides;
  "hello" is about 87 px wide and "Welcome to Ember" about 6 px tall. The sides are
  cropped, so the menus and the clock are hidden (the bar stays), and the black bezel is
  drawn again down both sides (asked by the user), as thick as its top edge and with the
  same rounded corners. The zoom takes over
  smoothly below about 590 px wide, where the whole strip's panel would be under 230 px.
- History, all 2026-12-03 at the user's looks: below 800 px the screen was a close-up at
  1:1 with the panel scaled to fill it (~90%: "should open like on an actual screen"); a
  taller whole-screen view, then the same strip as computers, smaller (40% of a 358 px box:
  "looks very small"), were tried and dropped for the zoom.
- **Above the fold on a MacBook:** the hero's top padding is 24 px (was 72) and the screen
  sits 96 px below the fact chips (was 120), so in a browser window on a 14" MacBook
  (about 1512 × 785 of page) the open panel and its glow are in view without scrolling:
  measured, the glow ends at 767 px. Most visitors will be on 13–14" MacBooks.
- **Phones (up to 480 px):** the screen sits 56 px below the fact chips (96 left a gap as
  tall as the screen), and the chips shrink a little (text 12–14 px) so the first two share
  a line and the third sits centred below, from 360 px up. At 320 px all three stack.

### Edge cases

- **Reduce Motion:** nothing moves: the panel is open, with "hello" written and "Welcome
  to Ember" shown (as the app does with Reduce Motion). The screen still
  scales to fit, and the clock still shows the time.
- **Without JavaScript:** the pill rests. The screen is not scaled: it shows its middle at
  1:1, cut off at the sides on narrower windows.
- **Screen readers:** the mock screen is an image (`role="img"`) labelled "The top of a
  MacBook screen: Ember's panel opens from the notch and says hello".

### Not now

Clicking or hovering the screen (the interactive Mac view, dropped 2026-12-07); a
pointer in the hero.

## Redesign after v1 (idea agreed 2026-11-16, not designed in detail)

Inspired by the layout of getcanopy.pro (its "Good to know" and "The highlights"
sections); the words and visuals stay our own. Kept as an idea: once v1 of the app is
done, **every demo is rebuilt from scratch** to match the real app. The current demo's
animations were judged not true enough to it.

- **Hero:** changed 2026-12-03: the Mac screen stays, and the pill says hello (built
  before the rest of the redesign; see "The hero's hello"). Direction A (no Mac screen, the
  pill hanging at the top of the hero playing live activities) was mocked up and dropped:
  any scene shows a feature, and the cards below show each one. The headline and the
  "Dynamic Island for your MacBook" line (now "…for your Mac") stay, so the hero says what Ember is at once. Under the buttons, **Good to know**:
  three short facts with bold lead-ins (first draft: Free and open source · Made for the
  notch · macOS 15 or later), replacing the fact chips. **Tried 2026-12-07 and kept for
  later** (the user did not like it in the hero; the chips stay): four facts in a row
  under the buttons, two by two on phones, each a small clay rose icon (code, a lock, the
  notch, a low battery; 20 px) over a bold lead-in and one line in 14.5 px: "**Free and
  open source.** No ads, no account, no catch." · "**Private.** Nothing leaves your Mac." ·
  "**Made for the notch.** MacBooks with a notch, macOS 15 or later." · "**Light on
  battery.** Almost no power at rest." What it cost: the screen moved down about 75 px on
  a 1440 × 900 laptop (120 on phones), and "Free and open source" repeats the line above
  it. Canopy shows its Good to know as a section of its own after the hero, with a heading;
  that placement was not tried.
- **Highlights:** the main features, each with a title, one sentence and its own live
  demo, replacing the features grid and the big screen demo.
- **Words:** every word of the redesign comes from docs/specs/content.md (draft): who we
  write for, the three beats, the moment cards and "Make it yours".
- **Explore everything Ember does:** a button under the highlights that opens the full
  list, the main features included, grouped, with what is on the way marked. Built
  2026-12-07: see "Everything Ember does" under the moment cards.
- Mockups from the discussion are kept locally in `.superpowers/mockups/hero/` (not
  committed). The useful lesson from them: the pill must follow the app's current
  `PillStyle` and `NotchGeometry` (no flare at rest, 32 px tall, no overshoot when it
  settles, the edge line wholly outside the black).
- **Last step of the rework (agreed 2026-11-23): the download.** The Download button links
  to the latest DMG on GitHub Releases,
  https://github.com/shajiyev/Ember_Dynamic_Island/releases/latest/download/Ember.dmg (the
  README's button links to the same file, so GitHub counts every download in one number;
  the DMG is never hosted on the site), the page says
  which version it is, and the out-of-date bits listed in the
  roadmap are gone (Calendar and the shelf "Planned", no Volume & Brightness card, the
  permissions card without Accessibility). Ember 1.0 itself is released before the
  rework, through GitHub Releases only; the appcast is already on the site.

## The moment cards (from 2026-12-04, being built)

The redesign's features section (words: docs/specs/content.md, "Moment cards"). It takes
the place of the features grid ("It glows when it matters."). Each card goes live on `main`
as soon as it is built (the user's choice, 2026-12-04: the site is not shared with anyone
yet, so an unfinished section costs nothing).

### Layout (Canopy's highlights, layout A)

- Heading "What your notch can do." One big card at a time: the words on the left (the
  feature's name small, the moment as a bold lead-in, one sentence), a whole Mac screen on
  the right. Under the card, dots (the current one a bar that fills as its scene plays) and
  a pause button. The next card peeks in from the right. A scene plays only while 60% of
  its Mac screen is on screen (on phones the words come first), and pauses otherwise. Until
  it first plays, the card shows the scene's first moment (the pill at rest); the still
  drawn in `index.html` (the scene's end) is only for Reduce Motion and no JavaScript.
  (Showing the still until then made the scene start with the new song's name, then jump
  back to rest: found by the user 2026-12-04.)
- **Switching cards (built 2026-12-04 with the second card):** the cards sit in a row that
  scrolls sideways and snaps to each card: a swipe on phones, the trackpad, or the dots.
  Each card is 64 px narrower than the row (28 on phones), so the next one peeks in at the
  right; clicking it goes there. A scene plays from its start once its card is current
  (60% of it in the row's view); at its end the row slides to the next card, after the
  last back to the first. A slide sent by a dot, a click or a scene's end passes the cards
  between without playing them. The dots are buttons, one per card, the current one a bar
  that fills; pause holds the scene and the switching. A card out of view goes back to
  its first moment. With the last card in view, a sliver of the one before shows at the
  left. Reduce Motion: no scene plays and no row slides by itself, but the row still
  scrolls (and the peek still jumps there); without JavaScript, the same, with no dots.
- **The timeline (built 2026-12-04, asked by the user):** the current card's bar can be
  dragged to any second of its scene. Once a mouse comes onto the current bar, until it
  leaves the dots' box (2026-12-06, the user's request: hovering another dot no longer
  grows it, but once grown, moving to another dot or between them keeps it held), focused
  from the keyboard, or pressed by a finger, it grows from 52 × 8 to 160 × 14 with a round handle where the scene is;
  each dot is a button 28 tall, pressable 8 px either side of the dot (24 wide, the
  dots 16 apart: the 24 px a finger needs, 2026-12-21), so it is easy to press. Dragging shows that moment as it
  stands: the scene goes back to its start and every step up to then is applied at once,
  with the screen's animations held (`.is-scrubbing`); a step's own animation shows from
  before or after it, not between. Letting go plays on from there (or stays, if paused).
  The arrow keys move a second, Home and End to the start and the last moment; screen
  readers hear a slider ("12 of 22 seconds"). A drag never reaches the very end, which
  would move on to the next card. Dragging the bar never swipes the cards.
- **The screen:** a 14" MacBook Pro's, 1512 × 982 points, drawn at that size and scaled to
  the card; the menu bar as in the hero (32 tall, Finder's menus, Wi-Fi, battery, the
  visitor's time). Wallpaper **B, Soft waves** (chosen 2026-12-04 over plain graphite,
  "too empty", Ember dusk and Night hills): three layered graphite curves with faint light
  edges, so the glow stays the only colour.
- **Phones (up to 700 px):** the words above the screen; the screen box is 4:3 and zooms in
  on the notch as in the hero, so the open panel is at least 230 px wide.
- **Only with the words above it (up to 900 px) may the screen zoom** (`screenScale`'s
  `zooms`, read from the same breakpoint in mac-stage.js). With the words beside it the
  whole screen always shows, however small: from 1024 to about 1300 px windows it used to
  zoom like a phone (the screen box under 693 px), the menu bar cut off. Chosen by the user
  2026-12-05 over stacking the words earlier or keeping the zoom. At 1280 it looks almost
  as at 1440; at 901 px, just before the words stack, the screen is at 0.29 (the panel
  about 145 px).
- Every scene is a person using the real app at **its defaults** (memory rule, 2026-12-03):
  sizes, glows, timing and layout are read from the code, as below. A pointer, drawn 1.4×
  its real 17 × 25 so it can be followed, does what a person would.
- **The pointer's waits are short** (halved 2026-12-06, the user's request: the cards felt
  slow): about 0.1 s from arriving to clicking, 0.3-0.75 s between one thing and the next,
  0.6-1.5 s for a result to be seen (a heads-up, the wings, a black screen's after), and
  0.65-0.9 s still before the curtain. Its moves, the app's own times (open and close
  delays, a heads-up's 6 s, a reminder's 1 s) and the drawn effects (dims, the key, the
  black screen, the curtain) keep their pace. The six cards went from about 104 s to 75 s (Glow's
  second opening included).
- **Each card's pointer ends in a place of its own** (2026-12-06, the user's requests): it
  moves at the end only to leave the open panel, and never back to its starting corner,
  for variety. Glow: on the Resting glow's note in Settings (found where it is, as the
  window is laid out apart on phones; not on a control). Music: up and left of the middle
  (560, 270). File shelf: in the draft. Timer: on the essay. Calendar: down and right
  (880, 410). Keep awake: above and right of the export window (1030, 200); its
  first leave, after the 1 h click, goes beside the window's left side (480, 300), not
  to the starting corner either. Points are in
  the screen's 1512 and inside what a phone shows (`site/tests/pointer-ends.test.mjs`).
  The next scene starts its pointer from its corner behind the curtain.

### The Glow card

First of the cards (the user's choice, 2026-12-04). Words (docs/specs/content.md): "Light it
your way." The scene (12.1 s, then the next card), at the app's defaults:

| s | What happens | From the app |
|---|---|---|
| 0 | The pill rests with its Ember rose glow. Ember's Settings is open on **Glow**: Glow on, Ember rose ringed, the resting glow's Strength 75%. The menu bar shows Ember's menus. | `PillStyle.glowColor`, `GlowSettings` (75%); `GlowPage`; Ember is a regular app while Settings is open (`showInFront`) |
| 0.6 → 1.55 | The pointer clicks **Blue**: the ring moves, the glow turns blue. | `GlowColors.presets` (`#5AA9F0`); the glow's colour animates with the pill (`PillView`) |
| 2.1 → 2.85 | It clicks **White** (`#F2F2F2`). | (The user chose Blue, then White; Mint at first, changed 2026-12-04.) |
| 3.4 → 5.15 | It drags Strength from 75% to 100%: the knob and number move in 5% steps, the glow brightens with them. | `StrengthRow`: 10-100%, step 0.05 |
| 5.65 → 6.7 | It clicks **Ember's icon** in the menu bar; Ember's menu opens. On phones the view first pans to the menu bar's right end. | `PillMenu`; the icon is `MenuBarIcon` |
| 6.95 → 7.65 | It unchecks **Glow** in the menu's Glow section: the menu closes, the glow fades out, the notch is plain black; in Settings the switch turns off, the rest greys out and the page's glow fades away. On phones the view pans back. | `settings.glowOn`; Glow's switches in the menu since 2026-12-03 |
| 8.15 → 9.15 | The pointer goes to the notch; the panel opens on **Music** with nothing played yet: "Nothing playing" (14 medium, 60%) over Open Music and Open Spotify, and no glow or edge line around it. Added 2026-12-06 at the user's request: the open panel without a glow. | Music is the tab at launch (`PanelSelection`); `NowPlayingPanelView.nothingPlaying`; Glow off, nothing glows, the edge line included (`PillView`: its opacity is the glow's) |
| 10.35 → 10.85 | The pointer leaves to the Resting glow's note in Settings; the panel closes to rest. | Close delay 0.2 |
| 11.5 → 12.1 | Fade to black; the next card. | |

- **Agreed, then changed while building:** the scene first closed Settings before the menu.
  On phones the window's close button sits just outside the zoomed view, and the menu
  works with Settings open, so the window stays, and its page shows Glow going off too.
- **Settings** (`SettingsView`, `GlowPage`, `GlowColorRow`, `StrengthRow`): 700 × 500, a
  210 sidebar (Search; General, Displays, Glow; Tabs: Music, Timer, Calendar, Shelf, Keep
  Awake; System: Battery, Volume & Brightness, Permissions, each with its icon square in its
  Dusk colour, Glow's row tinted Ember rose; Displays, with the app's 1.1 page, added
  2026-12-18: a monitor icon, `#icon-display`, on its slate `#6E8CA6`), then the page's header (the 44 rose tile, **Glow**
  and its line "The soft light around the notch when something is happening."), with the
  chosen glow colour glowing from the page's top (rose, then blue, then white, following
  the picks; blue without JavaScript), switches and sliders in the glow colour too (blue,
  then Ember rose again for White, as `GlowColors.controlTint` does; the Settings redesign,
  2026-12-10, docs/specs/settings.md "The look"), and the page as a grouped form: Glow and Glow colour (six 18 circles 8 apart, the chosen one
  ringed, then Custom), then each glow's section with its footer, as in the app: Resting
  glow (75%, 6 pt, 55%), Live activity glow (70%, 6 pt, 55%), Open panel glow (80%, 10 pt,
  60%), then Reset to Defaults; 160-wide sliders, the value after. The page goes on past the
  window's bottom, where it would scroll (the whole page asked for by the user, 2026-12-04;
  at first it stopped after the resting glow). Drawn in the dark look at x 396-1096, y 60-560.
  Zoomed in on a phone, it is scaled to fill the view across with 16 of room each side
  (`--shown`, the points the box shows, set by `mac-stage.js`), so the whole window shows
  (the user's request, 2026-12-04; at first it was cut at the sides).
- **Ember's menu** (`PillMenu`): Features (Music, Timer, Calendar, Shelf, Battery alerts,
  Volume, Brightness), Glow (Glow, Resting glow, Live activity glow, Open panel glow), Keep
  awake ›, Settings… ⌘, Check for Updates…, Share Feedback…, Quit Ember; everything ticked
  (every switch is on by default).
- **Phones:** the screen is zoomed on the notch; for the menu the view pans to the menu bar's
  right end (0.8 s) and back (`mac-stage.js`, `pan`); while panned the menu bar shows.
- **Reduce Motion / no JavaScript:** the glow blue, with Blue chosen in Settings.

### The Music card

Words: **Music** · "See what's playing at a glance." The song sits by the notch in its
cover's colour, and the next one's name drops down as it starts. Open it to jump to any
second.

**Gotcha, the glow's fade:** in the cards the glow's colour, strength and spread fade as
registered custom properties (`@property` in `cards.css`), so the light's own fades of its
shadow and glow (styles.css, for the hero) are turned off there; both at once could chase
each other and, in Safari, keep the rest's rose mixed into the panel's glow for longer
(seen by the user on an iPhone, 2026-12-04).

The scene (15.2 s, then again):

| s | What happens | From the app |
|---|---|---|
| 0 | At rest, Ember rose. "Ultraviolence" is paused in the player, so no wings. | Wings only while a song plays (`NowPlayingModel`) |
| 0.7 → 1.6 | The pointer goes to the notch. | |
| 1.7 | The panel opens on Music, glowing soft white. | Open delay 0.1 (`PillTiming`); Music at launch (`PanelSelection`); a cover with no colour glows white 0.9 (`CoverColor`); the glow turns from the rest's rose to white with the opening spring (`PillView`, its `.animation` on the glow), 0.45 s here |
| 2.3 → 3.3 | The pointer clicks play: the button turns to pause, the time counts. | |
| 3.8 → 4.3 | The pointer leaves; the panel closes onto the wings, which come in from its edges. | Close delay 0.2; `PillStyle.wingsFromPanel` |
| 5.8 → 6.25 | The F9 key (▶▶) rises at the bottom of the screen and is pressed. | Drawn, not the app's: a key press can't be seen |
| 6.6 | "Empire State Of Mind" plays: cover, bars and glow red; the pill grows 44 to show its name and artist. | Read 0.3 after the player's notices settle (`NowPlayingModel.settleDelay`); `SongStrip`, on by default, 2.5 s; red `#FF4951` from `CoverColor` on the real cover |
| 9.1 | The name goes back up. | |
| 9.48 → 10.48 | The pointer goes to the notch again; the panel opens on Music, glowing red. | The tab of what the wings show (`PanelSelection.openingTab`) |
| 11.08 → 12.08 | The pointer clicks forward 10, 10⟳ (white under the pointer): the time jumps 10 s. | On by default since 2026-12-04 (`MusicButtonRow.standard`); `NowPlayingLook.jumpTarget` |
| 12.7 → 13.2 | The pointer leaves; the panel closes onto the red wings. | |
| 14.6 → 15.2 | The live activity stays; a short fade to black, and again. | |

- **The pill** (`NotchGeometry`, `PillStyle`, `GlowSettings`): rest 185 × 32, no flare,
  bottom corners 14, a 2 pt line, Ember rose 75% / 6 / fade 55%. Wings 281 wide (48 a
  side), flares 6, the song's colour 70% / 6 / 55%: the cover 20 (corners 5) and the
  equalizer (4 bars 2.5 × 12, bouncing from 4, `EqualizerView`), each in its 42-wide wing.
  Open 460 × 187, flares 19, bottom 24, the song's colour 80% / 10 / 60%. The flares lie
  inside those widths. Springs: response 0.38, opening damping 0.8, all else 1.
- **The panel** (`PanelView`, the tabs in the top row, the default since 2026-12-16): the
  tabs left of the notch, 24 from the left, in the 32 pt top row, each 22
  wide with a 13 pt icon (`PanelTabLook`; 20 and 11 until 2026-12-25), side by side
  (`TopRowLayout`): Music (chosen, white at 15%), Shelf, Timer, Calendar; on the right Keep awake
  (left until 2026-12-25), the battery (34) and the gear (22), 4 apart, 24 from the right. The content from 32 in to 32 from the right
  (`PanelLayout.contentInset`). Until 2026-12-16 the sidebar: a rail 24 from the left with
  large tabs, "MUSIC" beside it, the content from 74 in.
  Style A (`NowPlayingPanelView`): a 96 cover (corners 12), 18 apart from the title (15
  semibold), artist (13, 60%), the bar (10 pt times at 50%, a 4 pt track `#4D4D4D`) and
  the standard row (an empty place, ⟲10, previous, play/pause on a 32 white circle, next,
  10⟳, an empty place), 7 above the middle.
- **Not the app's:** the player's icon after the title is left out (the site uses none of
  Apple's or Spotify's); the tab and button icons are drawn like Apple's symbols; the
  covers are blurred (as before, 2026-11-14), though the glow is the real cover's; the F9
  key.
- **Reduce Motion / no JavaScript:** the scene's key moment, still: the wings in red with
  the new song's name below.

### The File shelf card

Words (docs/specs/content.md): "Group project files, one drop away." The scene (12.5 s,
then the next card), at the app's defaults, read from the code. One window at a time
(2026-12-06, the user's request): with Finder and the draft side by side the files could
go straight into the email, and the shelf had no reason; so Finder is closed once its
files are on the shelf, and only then does the email open.

| s | What happens | From the app |
|---|---|---|
| 0 | The pill at rest. Only a Finder window, "Group project", under the notch: Essay.pdf, Slides.key and Chart.png; Finder's menus. | Rest glow, Ember rose |
| 0.6 → 2.2 | The pointer draws a selection box over the three files; each highlights as the box reaches it. | (macOS) |
| 2.35 → 3.95 | It takes Slides.key and drags the three to the notch: the files stacked under it with macOS's red "3". | (macOS) |
| 3.95 | The panel opens **at once** on **Shelf**, the shelf lit. | A file drag opens it whatever the hover delay (`PillState.fileDragEntered`) and shows Shelf (`PanelSelection.holdShelfForDrag`); the area under the files lights (`ShelfDropTarget`: the pointer is right of AirDrop's fifth) |
| 4.7 | Dropped: the three files in a row, in the order dragged; the count, 3, and Clear all appear. | `ShelfList.add` keeps a drop's order in front |
| 5.2 → 5.75 | The pointer goes to Finder's red close button; 0.2 after it leaves the panel, it closes. | Close delay 0.2 (`PillTiming`) |
| 6.0 | It clicks it: Finder fades away (0.2 s). The files are only on the shelf now. | (macOS) |
| 6.5 | A new Mail message opens (fades in) in the middle: to Group project, subject "Our slides", "Here are our slides for Friday."; the menu bar shows Mail's menus. | (Mail) |
| 7.1 → 8.1 | Back to the notch: the panel opens 0.1 later, on Shelf again. | Open delay 0.1; Shelf held 5 s after a drop (`shelfCooldown`, default 5): 8.1 < 4.7 + 5 |
| 9.1 | On Slides.key: × in its top-right corner. | `ShelfItemView` under the pointer |
| 9.4 → 9.95 | It drags Slides.key down to the message; 0.2 after the file leaves the panel, it closes. | The drag leaving starts the close delay (`PillState.fileDragExited`) |
| 10.7 | Let go in the message: it attaches. | (Mail) |
| 11.9 → 12.5 | The pointer stays in the message; fade to black; the next card. | |

- **The Shelf tab** (`ShelfPanelView`, `ShelfDropFrame`): the panel with Shelf chosen;
  below the top row, 32 in to 32 from the right (`PanelLayout.contentInset`), 12 from top and bottom: AirDrop on a fifth of
  the width after the 12 gap (`ShelfLook.airDropShare`), then the shelf. Dashed frames,
  corners 14, 1.5 wide: AirDrop's blue `#0A84FF` at 60% (its symbol 22 and "AirDrop" 12
  medium at 70%; 6 in from its top left the receiving mode, `AirDropModeButton`: a 20 circle
  of white at 10% with two people, Contacts Only, macOS's default), the shelf's white at 35% (empty: the tray 22 and "Drop files here to keep
  them handy"). Lit: a solid line and a 12% fill in the shelf's colour, Ember rose (the
  Shelf's Colour starts empty: the pill's own). Files: 44 previews over their names (10 pt,
  85%), 60 wide, 10 apart from the left; Clear all (10 pt on white 10%, 20 tall) 6 in
  from the top right, and 8 left of it how many files there are (`PanelCount`: 10 pt, white
  50%; since 2026-12-24); under the pointer, 16 round buttons (white 35%) on the corners. The
  open panel glows Ember rose (80% / 10).
- **The windows:** Finder and Mail drawn in macOS's dark style (traffic lights, a 38 bar),
  one at a time, each centred under the notch. Made bigger once they showed one at a time
  (2026-12-06, the user's request): 1.12× where a phone zooms in (from y 206; as big as
  Mail can be and still show whole under the open panel) and 1.8× with the whole screen in
  view (was 1.4×, 2026-12-04), Mail a little taller there for the attachment. The previews are drawn: a
  page of text, a slide, a bar chart. No app icons. The menu bar shows the front app's
  menus: Finder's, then Mail's once its message opens.
- **Reduce Motion / no JavaScript:** the panel open on Shelf with the three files above
  the waiting message (Finder already closed), Mail's menus.

### The Clipboard card (2026-12-25, for 1.2)

After File shelf, as in the app (Shelf, then Clipboard). Every main feature has a card
(docs/specs/content.md), and this was the only tab without one. The user agreed to the story
and left the rest to Claude.

Words: "Copied something else? The first one's still here." The story is the wrong paste, which
everyone knows: what you copied last comes out, not what you need. Considered: copying three
texts and pasting each (longer, harder to follow) and a search (mostly watching someone type).

At the app's defaults, but for one: Clipboard is off until it is turned on, so only this card
shows its tab, and the words say where to turn it on. The scene (10.9 s, then the next card):

| s | What happens | From the app |
|---|---|---|
| 0 | A chat with Maya: "Dinner on Saturday?", "Yes! What's the address?"; an empty field. The pill at rest. | Rest glow, Ember rose |
| 0.9 → 1.35 | The keys ⌘ V, pressed at 1.2: "eggs, milk, coffee" lands in the field, the text copied last. | (macOS) |
| 2.5 → 3.3 | ⌘ Z, pressed at 2.8: the field is empty again. | (macOS) |
| 3.3 → 4.2 | The pointer goes to the notch; the panel opens 0.1 later, on Clipboard (the tab used last). | Open delay 0.1 |
| 5.2 → 5.8 | To the third row, "14 Garden Street, 2nd floor": brighter under the pointer, with ×. | `ClipboardRow` |
| 5.9 | A click: ✓ in place of ×. The row stays where it is. | ✓ for 1.2 s (`ClipboardModel.copy`); it moves up the next time the panel opens |
| 6.65 → 7.45 | The pointer leaves; the panel closes 0.2 after. | Close delay 0.2 |
| 7.35 → 7.8 | ⌘ V, pressed at 7.65: the address lands in the field. | The keyboard never left the chat |
| 8.55 → 9.35 | return, pressed at 8.85: the address is sent, a blue bubble. | (macOS) |
| 10.25 → 10.85 | Fade to black; the next card. | |

- **The Clipboard tab** (`ClipboardPanelView`): 32 in to 32 from the right, 10 below the top row.
  The search (24 tall, white 10%, the magnifier at 50%, "Search" 12), 10 apart from the count (12;
  `PanelCount`) and Clear all (`PanelTextButton`). 8 below, the rows, 5 apart: 28 tall, corners 8,
  white 7% (14% under the pointer), the text symbol (10, 45%), the text (12, 90%) 9 after it, × or
  ✓ in the last 28. Three and a half show; the fourth is cut by the panel's end, as in the app.
- **The top row:** Clipboard (chosen) and Keep awake side by side on the right, then the battery
  and the gear. The clipboard icon is as tall as the others, as in the app.
- **The chat** is a plain dark window like the others: no app icon, Messages' menus in the menu
  bar. 1.8× with the whole screen in view; on a phone as big as fits under the open panel (1.12× at
  390 px), so it always ends inside the view: its field is where the pasted text lands.
- **The keys** (`.mac-keys`) look like the Music card's, drawn over the screen: two caps, or one
  wide one for return. Under the chat; on a phone the chat fills the view's end (they covered its
  field), so they show above it, under the closed pill.
- **The pointer** starts above the chat's corner and ends right of Maya's line, at a
  place in the window (`chat-side`), so it covers no text at any size.
- **Reduce Motion / no JavaScript:** the panel open on Clipboard with the address just copied, the
  chat waiting below.
- **Key files:** `site/clipboard-scene.js`, `site/clipboard-card.js`, the card in
  `site/index.html`, "The Clipboard card" in `site/cards.css`.
- **Tests:** `site/tests/clipboard-scene.test.mjs`; `site/tests/cards-page.test.mjs` (a dot for each
  card, the Glow card's Settings and menu list the app's pages).

- **Eight dots on a phone:** the dots' bar and pause fit from 320 px up. The current bar grows only
  as far as there is room, and while it is dragged the other dots move together. (With seven it
  already stuck out by 3 px at 390 px.)

With it: the Glow card's Settings sidebar and Ember's menu list Clipboard, as the app does since
1.2 (in the menu without a tick: it is off by default); "What stays on your Mac" names copied text.

### The Timer card

Words (docs/specs/content.md): "Work in sprints." (the user's change before committing
the card, 2026-12-05; first "Study in 25-minute sprints."). Agreed with the user on
2026-12-05: 25 minutes are skipped with "25 minutes later" (the timer never runs faster
than it does), an essay is the person's work, and a song plays throughout (snowfall,
Øneheart, chosen by the user after seeing the first version). Time's up is as in the app,
only silent: drawn sound rings were tried and taken out at the user's request. The scene
(15.3 s, then the next card), at the app's defaults:

| s | What happens | From the app |
|---|---|---|
| 0 | snowfall plays: its wings (the cover, the bars) in blue `#58B5F9`. A TextEdit window, "Essay": "The Industrial Revolution" and two lines. | The song's colour, read from the app's wings in the user's screenshot |
| 0.6 → 1.6 | The pointer goes to the notch; the panel opens on **Music**: snowfall playing from 0:15 of 2:04, glowing blue. | Open delay 0.1; the tab of what the wings show (`openingTab`) |
| 2.0 → 2.7 | It clicks the **Timer** tab (the top row's third): `0:00:00`, Reset and Start dimmed; the glow turns orange. | Timer always glows the timer's orange `#FF7A1E` |
| 3.1 → 3.8 | It clicks **25m**: `0:25:00`, Reset and Start lit. | `TimerLook.presetMinutes` 5, 25, 45 |
| 4.1 → 4.8 | It clicks **Start**: the ring moves to the middle with `25:00` in it, "Set 25 min" on its left, "Ends at" (the visitor's time + 25 minutes) on its right; ✕, pause, +1. | Style A, the default (`CompactTimerView`) |
| 5.3 → 5.8 | The pointer goes to the essay; the panel closes onto the orange wings: the timer symbol, the time left ticking. | Close delay 0.2; `TimerLook.running`; with a song too, the last tab used comes first (`LastingChoice`, default `lastTab`): Timer |
| 7.15 → 8.55 | The screen dims with **"25 minutes later"**: behind it the essay grows to a page and the menu bar's clock moves on as far as the timer does. | Drawn, not the app's |
| 8.55 → 10.55 | `0:02`, `0:01`. | |
| 10.55 | **Time's up**: the amber bell and `0:00`, the amber glow. No sound on the site. | `TimerLook.timesUp` `#FFA826`; Time's up always wins the wings (`endsWhenSeen`) |
| 11.85 → 12.85 | The pointer goes to the pill; the panel opens from the wings on **Timer**, back at `0:25:00`. | Hovering counts as seen; the panel opens on the alert's tab (`alertTab`); setup keeps the last time set |
| 13.55 → 14.05 | The pointer leaves; the panel closes to rest, rose: the song ended during the 25 minutes and the timer is done. | Nothing lasting to show (`LastingChoice`) |
| 14.7 → 15.3 | Fade to black; the next card. | |

- **Style A** (`CompactTimerView`, the default since the layouts went, 2026-11-27): first
  described to the user as the ring beside (Style B), changed while building to the app's
  default. In the 74-in, 32-from-right box below the top row: stopped, the 96 ring tile on
  the left (white 8%, corners 12, a 6 pt ring `#4D4D4D`, the timer symbol 24 in orange),
  the time in the middle (30 pt medium digits, each unit 40 wide between 16-tall chevrons
  at 70%, the colons at 50%), the presets on the right (48 × 24 chips, 6 apart, white 10%,
  12 medium at 85%, centred in a 96 column). Running: the ring in the middle with the time
  left (17 semibold), "Set" over "25 min" and "Ends at" over the time (12 at 55% over 15
  medium) centred in each side. The controls 16 above the bottom, 26 apart: Reset or ✕
  (17, 70%; 30% dimmed), the stopwatch (the white 32 circle with crown and side button,
  drawn 0.8×; 30% dimmed), +1 (14 semibold).
- **The wings** (`ActivityWings`): the symbol 13 semibold in the timer's colour in the left
  wing, the text 11 semibold white in the right (12 until 2026-12-12); glow the activity's colour at 70% / 6.
- **The essay:** a TextEdit window drawn like Finder and Mail (no app icon), x 506-1006, y
  200-468 where the phones' zoom shows it (tall enough for the grown essay); with the whole
  screen in view 1.4× and centred. The menu bar reads TextEdit's menus.
- **The song:** snowfall's cover is cropped from the user's screenshot and blurred like the
  others (`site/assets/covers/snowfall.jpg`). Its played time is only seen before the skip;
  2:04 long, it is over by the end, so the scene ends at rest (at first the song's wings
  came back; changed by the user, 2026-12-05). The player's icon is left out, as on the
  Music card.
- **Gotcha, two sets of wings:** the song's and the timer's are both drawn, the one not
  shown only faded out (`data-wings` on the pill). Hidden with `display: none`, the
  timer's wings had no starting point when the panel closed onto them, so they popped in
  instead of coming in from the panel's edges (seen by the user, 2026-12-05).
- **"25 minutes later":** over the screen (not on the stage, so it reads the same at every
  zoom), the screen dimmed to 80% black behind it (55% left the essay's lines fighting the words). The timer jumps 1494.25 s at the dim's
  middle, so it shows 0:02 as the dim lifts and reaches 0:00 exactly at Time's up.
- **Reduce Motion / no JavaScript:** the orange wings at `24:57` beside the essay.
- **Gotcha, the iPhone's text enlarging:** Safari on iPhone enlarges a block of text it
  finds wide and long; the essay is laid out 500 px wide, wider than a phone, so once it
  had four paragraphs its text jumped bigger as the panel closed at the end (found by the
  user, 2026-12-07). `.mac` sets `text-size-adjust: 100%`, so no screen's text is ever
  enlarged (the Glow card's Settings descriptions had been enlarged too; they are now
  their true size). Headless Chrome never enlarges text: check it in the iPhone Simulator.

### The Keep awake card

Last of the cards, after Calendar (the user's choice, 2026-12-12: the panel's tabs go
Calendar, then Keep awake; from 2026-12-06 it was fifth, before Calendar).
Words (docs/specs/content.md): "Close the lid, keep it working." Agreed with the user on
2026-12-06: a video exporting is the long job; the lid closing is the screen going black
with "Lid closed · 50 minutes later"; Also with the lid closed is taken as already on (the
tab's "Lid closed too" line; the words say where to turn it on). At the app's defaults:
the times 30 min, 1 h, 2 h, 3 h and ∞; the ring in the glow colour, Ember rose; and
nothing on the pill while keeping awake (only the tab's filled cup and the menu bar
icon's dot).

| s | What happens |
|---|---|
| 0 | An export window, "Exporting “Presentation.mp4”…", 12%, "About 50 minutes left"; the pill at rest; the visitor's clock; Ember's menu bar icon. |
| 0.6-1.6 | The pointer goes to the notch; the panel opens on Keep awake (the last tab used: no tab click): the cup in the ring, "Keep awake" over "Pick a time". |
| 2.1-2.8 | It clicks **1 h**: the arc sweeps full (0.5 s) around 1:00:00, "Awake · until …" (an hour from the visitor's now), "Lid closed too" and Stop fade in; 1 h is lit, the tab's cup filled, the menu bar icon gets its dot. |
| 3.4-3.9 | The pointer leaves to the export window's left side; the panel closes 0.2 s after; the pill rests. |
| 4.35-6.35 | The screen black, "Lid closed · 50 minutes later"; behind it the clock moves on 50 minutes and the export is done ("Presentation.mp4", a full bar, ✓ Done). 50, not 60: after the hour the session would end and the closed Mac sleep. |
| 6.95-7.95 | The panel opens again: about 9:55 left, the arc nearly empty, counting down. |
| 8.55-9.25 | It clicks **Stop**: the arc drains, the cup and "Pick a time" come back, the dot and the filled cup go. |
| 9.85-10.35 | The pointer leaves; the pill rests. Curtain at 11.0; the scene is 11.6 s. |

- **The tab, as KeepAwakePanelView:** down the middle of the content's box: the ring tile
  (TimerRing: 96, corners 12, white 8%, a 6 pt track, the arc from the top, round caps,
  hidden at zero once drained), the status (15 semibold; 12 at 55%; 11 at 40%; Stop a
  white capsule 26 tall, 10 below), the times (64 × 22 capsules 4 apart in a 96 column,
  the running one white). The ring's text: 13 pt for "1:00:00", 17 for "9:55".
- **The menu bar icon's dot:** MenuBarIcon, 0.3 of the 18-point icon at its lower right.
- **The export window** is placed where the phones' zoom shows it, and 1.4× centred under
  the notch with the whole screen in view, as the other windows.
- **The still (Reduce Motion, no JavaScript):** the open tab just started (1:00:00, "until"
  an hour from the visitor's now, Lid closed too, Stop), the export at 12%.

### The Calendar card

Fifth of the cards, after Timer, since 2026-12-12 (Keep awake moved after it, the user's
choice, to follow the panel's tab order).
Words (docs/specs/content.md): "Alerts before your next event." (the user's words,
2026-12-06; was "Five minutes before your next class.") Agreed with the user on
2026-12-06: nothing open on the screen (only the wallpaper and the menu bar, so the eye
stays on the notch); the panel opened during the heads-up and a reminder ticked. At the
app's defaults, with Show Calendar Events and Show Reminders on (the words promise both;
they are off until the user allows access).

| s | What happens |
|---|---|
| 0 | The pill at rest; Finder's menus; the clock at 9:54 (today's date, the visitor's format). |
| 0.75 | The clock turns 9:55 and the heads-up comes (CalendarLook.headsUp): the `calendar` symbol in the class's calendar colour, purple `#CC73E1` (University), and `5 min`; the glow in that purple. Silent, no drawn rings (as the Timer card). |
| 1.5-2.4 | The pointer goes to the notch; 0.1 s later the panel opens on Calendar (hovering during a heads-up opens that tab, today selected), glowing Ember rose (the tab asks for no colour). |
| 3.2-3.9 | The pointer goes to "Print notes"' circle; at 4.0 it ticks it: the circle fills in rose with the check cut out. |
| 5.0 | 1 s later (CalendarLook.completedReminderDelay) it moves to the end, struck through at 40%. |
| 6.25 | The pointer leaves; 0.2 s after it is off the panel, the pill rests at 6.75, as the heads-up's 6 s end (a heads-up runs its time even when seen: closed sooner, the wings would show it again). |
| 7.4 | Curtain; the scene is 8 s. |

- **The tab, as CalendarPanelView with both lists:** in the content's box 8 below the top
  row; the month (176 wide at the default panel width) 22 from the lists, which stand 18
  apart (90 each). Month and year (12 semibold, year at 45%) with ‹ ›, weekday letters (9
  medium, 40%), six weeks of 18-point days 1 apart (11; today a filled rose circle, bold
  black; weekends 55%; other months 25%). Headings "TODAY" and "REMINDERS" (10 medium,
  0.6 tracking, 45%). Events: a 3 × 24 bar in the calendar's colour, the title (11.5) over
  the time (10, 50%), 7 apart. Reminders: a 12 circle, 7 from the title, 8 apart.
- **Today's month and date are the visitor's:** calendar-card.js draws the grid for today,
  starting on the visitor's first weekday (`Intl.Locale` week info; Monday where the
  browser cannot tell), as the app follows the Mac's. The times are in the visitor's
  format; in 12-hour formats they are cut short ("10:00 AM – 11:…"), as the app's
  90-point column cuts them.
- **The classes:** Biology 10:00-11:30 and Maths 14:00-15:00, both in University. The
  reminders: "Print notes" and "Read ch. 4", short enough for the column ("Print lab
  sheet" and "Read chapter 4", first proposed, would be cut).
- **The still (Reduce Motion, no JavaScript):** the heads-up in the wings, at 9:55 (the
  card sets its clock when it is made; playing, the scene starts from 9:54).
- **The clock** is set by `macStage().setClockAt([h, m])`, today at that time (null goes
  back to the visitor's own time).

### For 1.1: every Mac, and the top row (agreed 2026-12-16)

Published with the 1.1 release, not before (docs/decisions.md, 2026-12-12: nothing public
promises what the download cannot do yet).

- **The words:** the badges and the FAQ above; the page's description ("Ember turns the
  notch, or the top of any screen, into a glowing island…"); Everything Ember does gains
  **Any screen** in Your Mac, before Out of the way: "A capsule in the menu bar on Macs
  without a notch and on monitors."
- **Every card's panel in the top row:** the app's default is the top row again
  (docs/specs/tab-sidebar.md), so each card's panel shows the tabs left of the notch
  (Music, Shelf, Timer, Calendar) and Keep awake, the battery and the gear on the right,
  in place of the rail. Each card is checked against the app at its defaults while doing
  it; a scene that clicked a rail tab clicks the same tab in the top row. Built
  2026-12-16 (the panel 460 wide, the content 32 in, the hero's welcome panel too; the
  phones' zoom keeps the panel 230 px wide), checked in headless Chrome at 1440 and 390 px.
- **A new card, Any screen,** the last card, before Everything Ember does:
  - **Text:** "**Any Mac, any screen.** No notch? Ember draws its own island in the menu
    bar, on a MacBook or on your monitor, and can tuck away until you reach for it."
  - **Scene (changed 2026-12-18, the user's request):** two Macs without a notch, a
    **monitor** and then a **MacBook without a notch** in its place, through black (a
    sideways camera pan was tried first; the user chose the fade). Nothing is on at first. On the monitor the pointer opens the capsule's panel on
    Music (a song paused, the Timer card's snowfall), presses play and leaves: the capsule
    closes onto the song, 96 wide, its cover and equalizer near the ends, glowing in the
    song's blue. The monitor's screen fades to black (0.5 s), the MacBook takes its place
    (0.4 s) and its screen fades in (0.5 s); there the pointer opens the
    panel on Music (nothing played yet), clicks the Timer tab, 25m and Start, and leaves:
    the capsule closes onto the timer's symbol and countdown in its orange. Then the
    curtain and the next card. (Before: one monitor, the panel opened on Music with nothing
    playing and closed again, 2026-12-16. Music on the monitor and the timer on the laptop
    was the user's order; a file on the shelf was dropped for the two live activities.)
  - **As built (2026-12-18):** `site/anyscreen-scene.js` (each step names its Mac),
    `site/anyscreen-card.js` (one `macStage` per Mac; the steps of one Mac go to its own),
    the markup in `site/index.html` (`.devices` > `.devices-track` > `.device-monitor`,
    `.device-laptop`), the styles at the end of `site/cards.css`. Both Macs share one grid
    cell; `.devices.on-laptop` fades one out and the other in (no fade when the scene
    starts over); each screen's own curtain darkens and lights it, the laptop's dark until
    it is in view.
    The monitor: 16:9, a thin even bezel, a stand. The MacBook: a 16:10 screen in a black
    bezel with a camera dot, 88% of the width, on a silver base with a thumb scoop. Both
    menu bars are 24 tall, unbroken. The capsule (`.pill.is-capsule`): 60 × 16, 4 from the
    top; with a song or a running timer 96 × 18 (120 until 2026-12-25), 3 from the top, the
    cover (12) or symbol 3 from its left end, the equalizer 10 from its right, the countdown centred in its 40 wing; open, 422 ×
    187, corners 22, the content laid out on the full 460 under the clip, the top row's
    tabs (22 wide, 13 pt icons, side by side; 6 apart until 2026-12-25) 30 in from the panel's edges (`TopRowLayout.capsuleRowInset`). Closing onto the
    wings, they come in from the panel's edges, (422 − 96) / 2 = 163 out. Phones zoom in
    on each capsule as on the notch. Checked in headless Chrome at 1440 and 390 px.

### Smooth on phones, and as the app does it (2026-12-18)

The user saw the Music card's skip stutter on their iPhone and asked for every card's
animations to be checked against the app on every device. Measured in headless Chrome at
390 px with the CPU 4× slower (frame times, and a trace of style, layout, paint and
raster per half second), and each card's timings read against the app's code:

- **The timings matched the app** (the pill's open and close springs, content sharpening
  out of a blur, the wings coming in from the panel, the song strip, the glow's colour,
  the timer and Keep awake rings), except three, now as the app: the song's played time
  and bar move **once a second** (the app's `TimelineView(.periodic(by: 1))`; the site
  moved them every frame); new files on the shelf **appear at once** (the site faded them
  in over 0.25 s); the music buttons turn white under the pointer **at once**
  (`PlainButton` has no animation; the site faded 0.15 s).
- **Nothing is redrawn while nothing changes:** every card's per-frame update (song time,
  timer and Keep awake countdowns, Glow's slider) writes only when its value changes.
  Rewriting the same text every frame cost a style, layout and paint each frame on every
  card.
- **Tried and taken back: the glow as a box-shadow** in place of `filter: drop-shadow`
  (cheaper to redraw in theory, and it looked the same). The skip still stuttered on the
  user's iPhone, so the filter stayed.
- **The cause of the iPhone stutter: Safari dropped the strip's grow.** In the user's screen
  recording the pill went from its wings to the full strip in one frame, with no
  animation (everything else on time; opening and closing animated well). Reproduced in
  the iOS Simulator: Safari starts the pill's height animation but does not apply it
  when, in the same moment, a colour fading on the pill itself (`--glow`, a registered
  custom property in the pill's transition list) starts too, which a skip does (the new
  song's colour, the strip at once). Chrome is not affected. **Fixed:** the glow's colour,
  strength and spread fade on the light (`.mac .pill .light`), which works out the edge
  colour from the fading colour itself; the pill transitions only its size, corners and
  flare. Checked in the Simulator (the strip grows over the 0.45 s, the colour fades with
  it) and in Chrome (each card's glow the same as before, pixel for pixel).
- **Measured after:** every card at 60 fps in headless Chrome, and the Music card's
  layout work from about 22 to 4 ms per half second.

### Everything Ember does (built 2026-12-07)

Under the dots, as Canopy does: the button **Explore everything Ember does** opens the full
list in place. It takes the place of the sixth card, "And the little things" (the user's
choice, 2026-12-07: a card with words only would have no scene to play, and the list says
more).

- **The button:** a pill like the dots' box (the surface colour, a 1 px line), 15 px
  semibold, with the FAQ's chevron, down when shut, up when open. No hover (2026-12-21: a
  darker border on hover looked uneven to the user, and vanished in dark mode).
- **Opening:** a native `<details>`: a click slides the list open under the button, a
  second slides it shut (the FAQ's recipe: CSS where the browser can animate to "auto",
  `motion.js` in Safari). With Reduce Motion it opens and shuts without the slide; without
  JavaScript it still opens and shuts.
- **The list:** four groups, a heading in small capitals in clay rose, then a bold name
  over one line each. Four columns; two at 900 px and narrower; one at 560 px and narrower.
  - **Music:** Now Playing (Apple Music and Spotify, picked up on their own) · Song
    changes (the next song's name drops down as it starts) · Jump anywhere (to any second,
    or 10 seconds back or forward) · Your buttons (shuffle and repeat too, arranged the
    way you like).
  - **Your Mac:** Battery (a glance when you plug in, a nudge at 20% and 10%) · Volume &
    brightness (shown in the notch, not over your work) · Keep awake (for a while or until
    you stop it, even with the lid closed) · Out of the way (hidden in screenshots and
    screen sharing, and in full-screen apps if you like).
  - **Tools:** File shelf (files one drop away; new screenshots can land there too) · AirDrop
    (send files from the shelf, and choose who can send to you) · Timer (a countdown by the
    notch, with a chime when time's up) · Calendar (today's events and reminders, and a
    heads-up before each event) · Clipboard history (the text you copied lately, one
    click away) · Color picker **Soon** (pick any colour on your screen).
  - **Extras:** Glow (rose, blue or any colour, as soft as you like; or none) · The
    shortcut (⌃⌥N opens the panel from anywhere) · Where you left it (the panel opens on
    the tab you last used) · Updates itself (checks for new versions daily if you let it;
    one click installs them). (Before 2026-12-21 the two said the screenshots and the checks
    happen, though both wait for the user to allow them.)
- **Soon:** only what is planned for an update soon (docs/features.md #17), a small
  tag in the Soon tags' colours by the name (the user wanted the planned items shown,
  2026-12-07). Features "later" without a date are left out: "Soon" would promise them.
  First planned for 1.1, which shipped without them; the user kept the tags at launch
  (2026-12-20): they are still coming. A tag comes off when its feature ships, as Clipboard
  history's did with 1.2 (2026-12-25).
- **Feedback, under the button:** "**Missing something?** Ideas and suggestions are
  welcome. **Send feedback**", always shown under the button (and under the list when it
  is open), so feedback is found before the footer (the user's request, 2026-12-07; it was
  first the list's last line, "Tell us what you'd like Ember to do next", hidden while
  the list was shut). "Send feedback" (semibold, `.section-link`) opens a new email to
  ember.share.feedback@gmail.com, subject "Ember feedback": the address the app's Share
  Feedback uses (docs/specs/settings.md, Feedback), so all ideas reach one inbox. Unlike
  the app's, the email has no Ember or macOS version in it.

## The install demo (designed 2026-12-18)

Ember isn't notarized, so the first opening is the one hard step: macOS blocks it and the
visitor has to find **Open Anyway**. Get started gets a drawn Mac below its three steps that
plays the whole install, in step with the fuse: the spark sits on each step while the
screen shows it. (Asked by the user 2026-12-18; choices: the whole install, in step with
the fuse; macOS 15 and 26's prompts, with a line for macOS 14; the password and the second
Open Anyway included, quickly; the screen under the steps. The published 1.1 release's
steps were corrected on GitHub too.)

### What plays (21 s, then again)

| s | The screen | The fuse |
|---|---|---|
| 0-3 | A browser on Ember's page: the pointer clicks **Download for macOS**, the toolbar's download arrow fills. | the spark on 1 |
| 3-6.5 | The Ember disk's window: Ember's icon, an arrow, Applications. Ember is dragged onto Applications; the window closes. | runs to 2, which lights |
| 6.5-8 | Applications in a Finder window: Ember is double-clicked. | runs to 3 |
| 8-9.6 | **"Ember" Not Opened** (held to be read) → **Done** | |
| 10-11.4 | System Settings opens on Privacy & Security at *"Ember" was blocked to protect your Mac.* → **Open Anyway** | |
| 11.6-12.8 | **Open "Ember"?** → **Open Anyway** | |
| 13-14.4 | The password prompt: the name filled in, dots typed → **OK** | |
| 15-20.5 | The windows fade; the notch lights up in Ember rose and opens on Ember's first-launch greeting (hello writes itself, then Welcome to Ember, as in the hero); Ember's icon appears in the menu bar. | 3 flares |
| 21 | Fades, and starts again. | back to unlit |

The order of the prompts is the real one, from the user's screenshots on macOS 15.6.1
(2026-12-18): Not Opened → Done; Privacy & Security → Open Anyway; Open "Ember"? → Open
Anyway; the password → OK. Before Ember runs the notch is plain black: no glow, no Ember
icon in the menu bar; both arrive with Ember.

### The words, as macOS shows them

- **"Ember" Not Opened** · Apple could not verify "Ember" is free of malware that may harm
  your Mac or compromise your privacy. · **Done** | **Move to Trash** (blue).
- Privacy & Security, under **Security**: Allow applications from · App Store & Known
  Developers; then *"Ember" was blocked to protect your Mac.* with **Open Anyway**, and
  under it Apple could not verify "Ember" is free of malware that may harm your Mac or
  compromise your privacy.
- **Open "Ember"?** · Apple is not able to verify that it is free from malware that could
  harm your Mac or compromise your privacy. (the rest left out, to be readable) ·
  **Move to Trash** (blue) / **Open Anyway** / **Done**, stacked.
- **Privacy & Security** · You are attempting to open an app that may cause harm to your
  Mac or compromise your privacy. Enter an administrator's username and password to allow
  this. · a name field with **you**, a password field filling with dots · **Cancel** | **OK**
  (blue). Macs with Touch ID may ask for a fingerprint here; every Mac can show the
  password prompt, so that is the one drawn.

The prompts' icons are our own simple drawings (a warning badge, a lock), not Apple's.
Every window is drawn in the site's own simple macOS style, like the cards'.

### The screen

- The cards' Mac (a 1512-point screen, cards.css), but shown closer: 1000 points across on
  computers, 560 on phones, centred on the notch, so the prompts can be read (about 9 px
  text on a phone; the cards' zoom would make it 6). Everything happens in that middle.
- Below the three steps (the user's choice, 2026-12-18: under the fuse animation already
  there), as wide as they are, then the closing line; full width on phones.
- Plays while at least 40% of it is on screen and pauses off screen, carrying on from there.
  On the screen's bottom-right corner, like a video's: a timeline and a pause button
  (anything moving longer than 5 s needs one), alike, dark and see-through with a faint
  edge. The timeline fills as the demo plays; dragged or clicked, the screen shows that
  moment as it stands and plays on from where it is let go (or stays, if paused); the arrow
  keys move a second, Home and End to the ends; a handle shows under the pointer, focused
  or dragged (the user's request, 2026-12-18: as the cards' timeline, in the pause's look).
  Under a mouse, focused or dragged, it also grows as the cards' timeline does (2026-12-21):
  132 → 200 px wide (to the left), the bar 4 → 14 px, a 22 px handle. On phones and touch
  screens it doesn't grow, which moved the bar under the finger as a drag began; it is
  180 px wide all the time instead (96 before). Its drawn site's Download button has the
  real one's colours (clay rose, warm white; it was Ember rose with white, 3.1:1).
  On phones they sit just under the screen's right corner: on it they covered the password
  prompt's OK. (First placed below the screen beside the steps, where it crowded step 3.)
- **Reduce Motion:** nothing plays. A still: Privacy & Security with the pointer on Open
  Anyway, the one most useful picture; the steps lit, as now.
- The screen is one picture to screen readers, its label telling the steps in words.

### The fuse and the steps

With the demo playing, the fuse follows the scene (the spark's place, the burnt length,
each step lighting, 3's flare) instead of its own 6 s loop; without motion it stays lit as
now. Step 3's text gains: *On macOS 14 it says Ember can't be opened: click OK, then do the
same.*

### Also fixed with it

The README's and the 1.1 release notes' install steps had the password before the second
Open Anyway (it comes after) and gave only macOS 15's words for the first prompt.

### Key files

- `site/install-scene.js` — the scene: its steps and times, pure (tested).
- `site/install-card.js` — plays it: windows, pointer, prompts, the fuse, pause.
- `site/install.css` — the demo's look.
- `site/index.html` — the screen's drawing, in Get started.
- `site/mac-stage.js` — the cards' Mac; shown closer when asked (`shows`, with
  `shownScale` in `site/screen-scale.js`).

### Gotchas

- Everything is drawn inside the middle 560 × 420 points (x 476-1036, the notch at 756):
  a phone shows only that. On computers the menu bar's ends are moved in to the shown
  edges (`--shown`), so Ember's icon is seen arriving; phones drop the clock and later
  menus for room. On phones the open hello panel covers Ember's icon.
- Get started centres its text: the screen sets it back to the left.
- The fuse is driven only while the demo plays (`.fuse-steps.is-driven`, `data-fuse`);
  with Reduce Motion it stays lit, and without JavaScript the CSS loop of before runs.

### Tests

`site/tests/install-scene.test.mjs`: the steps in order inside 21 s; the fuse 1, 2, 3,
lit with the screen; the prompts in macOS 15's order; every click after the pointer gets
there; the drag; the password before OK and Ember after; the hello read before the fade;
the pointer's end on a phone's view. `screen-scale.test.mjs`: `shownScale`. The timeline
checked in headless Chrome at 1440 and 390 px: the arrow keys (3 → 11 s), a drag (to 13 s,
the moment as it stands), playing on after letting go. Checked in
headless Chrome at 1440 and 390 px (dark, light, Reduce Motion's still), 60 fps at 390 px
with the CPU 4× slower, and in Safari in the iOS Simulator (2026-12-18).

## Look (light mode)

Colours come from the palette the user chose; the text colours come from the dark-mode
palette so the two modes share a base.

| Colour | Hex | Job |
|---|---|---|
| Cream | `#EEE4D7` | Page background |
| Clay rose | `#A8524A` | The page's one accent colour, chosen by the user (over orange, dark reds, black, gold, copper, dusty plum and honey): large headings and "spark" (4.2:1 on cream), the nav hover line, Get Ember and the Download buttons with the label in the logo E's warm white `#FFF1E2` (4.8:1) |
| Deep rust | `#9A2D19` | Links and small accent text (6:1 on cream) |
| Ember rose | `#D9776B` | Every glow on the page (the wide light): the same as the logo's glow and the app's (`PillStyle.glowColor`). Changed from gold/amber/orange with the logo's rose redesign (2026-11-12) |
| Pale rose | `#F2A496` | The close, paler edge of every glow, like the logo's E; also the feature list's Soon tags (dark brown text 7.1:1) |
| Near-black | `#1A190B` | Body text, and the GitHub button (white text, 17.7:1) |
| Dark brown | `#42240F` | Secondary text |

- **Glow:** a radial gradient from pale rose through Ember rose to clay rose, spreading
  from behind the pill, like the light around the logo's E. Focus rings are clay rose, 3 px, on everything the keyboard reaches (links, the dots, the pauses, both timelines and the card row too, 2026-12-21; some were 2 px rust or the browser's own). The pill itself stays black, as on a real Mac.
- **Lines:** headings (the cards' titles too), the hero's line and the intros are balanced, and paragraphs never end
  on a lone word (`text-wrap`, 2026-12-21). The moment cards' words are 21-26 px, scaling
  with the window (26 at 1444 px and wider), so mid-size windows don't get a 9-line column.
- **Alignment:** every section is centred on the page, like the hero and Get started: its
  small label, heading and intro line are centred, the FAQ's 760 px column sits in the
  middle. Text inside cards and FAQ answers stays left-aligned. The footer has three columns like the nav, so its links sit in
  the page's centre. (2026-11-13: before, Features, Privacy and FAQ were left-aligned and
  the FAQ was pinned left, which made the page look off-centre.)
- **Type:** Apple's system font (`-apple-system`, SF Pro); no web fonts.
- **Icons:** our own small inline SVGs, drawn to resemble the app's. Apple's licence does
  not allow SF Symbols on websites.
- **Colours are defined once,** as CSS variables at the top of `styles.css`, so dark mode
  is a second set of values.
- **Works on phones:** the layout holds from phone width up; no sideways scrolling. Nothing may be
  wider than the screen, not even decoration: the hero glow (656 × 180 px, at most 26% of
  the screen width tall; made 20% smaller at the user's request, then flat on 2026-12-20 so
  it stays below the badges: it was 368 tall and ran up behind them) is capped at 74% of the screen width (with room for its breathing scale), because a wider glow made phones zoom out to
  fit the page and the pinned nav misbehave.

## Dark mode

Agreed with the user on 2026-11-13. (The orange second palette planned earlier was
replaced: the site moved to Ember rose with the new logo.)

- **Follows the system:** the page opens in the device's light or dark mode (the browser's
  `prefers-color-scheme`, on phones too), and follows it if it changes while the page is
  open. The switch overrides it: the chosen mode is remembered in that browser
  (`localStorage`) and kept on later visits, even if the system mode changes. A small
  inline script in `<head>` applies a saved choice before the page is drawn, so the page
  never flashes the other mode. (Changed the same day from "always light first".)
- **Without JavaScript** the page still follows the system (it is plain CSS); only the
  switch, which needs JavaScript, stays hidden.
- **The change** cross-fades the page (a view transition, about 0.3 s) where the browser
  supports it; elsewhere, and with Reduce Motion on, it is instant.
- **Colours: Graphite,** chosen by the user over Warm night and Deep clay: the near-black
  of the logo's ground, warm-white text. Only the job variables change
  in `styles.css`, plus `color-scheme: dark`, in two rules with the same values: the
  system's dark mode when no light mode was chosen, and dark chosen with the switch.
  (CSS's `light-dark()` would avoid the repetition but breaks colours before iOS 17.5.)

| Job | Hex | Contrast |
|---|---|---|
| Page background | `#121214` | |
| Cards, the fact chips, the switch (surface) | `#1C1C20` | |
| Body text | `#FFF1E2` (the logo E's warm white) | 16.9:1 |
| Secondary text | `#BDB4AB` | 9.2:1 |
| Large headings, "spark", small accent text (clay rose's job) | `#E38A7E` | 7.3:1 |
| Links, eyebrows, tags | `#F2A496` (pale rose) | 9.4:1 |
| Lines | warm white at 12% | |
| The screen's shadow | black (brown would not show) | |

  The same in both modes: the black pill, the mock screen and its panel, every rose glow,
  the graphite GitHub buttons, the clay rose Download buttons, step circles and focus rings
  (3.5:1 on the dark page, above the 3:1 rings need), and the Soon tags.
- **The switch:** in the top bar just before Download, on phones too. A pill holding a sun
  and a moon, both always shown; a clay rose dot with a soft rose glow sits under the one
  that is on and slides across (0.25 s; instant with Reduce Motion). The icon on the dot is
  warm white, the other is faded text colour. It is one button with `role="switch"`,
  named "Dark mode", `aria-checked` on in dark mode; keyboard focus shows the clay rose
  ring.
- **Room on phones:** the switch (66 px) would push the bar past the screen on phones up
  to 400 px wide (it measures 4 px over at 375, 60 px over at 320). There the bar tightens:
  side padding 16 px (was 24), the logo 40 px and "Ember" 20 px (were 60 and 25), 8 px
  between the switch and Download, and Download's sides 14 px (were 20).

## The Updates page (built 2026-12-07)

The user's request: every version and what changed in it, on a page of its own, not on
the landing page, opened in a new tab from the nav's and the footer's Updates link (hidden
from 2026-12-07 until the launch, 2026-12-20, while the page said Ember was coming soon).

- **Where:** `site/updates/index.html`, so `getember.online/updates/`.
- **Built, not written:** `scripts/updates-page.mjs` makes it from what each release
  already has: its version and date from `site/appcast.xml`, its notes from
  `docs/releases/<version>.md` (the GitHub Release's text). Sparkle's update window links to this page.
  `scripts/release.sh` runs it after adding a version to the appcast; after a fix to the
  notes, run `node scripts/updates-page.mjs` by hand. Never edit the page itself.
- **What it shows:** the main page's top bar (Ember back home, the light/dark switch,
  Get Ember to Get started) and footer; label "Updates", heading "What's new in Ember", one
  line ("Every version, newest first. Ember checks for new ones once a day if you let it,
  and installs nothing until you click. Found a bug or have an idea? **Send feedback**",
  the link the same email as the main page's); then each version newest first, all open:
  "Ember 1.0.1" and its date in words ("7 December 2026", UTC) on one line, its first
  paragraph as the summary, then its headings (Fixed, Improved, What's in 1.0…) as small
  clay rose capitals over their lists. A 640 px column (720 until 2026-12-21: lines ran to about 100 characters); each version under a thin line.
- **Left out:** each release's Requirements, Install and Feedback: the notes stop at the
  first of those headings (they are for the GitHub Release page).
- **The notes' Markdown:** only what they use: paragraphs, `##` headings, `- ` lists (an
  item may run over several lines), `**bold**`, `[links](url)` (opened in a new tab);
  `<!-- comments -->` are dropped; everything else is shown as text.
- **Icons** (the sun, the moon, GitHub's mark) are copied from the main page's
  `index.html` when the page is built, so they are drawn in one place.

## Found in search (agreed 2026-12-21)

The user's goal: people searching for a Dynamic Island for their Mac find Ember near the
top. An audit with the seo-audit skill (2026-12-20) found Google had the homepage (under
its old "…MacBook" title) but not `/updates/`, and the site had no robots.txt, no sitemap,
no canonical address (`/index.html` served the page a second time), no structured data,
a headline without the words people search for, and a small link preview loaded from
GitHub. Search Console was set up the same day (Domain property, verified by a TXT record
at GoDaddy, where the domain's DNS is). Rankings themselves come mostly from other sites
linking to Ember (Product Hunt, AlternativeTo, r/macapps…): that is later work, not this.

- **robots.txt** (`site/robots.txt`): everything may be crawled; names the sitemap.
  ```
  User-agent: *
  Allow: /

  Sitemap: https://www.getember.online/sitemap.xml
  ```
- **sitemap.xml** (`site/sitemap.xml`): the two pages, `https://www.getember.online/` and
  `https://www.getember.online/updates/`. No dates: they would need changing by hand each
  release, and Google ignores dates it finds wrong.
- **Canonical address** on both pages: `<link rel="canonical">` to the address above. The
  Updates page gets it from `scripts/updates-page.mjs`, which builds that page.
- **Page title:** "Ember – a free Dynamic Island for your Mac" ("free": people search for
  it, and the best-known rivals are paid). The description stays as it is.
- **Structured data** (one JSON-LD block in the homepage's head, an `@graph` of two):
  - `WebSite`: name "Ember", the site's address, so Google can show "Ember" over the result
    instead of "getember.online".
  - `SoftwareApplication`: name "Ember", what it is (the description's words),
    `applicationCategory` UtilitiesApplication, `operatingSystem` "macOS 14 or later",
    an `Offer` at price 0 (USD), `downloadUrl` GitHub's `Ember.dmg`, the site's address,
    the share card as `image`, the GPL-3.0 licence, the repo in `sameAs`. No version
    (it would go stale each release) and no ratings: Google shows an app's rich result
    only with real ratings or reviews, which Ember does not have yet; never invent them.
  - No FAQ markup: Google stopped showing FAQ results in May 2026.
- **The headline** reads "Every Mac needs a **spark**." (lowercase from 2026-12-21: a
  capital S read as Readdle's Spark, a well-known Mac mail app). It and the line under it
  ("A free, open-source Dynamic Island for your Mac.") are one `<h1>` in the code, each a
  block `<span>` keeping its own class and `data-reveal`, so the page looks and moves as
  before while Google reads both lines as the page's heading.
- **Link preview** (Open Graph): title "Ember: every Mac needs a spark", the description
  as before, `og:url` and `og:site_name` (Ember), and a **share card**:
  `https://www.getember.online/assets/share-card.png`, 1200 × 630, with its size and alt
  text; `twitter:card` is `summary_large_image`, so it shows wide above the link.
- **The share card:** the app icon (240 px) beside "Ember" (128 px, 800) and "A free
  Dynamic Island / for your Mac" (40 px, on two lines), centred, on the light page's
  cream (`#EEE4D7`), plain: the icon's glowing E is the only light. "Ember" in the light
  page's ink (`#1A190B`), the line in its brown (`#42240F`), in the site's font. The
  user's pick (2026-12-21) after seeing the dark page's graphite, white, and a rose glow
  from the top or the centre; the light hero drawn as a card (headline and all) was
  dropped. Words and the logo only, not a screenshot, so it stays true when the demos
  change. Drawn as `scripts/share-card.html` (outside `site/`, so not served) and saved as
  the PNG with headless Chrome, the command written at the top of that file; kept under
  500 KB so every app shows it.

### Key files
- `site/robots.txt`, `site/sitemap.xml`: new.
- `site/index.html`: the head (title, canonical, Open Graph, the JSON-LD) and the hero's
  `<h1>`.
- `site/styles.css`: the `<h1>` around the two lines takes the page's own font, so each
  line keeps its look.
- `scripts/updates-page.mjs`, `site/updates/index.html`: the Updates page's canonical.
- `scripts/share-card.html`, `site/assets/share-card.png`: the share card and its picture.

### Gotchas
- The Updates page is built: its canonical goes in `scripts/updates-page.mjs`, then the
  script is run; never edited in `site/updates/index.html`.
- Link previews need an absolute address; apps keep a preview for days, so a changed card
  shows only on new posts (Facebook's and LinkedIn's debuggers can refresh theirs).
- Search Console shows data 1–3 days after a change, and rankings move over weeks.

### Tests
- `site/tests/seo.test.mjs`: robots.txt allows all and names the sitemap; the sitemap lists
  both pages and nothing else; each page's canonical; the JSON-LD parses, with the site's
  name, free, macOS 14, the DMG, and no ratings or version; the page has one `<h1>`
  holding both hero lines; the share card exists, is a 1200 × 630 PNG under 500 KB, and
  the preview tags point at it.
- `site/tests/launch.test.mjs`: the headline's lowercase spark, and the shared title.
  `site/tests/wording.test.mjs`: the page title ("a free Dynamic Island for your Mac") and
  the hero's line.
- By hand, after it is live: Google's Rich Results Test reads the data; a link pasted in a
  chat shows the wide card; Search Console: the sitemap submitted, indexing requested for
  both pages.

## Files

- `site/index.html`: all page content, plus page title, description and link-preview
  (Open Graph) tags.
- `site/styles.css`: colour variables, then the layout and the demo's look.
- `site/hello.js`: the hero's hello: the app's "hello" line as SVG path data and the
  loop's times; pure, tested in `site/tests/`.
- `site/demo.js`: plays the hello loop in the hero and respects Reduce Motion.
- `site/screen.js`: sizes the mock screen and the open panel; runs the menu bar clock.
- `site/screen-scale.js`: a mock screen's scale for a width; pure, tested.
- `site/cards.css`, `site/cards.js`: the moment cards' look, and the row: which card is
  current, the switching, the clock that plays the current scene. `cards.css` also styles
  the full list under them ("Everything Ember does").
- `site/mac-stage.js`: one card's screen (size, clock, pointer, pill), shared by the scenes.
- `site/glow-card.js`, `site/music-card.js`, `site/shelf-card.js`, `site/clipboard-card.js`, `site/timer-card.js`,
  `site/calendar-card.js`, `site/keepawake-card.js`, `site/anyscreen-card.js`: each card's scene applied to its
  screen (the Calendar card also draws today's month).
- `site/glow-scene.js`, `site/music-scene.js`, `site/shelf-scene.js`, `site/clipboard-scene.js`, `site/timer-scene.js`,
  `site/calendar-scene.js`, `site/keepawake-scene.js`, `site/anyscreen-scene.js`: each card's timed steps (and the
  Calendar card's month grid); pure, tested.
- `site/scene-time.js`: the timeline's sums (steps done by a second, the second a drag
  points at); pure, tested.
- `site/assets/covers/`: the blurred covers: the Music card's two, and the Timer card's snowfall.
- `site/clock.js`: the clock's text in the visitor's own format; pure, tested in
  `site/tests/`.
- `site/motion.js`: scroll reveals, the cards' light, and (in Safari) the FAQ's and the
  full list's slide; respects Reduce Motion.
- `site/theme.js`: the light/dark switch; remembers the choice.
- `site/nav.js`: the top bar hiding on phones, on both pages; `site/nav-scroll.js`: when it
  hides and comes back; pure, tested in `site/tests/nav-scroll.test.mjs`. The slide and the
  width it starts at are in `styles.css`, after the bar's other widths.
- `site/assets/`: the app icon in small sizes for the hero and the favicon, resized from
  the repo's `assets/` (Vercel only sees files inside `site/`), and `share-card.png`, the
  link preview's picture, drawn from `scripts/share-card.html` (see "Found in search").
- `site/updates/index.html`: the Updates page, built by `scripts/updates-page.mjs` (tested
  in `site/tests/updates-page.test.mjs`); its look is at the end of `styles.css`'s
  sections, before Get started.
- `site/tests/launch.test.mjs`: Ember shown as out: no "coming soon", both Download for
  macOS buttons and the install answer linking to `Ember.dmg`, Get Ember (no icon) in both
  top bars, the Updates links, the headline and shared title ("Every Mac needs a Spark"),
  What is Ember? naming any screen, Explore everything's two "if you let it" lines, no
  `<h4>` in the Timer demo, and the README's button, release notes link and install steps.
- `site/tests/hello.test.mjs`: the hero's hello loop times (rest 2 s, 8.95 s in all).
- `site/tests/wording.test.mjs`: the lines that say what Ember is (the page title, the
  link preview, the hero's line, the Updates page) say "for your Mac", not "MacBook".
- `.gitattributes` (repo root): hides `site/` from GitHub's language statistics.

## Credit

The page is about Ember. Atoll, Boring Notch and other open-source notch apps were
inspiration; where code was taken from them, it is credited in the README (snippets) or
by the original file header (whole files), as before. On the site
they are not named. In the README, the "Credits" section is replaced by one quieter line
near the License section: "Small portions of code are adapted from Atoll and Boring Notch
(GPL-3.0)." That line names both projects because it is what covers copied snippets that
carry no per-file header (see the 2026-11-10 credit decision).

## Checks before calling it done

- The page served locally looks right at desktop, tablet and phone widths.
- With Reduce Motion on, the hero shows the panel open with hello written, nothing moves, and all
  content is visible.
- With JavaScript off, all content is visible.
- The hero's Download jumps to Get started, whose Download for macOS gets `Ember.dmg`; the
  GitHub buttons open the repo in a new tab.
- Every text colour pair meets 4.5:1 (3:1 for large text), in both modes.
- No personal paths, secrets or email addresses in any file, apart from Ember's own
  feedback address (ember.share.feedback@gmail.com, already public in the app).
