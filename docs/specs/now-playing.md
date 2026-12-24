# Milestone 2, feature 3 design: Now Playing (#1)

Date: 2026-11-12. Status: built 2026-11-12 (plan: docs/plans/now-playing.md).

## Goal

Show what Apple Music or Spotify is playing, and control it, from the notch: the album
art and an equalizer in the closed pill's wings while music plays, and a full player in
the open panel.

When this is done, a user can play a song in Spotify, see its cover and a moving
equalizer beside the notch with a glow in the cover's colour, open the panel, drag the
scrubber, and skip to the next song.

## Why only Apple Music and Spotify

Since macOS 15.4 Apple blocks third-party apps from the private framework (MediaRemote)
that reports what any app is playing. The community workaround (mediaremote-adapter,
used by Boring Notch) runs Apple's `/usr/bin/perl` to reach it: it relies on an
undocumented exception Apple could close, and most likely needs the App Sandbox off.
Ember instead asks the two players directly with Apple Events, a documented API that
works inside the sandbox. Browsers, YouTube and podcast apps are not covered.

## What the user sees

### Closed pill while music plays

- The wings stay out for as long as music **plays**: the album art (rounded) in the left
  wing, a small animated equalizer in the right wing. The equalizer is a looping
  animation, not real audio levels (Ember cannot read those).
- **Glow:** the cover's dominant colour, whatever it is, so it changes with each song and
  carries its mood. Black, white and grey pixels are left out; of the rest, the hue
  covering the most area wins, vivid pixels counting more. Covers with almost no colour
  (black and white) glow soft white; songs without a cover glow Ember rose.
- **Paused or stopped:** the wings go; the pill returns to rest.

### Which lasting activity wins

The wings show one lasting activity at a time:

1. "Time's up" always wins: it is an alert.
2. If the user last closed the panel on the **Music** tab and a song plays, the song wins:
   they chose to see it. The timer keeps running in its tab.
3. Otherwise a running or paused timer wins over music: the user started it on purpose
   and it is about time.

When the timer ends (and "Time's up" is seen) or is cancelled, the music comes back by
itself. Brief alerts (battery) show over all of them for their few seconds, as before.

### Open panel: tabs

- The top row gets a tab row on the left: **Music | Timer**, as icons only since
  2026-11-12 (the name shows on hover and is read by VoiceOver). The battery stays on the
  right.
- **Which tab the panel opens on:** when the wings show something, its tab (the song:
  Music; a countdown or "Time's up": Timer). When they show nothing, the tab the panel
  was last closed on (Music at launch). This builds feature #32.

### Music tab

```
┌─ [♫ Music] [⏱ Timer] ───── notch ──────── 73% 🔋 ┐
│  ┌────┐  Song title                      [app] │
│  │ 💿 │  Artist                                 │
│  └────┘  1:12 ━━━━━━━━──────────────── 3:40     │
│                 ⏮    (⏯)    ⏭                   │
└─────────────────────────────────────────────────┘
```

- Artwork, title and artist (each cut with "…" if too long), the player's icon, a
  scrubber with the time played and the length, and previous / play-pause / next.
  (Layout as of 2026-11-14; the details are in the bullets below.)
- While the Music tab shows a song, the open panel glows in that song's colour, like the
  closed pill; "Nothing playing" glows Ember rose and the Timer tab the timer's orange
  (`PanelTab.glowColor`, since 2026-11-12). Only the panel's
  shape glows; nothing inside it (artwork, icons, text) casts a glow.
- **Dragging the scrubber** seeks when released.
- **Which player** (since 2026-11-14): the player's own app icon (19 pt), read from the
  installed app at run time, sits at the right end of the title's line, so it is clear
  whether the song comes from Music or Spotify. Its name shows on hover. Ember ships no
  player logos.
- **Clicking the cover, the title, the artist or the player's icon** opens that player
  (brings it to the front) and closes the panel, so it does not stay over the player;
  since 2026-11-14. **Open Music** / **Open Spotify** close the panel the same way.
