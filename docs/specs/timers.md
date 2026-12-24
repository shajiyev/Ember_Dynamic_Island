# Milestone 2, feature 2 design: timers (#13)

Date: 2026-11-11. Status: built 2026-11-11; Timer tab redesigned (design B) 2026-11-15
(plan: docs/plans/timers.md, part 2).

## Goal

One countdown timer, set and controlled in the open panel, shown in the closed pill's
wings while it runs, and announced with a glow and a sound when it reaches zero.

It also extends the live-activity pattern from the battery feature:
- **Lasting activities:** a feature can keep content on the pill for as long as it
  likes and update it (the countdown), not only for a few seconds.
- **Activities that last until seen:** "Time's up" stays until the user hovers over or
  clicks the pill.
- **Activities without a glow:** wings can show without the glow.

When this is done, a user can open the panel, click "5m", click Start, close the panel,
watch `4:59` count down in the wings, and five minutes later see the pill glow with a
bell and hear a sound.

## What the user sees

### Open panel

The Timer tab is built like the Music tab ("Music mirror", chosen 2026-11-15 from three
mockups; the first version had grey macOS buttons). A 96-point tile sits where the
song's cover would be, the time where its title would be, and the same row of controls
below: a plain icon, the white circle, a plain icon.

```
 ┌──────┐  ▴    ▴    ▴
 │ ◯ ⏱ │  0 : 25 : 00            (5m) (25m) (45m)        stopped
 │      │  ▾    ▾    ▾
 └──────┘           ↺    ( ▶ )    +1

 ┌──────┐  0:18:42
 │ ◔ ⏱ │  Ends at 14:35                                    running
 │      │  6:18 ━━━━━━━━──────────────────────── 25:00
 └──────┘           ✕    ( ⏸ )    +1
```

**The tile:** a rounded square like the cover, with a ring and the `timer` symbol in the
timer's orange. The ring is grey while stopped and fills in orange as the run goes on
(time gone ÷ length of the run).

**The buttons** are the Music tab's plain ones (shared, `Ember/Panel/PanelButtons.swift`):
light-grey symbols that turn white under the pointer, each in a slot of the same width.
The main one is the timer's own (since 2026-11-15, `StopwatchButton`): the white circle
with a black symbol, drawn as a stopwatch, with a crown on top and a small button at the
upper right, a fifth smaller than the Music tab's circle. A dimmed button is faded. The
presets are soft round chips that brighten under the pointer.

**Nothing moves between the Music and Timer tabs** (since 2026-11-15): in both, the
column beside the tile is as tall as the tile and ends with the controls, so the controls
sit level with the tile's bottom; the timer's taller time reaches up past the tile
instead. With the plain buttons' equal slots, the main button's centre is the same on
both tabs. The stopwatch is scaled down around that centre without changing the space it
takes.

**Setting a time (the timer is stopped):**
- The time in 30-point digits. Three units: hours (0–23), minutes (0–59), seconds
  (0–59). Each has a small ▲ above it, which adds 1, and ▼ below it, which takes 1 away.
- Each unit wraps inside itself: ▼ at 0 goes to its top (23 or 59), ▲ at the top goes
  to 0. A unit never changes its neighbour. The longest timer is `23:59:59`.
- Pressing an arrow steps once. Holding it repeats after 0.4 seconds, about 10 steps a
  second, until released.
- Presets **5m, 25m, 45m**, at the right end of the time's line, set the whole time in
  one click (for example `0:05:00`).
- Controls: **Reset** (`arrow.counterclockwise`) · **Start** (stopwatch, `play.fill`) ·
  **+1**. Start and Reset are dimmed at `0:00:00`. Reset sets the time back to
  `0:00:00`, so a new time can be set from scratch.

**Running or paused:**
- The time left without arrows, counting down normally (`1:00` → `0:59`). Under it,
  "Ends at 14:35" in the Mac's own time format while running, "Paused" while paused.
- Below that, a bar like the Music tab's scrubber (`CapsuleBar`), with the time gone on
  the left and the length of the run on the right. It cannot be dragged.
- Controls: **Cancel** (`xmark`) · **Pause** (stopwatch, `pause.fill`) or **Resume**
  (stopwatch, `play.fill`) · **+1**.
- The arrows and presets are gone: they only set the time of a stopped timer.
- Cancel returns to setup with the time that was last set.

**+1** adds a minute (tooltip "Add 1 minute"). Stopped, it adds to the time set. Running
or paused, it adds to this run: the time left, the ring and the bar grow, but the time
set, which Cancel and "Time's up" return to, stays. Nothing goes past `23:59:59`; near
it, +1 adds only what is left.

### Kept in reserve: design A, "Light touch"

