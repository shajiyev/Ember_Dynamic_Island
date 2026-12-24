# Release Plan

**Goal:** Ship Ember to the public as **1.0** through GitHub Releases (decided 2026-11-23;
a 0.9 public beta was planned first, then dropped the same day). The website's download button comes at the end of the landing
page's rework (docs/specs/landing-page.md, "Redesign after v1").

**Checklist source:** docs/roadmap.md, milestone 3 ("Ship it"). Releases are made with
`scripts/release.sh` (docs/specs/auto-updates.md).

## Part 1: 1.0

### Task 1: Performance audit
- [x] Measure the Release build: CPU and energy at rest (pill idle, resting glow on), with
  each live activity (a song, a timer, a heads-up, a level, Keep awake), with the panel
  open on each tab; memory over a long session (no leaks, no growth); timers, polling and
  animations still running while nothing shows. Numbers written down in
  docs/performance.md; anything that stands out fixed and measured again (2026-11-23: the
  equalizer, 6.5 % → 0 %, and the glow under a timer, 5.7 % → 0.2 %).
- [x] Memory after a long session compared with the first `leaks` (288 leaks, 14 KB): 290
  leaks (19 KB) after 11 minutes of heavy use, none from Ember's code (Apple's App Intents,
  once at launch). Task 1 done.

### Task 2: README for strangers
- [x] Install: the DMG from GitHub Releases, drag to Applications. Gatekeeper: on macOS 15
  and later an app that is not notarized opens only through System Settings → Privacy &
  Security → Open Anyway; the steps, plainly. Bar managers (Hidden Bar and the like) may
  hide Ember's menu bar icon. Where to report bugs (GitHub Issues). Done 2026-11-23, with
  what Ember does, the first launch, privacy, uninstalling, and building from source marked
  as for developers only.
- [x] Share Feedback opens an email to ember.share.feedback@gmail.com (`Feedback.mailURL`),
  with the versions filled in. 571 tests pass.

### Task 3: A real update, kept local
- [x] Two test versions (for example 0.99.0 → 0.99.1, below 1.0) with a feed served from this Mac only; a copy
  pointed at it updates from the app; the permissions are kept. Nothing published.
  Done 2026-11-23: 0.99.0 in Applications updated itself to 0.99.1 through Sparkle (feed
  and zip from 127.0.0.1 only), stayed signed with Ember Code Signing, kept Accessibility
  and Automation without a prompt (none of macOS's "Failed to match existing code
  requirement"), and carries no quarantine flag. The test copy and feed were removed.

### Task 4: A real first run (the user)
- [x] The 1.0 DMG in a fresh user account: Gatekeeper's warning, "hello", onboarding,
  each permission prompt, Keep awake, the first update check.

  Done 2026-11-23 in a new account ("Ember Test") with the DMG from the release script
  (marked as downloaded with Safari): everything worked. Found there: the dimmed Start
  button on the Timer tab showed its crown and side button through the circle; fixed
  (`StopwatchButton` is composited before it fades).

- [x] Again with a DMG made after the screenshot fix, in the same "Ember Test" account
  (its Ember has never been allowed the Desktop): onboarding's Shelf page → Turn on brings
  macOS's "would like to access files in your Desktop folder", and a screenshot lands on the
  shelf. (On the author's account the fixed build caught screenshots outside Xcode with no
  question: the permission was already given there.)

  Done 2026-11-24: macOS asked for the Desktop and the screenshot landed. A screenshot
  arrived about 5 s late and the panel lagged when opened just after: both from macOS's
  floating thumbnail (the file is written once it goes). Settings → Shelf and onboarding's
  Shelf page now have a switch for it; with it off, screenshots arrive at once and the lag
  is gone.

### Task 5: macOS 15 smoke test (the user)
- [x] In a virtual machine (no notch: it launches, onboarding and Settings work, nothing
  crashes).

  Done 2026-11-30 to 2026-12-03 in a UTM virtual machine with macOS 15.6.1 (4 GB, 4 cores;
  the DMG from `DRY_RUN=1 scripts/release.sh 1.0` through a shared folder). No pill, as
  expected without a notch; onboarding, the menu bar menu and every Settings page work and
  nothing crashed. Found and fixed: scrolling in Settings froze the whole screen for
  10–15 s (a background behind the sidebar layout; none before macOS 26 now); footers sat
  against the right edge; the number boxes' arrows were tiny. Also found on both systems:
  a search did not scroll to its match; now it does. Not testable there: the Automation
  question (Ember talks to Music only for a playing song or the open Music tab), checked
  on macOS 26 in Task 4.

### Task 6: Release 1.0
- [x] `scripts/release.sh 1.0`, then the GitHub Release v1.0 with the DMG, the zip and the
  notes in docs/releases/1.0.md (`gh release create v1.0 build/release/Ember-1.0.dmg
  build/release/Ember-1.0.zip --title "Ember 1.0" --notes-file docs/releases/1.0.md`), the
  appcast committed and deployed. Checkpoint and commit.

  Released as tested on macOS 26 and 15; the macOS 27 check comes after (Task 7, decided
  2026-12-04).

  Done 2026-12-04: 604 tests passed from a clean build; 1.0 is build 2 (the test DMGs
  before it were build 1, so copies installed from them are offered 1.0 as an update).
  Checked before publishing: arm64 and x86_64, macOS 15.0 minimum, signed with Ember Code
  Signing, the zip's Sparkle signature verified, the app's `SUPublicEDKey` matches the
  signing key, the DMG's checksum valid. The commit is tagged v1.0 and pushed (Vercel
  deploys the appcast with the site), then the release is made from the tag.

  Then, the same day: the README's link became a download button (Ember's own, drawn in
  `assets/download-button.svg`: a black pill with the pill's resting glow at its defaults,
  Strength 75% and Spread 6 with the bright edge, no fade and no logo; chosen over a
  shields.io badge, a row of small badges and an App Store–style badge) that downloads the
  DMG at once from `releases/latest/download/Ember.dmg`. So the DMG is `Ember.dmg` in every
  release from now on (the zip keeps its version); on v1.0, `Ember-1.0.dmg` was replaced
  by the same file named `Ember.dmg`, and the notes say so.

