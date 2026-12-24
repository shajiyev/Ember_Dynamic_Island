# Auto-updates (#27)

Agreed with the user 2026-11-23.

## What and why

Bug fixes and new versions reach users without them looking for them. Ember is free and
not notarized, so it is not in the App Store; it updates itself with **Sparkle**, the
open-source updater most Mac apps outside the App Store use (MIT licence, fine with
GPL-3.0). It is Ember's first outside dependency, added as a Swift package.

## How it works for the user

- Once a day Ember reads a small file online, the **appcast**, which lists its versions.
  When a newer one is there, Sparkle's own window shows a small card in Ember's look (since
  2026-12-24; before, all the notes): the glow at its top, "What's new in Ember <version>",
  the version's one-line summary and **See all the changes**, which opens the website's
  Updates page. It follows light and dark. Below it are **Install Update**,
  **Remind Me Later** and **Skip This Version**. Install downloads it, replaces Ember and
  opens it again. Nothing installs without the user's click.
- Sparkle asks on the second launch whether to check automatically (its standard
  question); the answer can be changed in Settings.
- **Check for Updates…** in Ember's menu bar menu and in Settings → About checks at once.
- **Settings → About → Check for updates automatically** (on once agreed): the daily check.
- The check sends nothing about the Mac: Sparkle's anonymous system profile stays off. It
  is the one network call the website's privacy promise allows.

## The notice in the notch (built 2026-12-24, for 1.1.3)

What the daily check shows first, so an update arrives the way Ember's other news does. The
window above stays as the place where an update is read about and installed.

- **The closed notch:** a live activity with a download symbol on the left, the version
  ("1.1.3") on the right, and the glow. It stays until the user chooses, so it cannot be
  missed or lost. It comes before a running timer and the song, which wait behind it. Only
  alerts show over it, and it comes back after them: battery and calendar for a few seconds,
  and "Time's up", which rings until it is seen.
- **Its colour** is a blue of its own, #2E8FFF: the symbol, the glow and the Update button.
  No other activity of Ember's uses it, and there is no setting for it.
- **Hovering over it or clicking it** opens the panel on a card instead of the tabs: Ember's
  icon, "Ember 1.1.3 is available", the version you have, and three buttons. Closing the
  panel without choosing keeps the notice.
  - **Update** closes the panel and opens the window above, in front. The notice stays:
    closing that window, or pressing Esc in it, is not a choice, and Update opens it again.
    Install Update, Skip This Version and Remind Me Later in the window end the notice as the
    card's buttons do. An install that is cancelled or fails brings it back.
  - **Remind Me Later** brings the notice back with the next daily check. After it, and
    after Skip This Version, the panel stays open on its usual tab.
  - **See all the changes**, outlined and apart from the three, closes the panel and opens
    getember.online/updates. It is not a choice: the notice keeps waiting.
  - **Skip This Version** says nothing more until a newer version. Check for Updates… still
    offers the skipped one.
- **The tabs stay in reach:** files dragged to the notch open the Shelf, and a fresh
  drop, a screenshot or a calendar heads-up opens its own tab. The tab icons stay above the card, none of them selected; one click
  leaves the card for that tab until the panel opens again.
- **Straight to the window, as today:** Check for Updates…, also while a notice waits, and
  when no screen has an island.
- **How:** Ember's own user driver, a subclass of `SPUStandardUserDriver`, holds an update
  found by the daily check and gives Sparkle no answer until the user installs, skips or
  postpones it, so Sparkle's window can be closed and opened again. Downloading, checking and
  installing stay Sparkle's.
- **Seen from the version after the one that brings it:** the notice belongs to the Ember
  that is installed when an update comes out.

## Trust

- Every update is signed with an **EdDSA private key** made once by Sparkle's
  `generate_keys`. It lives only in the login keychain of the Mac that makes releases;
  never in the repository, never on GitHub's servers. Ember carries the matching public
  key (`SUPublicEDKey`) and refuses any download not signed with it.
- The app itself is signed with the self-made **Ember Code Signing** certificate
  (decisions 2026-11-15). Releases use the same certificate, so macOS sees the same app
  after an update and keeps its permissions (Accessibility, Automation, Calendar).
- **Ember is protected against other programs loading code into it** (since 1.1.1; decisions 2026-12-23): the
  hardened runtime is on in every build, and a release carries no debugging permission
  (`get-task-allow`). `Ember/Ember.entitlements` holds what the hardened app still needs:
  Apple Events (Music, Spotify), Calendars, and `disable-library-validation`, without which
  macOS refuses Sparkle and Ember does not open, because the self-made certificate has no
  Team ID. `scripts/release.sh` stops if any of this is wrong. A new feature that needs the
  camera, microphone, location, contacts or photos needs its entitlement there too.
- **Both keys must be backed up** outside the Mac and outside the repository (an encrypted
  disk or a password manager). Losing the EdDSA key means installed copies can never be
  updated again; losing the certificate means every user re-allows the permissions after
  the next update.

## Where things live

