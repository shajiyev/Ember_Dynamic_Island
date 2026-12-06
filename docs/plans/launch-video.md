# Launch video Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A 21-second, 1080 × 1080 Apple-style film for Ember 1.0's launch: a MacBook opens,
the camera pushes into the notch, the glow lights on the music's hit, the camera pulls back
and Ember says hello. Rendered to an MP4 with music and two sounds of our own.

**Architecture:** `timeline.js` turns any second into plain numbers (pure, tested).
`film.js` draws those numbers onto a page (`index.html` + `film.css`). `render.mjs` serves
the repo, drives headless Chrome through its debugging connection, and saves one exact PNG
per frame. `sounds.mjs` makes the glow swell and the chime as WAV files (pure, tested).
`make.sh` runs both and joins frames, music and sounds with ffmpeg.

**Tech Stack:** HTML/CSS/ES modules, Node 24 (`node --test`, built-in `WebSocket`), Google
Chrome headless, ffmpeg (Homebrew). No npm packages.

## Global Constraints

- Spec: `docs/specs/launch-video.md`. Square 1080 × 1080, 30 fps, 21 s (630 frames).
- App defaults, read from code (as in `site/styles.css`, "The hero's pill"): notch 185 × 32,
  bottom corners 14; rest glow 75% / 6 / 55%, 2 pt line; open panel body 464 × 187 with
  flares 19, bottom corners 24, glow 80% / 10 / 60%, 1 pt line; Ember rose `#D9776B`;
  open spring response 0.38, damping 0.8; hello content in 0.3 s after 0.1 s; writing
  2.5 s after 0.3 s; "Welcome to Ember" 2.5 s after opening, 0.5 s fade, white at 65%.
- The hello line is imported from `site/hello.js`, never copied.
- Moments: lid 1–4 s, screen wakes 4–5.5 s, push 5.5–8 s, glow 8 s, pull back 9.5–11.5 s,
  panel opens 13 s, "Welcome to Ember" 15.5 s, end card 17.5 s.
- Music: user's Pixabay track (not in the repo), from 0:22; its hit at 0:30.0 lands on 8 s.
- No Apple logo or Apple assets anywhere. No personal paths in committed files.
- Output (not committed): `~/Documents/Ember Assets/LinkedIn/ember-launch.mp4` and
  `ember-launch-thumbnail.png`.
- The user makes every commit; each task ends with a paste-ready commit command.

## Files

| File | Role |
|---|---|
| `marketing/launch-video/timeline.js` | Pure: second → what's on screen |
| `marketing/launch-video/tests/timeline.test.mjs` | Its tests |
| `marketing/launch-video/index.html` | The film's markup: studio, MacBook, pill, end card |
| `marketing/launch-video/film.css` | The look |
| `marketing/launch-video/film.js` | Draws a second; `?t=` still or a live loop |
| `marketing/launch-video/render.mjs` | Headless Chrome → PNG frames |
| `marketing/launch-video/sounds.mjs` | Pure sound makers + script writing two WAVs |
| `marketing/launch-video/tests/sounds.test.mjs` | Their tests |
| `marketing/launch-video/make.sh` | Frames + sounds + music → MP4 and thumbnail |

---

### Task 1: The timeline

**Files:**
- Create: `marketing/launch-video/timeline.js`
- Test: `marketing/launch-video/tests/timeline.test.mjs`

