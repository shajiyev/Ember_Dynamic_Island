# Auto-updates Implementation Plan

**Goal:** Ember checks for, downloads and installs signed updates with Sparkle.

**Spec:** docs/specs/auto-updates.md.

**Build and test:** as in docs/plans/settings.md (clean `Build/Products` first; Debug and
Release with no warnings).

## Part 1: Sparkle

### Task 1: Set-up (the user, once)
- [x] Add the Sparkle package in Xcode (File → Add Package Dependencies…,
  `https://github.com/sparkle-project/Sparkle`, Up to Next Major from 2.0, product
  Sparkle to the Ember target).
- [x] Make the EdDSA key with Sparkle's `generate_keys` (kept in the keychain); give the
  public key for `Config/Info.plist`. Back up the private key (`generate_keys -x`) and the
  Ember Code Signing certificate (exported with its key) outside the repository.

### Task 2: The updater
- [x] Tests first: the feed address, the public key and system profiling off are in the
  built Info.plist; Check for Updates and the switch are found in search on About.
- [x] `Updater`, Check for Updates… in the menu and About, the switch. CLEAN, TEST, BUILD
  (Debug and Release, no warnings): 565 tests pass.

### Task 3: The release script
- [x] `scripts/release.sh`: version, Release build signed with Ember Code Signing, zip and
  DMG, `sign_update`, the appcast entry. Checked with a dry run that writes to
  `build/release/` only: a universal app signed with Ember Code Signing, the zip and DMG,
  a signature that `sign_update --verify` accepts (2026-11-23).
- [x] The user checks on screen (Check for Updates with an empty appcast says Ember is up
  to date; a real update before the first release, on the release checklist). Checkpoint
  and commit.

## Part 2: The notice in the notch (2026-12-24)

Spec: docs/specs/auto-updates.md, "The notice in the notch". For 1.1.3.

**Architecture:** `NotchUserDriver`, a subclass of Sparkle's standard user driver, holds back
an update the daily check found and puts it in `UpdateNotice`. The app delegate shows the
notice in the wings (`LastingChoice`) and `PanelSelection` decides when the panel opens on its
card. The card's answer goes back through the notice to Sparkle. Downloading and installing
stay Sparkle's.

### Task 1: The rules
**Files:** `Ember/Updates/UpdateNotice.swift` (new: `UpdateNotice`, `UpdateLook`),
`Ember/Activity/LastingChoice.swift`, `PanelSelection` in `Ember/Panel/PanelTabs.swift`; tests
in `UpdateNoticeTests` (new), `LastingChoiceTests`.
- [x] Tests first: a choice answers once and clears the notice; withdrawing answers nothing;
  in the wings the update comes before the timer and the song (changed 2026-12-24, after the
  user tried it), and "Time's up" before the update; the panel opens
  on the card, but not for a calendar heads-up, a file drag or a fresh drop; a tab picked, a
  file drag or an answer takes the card away; reopened, the card is back.
- [x] The code; the tests pass.

### Task 2: The driver and the card
**Files:** `Ember/Updates/NotchUserDriver.swift` and `Ember/Updates/UpdateCard.swift` (new),
`Ember/Updates/Updater.swift`, `Ember/Panel/PanelView.swift`, `PanelTabs.swift`,
`PanelRail.swift` (no tab selected while the card shows), `Ember/EmberApp.swift`.
- [x] The driver: only for an update the daily check found, with an island to show it on;
  Check for Updates… while a notice waits opens Sparkle's window.
- [x] The card in the panel's body, under the top row.
- [x] Debug builds: Simulate Update Notice in the menu.
- [x] After the user tried it (2026-12-24): the update in front of a running timer, blue, See
  all the changes on the card, no automatic installs
  (`SUAllowsAutomaticUpdates`), and the notice stays when Sparkle's window is closed without a
  choice.
- [x] TEST in Xcode (697 tests before, 712 now) and BUILD (Debug and Release, no warnings).

### Task 3: By hand
- [x] The user, from Xcode Run: Simulate Update Notice; the wings, the card and its buttons.
- [x] The user, from a test DMG with an older build number: the real daily check against the
  live feed shows the notice; Later, Skip and Update do what they say; Update installs.
  All works on macOS 26, and 1.1.2 installed (2026-12-24).
- [x] macOS 14 and 15 in the VMs (2026-12-24).