| What | Where |
|---|---|
| The appcast | `https://www.getember.online/appcast.xml`, the file `site/appcast.xml`, deployed with the website. Ember's own address, so hosting can change without breaking installed copies. |
| The update (zip) and the DMG | The GitHub Release of each version (`…/releases/download/v1.1/Ember-1.1.zip`). |
| The keys | The release Mac's login keychain, plus the backups. |

## Releasing a version

First write the notes in `docs/releases/<version>.md` (the script stops without them):
their first paragraph is the summary the update window shows, so keep it to one sentence.

`scripts/release.sh <version>` on the release Mac:
1. sets the version (marketing version, and the build number one higher), builds Release
   signed with Ember Code Signing, without Xcode's debugging permission, and checks the
   app's protection ("Trust" above);
2. makes `Ember-<version>.zip` (for Sparkle) and `Ember.dmg` (for first downloads) in
   `build/release/` (ignored by git). The DMG keeps one name in every release, so the
   README's download button (`releases/latest/download/Ember.dmg`) always gets the newest
   (live since the launch, 2026-12-20; until then a "Coming soon" picture, not a link);
3. signs the zip with Sparkle's `sign_update` (the key from the keychain);
4. adds the version to `site/appcast.xml` with its signature, size, the download address
   and the update window's card: `scripts/update-window.html` with the version and the
   notes' first paragraph filled in (tested in `site/tests/updates-page.test.mjs`). Without
   `sparkle:releaseNotesLink`, which Sparkle would show instead;
5. rebuilds the website's Updates page (`site/updates/`, `scripts/updates-page.mjs`) from
   the appcast and the notes (docs/specs/landing-page.md, "The Updates page").

Then, by hand: commit the version change, the appcast and the Updates page, tag it `v<version>` and push
(the site deploys the appcast), then create the GitHub Release from the tag with the zip,
the DMG and the notes in `docs/releases/<version>.md`:
`gh release create v<version> build/release/Ember.dmg build/release/Ember-<version>.zip
--title "Ember <version>" --notes-file docs/releases/<version>.md --verify-tag`.
Installed copies see it within a day.

## Before the first release

- Check a real update: install version N on a test account, publish N+1, update from the
  app, and confirm the permissions are kept.

## Not in this feature

- Silent installs, beta channels, delta updates.
- Building releases on GitHub's servers (the keys would have to go there).

## How it is built

| Unit | File | What it does |
|---|---|---|
| Updater | `Ember/Updates/Updater.swift` | Sparkle's updater with Ember's user driver; Check for Updates; the automatic check switch; the notice. |
| User driver | `Ember/Updates/NotchUserDriver.swift` | Sparkle's standard windows, except that an update found by the daily check goes to the notice first. |
| The notice | `Ember/Updates/UpdateNotice.swift` | The waiting version and the user's one answer; knows nothing about Sparkle. `UpdateLook`: the wings. |
| The card | `Ember/Updates/UpdateCard.swift` | The panel's body while the notice waits. `PanelSelection.showsUpdate` decides when. |
| The wings | `Ember/Activity/LastingChoice.swift` | The notice's place: before the timer and the song, after "Time's up". |
| Info | `Config/Info.plist` (outside the synced folder) | Sparkle's keys: `SUFeedURL`, `SUPublicEDKey`, `SUEnableSystemProfiling` and `SUAllowsAutomaticUpdates` (off). Merged with the generated Info.plist. |
| Menu and About | `EmberApp.swift`, `AboutPage.swift` | Check for Updates…, the switch. |
| Release | `scripts/release.sh` | The steps above. |

## Gotchas

- Sparkle opens the window of an update it found by itself behind other apps. After Update on
  the card, the driver calls `showUpdateInFocus()` too, so the window comes to the front.
- Sparkle gives the same answer (dismiss) for its window's close button, Esc and Remind Me
  Later. The driver tells them apart by pointing the Remind Me Later button at itself first
  (`watchRemindMeLater()`). It relies on that button's action in Sparkle's window: a test
  fails if a new Sparkle changes it, and closing then means later again. Check it by hand
  after every Sparkle update.
- Check for Updates… while a notice waits reaches the driver as `showUpdateInFocus()`, not as
  a new check.
- Sparkle's "Automatically download and install updates" is off for everyone since 1.1.3
  (`SUAllowsAutomaticUpdates` in `Config/Info.plist`), also for those who had ticked it: with
  it, an update installed quietly and the notice seldom showed.
- Debug builds have **Simulate Update Notice** in the menu. It is not a real update: Update
  there runs Check for Updates….

## Tests

`EmberTests/UpdateNoticeTests.swift` (the answer, the wings, when the card shows),
`LastingChoiceTests` (its place in the wings), `UpdaterTests` (the feed, the key, privacy).
The driver itself needs a real update from Sparkle, so it is checked by hand: an app with an
older build number against the live feed. Sparkle checks at launch when a day has passed, so
delete `SULastCheckTime` from Ember's preferences file before each launch.