- **Spotify-style scrubber and controls** (since 2026-11-14, with #11): the scrubber is a
  thin capsule bar (4 pt, as thick as Spotify's) with a white fill on grey, shared with the
  volume and brightness strip (`CapsuleBar`, see docs/specs/volume-brightness.md), with
  the time played left of it and the length right of it. Clicking anywhere on it seeks
  there; dragging moves the fill and seeks on release, and the bar stays where it was let
  go. While the pointer is on the bar, as in Spotify: a time label above the pointer, and a
  light grey track from the fill to the pointer when it is ahead. No knob (the user tried
  one and preferred the bar without). Previous and next are
  `backward.end.fill` / `forward.end.fill` in light grey (white on hover); play/pause is
  black on a filled white circle.
- **A paused song** (the player is open with a song loaded) shows with its play button,
  so one click resumes it.
- **Neither player open:** "Nothing playing" and buttons **Open Music** and **Open
  Spotify**, only for the apps that are installed.

### Which player

- If one player is playing, it is shown.
- If both are playing, the one that started playing last.
- If neither is playing, the one whose state changed last (its paused song shows).
- **Ember never launches a player by itself.** Asking a closed app anything with Apple
  Events would open it, so Ember checks that the player is running first. Only the Open
  buttons launch a player.

### Permissions

- The first time Ember talks to Music, macOS asks **"Ember wants to control Music"**;
  the same for Spotify. Ember explains why in that prompt ("to show what is playing and
  control playback from the notch").
- Declining means Ember shows nothing for that player and offers no controls for it;
  the user can allow it later in System Settings → Privacy & Security → Automation.
- The README documents the Automation permission (project rule for new permissions).

### The song when it changes (planned 2026-11-22, built 2026-11-23)

Asked 2026-11-22. A switch in Settings → Music, **Show the song when it changes**, on by
default.

```
        ┌──── wings ────┐ notch ┌──── wings ────┐
        │              Song title               │   ← the strip, as volume's,
        │                Artist                 │     a line taller
        └───────────────────────────────────────┘
```

- When the playing song changes, the pill grows down like it does for the volume and
  brightness (docs/specs/volume-brightness.md) and shows the new song: the title, and
  under it the artist in smaller grey text, centred, each cut with "…" (no symbol: asked
  2026-11-23 after the first look). It stays
  about 2.5 s, then the pill goes back up.
- **Skipping fast:** a new song while the strip is down keeps the strip down; the old
  name leaves and the new one comes in (the same blur used by the wings' content), and
  the 2.5 s start again. The pill does not go up and down between songs.
- **Volume and brightness come first:** when the volume or brightness changes while the
  song's name shows, or at the same time as the song changes, the strip shows the volume
  or brightness. When that strip goes, the pill goes back up; the song's name does not
  come back.
- Not shown when the music starts or resumes on the same song, while the panel is open,
  or while Ember is hidden in a full-screen app. It shows whatever the wings show (the
  song, the timer or nothing).
- A song counts as new when its player, title, artist or album differ from the song before
  and it is playing; a song skipped to while paused shows once it plays
  (`NowPlayingLook.isNewSong`). Opening the panel takes the strip away.
- Built as `SongReadout` (`NowPlayingModel.onSongChange`), `PillController.showSong` and
  `SongStrip`; the strip is 44 points (`PillMetrics.songStripHeight`), the level's 32 plus a
  line. Saved under `showsSongOnChange`.

### Arranging the buttons (planned 2026-11-22)

Asked 2026-11-22; Atoll's palette of slots is the reference, the look and the rules are
Ember's own. In Settings → Music, **Buttons** replaces Show shuffle and Show repeat:

```
  Buttons
     ⇄    ⏮    (⏯)    ⏭    ↻          ← the Music tab's row, as it looks
  ───────────────────────────────
  Spare:   ⟲10   10⟳   ☆              ← drag up to add, down to remove
```

- The row is a preview of the Music tab's buttons. Dragging a button moves it; dragging
  it down to Spare takes it out; dragging a spare one up adds it where it is dropped.
- Play/pause stays in the middle and cannot be removed.
- Spare starts with Shuffle and Repeat, so the default row is today's. Back and forward
  10 seconds (#46, built 2026-11-23) joined Spare: ⟲10 and 10⟳ jump back or forward 10
  seconds from where the song is, never past its start or end (`NowPlayingLook.jumpTarget`),
  through the same seek as the bar. The favourite star (#40) joins when it is built.
- **Default row (changed 2026-12-04, the user's choice):** ⟲10, previous, play/pause, next,
  10⟳, with an empty place at each end; Shuffle and Repeat spare
  (`MusicButtonRow.standard`). Until then the 10-second jumps started in Spare. A row
  someone already arranged and saved stays as it is.
- Reset to Defaults on the Music page brings back the default row.
- **Agreed 2026-11-23:** two places on each side of play/pause: the inner ones next to it,
  the outer ones at the panel's edges (where shuffle and repeat sat). An empty place stays
  empty, so play/pause never moves. **Changed the same day:** three places on each side, so
  every button (Previous, Next, Shuffle, Repeat, ⟲10, 10⟳) can be in the row at once; the
  seven places are spread evenly across the width, in the tab and the preview
  (`MusicButtonLayout`). A row saved with four places keeps its buttons on their sides. Dropping a button on a place that has one swaps the
  two (a spare one dropped there sends the other to Spare). The preview looks like the
  Music tab: a small black strip with the white buttons and the white play/pause circle;
  an empty place shows a faint dashed circle. Spare is a row of the same icons below it.
  Previous and Next can go to Spare too. Saved under `musicButtons` (six places, left to
  right; empty is ""), `MusicButtonRow`. Show shuffle and Show repeat (`showsShuffle`,
  `showsRepeat`) are gone and not carried over.

## How it is built

The pill learns to draw artwork and an equalizer in the wings, but still knows nothing
about music or timers: the app delegate decides which lasting activity it shows.

### Key files

| Unit | File | What it does | Depends on |
|---|---|---|---|
| Track | `Ember/NowPlaying/Track.swift` | `Track` (title, artist, album, length, position and when it was read, playing or not, artwork) and the player it came from. Pure. | Foundation |
| Player choice | `Ember/NowPlaying/PlayerChoice.swift` | Which player's track to show, by the rules above. Pure. | Track |
| Cover colour | `Ember/NowPlaying/CoverColor.swift` | The glow colour: the cover's dominant hue (not its average, which mixes colours into grey); soft white for covers without colour. Pure rule plus reading the cover's pixels. | SwiftUI `Color` |
| Music look | `Ember/NowPlaying/NowPlayingLook.swift` | The playing activity (artwork left, equalizer right, cover colour glow), the time text (`1:12`, `1:02:05`). Pure. | Live activity |
| Players | `Ember/NowPlaying/Player.swift`, `PlayerScripts.swift` | Read the current track and send play/pause, next, previous and seek through short AppleScript commands (`NSAppleScript`). Never run while the player is closed. Spotify's artwork is downloaded from its artwork URL. | Track, AppKit |
| Now Playing model | `Ember/NowPlaying/NowPlayingModel.swift` | Listens to the players' change notices (`com.apple.Music.playerInfo`, `com.spotify.client.PlaybackStateChanged`) and to apps opening and quitting; reads the players on a change; publishes the chosen track; advances the position on its own clock between changes; hands the pill the playing activity. | Players, choice, look |
| Lasting choice | `Ember/Activity/LastingChoice.swift` | Picks the one lasting activity for the wings: "Time's up" > a waiting update (docs/specs/auto-updates.md) > timer or music, by the user's choice in Settings. Pure. | Live activity |
| Live activity (changed) | `Ember/Activity/LiveActivity.swift` | Can carry artwork instead of a symbol in the left wing, and an equalizer instead of text in the right wing. | SwiftUI |
| Pill view (changed) | `Ember/Pill/PillView.swift` | Draws the artwork and the equalizer in the wings. | Live activity |
| Panel (changed) | `Ember/Panel/PanelView.swift`, `PanelTabs.swift` | The tab row and which tab the panel opens on. | Timer model, Now Playing model |
| Music tab | `Ember/NowPlaying/NowPlayingPanelView.swift` | The player in the panel. | Now Playing model |
| App delegate (changed) | `Ember/EmberApp.swift` | Creates the Now Playing model; passes the timer's and the music's lasting activities through the lasting choice to `PillController.setOngoing`. | All of the above |
| Entitlements | `Ember/Ember.entitlements`, build settings | For the players: `com.apple.security.automation.apple-events`, which the hardened runtime needs, and the Automation prompt text (`NSAppleEventsUsageDescription`). The sandbox-only ones went with the App Sandbox (2026-11-14). | — |

The change notices' names are the players' own and not documented by Apple (like the
screen-lock notification the timer uses); they have been stable for many years. If they
ever stop arriving, the panel still reads the players when it opens.

## Gotchas

- Never send an Apple Event to a player that is not running: it would launch it.
- Music announces a pause two or three times. Reads wait 0.3 s for the notices to settle, and
  a read replaced by a newer one is dropped, even after its cover has loaded; otherwise an
  old "playing" answer lands last. A command cancels a read under way for the same reason.
- The players' notices must be heard with `addImmediateObserver`: once Ember has been active
  (Settings open), macOS holds other apps' notices back. A freshly launched Ember does not
  show the fault.
- A player does not announce everything (a seek, for one), so the open Music tab reads it
  again every 2 s. Never in the background.
- `NSAppleScript` is not safe across threads (docs/performance.md, "Known").
- The equalizer must stay in Core Animation: redrawn by SwiftUI it cost 6.5% CPU.
- The glow takes the cover's dominant hue, not its average, which turns most covers grey.
- Spotify can repeat all or nothing from outside; only Music can repeat one song.
- Spotify gives a song's length in milliseconds, Music in seconds.

## Tests

- Unit tests: player choice (each rule), cover colour (bright colours kept, dark and grey
  fall back, no artwork falls back), time text, the playing activity, the lasting choice
  (each order), which tab the panel opens on, the position advancing between changes.
- Manual checks on the MacBook:
  1. The Automation prompt appears for Music and for Spotify; allowing it works.
  2. Spotify playing: cover and equalizer in the wings with the cover's colour; pausing
     hides the wings.
  3. Apple Music playing: the same.
  4. Panel: title, artist, artwork, time; play/pause, next, previous; dragging the
     scrubber seeks.
  5. Both players open: the rules for which one shows.
  6. Neither open: "Nothing playing" with Open buttons for the installed apps; Ember
     never opens a player by itself.
  7. A timer while music plays: closed on Timer, the timer takes the wings; closed on
     Music, the song does; "Time's up" always does, and hovering opens Timer; the panel
     opens on the tab of what the wings show.
  8. Declining the Automation prompt: nothing breaks; nothing shows for that player.

## Risks to check early

- **Apple Events from the sandbox:** the Automation prompt appears and commands work
  with the scripting-targets entitlement, for both players. Checked in the plan's first
  task, before anything depends on it.
- **Artwork:** reading Music's artwork data and downloading Spotify's artwork in the
  sandbox. Checked in the same task.

## Not in this feature

- Other players (browsers, YouTube, podcasts): not reachable without MediaRemote.
- Real audio levels in the equalizer.
- Shuffle, repeat and back / forward 10 seconds: a later feature, each switched on in
  Settings (#33).
- Volume and liking songs.