### Task 7: macOS 27 check on the real Mac, after 1.0 (the user)
**Dropped 2026-12-22, the user's choice** (docs/decisions.md). As it was planned:
- [ ] When the user updates the Mac to macOS 27 (27.2.1 offered on 2026-12-03; a Time
  Machine backup first is insurance, not a step of the update; a second volume did not fit
  on the disk, and other user accounts share one macOS), or on someone else's MacBook with
  a notch and macOS 27: install the 1.0 DMG and run the full checklist with the real notch:
  the pill sits around the notch; hover, open, close; each tab (Music with Apple Music and
  Spotify, Timer, Calendar, Shelf with drops and screenshots, Keep awake); the volume and
  brightness keys; battery alerts; each permission question; Settings; Check for Updates.
  What 27 changed is fixed in 1.0.1 (or 1.1), which is also the first real update.

## Part 2: the next release (1.0.1)

### Task 1: The release notes in the update window
- [x] Sparkle's window showed the top of the GitHub Release page (GitHub's header, the notes
  below it, out of sight), seen in the VM on 2026-12-04. Now each appcast entry links to its
  notes file on `main` (`raw.githubusercontent.com/…/main/docs/releases/<version>.md`),
  which Sparkle 2.10.1 draws as Markdown; the 1.0 entry was changed the same way. The
  release script stops if `docs/releases/<version>.md` is missing (checked: `release.sh
  9.9` stopped and changed nothing). Checked by the user on 2026-12-04 after the feed was
  deployed: on their Mac (1.0 build 1 in Applications), Check for Updates showed the 1.0
  notes as text.

### Task 2: Release 1.0.1
- [x] The notes completed (Requirements, Install for 1.0 users and new users, Feedback).
  The user's macOS 15 check in the VM with a dry-run build of the same code: the menu,
  every Settings page, Hover | Click, one Live activity glow row, Battery's Reset (Unplugged
  off), Permissions, Show Welcome Again, Check for Updates, settings kept after a relaunch.
- [x] `scripts/release.sh 1.0.1` on 2026-12-07: 1.0.1 build 3. Checked before publishing:
  arm64 and x86_64, macOS 15.0 minimum, signed with Ember Code Signing, the zip's Sparkle
  signature verified and its length matching the feed, the app's `SUPublicEDKey` matching
  the signing key, the DMG's checksum valid. 609 tests passed from a clean build.