**Interfaces:**
- Produces: `FPS` (30), `DURATION` (21), `AT` (moments), `progress(t, start, end)`,
  `easeInOut(x)`, `easeOut(x)`, `spring(seconds, {response, damping})`, `OPEN_SPRING`,
  `CAMERA`, `cameraAt(t) → {zoom, x, y}`, `frameAt(t) → {dark, lid, sweep, screen,
  camera, glow, bloom, panel, content, write, welcome, endCard, logo, words[3]}`.
  `lid` is 1 closed → 0 open; `panel` is 0 rest → 1 open (overshoots slightly); the rest
  run 0 → 1. Camera `x, y` are world points (the lid's top-left is 0, 0; the screen starts
  at 24, 24; the notch's middle is x 780).

- [ ] **Step 1: Write the failing tests**

```js
// marketing/launch-video/tests/timeline.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { frameAt, cameraAt, spring, AT, DURATION, FPS } from '../timeline.js';

const near = (a, b, within = 1e-6) => assert.ok(Math.abs(a - b) <= within, `${a} is not ${b}`);

test('it starts in black, the lid closed and the screen off', () => {
  const frame = frameAt(0);
  assert.equal(frame.dark, 1);
  assert.equal(frame.lid, 1);
  assert.equal(frame.screen, 0);
  assert.equal(frame.glow, 0);
});

test('the lid is open by 4 s and the screen awake by 5.5 s', () => {
  assert.equal(frameAt(AT.lidEnd).lid, 0);
  assert.equal(frameAt(AT.wakeEnd).screen, 1);
});

test("the glow lights on the music's hit at 8 s, with a bloom that fades", () => {
  assert.equal(frameAt(7.99).glow, 0);
  assert.equal(frameAt(7.99).bloom, 0);
  assert.equal(frameAt(8).bloom, 1);
  assert.equal(frameAt(9).glow, 1);
  assert.ok(frameAt(10).bloom < 0.02);
});

test("the camera is on the notch at 8 s and frames the screen's top at 11.5 s", () => {
  near(cameraAt(8).zoom, 3.6);
  near(cameraAt(8).y, 64);
  near(cameraAt(11.5).zoom, 1.25);
  near(cameraAt(11.5).y, 174);
});

test('the camera never jumps between frames', () => {
  for (let i = 1; i < DURATION * FPS; i++) {
    const a = cameraAt((i - 1) / FPS);
    const b = cameraAt(i / FPS);
    assert.ok(Math.abs(Math.log(b.zoom / a.zoom)) < 0.1, `zoom jumps at frame ${i}`);
    assert.ok(Math.abs(b.y - a.y) < 30, `y jumps at frame ${i}`);
  }
});

test("the panel opens at 13 s with the app's spring: a slight overshoot, then settled", () => {
  assert.equal(frameAt(AT.open).panel, 0);
  const values = Array.from({ length: 60 }, (_, i) => frameAt(AT.open + i / FPS).panel);
  const most = Math.max(...values);
  assert.ok(most > 1.01 && most < 1.1, `peak ${most}`);
  near(frameAt(15).panel, 1, 0.005);
});

test('a spring with damping 1 never overshoots', () => {
  for (let s = 0; s < 2; s += 0.01) assert.ok(spring(s, { response: 0.38, damping: 1 }) <= 1);
});

test('hello writes from 13.3 to 15.8 s; Welcome to Ember fades in from 15.5 s', () => {
  assert.equal(frameAt(13.3).write, 0);
  assert.equal(frameAt(15.8).write, 1);
  assert.equal(frameAt(15.5).welcome, 0);
  assert.equal(frameAt(16).welcome, 1);
});

test('the end card covers the film by 18.3 s and its words are in by 20 s', () => {
  assert.equal(frameAt(17.5).endCard, 0);
  assert.equal(frameAt(18.3).endCard, 1);
  assert.deepEqual(frameAt(20).words, [1, 1, 1]);
});
```

- [ ] **Step 2: Run them to see them fail**

Run: `node --test marketing/launch-video/tests/*.test.mjs`
Expected: FAIL, `Cannot find module '.../timeline.js'`.

- [ ] **Step 3: Write the timeline**

```js
// marketing/launch-video/timeline.js
// The launch film's timeline (docs/specs/launch-video.md): everything on screen as plain
// numbers for any second `t`, so each frame is drawn exactly, and the same every time.
// Pure, no DOM, so `node --test` can run it; film.js draws what it returns.

export const FPS = 30;
export const DURATION = 21;

/** The storyboard's moments, in seconds. */
export const AT = { lidStart: 1, lidEnd: 4, wakeEnd: 5.5, glow: 8, open: 13, endCard: 17.5 };

const clamp01 = (x) => Math.min(Math.max(x, 0), 1);
const lerp = (a, b, x) => a + (b - a) * x;
/** How far `t` has come from `start` to `end`, 0–1. */
export const progress = (t, start, end) => clamp01((t - start) / (end - start));
export const easeInOut = (x) => (x < 0.5 ? 4 * x ** 3 : 1 - (-2 * x + 2) ** 3 / 2);
export const easeOut = (x) => 1 - (1 - x) ** 3;

/** SwiftUI's spring from 0 to 1, `seconds` after it starts. */
export function spring(seconds, { response, damping }) {
  if (seconds <= 0) return 0;
  const w = (2 * Math.PI) / response;
  if (damping >= 1) return 1 - Math.exp(-w * seconds) * (1 + w * seconds);
  const wd = w * Math.sqrt(1 - damping ** 2);
  return 1 - Math.exp(-damping * w * seconds)
    * (Math.cos(wd * seconds) + ((damping * w) / wd) * Math.sin(wd * seconds));
}

/** The panel opens with the app's spring at the default speed (PillTiming). */
export const OPEN_SPRING = { response: 0.38, damping: 0.8 };

/** Where the camera looks: from each key to the next, the zoom and the world point at the
    frame's middle. `inOut` moves are the push and the pull; `linear` ones a slow drift. */
export const CAMERA = [
  { at: 0, zoom: 0.52, x: 780, y: 640 },
  { at: 5.5, zoom: 0.58, x: 780, y: 620, ease: 'linear' },
  { at: 8, zoom: 3.6, x: 780, y: 64, ease: 'inOut' },
  { at: 9.5, zoom: 3.75, x: 780, y: 64, ease: 'linear' },
  { at: 11.5, zoom: 1.25, x: 780, y: 174, ease: 'inOut' },
  { at: DURATION, zoom: 1.36, x: 780, y: 174, ease: 'linear' },
];

export function cameraAt(t) {
  const next = CAMERA.findIndex((key) => key.at > t);
  if (next <= 0) {
    const { zoom, x, y } = next === 0 ? CAMERA[0] : CAMERA.at(-1);
    return { zoom, x, y };
  }
  const from = CAMERA[next - 1];
  const to = CAMERA[next];
  const raw = progress(t, from.at, to.at);
  const way = to.ease === 'inOut' ? easeInOut(raw) : raw;
  // The zoom moves evenly in steps of ×, so a big push feels as steady as a small one.
  return { zoom: from.zoom * (to.zoom / from.zoom) ** way, x: lerp(from.x, to.x, way), y: lerp(from.y, to.y, way) };
}

export function frameAt(t) {
  const sinceGlow = t - AT.glow;
  return {
    dark: 1 - easeInOut(progress(t, 0, 2.2)),            // black over all, lifting
    lid: 1 - easeInOut(progress(t, AT.lidStart, AT.lidEnd)),
    sweep: progress(t, AT.lidStart, AT.lidEnd),          // light across the aluminium
    screen: easeOut(progress(t, AT.lidEnd, AT.wakeEnd)),
    camera: cameraAt(t),
    glow: easeOut(progress(t, AT.glow, AT.glow + 0.6)),  // the resting glow, 0 → the app's
    bloom: sinceGlow >= 0 ? Math.exp(-sinceGlow / 0.5) : 0, // extra light as it lights up
    panel: spring(t - AT.open, OPEN_SPRING),
    content: progress(t, AT.open + 0.1, AT.open + 0.4),
    write: easeInOut(progress(t, AT.open + 0.3, AT.open + 2.8)),
    welcome: easeOut(progress(t, AT.open + 2.5, AT.open + 3)),
    endCard: easeInOut(progress(t, AT.endCard, AT.endCard + 0.8)),
    logo: easeOut(progress(t, AT.endCard + 0.4, AT.endCard + 1.4)),
    words: [0, 1, 2].map((n) => easeOut(progress(t, AT.endCard + 0.7 + 0.2 * n, AT.endCard + 1.5 + 0.2 * n))),
  };
}
```

- [ ] **Step 4: Run the tests to see them pass**

Run: `node --test marketing/launch-video/tests/*.test.mjs`
Expected: 9 tests, all pass.

- [ ] **Step 5: Checkpoint** (doc-only check for the user; no hand test yet) and give the
  commit command:

```bash
git add marketing/launch-video/timeline.js marketing/launch-video/tests/timeline.test.mjs docs/specs/launch-video.md docs/plans/launch-video.md && git commit -m "Added the launch video's design and its timeline" && git push
```

---

### Task 2: The film page and the frame renderer

**Files:**
- Create: `marketing/launch-video/index.html`, `film.css`, `film.js`, `render.mjs`

**Interfaces:**
- Consumes: `frameAt`, `DURATION`, `FPS` from `timeline.js`; `helloPath()` from `site/hello.js`.
- Produces: `window.film = { draw(t), ready }` on the page; `node render.mjs <folder>`
  writes `0000.png … 0629.png`; `node render.mjs <folder> --at 2.5,8.3` writes `at-2.5s.png …`.

- [ ] **Step 1: The markup**

```html
<!DOCTYPE html>
<!-- marketing/launch-video/index.html -->
<html lang="en">
<head>
<meta charset="utf-8">
<title>Ember launch film</title>
<link rel="stylesheet" href="film.css">
</head>
<body>
<!-- Ember's launch film (docs/specs/launch-video.md). ?t=8.5 shows one moment; without it
     the film plays on a loop. render.mjs draws it frame by frame for the video. -->
<div class="frame">
  <div class="camera">
    <div class="mac">
      <div class="deck"><div class="keyboard"></div><div class="trackpad"></div></div>
      <div class="lip"></div>
      <div class="lid">
        <div class="lid-back"></div>
        <div class="lid-front">
          <div class="screen">
            <div class="menubar">
              <span class="menu-items"><b>Finder</b><span>File</span><span>Edit</span><span>View</span><span>Go</span><span>Window</span><span>Help</span></span>
              <span class="menu-items">
                <svg width="16" height="12" viewBox="0 0 16 12"><path d="M8 11.5 5.6 9a3.4 3.4 0 0 1 4.8 0zM3.5 7a6.4 6.4 0 0 1 9 0l-1.2 1.2a4.7 4.7 0 0 0-6.6 0zM1.2 4.7a9.6 9.6 0 0 1 13.6 0l-1.2 1.2a7.9 7.9 0 0 0-11.2 0z"/></svg>
                <svg width="22" height="11" viewBox="0 0 28 14"><rect x="1" y="1" width="23" height="12" rx="3.5" fill="none" stroke="currentColor" stroke-width="1.5" opacity=".5"/><rect x="3" y="3" width="15.6" height="8" rx="2"/><path d="M25.75 5v4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" opacity=".5"/></svg>
                <span>Sat 6 Dec&nbsp; 10:30</span>
              </span>
            </div>
            <div class="pill">
              <span class="flare flare-left"></span>
              <span class="flare flare-right"></span>
              <span class="light"></span>
              <div class="pill-body">
                <!-- The app's first-launch greeting, as on the website's hero (site/index.html). -->
                <div class="hello">
                  <svg class="hello-word" width="190" height="66" viewBox="2 1 84 32">
                    <defs>
                      <linearGradient id="hello-ink" gradientUnits="userSpaceOnUse" x1="-2.06" y1="0" x2="88.06" y2="0">
                        <stop offset="0" stop-color="#D9786B"/>
                        <stop offset="0.333" stop-color="#ED739E"/>
                        <stop offset="0.667" stop-color="#A87AF2"/>
                        <stop offset="1" stop-color="#6B9EFF"/>
                      </linearGradient>
                    </defs>
                    <path class="hello-line" fill="none" stroke="url(#hello-ink)" stroke-width="2.42" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                  <p class="hello-welcome">Welcome to Ember</p>
                </div>
              </div>
            </div>
            <div class="screen-off"></div>
          </div>
        </div>
      </div>
    </div>
  </div>
  <div class="end-card">
    <!-- The logo's E and its glow (assets/Ember_logo.svg), without its square. -->
    <svg class="end-logo" width="200" height="272" viewBox="300 120 1000 1360" aria-hidden="true">
      <defs>
        <filter id="logo-wide" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="36"/></filter>
        <filter id="logo-close" x="-40%" y="-40%" width="180%" height="180%"><feGaussianBlur stdDeviation="12.6"/></filter>
        <g id="logo-e">
          <rect x="452.5" y="266.6" width="323.3" height="1065.4" rx="37.7"/>
          <rect x="824.2" y="266.6" width="323.3" height="321.9" rx="37.7"/>
          <rect x="824.2" y="638.4" width="323.3" height="321.9" rx="37.7"/>
          <rect x="824.2" y="1010.1" width="323.3" height="321.9" rx="37.7"/>
        </g>
      </defs>
      <use href="#logo-e" fill="#D9776B" filter="url(#logo-wide)"/>
      <use href="#logo-e" fill="#D9776B" opacity="0.6" filter="url(#logo-wide)"/>
      <use href="#logo-e" fill="#F2A496" filter="url(#logo-close)"/>
      <use href="#logo-e" fill="#F2A496" opacity="0.7" filter="url(#logo-close)"/>
      <use href="#logo-e" fill="#FFF1E2"/>
    </svg>
    <h1 class="word">Ember</h1>
    <p class="word tagline">A Dynamic Island for your MacBook</p>
    <p class="word site">Free&nbsp; ·&nbsp; getember.online</p>
  </div>
  <div class="dark"></div>
</div>
<script type="module" src="film.js"></script>
</body>
</html>
```

- [ ] **Step 2: The look**

```css
/* marketing/launch-video/film.css
   The launch film's look (docs/specs/launch-video.md). The pill, its light and the
   greeting are the app's defaults, drawn as on the website's hero (site/styles.css, "The
   hero's pill"); here film.js sets their sizes for each moment instead of transitions.
   World units are screen points: the screen is a 14" MacBook Pro's, 1512 × 982. */
* { box-sizing: border-box; }
html, body { margin: 0; background: #000; }
body { font-family: -apple-system, BlinkMacSystemFont, "SF Pro Text", "Helvetica Neue", sans-serif; }

/* A dark studio, lit softly from above the MacBook. */
.frame {
  position: relative; width: 1080px; height: 1080px; overflow: hidden;
  background: radial-gradient(90% 70% at 50% 42%, #1B1B1E 0%, #0A0A0B 55%, #000 100%);
}
.dark { position: absolute; inset: 0; background: #000; }

/* film.js moves the camera: the world point it looks at sits in the frame's middle. */
.camera { position: absolute; left: 0; top: 0; transform-origin: 0 0; }

/* The MacBook, space black, head-on and seen from a little above. The lid is 1560 × 1046
   (screen + bezel); the base lies flat in front of its hinge, 1700 wide. */
.mac {
  --sweep: 0;
  position: absolute; left: 0; top: 0; width: 1560px; height: 1046px;
  perspective: 2600px; perspective-origin: 50% -40%; transform-style: preserve-3d;
}
.deck {
  position: absolute; left: -70px; top: 1046px; width: 1700px; height: 1046px;
  transform-origin: top center; transform: rotateX(90deg);
  border-radius: 0 0 36px 36px; overflow: hidden;
  background: linear-gradient(#1E1F22, #26272B);
}
.keyboard {
  position: absolute; left: 230px; top: 90px; width: 1240px; height: 500px; border-radius: 14px;
  background:
    repeating-linear-gradient(180deg, transparent 0 74px, #0E0E10 74px 82px),
    repeating-linear-gradient(90deg, #1A1B1E 0 74px, #0E0E10 74px 82px);
}
.trackpad {
  position: absolute; left: 540px; top: 640px; width: 620px; height: 360px; border-radius: 18px;
  background: #222327; box-shadow: inset 0 0 0 1px rgb(255 255 255 / 0.06);
}
/* The base's front edge, facing the camera; its top catches the first light. */
.lip {
  position: absolute; left: -70px; top: 1046px; width: 1700px; height: 24px;
  transform: translateZ(1046px); border-radius: 0 0 22px 22px;
  background: linear-gradient(#3A3B40 0 1px, #1C1D20 3px, #111214);
}
.lid {
  position: absolute; inset: 0; transform-origin: bottom center; transform-style: preserve-3d;
}
.lid-back, .lid-front {
  position: absolute; inset: 0; border-radius: 30px 30px 12px 12px; backface-visibility: hidden;
}
/* The lid's outside: what shows while it is closed. A band of light slides across it. */
.lid-back {
  transform: rotateY(180deg); overflow: hidden;
  background: linear-gradient(#2A2B2F, #1B1C1F);
}
.lid-back::after, .deck::after {
  content: ""; position: absolute; top: 0; bottom: 0; width: 30%;
  left: calc(-40% + var(--sweep) * 180%);
  background: linear-gradient(100deg, transparent, rgb(255 255 255 / 0.09), transparent);
}
.lid-front { background: #050506; box-shadow: inset 0 0 0 2px #2B2C30; }

.screen {
  position: absolute; left: 24px; top: 24px; width: 1512px; height: 982px; overflow: hidden;
  border-radius: 10px 10px 0 0;
  /* As the website's hero: neutral graphite, so the only colour is Ember's own glow. */
  background: radial-gradient(120% 140% at 50% 0%, #232326 0%, #141416 70%);
}
.screen-off { position: absolute; inset: 0; background: #000; }

.menubar {
  display: flex; align-items: center; justify-content: space-between;
  height: 32px; padding: 0 16px; background: rgb(255 255 255 / 0.06);
  color: rgb(255 255 255 / 0.92); font: 500 13px/1 -apple-system, BlinkMacSystemFont, sans-serif;
  white-space: nowrap;
}
.menu-items { display: flex; align-items: center; gap: 20px; fill: currentColor; }
.menu-items b { font-weight: 700; }

/* The pill (site/styles.css, "The hero's pill"). film.js sets its width, height, corners,
   --flare and the glow's --glow-strength, --glow-spread, --glow-fade and --line. */
.pill {
  --glow: #D9776B;
  --edge: color-mix(in oklab, var(--glow), white 45%);   /* PillStyle.edgeColor */
  position: absolute; top: 0; left: 50%; translate: -50% 0; background: #000;
}
.flare { position: absolute; top: 0; width: var(--flare); height: var(--flare); }
.flare-left {
  left: calc(-1 * var(--flare));
  background: radial-gradient(circle at 0 100%, transparent var(--flare), #000 calc(var(--flare) + 0.5px));
}
.flare-right {
  right: calc(-1 * var(--flare));
  background: radial-gradient(circle at 100% 100%, transparent var(--flare), #000 calc(var(--flare) + 0.5px));
}
.light {
  position: absolute; inset: -40px; z-index: -1;
  -webkit-mask-image: linear-gradient(to bottom, transparent 40px, #000 calc(40px + var(--glow-fade) * (100% - 80px)));
  mask-image: linear-gradient(to bottom, transparent 40px, #000 calc(40px + var(--glow-fade) * (100% - 80px)));
}
.light::before {
  content: ""; position: absolute; inset: 40px; border-radius: inherit; background: #000;
  box-shadow: 0 0 0 var(--line) color-mix(in srgb, var(--edge) var(--glow-strength), transparent);
  filter: drop-shadow(0 0 var(--glow-spread) color-mix(in srgb, var(--glow) var(--glow-strength), transparent));
}
.pill-body { position: absolute; inset: 0; overflow: hidden; border-radius: inherit; }
.hello {
  position: absolute; top: 32px; left: 50%; translate: -50% 0;
  display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px;
  width: 502px; height: 155px; padding-bottom: 40px; color: #fff;
}
.hello-word { flex: none; overflow: visible; }
.hello-welcome { margin: 0; font-size: 14px; font-weight: 500; line-height: 17px; color: rgb(255 255 255 / 0.65); }

/* The end card, on the logo's graphite. */
.end-card {
  position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center;
  background: radial-gradient(60% 50% at 50% 40%, rgb(196 100 90 / 0.18), transparent), linear-gradient(#26262A, #111114);
  color: #FFF1E2; text-align: center;
}
.end-logo { overflow: visible; margin-bottom: 26px; }
.end-card h1 { margin: 0; font-size: 76px; font-weight: 700; letter-spacing: -1px; text-shadow: 0 0 26px rgb(217 119 107 / 0.45); }
.tagline { margin: 14px 0 0; font-size: 28px; font-weight: 500; color: #BDB4AB; }
.site { margin: 22px 0 0; font-size: 24px; font-weight: 600; color: #F2A496; }
```

- [ ] **Step 3: Drawing a second**

```js
// marketing/launch-video/film.js
// Draws Ember's launch film (docs/specs/launch-video.md) for any second: the numbers come
// from timeline.js, the look from film.css. ?t=8.5 shows one moment; without it the film
// plays on a loop. render.mjs calls window.film.draw(t) for each frame.
import { helloPath } from '../../site/hello.js';
import { frameAt, DURATION } from './timeline.js';

const FRAME = 1080;
const $ = (selector) => document.querySelector(selector);
const camera = $('.camera');
const mac = $('.mac');
const lid = $('.lid');
const screenOff = $('.screen-off');
const pill = $('.pill');
const light = $('.light');
const hello = $('.hello');
const line = $('.hello-line');
const welcome = $('.hello-welcome');
const endCard = $('.end-card');
const logo = $('.end-logo');
const words = [...document.querySelectorAll('.end-card .word')];
const dark = $('.dark');

line.setAttribute('d', helloPath());
const lineLength = line.getTotalLength();
line.style.strokeDasharray = `${lineLength} ${lineLength}`;

const lerp = (a, b, x) => a + (b - a) * x;

function draw(t) {
  const f = frameAt(t);
  const { zoom, x, y } = f.camera;
  camera.style.transform = `translate(${FRAME / 2}px, ${FRAME / 2}px) scale(${zoom}) translate(${-x}px, ${-y}px)`;
  dark.style.opacity = f.dark;
  // Closed, the lid lies on the base (8 above it, so the two never flicker).
  lid.style.transform = `translateY(-8px) rotateX(${-90 * f.lid}deg)`;
  mac.style.setProperty('--sweep', f.sweep);
  screenOff.style.opacity = 1 - f.screen;

  // The pill from rest (the notch) to the open panel, with the app's values for each.
  const p = f.panel;
  pill.style.width = `${lerp(185, 464, p)}px`;
  pill.style.height = `${lerp(32, 187, p)}px`;
  const corners = `0 0 ${lerp(14, 24, p)}px ${lerp(14, 24, p)}px`;
  pill.style.borderRadius = corners;
  light.style.borderRadius = corners;
  pill.style.setProperty('--flare', `${Math.max(0, 19 * p)}px`);
  // The glow comes in from nothing; the bloom adds light as it lights, then fades.
  const strength = Math.min(1, lerp(0.75, 0.8, p) * f.glow + 0.25 * f.bloom);
  pill.style.setProperty('--glow-strength', `${strength * 100}%`);
  pill.style.setProperty('--glow-spread', `${lerp(6, 10, p) * f.glow + 14 * f.bloom}px`);
  pill.style.setProperty('--glow-fade', lerp(0.55, 0.6, p));
  pill.style.setProperty('--line', `${Math.max(1, lerp(2, 1, p))}px`);

  hello.style.opacity = f.content;
  hello.style.filter = `blur(${3 * (1 - f.content)}px)`;
  line.style.strokeDashoffset = lineLength * (1 - f.write);
  line.style.visibility = f.write > 0 ? 'visible' : 'hidden';   // no round dot before it starts
  welcome.style.opacity = f.welcome;

  endCard.style.opacity = f.endCard;
  logo.style.opacity = f.logo;
  logo.style.transform = `scale(${0.94 + 0.06 * f.logo})`;
  words.forEach((word, i) => {
    word.style.opacity = f.words[i];
    word.style.transform = `translateY(${14 * (1 - f.words[i])}px)`;
  });
}

window.film = { draw, ready: document.fonts.ready.then(() => true) };

const still = new URLSearchParams(location.search).get('t');
if (still !== null) {
  draw(Number(still));
} else {
  const start = performance.now();
  const tick = (now) => {
    draw(((now - start) / 1000) % DURATION);
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}
```

- [ ] **Step 4: The renderer**

```js
// marketing/launch-video/render.mjs
// Renders Ember's launch film (docs/specs/launch-video.md) to PNG frames with headless
// Chrome, one exact frame at a time. It serves the repo itself, so the film can import the
// website's hello, and talks to Chrome over its debugging connection: no npm packages.
//   node marketing/launch-video/render.mjs <folder>              every frame, 0000.png…
//   node marketing/launch-video/render.mjs <folder> --at 2.5,8.3  only those seconds
import { createServer } from 'node:http';
import { spawn } from 'node:child_process';
import { mkdtemp, mkdir, readFile, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { extname, join, normalize } from 'node:path';
import { fileURLToPath } from 'node:url';
import { DURATION, FPS } from './timeline.js';

const CHROME = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const ROOT = fileURLToPath(new URL('../../', import.meta.url));
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css' };

const [folder, flag, list] = process.argv.slice(2);
if (!folder) {
  console.error('Usage: node render.mjs <folder> [--at 2.5,8.3]');
  process.exit(1);
}
const seconds = flag === '--at'
  ? list.split(',').map(Number)
  : Array.from({ length: DURATION * FPS }, (_, i) => i / FPS);

// The repo, served on a free port, to this Mac only.
const server = createServer(async (request, response) => {
  const path = normalize(join(ROOT, decodeURIComponent(new URL(request.url, 'http://local').pathname)));
  if (!path.startsWith(ROOT)) return response.writeHead(403).end();
  try {
    const body = await readFile(path);
    response.writeHead(200, { 'content-type': TYPES[extname(path)] ?? 'application/octet-stream' }).end(body);
  } catch {
    response.writeHead(404).end();
  }
});
await new Promise((ready) => server.listen(0, '127.0.0.1', ready));
const url = `http://127.0.0.1:${server.address().port}/marketing/launch-video/index.html?t=0`;

// Headless Chrome with a throwaway profile; it prints its debugging address on stderr.
const profile = await mkdtemp(join(tmpdir(), 'ember-film-'));
const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`,
  '--hide-scrollbars', '--force-color-profile=srgb', 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const address = await new Promise((found, failed) => {
  let said = '';
  chrome.stderr.on('data', (chunk) => {
    said += chunk;
    const match = said.match(/ws:\/\/\S+/);
    if (match) found(match[0]);
  });
  chrome.on('exit', () => failed(new Error(`Chrome quit: ${said}`)));
});

// Chrome's debugging connection: numbered commands, each answered once; and events.
const socket = new WebSocket(address);
await new Promise((open) => socket.addEventListener('open', open, { once: true }));
let lastId = 0;
const answers = new Map();
const events = new Map();
socket.addEventListener('message', ({ data }) => {
  const message = JSON.parse(data);
  if (message.method) events.get(message.method)?.(message.params);
  const answer = answers.get(message.id);
  if (!answer) return;
  answers.delete(message.id);
  if (message.error) answer.failed(new Error(message.error.message));
  else answer.found(message.result);
});
function send(method, params = {}, sessionId) {
  const id = ++lastId;
  socket.send(JSON.stringify({ id, method, params, sessionId }));
  return new Promise((found, failed) => answers.set(id, { found, failed }));
}

const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
const page = (method, params) => send(method, params, sessionId);
async function evaluate(expression) {
  const { result, exceptionDetails } = await page('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
  return result.value;
}

await page('Emulation.setDeviceMetricsOverride', { width: 1080, height: 1080, deviceScaleFactor: 1, mobile: false });
await page('Page.enable');
const loaded = new Promise((done) => events.set('Page.loadEventFired', done));
await page('Page.navigate', { url });
await loaded;
await evaluate('window.film.ready');

await mkdir(folder, { recursive: true });
for (const [index, second] of seconds.entries()) {
  // Draw, then wait for Chrome to paint it before taking the picture.
  await evaluate(`film.draw(${second}); new Promise((painted) => requestAnimationFrame(() => requestAnimationFrame(painted)))`);
  const { data } = await page('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: 1080, height: 1080, scale: 1 } });
  const name = flag === '--at' ? `at-${second}s.png` : `${String(index).padStart(4, '0')}.png`;
  await writeFile(join(folder, name), Buffer.from(data, 'base64'));
  if (index % FPS === 0) process.stdout.write(`\r${index + 1} / ${seconds.length}`);
}
console.log(`\n${seconds.length} frames in ${folder}`);

socket.close();
chrome.kill();
server.close();
await rm(profile, { recursive: true, force: true });
```

- [ ] **Step 5: Render the key stills and look at each one**

Run (stills go to the session's scratchpad, never into the repo):
`node marketing/launch-video/render.mjs <scratchpad>/stills --at 0.6,2.5,4.8,7.5,8.3,10.5,14.5,16.5,19.5`
Expected: `9 frames in …`. Open every PNG and check:
- 0.6 s: nearly black, a faint line of light at the base's front edge.
- 2.5 s: the lid half open in believable perspective, light on the aluminium; no gap or
  flicker where lid meets base.
- 4.8 s: the whole MacBook, screen waking, notch at the top.
- 7.5 s: close on the notch, dark.
- 8.3 s: the glow blooming around the pill, **sharp, not blurry** (if it is blurry, the
  3D lid is being drawn at low resolution: after `AT.lidEnd`, set `lid.style.transform =
  'none'` and the deck's `display: none` in `draw`, and render again).
- 10.5 s: pulling back; the pill's glow and the screen's top.
- 14.5 s: the panel open, "hello" half written.
- 16.5 s: "hello" whole, "Welcome to Ember" under it.
- 19.5 s: the end card, everything in.
Fix anything wrong in `film.css` / `CAMERA` and render again until all nine look right.

- [ ] **Step 6: Show the user the stills**, ask what to change, change it, and repeat until
  they are happy. Then the checkpoint (update the spec's Key files and Gotchas) and the
  commit command:

```bash
git add marketing/launch-video/index.html marketing/launch-video/film.css marketing/launch-video/film.js marketing/launch-video/render.mjs docs/specs/launch-video.md && git commit -m "Added the launch video's film page and its frame renderer" && git push
```

---

### Task 3: Sounds, music and the MP4

**Files:**
- Create: `marketing/launch-video/sounds.mjs`, `marketing/launch-video/make.sh`
- Test: `marketing/launch-video/tests/sounds.test.mjs`

**Interfaces:**
- Consumes: `render.mjs` (Task 2).
- Produces: `RATE` (48000), `GLOW_HIT` (1.5 s), `wav(left, right) → Buffer`,
  `glowSound() → [left, right]`, `chimeSound() → [left, right]` (Float32Arrays);
  `node sounds.mjs <folder>` writes `glow.wav`, `chime.wav`;
  `make.sh <music> <out.mp4>` writes the MP4 and `<out>-thumbnail.png`.

- [ ] **Step 1: Write the failing tests**

```js
// marketing/launch-video/tests/sounds.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { wav, glowSound, chimeSound, RATE, GLOW_HIT } from '../sounds.mjs';

const loudest = (samples, from, to) =>
  samples.subarray(Math.round(from * RATE), Math.round(to * RATE)).reduce((most, s) => Math.max(most, Math.abs(s)), 0);

test('wav: 16-bit stereo at 48 kHz, every sample written', () => {
  const bytes = wav(new Float32Array([0, 1]), new Float32Array([0, -1]));
  assert.equal(bytes.toString('ascii', 0, 4), 'RIFF');
  assert.equal(bytes.toString('ascii', 8, 12), 'WAVE');
  assert.equal(bytes.readUInt16LE(22), 2);
  assert.equal(bytes.readUInt32LE(24), 48000);
  assert.equal(bytes.readUInt16LE(34), 16);
  assert.equal(bytes.readUInt32LE(40), 8);
  assert.equal(bytes.readInt16LE(48), 32767);
  assert.equal(bytes.readInt16LE(50), -32767);
});

test('the glow is quiet at first, loudest just after its hit, and fades out', () => {
  const [left] = glowSound();
  assert.equal(left.length, 4 * RATE);
  assert.ok(loudest(left, 0, 0.2) < 0.02);
  assert.ok(loudest(left, GLOW_HIT, GLOW_HIT + 0.2) > 0.7);
  assert.ok(loudest(left, 3.8, 4) < 0.05);
});

test('the chime starts at once and dies away to silence', () => {
  const [left] = chimeSound();
  assert.ok(loudest(left, 0, 0.1) > 0.5);
  assert.ok(Math.abs(left.at(-1)) < 0.001);
});
```

- [ ] **Step 2: Run them to see them fail**

Run: `node --test marketing/launch-video/tests/*.test.mjs`
Expected: the timeline's 9 pass; sounds fail with `Cannot find module '.../sounds.mjs'`.

- [ ] **Step 3: Write the sounds**

```js
// marketing/launch-video/sounds.mjs
// The launch film's own sounds (docs/specs/launch-video.md): the glow's swell and the chime
// under "Welcome to Ember", made from sine waves and noise, so they need no licence. Run as
// a script it writes glow.wav and chime.wav:  node marketing/launch-video/sounds.mjs <folder>
import { writeFile } from 'node:fs/promises';
import { join } from 'node:path';

export const RATE = 48000;
/** When the glow's light comes on inside glow.wav: make.sh places the file so it lands on
    the film's 8 s, the music's hit. Before it, a rush of air rises into it. */
export const GLOW_HIT = 1.5;

/** High notes over the glow, each [hertz, loudness]: E6, B6, E7, B7. */
const SHIMMER = [[1318.5, 0.06], [1975.5, 0.05], [2637, 0.04], [3951, 0.025]];
/** The chime's partials on C6, a soft bell: [× the note, loudness, seconds to die away]. */
const BELL = [[1, 0.3, 1.6], [2, 0.12, 1], [2.76, 0.08, 0.7], [4.07, 0.04, 0.4], [0.5, 0.1, 1.2]];

const clamp = (x) => Math.min(Math.max(x, -1), 1);

/** 16-bit stereo WAV bytes from two channels of samples in -1…1. */
export function wav(left, right) {
  const bytes = Buffer.alloc(44 + left.length * 4);
  bytes.write('RIFF', 0);
  bytes.writeUInt32LE(36 + left.length * 4, 4);
  bytes.write('WAVEfmt ', 8);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20);          // plain PCM
  bytes.writeUInt16LE(2, 22);          // stereo
  bytes.writeUInt32LE(RATE, 24);
  bytes.writeUInt32LE(RATE * 4, 28);
  bytes.writeUInt16LE(4, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write('data', 36);
  bytes.writeUInt32LE(left.length * 4, 40);
  for (let i = 0; i < left.length; i++) {
    bytes.writeInt16LE(Math.round(clamp(left[i]) * 32767), 44 + i * 4);
    bytes.writeInt16LE(Math.round(clamp(right[i]) * 32767), 46 + i * 4);
  }
  return bytes;
}

/** Makes `seconds` of stereo from `sample(t) → [left, right]`, faded out over its last
    0.3 s, its loudest sample scaled to `peak`. */
function make(seconds, peak, sample) {
  const length = Math.round(seconds * RATE);
  const left = new Float32Array(length);
  const right = new Float32Array(length);
  let most = 0;
  for (let i = 0; i < length; i++) {
    const t = i / RATE;
    const tail = Math.min(1, (seconds - t) / 0.3);
    const [l, r] = sample(t);
    left[i] = l * tail;
    right[i] = r * tail;
    most = Math.max(most, Math.abs(left[i]), Math.abs(right[i]));
  }
  for (let i = 0; i < length; i++) {
    left[i] *= peak / most;
    right[i] *= peak / most;
  }
  return [left, right];
}

export function glowSound() {
  let seed = 1;
  const noise = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 2 ** 31 - 1;
  let airLeft = 0;
  let airRight = 0;
  return make(4, 0.8, (t) => {
    const since = t - GLOW_HIT;
    if (since < 0) {
      // A soft rush of air rising into the hit, its filter opening as it rises.
      const rise = (t / GLOW_HIT) ** 3;
      const open = 0.01 + 0.2 * rise;
      airLeft += open * (noise() - airLeft);
      airRight += open * (noise() - airRight);
      return [1.2 * rise * airLeft, 1.2 * rise * airRight];
    }
    // A low thump falling from 90 to 45 Hz…
    const phase = 2 * Math.PI * (45 * since + 45 * 0.15 * (1 - Math.exp(-since / 0.15)));
    const thump = 0.8 * Math.sin(phase) * Math.exp(-since / 0.7) * Math.min(1, since / 0.005);
    // …under high notes, a little apart in each ear, that shimmer and fade.
    const swell = Math.min(1, since / 0.12) * Math.exp(-since / 1.1);
    let left = 0;
    let right = 0;
    for (const [hertz, loudness] of SHIMMER) {
      left += loudness * Math.sin(2 * Math.PI * (hertz - 1.5) * since);
      right += loudness * Math.sin(2 * Math.PI * (hertz + 1.5) * since);
    }
    return [thump + swell * left, thump + swell * right];
  });
}

export function chimeSound() {
  return make(3.5, 0.6, (t) => {
    const strike = Math.min(1, t / 0.004);
    let left = 0;
    let right = 0;
    for (const [times, loudness, decay] of BELL) {
      const hertz = 1046.5 * times;
      const fade = loudness * Math.exp(-t / decay);
      left += fade * Math.sin(2 * Math.PI * (hertz - 0.8) * t);
      right += fade * Math.sin(2 * Math.PI * (hertz + 0.8) * t);
    }
    return [strike * left, strike * right];
  });
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const folder = process.argv[2];
  await writeFile(join(folder, 'glow.wav'), wav(...glowSound()));
  await writeFile(join(folder, 'chime.wav'), wav(...chimeSound()));
  console.log(`glow.wav and chime.wav in ${folder}`);
}
```

- [ ] **Step 4: Run the tests to see them pass**

Run: `node --test marketing/launch-video/tests/*.test.mjs`
Expected: 12 tests, all pass.

- [ ] **Step 5: Install ffmpeg** (a tool on the Mac, not part of the project; ask the user first)

Run: `brew install ffmpeg`, then `ffmpeg -version | head -1`.
Expected: `ffmpeg version …`.

- [ ] **Step 6: Write make.sh**

```sh
#!/bin/sh
# marketing/launch-video/make.sh
# Makes Ember's launch film (docs/specs/launch-video.md): every frame, the two sounds, then
# one MP4 with the music, for LinkedIn, and a thumbnail beside it.
#   marketing/launch-video/make.sh <music.mp3> <out.mp4>
# Needs Google Chrome, Node and ffmpeg (brew install ffmpeg).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
music=$1
out=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

node "$here/render.mjs" "$work/frames"
node "$here/sounds.mjs" "$work"

# The music from 0:22, so its break falls on the push into the notch and its hit (0:30) on
# the glow at 8 s: in over 1.5 s, a little louder from 13 s for the hello, out from 18 s.
# glow.wav starts 1.5 s before its hit, so at 6.5 s; the chime comes with "Welcome to
# Ember" at 15.5 s.
ffmpeg -loglevel error -y \
  -framerate 30 -i "$work/frames/%04d.png" \
  -ss 22 -t 21 -i "$music" \
  -i "$work/glow.wav" -i "$work/chime.wav" \
  -filter_complex "\
[1:a]aresample=48000,volume='0.8*(1+0.3*min(max((t-13)/1.5,0),1))':eval=frame,afade=t=in:d=1.5,afade=t=out:st=18:d=3[music];\
[2:a]adelay=6500|6500,volume=0.9[glow];\
[3:a]adelay=15500|15500,volume=0.5[chime];\
[music][glow][chime]amix=inputs=3:normalize=0:duration=first,alimiter=limit=0.95[audio]" \
  -map 0:v -map "[audio]" \
  -c:v libx264 -preset slow -crf 16 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart -t 21 "$out"

# The thumbnail: "hello" whole, with "Welcome to Ember".
ffmpeg -loglevel error -y -ss 17 -i "$out" -frames:v 1 "${out%.mp4}-thumbnail.png"
echo "Made $out"
```

Run: `chmod +x marketing/launch-video/make.sh`

- [ ] **Step 7: Make the video**

Run: `marketing/launch-video/make.sh "$HOME/Documents/Ember Assets/LinkedIn/lnplusmusic-brand-branding-product-music-612872.mp3" "$HOME/Documents/Ember Assets/LinkedIn/ember-launch.mp4"`
Then: `ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact "$HOME/Documents/Ember Assets/LinkedIn/ember-launch.mp4"`
Expected: `Made …`; h264 1080×1080 and aac; duration 21.0.

- [ ] **Step 8: The user watches it** (with sound) and says what to change: levels
  (`volume=` in make.sh), the sounds (`sounds.mjs`), timing (`timeline.js`). Repeat Step 7
  after each change.

- [ ] **Step 9: Checkpoint**: the spec's Key files, Gotchas and Tests as built; roadmap
  Current status (launch video done); a decisions entry (option A, the track and 0:22);
  then the commit command:

```bash
git add marketing/launch-video/sounds.mjs marketing/launch-video/tests/sounds.test.mjs marketing/launch-video/make.sh docs/specs/launch-video.md docs/roadmap.md docs/decisions.md && git commit -m "Added the launch video's sounds and the script that makes the MP4" && git push
```

---

## What changed while building (2026-12-06)

Agreed with the user stills by stills; the spec describes the result.
- The MacBook rebuilt after Apple's product photo: rounded lit edges, a real keyboard,
  grilles, hinge, the camera in the notch, and the Apple logo (the system font's U+F8FF)
  on the lid's back (`macbook.js`, new).
- The opening from above and to the right, turning straight on as the lid opens; the
  opening made quicker twice; a half-second rest at the notch before the glow (6.9 s).
- The film's own black, grey and white wallpaper, a transparent menu bar, and a studio wall
  and floor behind the MacBook.
- After hello, a wider shot of the whole screen; the ending is one fade from the MacBook,
  pulling away, to the end card, whose lines give way to "Coming soon", then black.
- 4K (2160 × 2160) and 60 fps; make.sh reads its sound times from `timeline.js`, so the
  music's start (0:30 minus the glow's time) follows the timing.

