# Performance

What Ember costs the Mac, measured before the first release (docs/plans/release.md,
Task 1). Release build, MacBook Pro 14" (Apple silicon), macOS 26.6.2, 2026-11-23.
Sampled once a second with `top` (CPU, energy impact, idle wake-ups, memory) for 20–60 s
per state; `leaks` and `footprint` for memory.

## Results

| State | CPU | Energy impact | Idle wake-ups/s | Notes |
|---|---|---|---|---|
| Rest: pill closed, resting glow on | 0.00 % (max 0.1 %) | 0.00 | 0 | 20 MB just after launch |
| A song playing: cover and equalizer in the wings | **0.00 %** | 0.00 | 0 | Was 6.5 % (fixed, below) |
| A timer running in the wings | **0.21 %** | 0.21 | 0 | Was 5.7 %, peaks 27 % (fixed, below) |
| Keep awake on | 0.00 % | 0.00 | 0 | Its 15-second check does not show |
| Panel open on Music, a song playing | 2.9 % (max 7.7 %) | 2.9 | 0 | The player is re-read every 2 s while the tab shows |
| Panel open on Timer, running | 0.54 % | 0.54 | 0 | |
| Panel open on Calendar | 0.69 % | 0.69 | 0 | |
| Panel open on Shelf | 0.27 % | 0.27 | 0 | |
| Volume keys, about one press every 2 s | 10.8 % (max 26 %) | 10.8 | 0 | Only while pressing (see below) |

**Memory:** 20 MB footprint after launch; 64 MB after the panel, every tab and Settings
had been opened. Since 2026-11-24 the Settings window is built at launch and kept (so it
opens in front at once; docs/decisions.md): 60 MB just after launch instead of 23 MB,
about 37 MB, measured the same way on the same build with and without it. In the fresh
test account, after using the panel and Settings, Activity Monitor showed 75 MB. **Leaks:** 288 small leaks (14 KB) after the first session and 290 (19 KB)
after 11 minutes of heavy use (songs skipped, every tab, volume keys, a timer): they do not
grow. Recorded with `MallocStackLogging`, none comes from Ember's code: they are one
connection Apple's App Intents framework opens at launch to a Shortcuts service that is not
running (`com.apple.linkd.autoShortcut`, "[no process]") and never cleans up. (A Debug
build shows thousands more, from Debug's own bookkeeping; only Release counts.)

## Fixed during the audit

- **The equalizer** in the wings was redrawn by SwiftUI 24 times a second, and with it the
  whole pill: 6.5 % CPU for as long as music played. It is now drawn with Core Animation
  (`EqualizerView`): each bar's bounce is handed to macOS once and played by the system at
  the display's own rate. 0.00 %, and smoother.
- **The glow** was redrawn with its blur every time the wings' content changed, so a
  running timer's countdown cost 5.7 % (with the glow off: 0.2 %). The glow is now its own
  equatable view (`PillLight`): SwiftUI redraws it only when the light itself changes.
  0.21 %.

## The pointer watch (#28), 2026-12-13

With Show on = The screen with the pointer, the island follows the pointer between screens.
Measured on the Release build, a MacBook and a monitor connected, as Ember's CPU time over
20 s, twice each; "moving" is the pointer circling over one screen, 60 moves a second.

| Build | Still | Moving |
|---|---|---|
| Before #28's Task 6 (no pointer watch) | 0 % | 0–0.05 % |
| Pointer events (`NSEvent` global + local monitors) | 0–0.35 % | 2.25–2.5 % |
| A look 5 times a second (`IslandScreens.watchPointer`) | 0.10–0.15 % | 0.10 % |

With Hide automatically on, a second look watches the top of the screen 10 times a second
(only for a capsule with the setting on): **0.20–0.25 %**, still or moving, both looks
together (2026-12-13).

A sample showed Ember's own code almost absent with the event monitors: the cost was macOS
delivering every pointer movement to the app. The look runs only while there is something
to follow (that setting and more than one screen), so a MacBook alone pays nothing.

## Clipboard history (#16), 2026-12-24

On, Ember compares the clipboard's change count twice a second, and reads the clipboard only
when it has changed. Release build, macOS 26.6.2, pill at rest, nothing copied, as Ember's CPU
time over 20 s, twice each (steps of 0.05 %):

| Clipboard | CPU |
|---|---|
| On | 0.05 %, 0.05 % |
| Off | 0.10 %, 0 % |

No difference that can be measured.

## Known, kept for after the beta

- **Animations of the pill's size** (a level strip coming and going, the panel opening and
  closing) redraw the glow's blur every frame, because the glow follows the shape: about
  10 % while pressing the volume keys. A burst while something moves, not a lasting cost.
  Cheaper: drawing the glow with Core Animation.
- **The Music tab** re-reads the player every 2 s while it shows, and each read compiles its
  AppleScript again: 2.9 %, only while the tab is open. Cheaper: compile each script once
  and run them on one thread of their own (NSAppleScript is not safe across threads).
