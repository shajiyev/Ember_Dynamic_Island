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

## The notice in the notch (designed 2026-12-24, not built)

What the daily check shows first, so an update arrives the way Ember's other news does. The
window above stays as the place where an update is read about and installed.

- **The closed notch:** a live activity with a download symbol on the left, the version
  ("1.1.3") on the right, and the glow. It stays until the user chooses, so it cannot be
  missed or lost. It comes before the song; a running timer and "Time's up" come before it,
  and brief alerts (battery, a calendar heads-up) show over it as they do over everything.
- **Hovering over it or clicking it** opens the panel on a card instead of the tabs: Ember's
  icon, "Ember 1.1.3 is available", the version you have, and three buttons. Closing the
  panel without choosing keeps the notice.
  - **Update** closes the panel and opens the window above, in front. The changes are read
    from there, so nothing on the card leads away from the update.
  - **Remind Me Later** brings the notice back with the next daily check.
  - **Skip This Version** says nothing more until a newer version. Check for Updates… still
    offers the skipped one.
- **The tabs stay in reach:** while a timer has the notch, the panel opens as usual; files
  dragged to the notch open the Shelf.
- **Straight to the window, as today:** Check for Updates…, also while a notice waits, and
  when no screen has an island.
- **How:** Ember's own user driver, a subclass of `SPUStandardUserDriver`, holds back an
  update found by the daily check and gives Sparkle the card's answer (dismiss or skip), or
  passes the update on to Sparkle's window. Downloading, checking and installing stay
  Sparkle's.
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
| Updater | `Ember/Updates/Updater.swift` | Sparkle's standard updater controller; Check for Updates; the automatic check switch. |
| Info | `Config/Info.plist` (outside the synced folder) | Sparkle's keys: `SUFeedURL`, `SUPublicEDKey`, `SUEnableSystemProfiling` (off). Merged with the generated Info.plist. |
| Menu and About | `EmberApp.swift`, `AboutPage.swift` | Check for Updates…, the switch. |
| Release | `scripts/release.sh` | The steps above. |