- [x] Published by the user: commit, tag v1.0.1, push, then the GitHub Release from the tag
  (2026-12-07, marked Latest; the site's appcast lists 1.0.1).
- [x] The first real update: on the user's Mac and in the VM, Check for Updates offered
  1.0.1, showed its notes and installed it; settings and permissions stayed (2026-12-07).


## Part 3: release 1.0.2 (the redesign)

### Task 1: Release 1.0.2
- [x] Waited for the onboarding, the Settings redesign and the AirDrop button, released
  together as one redesign (the user's choice, 2026-12-10). The notes' opening line says so.
- [x] 622 tests passed from a clean build. The user's macOS 15 check in the VM with a
  dry-run build of the same code (`Ember-1.0.2-trial.dmg`): the welcome window, every
  Settings page, a setting kept after a relaunch, the shelf's AirDrop button and its menu
  (AirDrop itself cannot run in the VM), Check for Updates (2026-12-10).
- [x] `scripts/release.sh 1.0.2` on 2026-12-10: 1.0.2 build 4. Checked before publishing:
  arm64 and x86_64, macOS 15.0 minimum, signed with Ember Code Signing, the zip's Sparkle
  signature verified and its length matching the feed, the app's `SUPublicEDKey` matching
  the signing key, the DMG's checksum valid.
- [x] Rebuilt the same day for one more change (the glows in Settings and the welcome
  window go off with Glow): the earlier runs' version change, appcast entry and Updates
  page put back, then `scripts/release.sh 1.0.2` again: still 1.0.2 build 4, one appcast
  entry; the same checks passed. The macOS 15 check above still holds: Settings' glow is
  drawn only on macOS 26, and the welcome window's only fades while Glow is off.
- [x] Published by the user: commit, tag v1.0.2, push, then the GitHub Release from the tag
  (2026-12-10, 14:15 UTC).
- [x] The update: on the user's Mac and in the VM (the trial build labelled 1.0.1), Check
  for Updates offered 1.0.2, showed its notes and installed it; settings and permissions
  stayed (2026-12-10).

## Part 4: release 1.1 (macOS 14, then Macs without a notch)

Ember opens on macOS 14 (Sonoma) as well (asked 2026-12-11: people the user asked to test
it were still on 14). The 15.0 minimum (decision 2026-11-10) was a choice: a test build aimed
at 14.0 failed in only three places. Nothing public changes until the macOS 14 check passes.
Each macOS version is checked once per release, on its newest release; the compiler makes
sure nothing Ember uses is missing on older releases of 14.

### Task 1: A build that opens on macOS 14 (kept local)
- [x] Deployment target 14.0. A build aimed at 14.0 found seven places, not the three of the
  first try (the compiler stops at a few per pass): the song time's hand pointer (15+ only),
  `MusicButtonLayout` (now `MusicButtonSpread`, a `Layout` of Ember's own on every macOS,
  with `MusicButtonSpreadTests`), the AirDrop "Everyone" second line (14.4+), the pill's
  edge-line colour (`mix` is 15+; RGB on 14), the welcome cards' hairlines (`Group(subviews:)`
  on 15+, `_VariadicView` on 14), the Settings title (`toolbar(removing:)` on 15+, the
  window's `titleVisibility` on 14), and a test's `Mutex` (now `OSAllocatedUnfairLock`).
- [x] 627 tests passed from a clean build, no new warnings; the app says 14.0 minimum, arm64
  and x86_64. Trial DMGs `ember-macos14-a.dmg`, then `-b.dmg`, in the VM's shared folder.

### Task 2: macOS 14 check in a new VM (the user)
- [x] UTM VM "macOS for Ember macOS14" with macOS 14.6.1 (the newest full macOS 14 IPSW,
  `UniversalMac_14.6.1_23G93_Restore.ipsw` from Apple's CDN), automatic updates off.
- [x] With `-a`: everything passed but two things, fixed in `-b`: the Timer presets and
  Keep awake times cut off three-digit numbers and sat low (the number field's empty label
  kept room in the form; now hidden), and Settings opened behind the app in front (now in
  front of every app on 14). Also changed at the user's request, on every macOS: Slow and
  Fast in the other sliders' grey, beside the slider. With `-b` all passed (2026-12-12).
- [x] The macOS 15 check in its VM and a look on macOS 26 with the same build (2026-12-12).
  The shelf's AirDrop button cannot be reached in a VM (no notch, no pill), so on 14 and 15
  only the compiler vouches for it; it is checked on the user's Mac.
- [x] No Gatekeeper warning on the first opening in the VM: the DMG came through the shared
  folder, which carries no "downloaded from the internet" mark, so this says nothing about
  what macOS 14 users see.

### Task 2b: Two look changes asked during the check (the user's Mac)
- [x] The wings' text 11 pt, not 12 (every live activity), so the timer's "23:29" clears the
  wing's edge; the website's Timer card follows (`.wing-text`).
- [x] A selected shelf item: a light outline and a white check in its top-left corner, as
  well as the soft highlight (the user's reference picture).
- [x] Also for 1.1, the user's asks: selecting on the shelf without ⌘ and with a box that
  scrolls the row, the × on one item at most, a dragged selection in the order it was made
  (docs/plans/file-shelf.md, part 6). Checked by the user on macOS 26.6.2. None of these
  show in the VMs (no notch), so the macOS 14 and 15 checks with `-b` still hold.

### Task 3: Make it public (only after Task 2 passes)
- [x] `scripts/release.sh` writes `minimumSystemVersion` 14.0 for new appcast entries; the
  entries already in `site/appcast.xml` keep 15.0 (those builds need 15).
- [x] "macOS 14 or later" in CLAUDE.md and `docs/vision.md`.
- [x] "macOS 14 or later" in `site/index.html` (badge and FAQ), README (requirements and the
  download button's alt text) and both download button pictures in `assets/`: made, then put
  back on 2026-12-12 so the commit before 1.1 does not claim it publicly; redone at release
  (with the wording for Macs without a notch).
- [x] The release checklist (`docs/roadmap.md`, milestone 3): smoke-test on macOS 14 and 15
  before each public release. A dated entry in `docs/decisions.md` replacing the 15.0 minimum.
- [x] The release notes: "Ember now runs on macOS 14 Sonoma" under New, and the requirements
  line (docs/releases/1.1.md).
- [x] The site, README and download buttons redone for 1.1 (2026-12-16 to 12-18: every Mac
  and macOS 14, the cards' panels in the top row, the Any screen card); uncommitted until
  the release.

### Task 3b: The last changes in the VMs (the user)
- [x] `ember-1.1-a.dmg` (2026-12-18, `DRY_RUN=1 scripts/release.sh 1.1`: x86_64 arm64, 14.0
  minimum; About still says 1.0.2, as every dry run) in the shared folder. In the macOS 14
  and 15 VMs: the panel opens with every tab in the top row on the left; Keep awake as
  Pop-up shows the cup and its menu; Settings → Shelf's Trash switch, also on onboarding's
  Shelf page (Show Welcome Again), and a file removed with it on lands in the Trash; with
  music or a timer the capsule is 120 wide, the cover and equalizer near its ends; the open
  panel's tabs and gear clear of its round corners. All passed on both (the user, 2026-12-18).

### Task 4: Release
- [x] 2026-12-18: 685 tests (and 80 site tests) passed from a clean build; `scripts/release.sh 1.1`
  made 1.1 build 5, and every check below passed: x86_64 and arm64, 14.0 minimum in the
  app, the DMG and the appcast entry, signed with Ember Code Signing, the zip's Sparkle
  signature verified and its length (5345120) matching the feed, `SUPublicEDKey` matching
  the keychain's key, the DMG's checksum valid. Before that: 632 tests passed from a clean build. `scripts/release.sh 1.1` on 2026-12-12: 1.1
  build 5. Then 1.1 grew (Macs without a notch and external displays, the user's choice), so
  the run's version change, appcast entry and Updates page were put back and the rest
  committed; the script runs again at release. That first run's checks, to repeat then: arm64 and x86_64, macOS 14.0 minimum (app, DMG and the
  appcast entry), signed with Ember Code Signing, the zip's Sparkle signature verified and
  its length matching the feed, the app's `SUPublicEDKey` matching the signing key, the
  DMG's checksum valid.
- [x] Published by the user (2026-12-18): commit, tag v1.1, push, then the GitHub Release from
  the tag.
- [ ] The update checked on the user's Mac (from 1.0.2) and in the macOS 15 VM; in the macOS
  14 VM, the DMG downloaded from the Release in Safari, to see the Gatekeeper warning macOS 14
  users get (the shared-folder copy showed none) and add a line for it to the install steps
  if it differs from macOS 15's.

## Part 5: release 1.1.1 (Keep awake, and the app's protection)

### Task 1: Protect the app
- [x] The check in `scripts/release.sh`, seen refusing 1.1's build first; then the hardened
  runtime, the two entitlements, and no debugging permission in a release (2026-12-23).
- [x] 692 tests passed on the hardened Debug build (macOS 26.6.2). The Release build opens
  and loads Sparkle, an injected library is refused, and it meets 1.1's signing requirement,
  so macOS should see the same app and keep its permissions.
- [x] The user's check, from Xcode Run (2026-12-23, all passed): Music or Spotify shows and answers its buttons;
  calendar events and reminders show, and a reminder can be ticked off; the volume and
  brightness keys show in the pill; AirDrop from the shelf opens.

### Task 2: Release 1.1.1
- [x] The notes finished (Requirements, Install, Feedback).
- [x] Before it is published, the update from 1.1 tried locally, as in Part 1, Task 3
  (2026-12-23): GitHub's own 1.1, in Applications, updated itself to a practice 1.1.1 (build
  5.1) from a feed on this Mac only; Ember opened again, and macOS's log shows no permission
  prompt, with Accessibility, Calendar and Reminders still allowed. The first try updated
  Xcode's own copy instead: move that one away first, and check which one runs.
- [x] `scripts/release.sh 1.1.1` made build 6 (2026-12-23): 693 app tests and 158 site tests
  pass, and the checks listed in Part 4, Task 4 passed.
- [x] The DMG opened in the macOS 14 and macOS 15 VMs, the first protected version there: it
  opens, the panel opens, Settings opens, Check for Updates… answers. Passed on both (the
  user, 2026-12-23).
- [x] Published by the user (2026-12-23): commit, tag v1.1.1, push, then the GitHub Release
  from the tag. GitHub took about two minutes to serve the new downloads. The user's own
  Ember then updated itself from the public feed.

## Part 6: release 1.1.2 (Settings opens and closes like any other app's window)

- [x] The fix checked by the user on macOS 26 and in the macOS 14 and 15 VMs, from a test DMG
  of the same code (2026-12-24; docs/plans/settings.md, Part 21). 697 app tests pass.
- [x] `scripts/release.sh 1.1.2` made build 7 (2026-12-24), and the checks listed in Part 4,
  Task 4 passed.
- [x] Published by the user (2026-12-24): commit, tag v1.1.2, push, then the GitHub Release.
  The downloads, the feed, the notes and the Updates page live, the same as the files built.
- [x] The update installed on the user's Mac (2026-12-24), from a test copy of the next version.

## Part 7: release 1.1.3 (the notch tells you about updates)

- [x] The notice checked by the user on macOS 26 and in the macOS 14 and 15 VMs, from a test
  copy that found the real 1.1.2 (2026-12-24; docs/plans/auto-updates.md, Part 2). 712 app
  tests pass.
- [x] `scripts/release.sh 1.1.3` made build 8 (2026-12-24), and the checks listed in Part 4,
  Task 4 passed.
- [x] Published by the user (2026-12-24): commit, tag v1.1.3, push, then the GitHub Release.
  The downloads, the feed, the notes and the Updates page live, the same as the files built.
- [x] 1.1.3 on the user's Mac, installed from the website's download like a new user
  (2026-12-24). The settings were kept.

## Part 8: release 1.2 (Clipboard history)

- [x] The update from the public 1.1.3 tried in the macOS 15 VM with practice builds of 1.2
  (2026-12-25; docs/plans/clipboard-history.md).
- [x] `scripts/release.sh 1.2` run once (2026-12-25) and the checks listed in Part 4, Task 4 passed;
  it also met 1.1.3's signing requirement, with the same entitlements. Then the tab icons changed
  (docs/plans/settings.md, Part 22), so the run's version change, appcast entry and Updates page
  were put back.
- [x] `scripts/release.sh 1.2` run again (build 9, 2026-12-25), with the same checks. From a clean
  build 748 app tests pass, and 120 site tests.
- [x] The Soon tag off Clipboard history on the website.
- [x] The finished DMG opened in the macOS 14 and 15 VMs: all fine, the shortened clipboard icon too
  (the user, 2026-12-25).
- [x] Published by the user (2026-12-25): commit, tag v1.2, the GitHub Release, then the push of
  `main`. In this order the feed never names a download that is not there yet. The downloads,
  the feed, the notes, the home page and the Updates page live, the same as the files built.
- [ ] The update from 1.1.3 to the real 1.2.