The user liked this one too and may switch to it. It keeps the first version's layout and
only swaps the buttons for the Music tab's:
- Left: the 36-point digits with ▲/▼ arrows, as in the first version. While a timer runs
  the arrows are dimmed and a thin `CapsuleBar` (no labels) under the digits shows the
  time gone.
- Right, centred in a column: the 5m · 25m · 45m chips, then the controls: white circle
  (Start / Pause / Resume) and one plain icon beside it (Reset while stopped, Cancel
  while running or paused). No +1, no tile, no "Ends at".

Mockups of today's first version, A, B and a third option (C, "Wide") at real size:
`docs/mockups/timer-tab.html`. Switching to A means rewriting only
`TimerPanelView.swift` (and dropping `TimerRing.swift`); the shared buttons and
`Countdown` stay.

### Closed pill while running

- The left wing shows the `timer` symbol in the timer's orange, #FF7A1E (`TimerLook.color`);
  the right wing shows the time left in white. While paused, the left wing shows `pause.fill` instead and the time left
  stays still.
- The pill glows the timer's orange while the timer runs or is paused
  (`TimerLook.runningGlowColor`; chosen on screen, see docs/decisions.md). The orange
  stays when Ember's own glow became rose (2026-11-12): timers are orange in Apple's
  Clock app. The open panel's Timer tab glows the same orange.
- Wing text, to fit a 34-point wing:
  - under an hour: minutes and seconds, `24:59`, `0:42`
  - from an hour up: hours and minutes, `1h25`, `23h59`
- A battery alert takes over the wings for its few seconds; the countdown then comes back.

### At zero: "Time's up"

- The wings show the `bell.fill` symbol and `0:00` in a brighter amber, #FFA826, with an
  amber glow, so it stands apart from the orange running glow and the low-battery yellow.
- The system sound "Glass" plays, then repeats every 2 seconds until "Time's up" is seen,
  for at most 1 minute.
- It plays only once if nobody can be watching: the screen is locked or off, or the Mac
  slept through the end (the timer is found finished more than 2 seconds late). Locking
  the screen or sleeping the Mac while it repeats stops the repeats.
- Hovering over or clicking the pill counts as seeing it: the sound stops at once.
  "Time's up" stays in the wings until the panel opens, so the pill grows straight from
  the wings into the panel; if the pointer leaves first, it goes then.
- If the panel is open at that moment, the user is looking at it: the sound plays once
  and "Time's up" counts as seen at once.
- A battery alert during "Time's up" takes over the wings for its few seconds; "Time's
  up" then comes back.
- The timer is back in setup with the last time set, so one click on Start runs it again.

### Edge cases

- **Sleep:** the countdown works from its end time. After the Mac wakes, the time left
  is correct, or "Time's up" shows at once if the end time has passed.
- **Quitting Ember** cancels the timer. Nothing is saved between launches.

## How it is built

The pill module still knows nothing about features. The timer hands the pill
`LiveActivity` values like the battery does, through a second, lasting slot.

### Key files

| Piece | File | Job | Depends on |
|---|---|---|---|
| Live activity (changed) | `Ember/Activity/LiveActivity.swift` | `duration` becomes optional: a value for brief activities, none for lasting ones. `glowColor` becomes optional: none means no glow. New `endsWhenSeen` flag. | SwiftUI `Color` |
| Pill controller (changed) | `Ember/Pill/PillController.swift` | Two slots. **Brief:** `show(_:)` as today, kept for its duration (battery). **Ongoing:** new `setOngoing(_:)`; the feature sets it, replaces it every second, or clears it with nil. The pill shows the brief activity if there is one, otherwise the ongoing one, and is active while either exists. Hovering over or clicking the pill clears an ongoing activity marked `endsWhenSeen`; one set while the panel is open is treated as seen at once. | Live activity |
| Pill view (changed) | `Ember/Pill/PillView.swift` | Draws the shown activity. An activity without a glow colour gets wings but no glow and no edge line. | Controller |
| Timer setting | `Ember/Timer/TimerSetting.swift` | Hours, minutes, seconds; step up or down one unit with wrapping inside the unit; total seconds; set from a preset. Pure. | Nothing |
| Countdown | `Ember/Timer/Countdown.swift` | The rules: setup → running (end time) → paused (time left) → setup, on cancel or at zero. Gives the time left and whether it has finished for a given clock time, so sleep is just a clock jump. Keeps the length of the run for the ring and bar, and adds a minute (+1). Pure, no timers. | Timer setting |
| Timer look | `Ember/Timer/TimerLook.swift` | The running and "Time's up" activities, symbols, colours, sound name, presets, the short wing text, and the glow-while-running value. Pure. | Live activity |
| Timer model | `Ember/Timer/TimerModel.swift` | Owns the setting and the countdown, ticks once a second while running, hands the current activity (or none) to the pill through a closure, and plays the sound at zero. | Countdown, look |
| Timer panel | `Ember/Timer/TimerPanelView.swift` | Design B: the tile, the time (with arrows while stopped), presets or "Ends at" and the bar, and the control row. | Timer model, timer ring, panel buttons |
| Timer ring | `Ember/Timer/TimerRing.swift` | The 96-point tile with the orange progress ring and the `timer` symbol. | Timer look |
| Panel buttons | `Ember/Panel/PanelButtons.swift` | The white circle button and the plain hover-bright button, shared with the Music tab. | SwiftUI |
| Hold-repeat button | `Ember/Timer/HoldRepeatButton.swift` | A button that acts once on press and repeats while held (after 0.4 s, about 10 times a second). | SwiftUI |
| Panel content (changed) | `Ember/Panel/PanelView.swift` | The body shows the timer panel instead of the placeholder. | Timer panel |
| App shell (changed) | `Ember/EmberApp.swift` | Creates the timer model and connects its activity to `controller.setOngoing`. | All of the above |

