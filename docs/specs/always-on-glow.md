# Design: always-on glow (#29), resting style

Date: 2026-11-11. Status: built 2026-11-11.

## Goal

While nothing is happening, the notch keeps a soft Ember glow instead of being invisible.
It is on by default; Settings → Glow turns it off, which brings back the invisible rest.

## What the user sees

- **At rest:** a soft Ember glow (`PillStyle.glowColor`, Ember rose #D9776B since 2026-11-12; first #FF7A1E) around the notch,
  and a thin brighter line that traces both sides and the bottom of the notch, fading out
  towards the top of the screen.
- **Alerts, "Time's up" and the open panel** are unchanged; they flare to their full glow.
- **A running or paused timer** still has no glow, so the notch goes dark during a
  countdown. How the timer and the always-on glow work together is decided separately.

## Values

The first ones, from 2026-11-11. Today's defaults, chosen again on 2026-11-20, are in
`PillStyle.swift` and docs/specs/settings.md, "Glow".

Chosen by eye on a 14" MacBook Pro with temporary sliders and menu items (removed afterwards):

| Value | Rest | Active (unchanged) |
|---|---|---|
| Glow strength (opacity) | 0.6 | 0.85 |
| Glow spread (radius) | 8 | 10 |
| Glow pushed down | 0 (centred) | 5 |
| Edge line thickness | 2 | 1 |
| Edge line fully bright at | 60% of the height (fades in from the top) | 100% (fades in from the middle) |
| Edge line outside the shape | 6 at each side, 0 at the bottom | 0 |

## How it works

- **One switch:** Settings → Glow (`AppSettings.alwaysOnGlow`). Off gives the old invisible
  rest.
- **The edge line lies wholly outside the shape, touching it** (since 2026-11-15, in every
  state; see docs/decisions.md). At rest the shape is exactly the notch, with no top flare,
  so the line runs just outside the physical notch's edges, where the screen has pixels.
  (Until then the resting shape had flares that made its black 12 points narrower than the
  notch, and the line was drawn 6 points out at each side to make up for it.)
- **Rest stops at the reported notch height,** like the active pill
  (`PillMetrics.bottomExtension` 0). The physical notch is about 0.5 point taller than
  macOS reports, so the black ends inside it and the notch hides the top half point of the
  edge line below it.
- **The notch is centred on the screen.** macOS reports the notch as the gap between the
  menu bar areas beside it, which are whole points (663 left, 664 right on a 14" MacBook
  Pro), so their edges put it half a point left of the physical notch. Ember keeps the
  reported width and centres it, so both sides of the line are equally far out.

## Key files

- `Ember/Pill/PillStyle.swift`: each state's glow and edge line (`edgeOutset`).
- `Ember/Pill/GlowSettings.swift`: the glow after the user's settings; `AppSettings.glow`
  builds it.
- `Ember/Pill/PillView.swift` (`PillLight`): draws the glow and the edge line.
- `Ember/Pill/NotchGeometry.swift`: the rest shape and `PillMetrics.bottomExtension`.

## Gotchas

- The edge line lies wholly outside the shape in every state. Centred on the edge, the notch
  hid its inner half beside the notch but not below it.
- At rest the black must be exactly the notch: no flare at the top.
- The line below the notch looks slightly thinner than beside it (the notch hides its top half
  point). Accepted.
- On a 1× screen never draw the line on a half-point frame (docs/specs/no-notch-screens.md,
  Gotchas).

## Tests

- Geometry: the notch is centred on the screen; rest is exactly the reported notch.
- Style: rest glows, softer than active and centred; the rest edge line starts at the top
  and lies outside the shape; active and open are unchanged.
- On screen: the line traces both sides and the bottom evenly, seen from straight on.