`PillModel` (the open/close rules) does not change. Battery alerts use the brief slot as
before; their values gain only the explicit "brief" duration they already have.

## Gotchas

- The end is a clock time, not a count of ticks, so sleep is only a jump of the clock.
- The model updates at once on Start, Resume and +1; waiting for the next tick showed the old
  time for a moment.
- "Time's up" is cleared when the panel opens, not on hover, or the pill shrinks to rest
  before it grows into the panel. Hover only stops the sound.
- The sound rings once, without repeating, when nobody can hear it: the screen locked or off,
  or the Mac asleep at the end.
- The screen lock's notices (`com.apple.screenIsLocked`, `screenIsUnlocked`) are not
  documented by Apple, and must be heard with `addImmediateObserver`. If they stop, the sound
  repeats for up to a minute while locked.
- The ring's arc is always drawn, and hidden at zero, so a change sweeps instead of fading.
- The timer keeps its own orange (#FF7A1E), and "Time's up" its amber: neither is Ember rose.

## Tests

- **Unit tests**, written before the code they test:
  - Timer setting: up and down in each unit; wrapping at both ends of hours (0, 23),
    minutes and seconds (0, 59); units independent of each other; total seconds; presets.
  - Countdown: start, pause, resume, cancel; time left during a run and across a pause;
    finishing exactly at the end time; a clock jump past the end (sleep); cancel and
    finish both return to setup with the last set time; start is refused at zero.
    Redesign (part 2): +1 while stopped, running and paused; the time set stays when a
    run grows; the 23:59:59 cap; the run's length and time gone, across a pause and a +1.
  - Timer look: wing text at 0:59, 59:59, 1:00:00 and 23:59:59; the running, paused and
    "Time's up" activities' symbols, colours, glow and `endsWhenSeen`; the line under
    the time ("Ends at …", "Paused", none while stopped).
  - Pill controller: an ongoing activity makes the pill active and stays; replacing and
    clearing it; a brief activity shows over it and the ongoing one returns when the
    brief one ends; hovering or clicking clears an `endsWhenSeen` activity but not a
    plain ongoing one; an `endsWhenSeen` activity set while open is not shown after
    closing.
- **Build check** after each change.
- **Manual checklist** on a real MacBook:
  1. Arrows step each unit and wrap inside it; holding repeats; presets set the time;
     Start is dimmed at 0:00:00.
  2. Start: the panel counts down, arrows and presets dim, Pause and Cancel show.
  3. Pause holds the time; Resume continues from it; Cancel returns to the last set time.
  4. Closed pill: timer icon and time left, no glow; `1h25` style from an hour up.
  5. A simulated battery alert during the countdown takes over, then the countdown returns.
  6. At zero: bell, `0:00`, orange glow and the sound; hovering clears it; the panel
     shows setup with the last time.
  7. At zero with the panel open: the sound plays and nothing stays on the pill after
     closing.
  8. Sleep the Mac during a short timer and wake it after the end: "Time's up" shows.
  9. The glow comparison: switch the glow-while-running value on, compare, record the choice.
  10. Everything from the battery and milestone 1 checklists still works.

## Risks to check early

- **Press-and-hold in a panel that never takes focus.** Clicks already work in the
  panel; a held press and its release must reach the button too. The plan's first task
  checks this.
- **Sound in the App Sandbox.** System sounds are expected to play without permission;
  checked with the first "Time's up".

## Code reused from Atoll

None planned.

## Not in this feature (coming in future features)

Typing a time with the keyboard (needs the panel to take keyboard focus, which Ember
avoids so far; worth designing on its own), several timers at once, named timers, a
stopwatch, a setting to choose the sound, and the tab row.
