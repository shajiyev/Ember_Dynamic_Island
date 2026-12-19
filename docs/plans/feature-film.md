# Feature film Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ember's launch-post film (docs/specs/feature-film.md): about 1:09, 4K square,
60 fps, the voice over six moments and Keep awake, as one MP4 with a caption file.

**Architecture:** Like the "Coming soon" film (docs/specs/launch-video.md): a page draws
the film for any second, headless Chrome saves every frame, ffmpeg joins frames and sound.
New here: the website's moment cards play inside the film, so the page's own clocks are
replaced by the film's (`film-clock.js`) to make their CSS transitions exact; and the sound
is a mix of ten voice files, the music (cut for the silence, lowered under the voice) and
three made sounds, built by `mix.mjs` from the numbers in `timeline.js`.

**Tech Stack:** plain ES modules in the browser, Node 24 (`node --test`, no npm
packages), Google Chrome (headless, over its debugging connection), ffmpeg (Homebrew).

**Two parts.** Part 1 proves the exact frames, then builds everything that does not depend
on how the cards are hosted: the timeline, the captions, the lid's thud and the mix, ending
with a soundtrack the user can listen to. Part 2 (the picture) is written into this file
after Task 1's result, because its code depends on it (spec, Design: if the clock cannot be
made exact, the moments are drawn from `t` instead).

## Global Constraints

- Square, 2160 × 2160 (the page laid out at 1080 × 1080, drawn at 2×), 60 fps, H.264 +
  AAC MP4, `-pix_fmt yuv420p`.
- No npm packages; Node's own `node:test`; Chrome at
  `/Applications/Google Chrome.app/Contents/MacOS/Google Chrome` (or `$CHROME`).
- Output is never committed: `~/Documents/Ember Assets/LinkedIn/ember-features.mp4`,
  `ember-features.srt`, `ember-features-thumbnail.png`. Voice files are read from
  `~/Documents/Ember Assets/LinkedIn/voice/`, the music from
  `~/Documents/Ember Assets/LinkedIn/lnplusmusic-brand-branding-product-music-612872.mp3`.
- No absolute `/Users/...` paths in code or docs; paths come in as arguments.
- The website's files (`site/`) are read, not changed, except where a task says so.
- Comments and names readable by strangers; the repo's style: short files, a header
  comment saying what the file is and where its spec is.
- The user makes every commit: each task ends by listing files and a paste-ready command;
  never run `git add`/`commit`. Other sessions' pending docs (onboarding work) are never
  part of these commits.

## Files

| File | Role |
|---|---|
| `marketing/feature-film/film-clock.js` | Replaces the page's clocks (Date, performance.now, requestAnimationFrame, timers) and holds every CSS animation at film time. |
| `marketing/feature-film/card-host.js` | Brings a website moment card (markup and icons) from `site/index.html` into the film page. |
| `marketing/feature-film/index.html`, `film.css`, `film.js` | The film page. Task 1: one card, to prove the clock; Part 2 grows it into the film. |
| `marketing/feature-film/timeline.js` | The whole film as numbers: moments, voice, titles, the silence, the music's level; captions. |
| `marketing/feature-film/mix.mjs` | Builds and runs the ffmpeg mix (and, given frames, the MP4). |
| `marketing/feature-film/make.sh` | Frames, sounds, mix, captions, thumbnail: one command. |
| `marketing/feature-film/tests/*.test.mjs` | Timeline, captions and mix tests. |
| `marketing/launch-video/render.mjs` | Shared renderer: learns `--film <folder>`. |
| `marketing/launch-video/sounds.mjs` | Shared sound-maker: gains the lid's thud. |

---

## Part 1: exact frames, timeline and sound

### Task 1: The film clock, proved on the Shelf card

**Files:**
- Create: `marketing/feature-film/film-clock.js`, `marketing/feature-film/card-host.js`,
  `marketing/feature-film/index.html`, `marketing/feature-film/film.css`,
  `marketing/feature-film/film.js`
- Modify: `marketing/launch-video/render.mjs` (arguments, the film's page, waiting for paint)

**Interfaces:**
- Produces: `film-clock.js` exports `advance(ms)`, `holdAnimations()`, `filmNow()` (ms),
  `paint()` (a promise for the next real paint). `card-host.js` exports
  `hostCard(scene, into) → Promise<HTMLElement>` (the `.moment` element). The page sets
  `window.film = { draw(t) → Promise, ready, painted() }`. `render.mjs` takes
  `<folder> [--film <folder under marketing/>] [--at 1,2.5]`.

- [ ] **Step 1: Write the clock**

```js
// marketing/feature-film/film-clock.js
// The feature film's clock (docs/specs/feature-film.md): stands in for the page's own
// clocks, so the website's moment cards, which move with CSS transitions,
// requestAnimationFrame, timers and Date, play exactly the same on every render. Import it
// before anything else. Each frame: advance(ms), apply the film's steps, holdAnimations().
const realFrame = window.requestAnimationFrame.bind(window);
/** The menu bar's time at the film's start. */
const START = new Date(2026, 11, 9, 9, 41).getTime();

let now = 0;           // film time, ms
let frames = [];       // requestAnimationFrame callbacks waiting for the next frame
let timers = [];       // { id, at, run }
let lastId = 0;
/** When each CSS transition or animation started, in film time. */
const born = new WeakMap();

const RealDate = Date;
class FilmDate extends RealDate {
  constructor(...args) { super(...(args.length ? args : [START + now])); }
  static now() { return START + now; }
}
window.Date = FilmDate;
performance.now = () => now;
window.requestAnimationFrame = (run) => { frames.push({ id: ++lastId, run }); return lastId; };
window.cancelAnimationFrame = (id) => { frames = frames.filter((frame) => frame.id !== id); };
window.setTimeout = (run, ms = 0, ...args) => {
  timers.push({ id: ++lastId, at: now + ms, run: () => run(...args) });
  return lastId;
};
window.setInterval = (run, ms, ...args) => {
  const id = ++lastId;
  const again = () => { timers.push({ id, at: now + ms, run: again }); run(...args); };
  timers.push({ id, at: now + ms, run: again });
  return id;
};
window.clearTimeout = (id) => { timers = timers.filter((timer) => timer.id !== id); };
window.clearInterval = window.clearTimeout;

export const filmNow = () => now;

/** Film time moves on by `ms`: the timers due run in time order, then the frame's
    requestAnimationFrame callbacks. */
export function advance(ms) {
  now += ms;
  for (;;) {
    const due = timers.filter((timer) => timer.at <= now).sort((a, b) => a.at - b.at)[0];
    if (!due) break;
    timers = timers.filter((timer) => timer !== due);
    due.run();
  }
  const waiting = frames;
  frames = [];
  waiting.forEach(({ run }) => run(now));
}

/** Every CSS transition and animation set to where film time has brought it: new ones
    start now; finished ones end, so their end values apply. */
export function holdAnimations() {
  document.body.offsetWidth;   // style the page now, so this frame's changes start their transitions
  for (const animation of document.getAnimations()) {
    if (!born.has(animation)) born.set(animation, now);
    const since = now - born.get(animation);
    const end = animation.effect?.getComputedTiming().endTime ?? Infinity;
    if (since >= end) animation.finish();
    else {
      animation.pause();
      animation.currentTime = since;
    }
  }
}

/** The next real paint, for the renderer to wait on (the page's own is the film's). */
export const paint = () => new Promise((painted) => realFrame(() => realFrame(painted)));
```

- [ ] **Step 2: Write the card host**

```js
// marketing/feature-film/card-host.js
// Brings one of the website's moment cards into the film page (docs/specs/feature-film.md):
// its markup and the icons it uses come from site/index.html itself, so the film shows the
// card exactly as the site does. Its look is site/cards.css, linked by the page.
export async function hostCard(scene, into) {
  const page = new DOMParser().parseFromString(await (await fetch('/site/index.html')).text(), 'text/html');
  if (!document.querySelector('.site-icons')) {
    const icons = document.importNode(page.querySelector('svg symbol').closest('svg'), true);
    icons.classList.add('site-icons');
    document.body.prepend(icons);
  }
  const card = document.importNode(page.querySelector(`.moment[data-scene="${scene}"]`), true);
  // Pictures named from the site's folder.
  card.querySelectorAll('[src]').forEach((element) => {
    element.src = new URL(element.getAttribute('src'), `${location.origin}/site/`).href;
  });
  into.append(card);
  return card;
}
```

- [ ] **Step 3: Write the proof page**

```html
<!-- marketing/feature-film/index.html -->
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Ember feature film</title>
<link rel="stylesheet" href="/site/styles.css">
<link rel="stylesheet" href="/site/cards.css">
<link rel="stylesheet" href="film.css">
</head>
<body>
<!-- Ember's feature film (docs/specs/feature-film.md). ?t=3.5 shows that second.
     render.mjs draws it frame by frame. -->
<div class="frame"><div class="screen"></div></div>
<script type="module" src="film.js"></script>
</body>
</html>
```

```css
/* marketing/feature-film/film.css: the film's frame (docs/specs/feature-film.md). */
html, body { margin: 0; background: #000; }
.frame { position: relative; width: 1080px; height: 1080px; overflow: hidden; }
.screen { position: absolute; inset: 0; display: grid; place-items: center; }
/* Only the card's Mac screen: its words are the website's. */
.screen .moment { width: 1080px; }
.screen .moment-words { display: none; }
```

```js
// marketing/feature-film/film.js
// Draws Ember's feature film (docs/specs/feature-film.md) for any second, going forward
// one 60th of a second at a time on the film's clock. Task 1: the Shelf card alone, with
// the website's own steps, to prove every frame is exact.
import { advance, holdAnimations, filmNow, paint } from './film-clock.js';
import { hostCard } from './card-host.js';
import { shelfCard } from '/site/shelf-card.js';

const STEP = 1000 / 60;
const card = await hostCard('shelf', document.querySelector('.screen'));
card.classList.add('is-current', 'is-playing');
const scene = shelfCard(card);
scene.actions.reset(scene.steps[0], 0);
let next = 1;

async function draw(t) {
  if (t * 1000 < filmNow() - STEP / 2) throw new Error('The film only goes forward: ask for seconds in order.');
  while (filmNow() + STEP / 2 <= t * 1000) {
    advance(STEP);
    const seconds = filmNow() / 1000;
    while (next < scene.steps.length && scene.steps[next].at <= seconds) {
      scene.actions[scene.steps[next].action](scene.steps[next], seconds);
      next += 1;
    }
    scene.tick?.(seconds);
    holdAnimations();
  }
  holdAnimations();
}

window.film = { draw, ready: document.fonts.ready.then(() => true), painted: paint };
const still = new URLSearchParams(location.search).get('t');
if (still !== null) await draw(Number(still));
```

- [ ] **Step 4: Teach the renderer which film to open**

In `marketing/launch-video/render.mjs`:

Replace the header's usage lines and the argument parsing:

```js
//   node marketing/launch-video/render.mjs <folder>                       every frame, 0000.png…
//   node marketing/launch-video/render.mjs <folder> --at 2.5,8.3          only those seconds
//   node marketing/launch-video/render.mjs <folder> --film feature-film   another film's page
```

```js
const args = process.argv.slice(2);
const folder = args[0];
const option = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : undefined);
/** The film: its folder next to this one (launch-video or feature-film). */
const film = option('--film') ?? 'launch-video';
const at = option('--at');
if (!folder) {
  console.error('Usage: node render.mjs <folder> [--film feature-film] [--at 2.5,8.3]');
  process.exit(1);
}
const { DURATION, FPS } = at ? { DURATION: 0, FPS: 60 } : await import(`../${film}/timeline.js`);
const seconds = at ? at.split(',').map(Number) : Array.from({ length: Math.round(DURATION * FPS) }, (_, i) => i / FPS);
```

Remove the now-unused `import { DURATION, FPS } from './timeline.js';` line. Change the
page's address to `/marketing/${film}/index.html?t=0`. Add `'.svg': 'image/svg+xml'`,
`'.jpg': 'image/jpeg'`, `'.png': 'image/png'` and `'.woff2': 'font/woff2'` to `TYPES`.
Replace the draw-and-wait line with:

```js
  await evaluate(`Promise.resolve(film.draw(${second})).then(() => film.painted ? film.painted()
    : new Promise((painted) => requestAnimationFrame(() => requestAnimationFrame(painted))))`);
```

and the file name line with ``const name = at ? `at-${second}s.png` : ...`` (same as
before, `flag === '--at'` replaced by `at`).

- [ ] **Step 5: Check the first film still renders as before**

Run: `node --test marketing/launch-video/tests/*.test.mjs` → 18 pass.
Run: `node marketing/launch-video/render.mjs "$TMPDIR/lv" --at 8.3` and open
`$TMPDIR/lv/at-8.3s.png`: the glowing notch, as the approved film.

- [ ] **Step 6: Prove the frames are exact**

```sh
d="$TMPDIR/ff-proof"; rm -rf "$d"
node marketing/launch-video/render.mjs "$d/a" --film feature-film --at 1,2,3.3,4.5
node marketing/launch-video/render.mjs "$d/b" --film feature-film --at 1,2,3.3,4.5
node marketing/launch-video/render.mjs "$d/c" --film feature-film --at 3.3
md5 -q "$d"/a/*.png "$d"/b/*.png "$d"/c/*.png
```

Expected: the four `a` sums equal the four `b` sums in order, and `c`'s equals the third.
Then look at the four stills: the card drawn as on the website (Finder, the pill, the
pointer), and between steps a move half done (the pointer between its places), not
jumping. Compare with the live card at https://www.getember.online (File shelf).

- [ ] **Step 7: Record the result**

Write the result under "Task 1 result" at the end of this plan: exact or not; what had to
change (styles, URLs, a card relying on real time). **If exact:** Part 2 hosts the cards.
**If not, after two honest attempts:** stop and tell the user; Part 2 draws the moments
from `t` (the first film's way) using the cards' step timings.

- [ ] **Step 8: Checkpoint**

Tell the user the result with two stills. Prepare the commit (files above, plus this
plan and the spec); message: "Added the feature film's clock and proved its frames are
exact". The user commits.

### Task 2: The timeline and the captions

**Files:**
- Create: `marketing/feature-film/timeline.js`
- Test: `marketing/feature-film/tests/timeline.test.mjs`

**Interfaces:**
- Produces: `FPS`, `DURATION`, `AT`, `MOMENTS`, `VOICE`, `TITLES`, `MUSIC`,
  `musicVolumeExpression() → string` (ffmpeg's `volume` expression of `t`),
  `musicLevelAt(t) → number`, `captions() → string` (SRT). Part 2 adds `CAMERA` and
  `frameAt(t)` here.

- [ ] **Step 1: Write the failing tests**

```js
// marketing/feature-film/tests/timeline.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { FPS, DURATION, AT, MOMENTS, VOICE, TITLES, MUSIC, musicLevelAt, musicVolumeExpression, captions }
  from '../timeline.js';

const lineEnd = (line) => line.at + line.length;
const SPOKEN_IN = ['open', 'music', 'volume', 'shelf', 'timer', 'calendar', 'glow', 'awake', 'awake', 'end'];

test('60 fps and about a minute and ten seconds', () => {
  assert.equal(FPS, 60);
  assert.ok(DURATION >= 65 && DURATION <= 72);
});

test('the moments follow one another, from the start to the end, in the agreed order', () => {
  assert.deepEqual(MOMENTS.map((moment) => moment.name),
    ['open', 'music', 'volume', 'shelf', 'timer', 'calendar', 'glow', 'awake', 'end']);
  assert.equal(MOMENTS[0].from, 0);
  MOMENTS.slice(1).forEach((moment, i) => assert.equal(moment.from, MOMENTS[i].to));
  assert.equal(MOMENTS.at(-1).to, DURATION);
});

test('each voice line is spoken inside its moment, with a breath around it, never over another', () => {
  assert.equal(VOICE.length, 10);
  VOICE.forEach((line, i) => {
    const moment = MOMENTS.find((m) => m.name === SPOKEN_IN[i]);
    assert.ok(line.at >= moment.from + 0.3, `${line.file} starts too soon`);
    assert.ok(lineEnd(line) <= moment.to - 0.3, `${line.file} runs into the next moment`);
    if (i > 0) assert.ok(line.at >= lineEnd(VOICE[i - 1]) + 0.5, `${line.file} follows too closely`);
  });
});

test('Keep awake: one line before the pull back, none in the silence, one after the lid opens', () => {
  assert.ok(lineEnd(VOICE[7]) <= AT.pullBack[0]);
  VOICE.forEach((line) => assert.ok(lineEnd(line) <= AT.silence[0] || line.at >= AT.silence[1]));
  assert.ok(VOICE[8].at >= AT.lidOpen[1]);
});

test('each title is on screen for the whole of its line; titles never overlap', () => {
  for (const title of TITLES.filter((t) => t.line)) {
    const line = VOICE.find((l) => l.file === title.line);
    assert.ok(title.from <= line.at && title.to >= lineEnd(line), title.text);
  }
  TITLES.slice(1).forEach((title, i) => assert.ok(title.from >= TITLES[i].to, title.text));
  const later = TITLES.find((t) => t.text === '50 minutes later');
  assert.ok(later.from > AT.silence[0] && later.to < AT.silence[1]);
});

test('the music: its hit on the glow, silent from the thud until the lid opens, then further on', () => {
  assert.ok(Math.abs(MUSIC.from + AT.glow - 30) < 1e-9);
  assert.equal(AT.lidClose[1], AT.silence[0]);
  assert.equal(musicLevelAt(AT.silence[0] + 0.1), 0);
  assert.equal(musicLevelAt(AT.silence[1] - 0.1), 0);
  const stoppedAt = MUSIC.from + AT.silence[0];
  assert.ok(MUSIC.resumeFrom > stoppedAt, 'it comes back further, never where it stopped');
  assert.ok(MUSIC.resumeFrom + (DURATION - AT.silence[1]) <= MUSIC.length);
});

test('the music goes down under the voice and back up between lines, and fades out at the end', () => {
  assert.ok(musicLevelAt(VOICE[1].at + 1) < musicLevelAt(lineEnd(VOICE[1]) + 0.6));
  assert.equal(musicLevelAt(VOICE[1].at + 1), MUSIC.underVoice);   // inside a line
  assert.equal(musicLevelAt(lineEnd(VOICE[0]) + 0.6), MUSIC.level); // between lines
  assert.equal(musicLevelAt(DURATION), 0);
});

test('ffmpeg is given the same level as musicLevelAt, in its own words', () => {
  const expression = musicVolumeExpression();
  assert.match(expression, /^[\d.t()+\-*/,a-z ]+$/);   // only numbers, t and ffmpeg's functions
  assert.ok(expression.includes('between(t,'));
});

test('captions: one numbered cue per line, at its times, with the web address written out', () => {
  const srt = captions();
  assert.ok(srt.startsWith(`1\n00:00:0${VOICE[0].at.toFixed(3).replace('.', ',')} --> `));
  assert.equal(srt.trim().split('\n\n').length, 10);
  assert.ok(srt.includes('Meet Ember. It makes the notch on your MacBook useful.'));
  assert.ok(srt.includes('available now at getember.online.'));
  assert.match(srt, /00:01:0\d,\d{3} --> 00:01:0\d,\d{3}\nEmber\. Free/);
});
```

- [ ] **Step 2: Run them to see them fail**

Run: `node --test marketing/feature-film/tests/timeline.test.mjs`
Expected: FAIL, "Cannot find module '../timeline.js'".

- [ ] **Step 3: Write the timeline**

```js
// marketing/feature-film/timeline.js
// The feature film's timeline (docs/specs/feature-film.md): the moments, the voice, the
// titles, the silence and the music's level, as plain numbers. Pure, no DOM, so
// `node --test` runs it; film.js draws from it and mix.mjs makes the sound from it.

export const FPS = 60;
export const DURATION = 69;

/** The story's turns, in seconds. Pairs are [start, end]. The glow lights on the music's
    hit; the lid's thud starts the silence. */
export const AT = {
  glow: 1.6,
  intoScreen: [4.5, 6.5],
  pullBack: [46.5, 49],
  lidClose: [49, 50.2],
  silence: [50.2, 53.4],
  lidOpen: [53.4, 54.8],
  pushIn: [54.8, 56.8],
  endCard: 60,
  chime: 61.2,
  fadeOut: 68,
};

/** One after another, the whole film. */
export const MOMENTS = [
  { name: 'open', from: 0, to: 6.5 },
  { name: 'music', from: 6.5, to: 13.5 },
  { name: 'volume', from: 13.5, to: 18 },
  { name: 'shelf', from: 18, to: 25.5 },
  { name: 'timer', from: 25.5, to: 31.5 },
  { name: 'calendar', from: 31.5, to: 37.5 },
  { name: 'glow', from: 37.5, to: 42 },
  { name: 'awake', from: 42, to: 60 },
  { name: 'end', from: 60, to: DURATION },
];

/** The voice (recorded 2026-12-09 in ElevenLabs): each file, when its speech starts, and
    its speech's length in seconds, measured with the silence at its end trimmed; the text
    is the caption. */
export const VOICE = [
  { file: '01-meet.mp3', at: 2.0, length: 3.54, text: 'Meet Ember. It makes the notch on your MacBook useful.' },
  { file: '02-music.mp3', at: 7.3, length: 5.15, text: 'Your music lives right in the notch. The cover, the controls, even the colour.' },
  { file: '03-volume.mp3', at: 14.0, length: 2.28, text: 'Volume and brightness show up here too.' },
  { file: '04-shelf.mp3', at: 18.6, length: 5.24, text: 'Drag a file to the notch to keep it close. Then drop it anywhere, or AirDrop it.' },
  { file: '05-timer.mp3', at: 26.1, length: 3.96, text: 'Start a timer in two clicks. The countdown stays in sight.' },
  { file: '06-calendar.mp3', at: 32.1, length: 4.16, text: 'Ember reminds you before your next meeting, and shows your whole day.' },
  { file: '07-glow.mp3', at: 38.2, length: 1.77, text: 'Even the glow is your colour.' },
  { file: '08-awake-before.mp3', at: 42.5, length: 3.23, text: 'Got something that takes a while? Keep your Mac awake.' },
  { file: '09-awake-after.mp3', at: 55.6, length: 3.74, text: "Close the lid, walk away. When you're back, it's done." },
  { file: '10-end.mp3', at: 61.4, length: 4.6, text: 'Ember. Free, and available now at getember.online.' },
];

/** The short lines on screen, each with the voice line it goes with; "50 minutes later" is
    shown in the dark, with no voice. */
export const TITLES = [
  { text: 'Your music, in the notch.', from: 7.1, to: 13.2, line: '02-music.mp3' },
  { text: 'Volume, right where you look.', from: 13.8, to: 17.7, line: '03-volume.mp3' },
  { text: 'A shelf for your files.', from: 18.4, to: 25.2, line: '04-shelf.mp3' },
  { text: 'Timers at a glance.', from: 25.9, to: 31.2, line: '05-timer.mp3' },
  { text: 'Your day, one hover away.', from: 31.9, to: 37.2, line: '06-calendar.mp3' },
  { text: 'Make it yours.', from: 37.9, to: 41.7, line: '07-glow.mp3' },
  { text: '50 minutes later', from: 50.8, to: 52.8 },
  { text: 'Close the lid. Keep working.', from: 55.4, to: 59.8, line: '09-awake-after.mp3' },
];

/** The music: the first film's Pixabay track (96.5 s). It starts in the track's quiet
    break, so its hit (0:30) lands on the glow; after the silence it comes back further on,
    so the track's own ending falls at the film's end. Levels are tuned by ear. */
export const MUSIC = {
  length: 96.49,
  from: 30 - AT.glow,
  resumeFrom: 96.49 - (DURATION - AT.silence[1]) - 0.5,
  level: 0.8,
  underVoice: 0.3,
  fadeOut: [65, 68.5],
};

/** How long the music takes to go down before a line and back up after it. */
const RAMP = 0.25;

/** The music's level over the film as ffmpeg's `volume` expression of `t`: lower under each
    line, nothing in the silence, faded out at the end. The same text gives musicLevelAt. */
export function musicVolumeExpression() {
  const ducks = VOICE.map(({ at, length }) => {
    const a = (at - RAMP).toFixed(2);
    const b = (at + length + RAMP).toFixed(2);
    return `clip((t-${a})/${RAMP},0,1)*clip((${b}-t)/${RAMP},0,1)`;
  });
  const duck = ducks.reduce((most, next) => `max(${most},${next})`);
  const [quietFrom, quietTo] = AT.silence;
  const [outFrom, outTo] = MUSIC.fadeOut;
  return `(${MUSIC.level}-${(MUSIC.level - MUSIC.underVoice).toFixed(2)}*${duck})`
    + `*(1-between(t,${quietFrom},${quietTo}))`
    + `*clip((${outTo}-t)/${(outTo - outFrom).toFixed(2)},0,1)`;
}

const levelOf = new Function('t', 'clip', 'max', 'between', `return ${musicVolumeExpression()};`);
const clip = (x, low, high) => Math.min(Math.max(x, low), high);
const between = (x, low, high) => (x >= low && x <= high ? 1 : 0);

/** The music's level at a second, read from the very expression ffmpeg is given. */
export const musicLevelAt = (t) => Math.round(levelOf(t, clip, Math.max, between) * 1000) / 1000;

/** A time as SRT writes it: 00:01:02,345. */
function stamp(seconds) {
  const ms = Math.round(seconds * 1000);
  const two = (n) => String(n).padStart(2, '0');
  return `${two(Math.floor(ms / 3600000))}:${two(Math.floor(ms / 60000) % 60)}:${two(Math.floor(ms / 1000) % 60)},${String(ms % 1000).padStart(3, '0')}`;
}

/** The caption file for LinkedIn: each voice line, numbered, at its times. */
export function captions() {
  return VOICE.map((line, i) => `${i + 1}\n${stamp(line.at)} --> ${stamp(line.at + line.length)}\n${line.text}\n`).join('\n');
}
```

- [ ] **Step 4: Run the tests**

Run: `node --test marketing/feature-film/tests/timeline.test.mjs`
Expected: all 9 pass. (If the "further on" test fails, `resumeFrom` is too early for the
track's length: move the silence, not the test.)

- [ ] **Step 5: Checkpoint**

Prepare the commit: `marketing/feature-film/timeline.js`,
`marketing/feature-film/tests/timeline.test.mjs`; message: "Added the feature film's
timeline and captions".

### Task 3: The lid's thud

**Files:**
- Modify: `marketing/launch-video/sounds.mjs` (add `thudSound`, write `thud.wav`)
- Test: `marketing/launch-video/tests/sounds.test.mjs`

**Interfaces:**
- Produces: `thudSound() → [left, right]` (1.2 s at 48 kHz); the script writes
  `thud.wav` beside `glow.wav` and `chime.wav`.

- [ ] **Step 1: Write the failing test** (append to `sounds.test.mjs`; add `thudSound` to its import)

```js
test("the lid's thud: soft at once, low, gone within a second", () => {
  const [left] = thudSound();
  assert.equal(left.length, Math.round(1.2 * RATE));
  assert.ok(loudest(left, 0, 0.08) > 0.5);
  assert.ok(loudest(left, 0.9, 1.2) < 0.02);
});
```

- [ ] **Step 2: Run it to see it fail**

Run: `node --test marketing/launch-video/tests/sounds.test.mjs`
Expected: FAIL, "thudSound is not a function" (or not exported).

- [ ] **Step 3: Write the thud** (in `sounds.mjs`, after `chimeSound`; update the header comment
  to name the feature film and `thud.wav`)

```js
/** The feature film's lid closing (docs/specs/feature-film.md): a soft, low knock, felt
    more than heard, with a breath of air as the lid meets the base. */
export function thudSound() {
  let seed = 7;
  const noise = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 2 ** 31 - 1;
  let air = 0;
  return make(1.2, 0.7, (t) => {
    const knock = Math.sin(2 * Math.PI * (55 * t + 55 * 0.05 * (1 - Math.exp(-t / 0.05))))
      * Math.exp(-t / 0.18) * Math.min(1, t / 0.003);
    air += 0.08 * (noise() - air);
    const breath = 0.6 * air * Math.exp(-t / 0.04);
    return [knock + breath, knock + breath];
  });
}
```

and in the script part:

```js
  await writeFile(join(folder, 'thud.wav'), wav(...thudSound()));
  console.log(`glow.wav, chime.wav and thud.wav in ${folder}`);
```

(replacing the old `console.log` line).

- [ ] **Step 4: Run the tests**

Run: `node --test marketing/launch-video/tests/*.test.mjs` → 19 pass.

- [ ] **Step 5: Checkpoint**

Prepare the commit: `marketing/launch-video/sounds.mjs`,
`marketing/launch-video/tests/sounds.test.mjs`; message: "Added the lid's thud to the
films' sounds".

### Task 4: The mix, and a soundtrack to listen to

**Files:**
- Create: `marketing/feature-film/mix.mjs`, `marketing/feature-film/make.sh`
- Test: `marketing/feature-film/tests/mix.test.mjs`

**Interfaces:**
- Consumes: `VOICE`, `AT`, `MUSIC`, `DURATION`, `FPS`, `musicVolumeExpression`,
  `captions` (Task 2); `GLOW_HIT` and the WAVs (Task 3).
- Produces: `mixGraph() → string` (ffmpeg's filter graph); `node mix.mjs <music.mp3>
  <voice folder> <sounds folder> <out> [frames folder]`: without frames it writes the
  soundtrack alone (`.m4a`); with them, the MP4. `make.sh <assets folder> <out.mp4>
  [--sound-only]`.

- [ ] **Step 1: Write the failing tests**

```js
// marketing/feature-film/tests/mix.test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mixGraph, INPUTS } from '../mix.mjs';
import { VOICE, AT, MUSIC, DURATION } from '../timeline.js';

test('every voice line is trimmed to its speech and placed at its time', () => {
  const graph = mixGraph();
  VOICE.forEach((line, i) => {
    const input = INPUTS.voice + i;
    assert.ok(graph.includes(`[${input}:a]atrim=0:${line.length}`), line.file);
    assert.ok(graph.includes(`adelay=${Math.round(line.at * 1000)}:all=1`), line.file);
  });
});

test('the music stops at the thud and comes back, further on, as the lid opens', () => {
  const graph = mixGraph();
  assert.ok(graph.includes(`atrim=start=${MUSIC.from}:end=${(MUSIC.from + AT.silence[0]).toFixed(3)}`));
  assert.ok(graph.includes(`atrim=start=${MUSIC.resumeFrom.toFixed(3)}`));
  assert.ok(graph.includes(`adelay=${Math.round(AT.silence[1] * 1000)}:all=1`));
});

test('the sound ends exactly with the film', () => {
  assert.ok(mixGraph().includes(`atrim=0:${DURATION}`));
});
```

- [ ] **Step 2: Run them to see them fail**

Run: `node --test marketing/feature-film/tests/mix.test.mjs`
Expected: FAIL, "Cannot find module '../mix.mjs'".

- [ ] **Step 3: Write the mix**

```js
// marketing/feature-film/mix.mjs
// Mixes the feature film's sound (docs/specs/feature-film.md) from timeline.js: the music,
// cut for the silence and lowered under the voice; the ten voice lines; the glow's swell,
// the lid's thud and the chime. With frames it makes the MP4; without, the soundtrack alone.
//   node mix.mjs <music.mp3> <voice folder> <sounds folder> <out> [frames folder]
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { VOICE, AT, MUSIC, DURATION, FPS, musicVolumeExpression } from './timeline.js';
import { GLOW_HIT } from '../launch-video/sounds.mjs';

/** ffmpeg's inputs, in order: the music twice (before and after the silence), the voice
    lines, the three sounds, then the frames. */
export const INPUTS = { music: 0, musicAgain: 1, voice: 2, glow: 12, thud: 13, chime: 14, frames: 15 };

const ms = (seconds) => Math.round(seconds * 1000);

export function mixGraph() {
  const stop = (MUSIC.from + AT.silence[0]).toFixed(3);
  const rest = (DURATION - AT.silence[1]).toFixed(3);
  const parts = [
    `[${INPUTS.music}:a]atrim=start=${MUSIC.from}:end=${stop},asetpts=PTS-STARTPTS,`
      + `afade=t=out:st=${(AT.silence[0] - 0.03).toFixed(2)}:d=0.03[before]`,
    `[${INPUTS.musicAgain}:a]atrim=start=${MUSIC.resumeFrom.toFixed(3)}:duration=${rest},asetpts=PTS-STARTPTS,`
      + `afade=t=in:d=0.4,adelay=${ms(AT.silence[1])}:all=1[after]`,
    `[before][after]amix=inputs=2:normalize=0:duration=longest,aresample=48000,`
      + `volume='${musicVolumeExpression()}':eval=frame[music]`,
    ...VOICE.map((line, i) => `[${INPUTS.voice + i}:a]atrim=0:${line.length},asetpts=PTS-STARTPTS,`
      + `afade=t=out:st=${(line.length - 0.05).toFixed(2)}:d=0.05,aresample=48000,`
      + `adelay=${ms(line.at)}:all=1[v${i}]`),
    `[${INPUTS.glow}:a]adelay=${ms(AT.glow - GLOW_HIT)}:all=1,volume=0.9[glow]`,
    `[${INPUTS.thud}:a]adelay=${ms(AT.lidClose[1])}:all=1,volume=0.9[thud]`,
    `[${INPUTS.chime}:a]adelay=${ms(AT.chime)}:all=1,volume=0.5[chime]`,
    `[music]${VOICE.map((_, i) => `[v${i}]`).join('')}[glow][thud][chime]`
      + `amix=inputs=${VOICE.length + 4}:normalize=0:duration=longest,apad,atrim=0:${DURATION},`
      + 'alimiter=limit=0.95[audio]',
  ];
  return parts.join(';');
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const [music, voices, sounds, out, frames] = process.argv.slice(2);
  const args = ['-loglevel', 'error', '-y', '-i', music, '-i', music,
    ...VOICE.flatMap((line) => ['-i', join(voices, line.file)]),
    '-i', join(sounds, 'glow.wav'), '-i', join(sounds, 'thud.wav'), '-i', join(sounds, 'chime.wav')];
  if (frames) args.push('-framerate', String(FPS), '-i', join(frames, '%04d.png'));
  args.push('-filter_complex', mixGraph(), '-map', '[audio]');
  if (frames) {
    args.push('-map', `${INPUTS.frames}:v`, '-c:v', 'libx264', '-preset', 'slow', '-crf', '15',
      '-profile:v', 'high', '-level', '5.2', '-pix_fmt', 'yuv420p');
  }
  args.push('-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', '-t', String(DURATION), out);
  const run = spawnSync('ffmpeg', args, { stdio: 'inherit' });
  process.exit(run.status ?? 1);
}
```

- [ ] **Step 4: Write make.sh**

```sh
#!/bin/sh
# Makes Ember's feature film (docs/specs/feature-film.md): every frame, the sounds, the
# mix, the caption file and a thumbnail: 2160 × 2160, 60 fps.
#   marketing/feature-film/make.sh <assets folder> <out.mp4> [--sound-only]
# <assets folder> holds the music (lnplusmusic-brand-branding-product-music-612872.mp3)
# and voice/01-meet.mp3 … voice/10-end.mp3. --sound-only makes <out>.m4a, the soundtrack
# alone, to listen to before any frame is drawn.
# Needs Google Chrome, Node and ffmpeg (brew install ffmpeg).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
assets=$1
out=$2
music="$assets/lnplusmusic-brand-branding-product-music-612872.mp3"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

node "$here/../launch-video/sounds.mjs" "$work"
(cd "$here" && node --input-type=module -e "import { captions } from './timeline.js'; process.stdout.write(captions());") > "${out%.*}.srt"

if [ "${3:-}" = "--sound-only" ]; then
  node "$here/mix.mjs" "$music" "$assets/voice" "$work" "${out%.*}.m4a"
  echo "Made ${out%.*}.m4a and ${out%.*}.srt"
  exit 0
fi

node "$here/../launch-video/render.mjs" "$work/frames" --film feature-film
node "$here/mix.mjs" "$music" "$assets/voice" "$work" "$out" "$work/frames"
# The thumbnail: the Music moment, its title in.
ffmpeg -loglevel error -y -ss 10 -i "$out" -frames:v 1 "${out%.mp4}-thumbnail.png"
echo "Made $out, ${out%.*}.srt and the thumbnail"
```

Run: `chmod +x marketing/feature-film/make.sh`

- [ ] **Step 5: Run the tests**

Run: `node --test marketing/feature-film/tests/*.test.mjs marketing/launch-video/tests/*.test.mjs`
Expected: all pass (12 feature film, 19 launch video).

- [ ] **Step 6: Make the soundtrack and check it**

Run: `marketing/feature-film/make.sh ~/Documents/"Ember Assets"/LinkedIn ~/Documents/"Ember Assets"/LinkedIn/ember-features.mp4 --sound-only`
Expected: `ember-features.m4a` (69.0 s: check with `ffprobe -v error -show_entries
format=duration -of csv=p=0`) and `ember-features.srt` (10 cues).
Check with ffmpeg's `silencedetect` that the 3.2 s from 50.2 s are silent, and with
`volumedetect` over 7.5–12 s (a line) that the voice is clearly above the music.

- [ ] **Step 7: Checkpoint: the user listens**

Ask the user to listen to `ember-features.m4a`: the voice's pace and the gaps, the music's
level under the voice, the hit on the glow, the cut at the lid and how it comes back, the
ending. Tune `VOICE[].at`, `MUSIC.level`/`underVoice`, `MUSIC.from`/`resumeFrom` from what
they say (re-run the tests after each change). Prepare the commit: `mix.mjs`, `make.sh`,
`tests/mix.test.mjs`; message: "Added the feature film's sound mix and caption file".

---

## Part 2: the picture

Written 2026-12-10, after Task 1 proved the cards exact. The picture is tuned by eye, so
these tasks give the structure, the numbers and the checks; the code is written against
stills shown to the user, and each task records what was built in the spec's Key files.

**How the film page is built.** The studio MacBook (the launch film's markup classes,
`marketing/launch-video/film.css` and `macbook.js`, imported) has a screen of 1512 × 982
points, the same as the cards' screen. Each moment's card plays in an iframe sized
1512 × 982 inside that screen, so the camera zooms into the real card. An iframe, not the
card's markup on the film's page: the two films' CSS share class names (`.mac`, `.screen`,
`.pill`, `.menubar`) and would clash; the iframe also keeps each card on the film clock
proved in Task 1. The page around it is drawn from `t` alone, like the launch film.

- `card.html` + `card.js` (from Task 1's `index.html`/`film.js`): one card, chosen by
  `?scene=music`, playing the film's own steps for it; exposes `window.card.draw(localT)`.
  Film-only additions to a card (the made-up song, the volume strip, glow held for the
  opening) are injected here, never written into `site/`.
- `moments.js`: the film's steps for each moment, in the website's step format, and the
  made-up song.
- `index.html` + `film.css` + `film.js`: the studio, the screen with one iframe per
  moment, the titles, "50 minutes later", the end card; `film.draw(t)` draws the frame and
  advances the moment's card to `t − moment.from`.
- `timeline.js` gains `CAMERA` and `frameAt(t)` (tested like the launch film's).

### Task 5: The studio, the screen and the camera
Files: `card.html`, `card.js`, `index.html`, `film.css`, `film.js`, `timeline.js` (+ tests).
The opening (0-6.5 s): the open MacBook straight on, the screen showing the music card at
rest, its glow lighting at `AT.glow` with a bloom; the camera pushing into the screen until
its top half fills the frame (`AT.intoScreen`). Tests: the camera has no jumps, ends
`AT.intoScreen` framing the screen's top, is straight on throughout. Stills to the user:
1.0 s, 2.2 s (the glow), 6.5 s (inside the screen).

### Task 6: The titles, and moments 1-3 (Music, Volume, Shelf)
The title layer (SF Pro, large, the lower part of the frame; fade and rise in over 0.4 s,
out over 0.3 s, from `TITLES`). Music: the made-up song in the wings, the panel opened,
its cover's colour on the glow. Volume: the volume key shown (the music card's key
drawing, with the speaker key), the pill growing by the 32 pt strip (symbol, capsule bar
with step dots, percentage; `Ember/Levels/`, `PillView.swift`), two presses. Shelf: the
website's steps, shortened to the drag in and the drop, the AirDrop mode button in view.
Cuts between moments are 0.3 s cross-fades while the screen fills the frame. Stills: one
per moment, at its title.

### Task 7: Moments 4-6 (Timer, Calendar, Glow)
The website's Timer, Calendar and Glow steps, each shortened to fit its moment (Timer: the
tab, 25 minutes, Start, the countdown in the wings; Calendar: the heads-up, then the tab;
Glow: Settings → Glow, two colours picked). Stills: one per moment.

### Task 8: Keep awake and the end card
The Keep awake card's export window and 1 h; the camera's pull back (`AT.pullBack`); the
lid closing (`AT.lidClose`, the launch film's lid turn) to black; "50 minutes later";
the lid opening and the push back in; the card after its skip (export complete, the ring
at 10 minutes). The end card: the launch film's, with "Free · Available now" and
"getember.online", no "Coming soon"; the fade to black. Tests: the lid's angle against
`AT`, black during the silence, the end on black. Stills: 45 s, 51.5 s, 57 s, 63 s.

### Task 9: The full render
`make.sh` end to end (frames ≈ 4,140 at 4K: about 2 hours); check the MP4's length,
frame rate and size with ffprobe; the user watches it with the sound and muted. Record the
result, update the spec, decisions, roadmap and features at the checkpoint.

## Task 1 result

**Exact (2026-12-10, macOS 26.6.2, Chrome headless).** The Shelf card, played with the
website's own steps on the film's clock: stills at 1, 2, 3.3 and 4.5 s rendered twice gave
the same four files byte for byte, and 3.3 s rendered alone gave the same file as 3.3 s
after the others, so a frame does not depend on how it was reached. Frames between steps
are true in-betweens: the dragged files glide up to the notch over 3.0-3.6 s and the panel
springs open over 3.98-4.3 s, with the new AirDrop mode button in the Shelf panel's corner.

What had to change from the plan: only the film's CSS. The card is a grid with its words
beside the screen; with the words hidden, `.screen .moment` is made a plain block 1080
wide without the card's padding, border and background, so the Mac screen fills the width.
Everything else worked as written: the menu bar shows the film's 9:41 (the clock's Date),
icons and pictures load from the site, and the cards' own timers (the button presses'
150 ms) follow film time.

So Part 2 hosts the website's cards.

## Part 1 result (2026-12-10)

Tasks 2-4 built as written; 12 feature-film tests and 19 launch-film tests pass. The
soundtrack (`ember-features.m4a`, 69.0 s) and captions (10 cues) were made from the user's
files. One change from the plan, from measuring the mix: the voice files are about 4 dB
quieter than the track, so the music under the voice was as loud as the words. Now
`MUSIC.level` 0.6, `MUSIC.underVoice` 0.12 and the voice raised ×1.6 in `mix.mjs`
(`VOICE_GAIN`): about 13 dB between voice and music, −15.3 LUFS overall. The silence runs
from the thud's fade (51.1 s) to the music's return (53.4 s).

## Part 2 result (2026-12-10)

Built as planned, with these changes, all agreed with the user or seen in stills:
- **Order:** the landing page's (Glow, Music, Volume, Shelf, Timer, Calendar, then Keep
  awake), the user's choice; `MOMENTS`, `VOICE` and `TITLES` moved with it.
- **Camera:** Settings → Glow framed wider (zoom 1.42); the panels closer (1.7); Volume
  close on the pill (2.6), as the strip is small on a phone. Kept inside the screen
  between the push in and the pull back (`cameraIn`).
- **Volume:** three presses (56%, 63%, 69%), the F12 key drawn above the pill.
- **Keep awake:** the website's 50-minute jump moved to 9.5 s, while the lid is shut;
  the studio dims to 60% under a smaller "50 minutes later"; the panel opens again after,
  on the ring at about 9:48.
- **Stacking:** the cards in film order, so each fades in over the last.
- **Render time:** about 10 s per film second at 4K, about 12 minutes in all (not 2 hours).
- Tests: 20 (feature film) and 19 (launch film's sounds), all passing.
- **After the first watch:** line 07 re-recorded ("Your notch, your colour."); the
  opening's bloom bigger (its light's margin widened in `card.css`); `HEADROOM` above the
  screen in every view inside it, and the views a little wider.

---

## Part 3: the 1.1 cut (written 2026-12-18)

**Goal:** the film for the launch post after 1.1 (spec, "The 1.1 cut"): an Any screen
moment before Keep awake (a monitor beside the MacBook, the film's song arriving in its
capsule), line 01 re-recorded, a new line 11, "A Dynamic Island for your Mac" on the end
card, a phrase of the track played twice; about 1:15.5.

**Architecture:** unchanged: `frameAt(t)` from `timeline.js` draws every frame; cards play
in iframes on the film's clock. New: a second screen in the studio (the monitor, its screen
an iframe of the website's Any screen card showing only its monitor's screen), camera keys
out to it and back, and a music track in two pieces.

**Starting numbers** (each task's tests hold them; the voice-fit task moves them to the
measured lines):

| | 1.0.2 cut | 1.1 cut |
|---|---|---|
| `MOMENTS` | … calendar 36–42, awake 42–57.5, end 57.5–66.5 | … calendar 36–42, **anyscreen 42–51**, awake 51–66.5, end 66.5–75.5 |
| `DURATION` | 66.5 | 75.5 |
| `AT` after Calendar | pullBack 46.5–49 … endCard 57.5, chime 58.7, fadeOut 65.5 | every value + 9 (pullBack 55.5–58, lidClose 58–59.2, shut 59.2–62.4, lidOpen 62.4–63.8, pushIn 63.8–65.8, endCard 66.5, chime 67.7, fadeOut 74.5) |
| `VOICE` | 11 entries | 12: `11-anyscreen.mp3` at 44.6, length 4.0 (estimate until recorded), between 06 and 08; 08, 09, 09b, 10 + 9; 01's length an estimate (3.3) until recorded |
| `TITLES` | | `Any Mac, any screen.` 44.4–48.9, line `11-anyscreen.mp3`; those after it + 9 |
| `MUSIC.fadeOut` | 62.5–65.5 | 71.5–74.5 |

**The track's tempo** (measured 2026-12-18 from the envelope's autocorrelation, 30–90 s):
about 130 BPM, a beat ≈ 0.4615 s, a bar ≈ 1.846 s; the hit at 30.022 s is a downbeat. The
track starts fading by itself at about 1:30 (track time). Repeating **one 8-bar phrase
(≈ 14.77 s)** keeps the film's fade-out (track ≈ 85–88 s after the jump) before the track's
own; 9 s would not (the 1.0.2 cut's fade already overlapped it).

### Task 10: The timeline of the 1.1 cut

**Files:** Modify `marketing/feature-film/timeline.js`,
`marketing/feature-film/tests/timeline.test.mjs`.

**Interfaces:** Produces `MOMENTS` with `{ name: 'anyscreen', from: 42, to: 51 }`; the
`VOICE` entry `{ file: '11-anyscreen.mp3', at, length, text }`; `shotsAt(t)` keeps
Calendar's card on the MacBook's screen through `anyscreen` (the monitor has its own card,
Task 12).

- [ ] **Step 1: Change the tests first.** In `timeline.test.mjs`:

```js
const SPOKEN_IN = ['open', 'glow', 'music', 'volume', 'shelf', 'timer', 'calendar', 'anyscreen', 'awake', 'awake', 'awake', 'end'];

test('60 fps and about a minute and a quarter', () => {
  assert.equal(FPS, 60);
  assert.ok(DURATION >= 73 && DURATION <= 80);
});

test('the moments follow one another, from the start to the end, in the landing page\'s order', () => {
  assert.deepEqual(MOMENTS.map((moment) => moment.name),
    ['open', 'glow', 'music', 'volume', 'shelf', 'timer', 'calendar', 'anyscreen', 'awake', 'end']);
  assert.equal(MOMENTS[0].from, 0);
  MOMENTS.slice(1).forEach((moment, i) => assert.equal(moment.from, MOMENTS[i].to));
  assert.equal(MOMENTS.at(-1).to, DURATION);
});
```

`assert.equal(VOICE.length, 11)` becomes 12; the Keep awake test's indexes move by one
(`VOICE[8]` before the pull back, `VOICE[9]`/`VOICE[10]` the halves of 09). Captions: 12
cues, `'Meet Ember. It adds a Dynamic Island to your Mac.'` and `'No notch? Ember draws its
own island, on any Mac and any screen.'` included, the old line 01 not. New:

```js
test('Any screen: its title is on screen while line 11 is spoken', () => {
  const title = TITLES.find((t) => t.text === 'Any Mac, any screen.');
  const moment = MOMENTS.find((m) => m.name === 'anyscreen');
  assert.equal(title.line, '11-anyscreen.mp3');
  assert.ok(title.from >= moment.from && title.to <= moment.to);
});

test('through Any screen the MacBook keeps Calendar\'s card; Keep awake\'s fades in after it', () => {
  const moment = MOMENTS.find((m) => m.name === 'anyscreen');
  assert.deepEqual(frameAt(moment.from + 3).shots.map((s) => s.moment), ['calendar']);
  assert.deepEqual(frameAt(moment.to + 0.15).shots.map((s) => s.moment), ['calendar', 'awake']);
});
```

The camera's "inside the screen" test checks only the time inside the MacBook's screen:
from `AT.intoScreen[1]` to the Any screen moment's start, and from its end to `AT.pullBack[0]`.

- [ ] **Step 2: Run, see them fail.** `node --test marketing/feature-film/tests/*.test.mjs`:
fails on the moments' names, the voice count and the captions.

- [ ] **Step 3: Make them pass** with the numbers in the table above: the moment, `AT`,
`VOICE` (new 01 text, 11 added), `TITLES`, `MUSIC.fadeOut`, `DURATION`. In `shotsAt`,
`ON_CARDS` leaves out `anyscreen` as well as `end`. In `cameraIn`, the clamp to the
MacBook's screen does not apply during `anyscreen` (the camera keys there come in Task 12;
until then the camera holds `INSIDE`).

- [ ] **Step 4: Run, see them pass,** and the launch film's tests too:
`node --test marketing/feature-film/tests/*.test.mjs marketing/launch-video/tests/*.test.mjs`.

- [ ] **Step 5: Commit command** (the user commits): `timeline.js`, `timeline.test.mjs`.

### Task 11: A phrase of the track played twice

**Files:** Modify `marketing/feature-film/timeline.js`, `marketing/feature-film/mix.mjs`,
`marketing/feature-film/tests/timeline.test.mjs`, `marketing/feature-film/tests/mix.test.mjs`.

**Interfaces:** Produces `MUSIC.bar` (seconds), `MUSIC.repeat = { at, back }` (track
seconds: on reaching `at`, the track goes on from `at − back`) and
`trackTimeAt(filmSeconds)`.

- [ ] **Step 1: Measure the exact numbers** with a throwaway script in the scratchpad (not
committed): the track decoded mono at 11 025 Hz (`ffmpeg -ac 1 -ar 11025 -f f32le`), an
onset envelope every 1 ms; `back` = the lag near 8 bars (14.6–14.95 s) where the envelope
of 40–75 s best matches itself; `bar` = `back / 8`; `at` = the downbeat
`30.022 + k × bar` (track 50–70 s) where the 2 s before `at` and before `at − back` match
best. Write the three numbers and how they were found in a comment by `MUSIC`.

- [ ] **Step 2: The tests first.**

```js
test('the music jumps back one 8-bar phrase, on a downbeat', () => {
  const bars = MUSIC.repeat.back / MUSIC.bar;
  assert.ok(Math.abs(bars - 8) < 1e-6);
  const fromHit = (MUSIC.repeat.at - 30.022) / MUSIC.bar;
  assert.ok(Math.abs(fromHit - Math.round(fromHit)) < 0.01, 'a whole number of bars after the hit');
});

test('the track plays straight up to the jump, then on from a phrase back, and fades before its own end', () => {
  const jump = MUSIC.repeat.at - MUSIC.from;   // the film's second of the jump
  assert.ok(Math.abs(trackTimeAt(jump - 1) - (MUSIC.repeat.at - 1)) < 1e-9);
  assert.ok(Math.abs(trackTimeAt(jump + 1) - (MUSIC.repeat.at - MUSIC.repeat.back + 1)) < 1e-9);
  assert.ok(trackTimeAt(MUSIC.fadeOut[1]) <= 90, 'before the track starts fading by itself');
});
```

`mix.test.mjs`: the music test becomes two pieces, joined:

```js
test('the music is two pieces of the track, the second a phrase back, joined with a short crossfade', () => {
  const graph = mixGraph();
  assert.equal(graph.match(/atrim=start=/g).length, 2);
  assert.ok(graph.includes(`atrim=start=${MUSIC.from}:end=${MUSIC.repeat.at}`));
  assert.ok(graph.includes(`atrim=start=${MUSIC.repeat.at - MUSIC.repeat.back}`));
  assert.ok(graph.includes('acrossfade=d=0.03'));
  assert.ok(!graph.includes('thud'));
});
```

- [ ] **Step 3: Run, see them fail** (`MUSIC.repeat` and `trackTimeAt` missing).

- [ ] **Step 4: Make them pass.** `trackTimeAt(t)` = `MUSIC.from + t` before the jump,
`MUSIC.from + t − MUSIC.repeat.back` after. In `mix.mjs` the music input is split
(`asplit=2`), each half trimmed, and joined:
`[a]atrim=start=FROM:end=AT,asetpts=PTS-STARTPTS[m1];[b]atrim=start=AT−BACK,asetpts=PTS-STARTPTS[m2];[m1][m2]acrossfade=d=0.03:c1=tri:c2=tri,…`
then the same `aresample`, `atrim` to `DURATION` and level as before.

- [ ] **Step 5: Run, see them pass.** Then, with the user's files in place, the soundtrack
alone: `marketing/feature-film/make.sh "<assets>" "<assets>/ember-features.mp4" --sound-only`
writes `ember-features.m4a`. **The user listens** for the jump (it should not be heard) and
for the end's fade. Until 01 and 11 are recorded, `make.sh` fails on the missing file:
then the jump is checked with the music alone (a scratch `ffmpeg` of the two pieces).

- [ ] **Step 6: Commit command:** `timeline.js`, `mix.mjs`, both tests.

### Task 12: The monitor, the Any screen moment and the end card's words

Tuned by eye, like Part 2: structure, numbers and checks here; the look against stills.

**Files:** Modify `marketing/feature-film/timeline.js` (`MONITOR`, `CAMERA`),
`film.js`, `film.css`, `card.js`, `card.css`, `moments.js`, `tests/timeline.test.mjs`.

**Interfaces:** Consumes `MOMENTS.anyscreen` (Task 10). Produces `MONITOR = { left, top,
width, height, scale }`: the monitor's screen in world units (the MacBook's screen is
`SCREEN`), `scale` = world units per monitor point.

- **The card:** `card.js` gets `anyscreen: ['/site/anyscreen-card.js', 'anyScreenCard']`.
  `card.css`, for `?moment=anyscreen`: only the monitor's screen (`.device-monitor .mac`,
  1512 × 850 points, its stage), edge to edge, no bezel, neck or foot, the laptop hidden.
  Its song is already the film's: `card.js` sets the Timer card's `SONG`, which
  `anyscreen-scene.js` re-exports; check the capsule's cover shows "Attention" (if the
  markup carries the website's cover, set it as `card.js` does for the Timer card).
- **Its steps** (`moments.js`), no pointer:
  `anyscreen: { card: 'anyscreen', pointer: false, steps: [ { at: 0, action: 'reset' },
  { at: 3.4, screen: 'monitor', action: 'play' }, { at: 3.4, screen: 'monitor', action:
  'state', state: 'active', wings: 'song' } ] }`: the song arrives once the camera is
  close (Step "camera" below; moved with it).
- **The monitor** (`film.js`, `film.css`): in `.stage`, beside `.mac`: a graphite body with
  a thin even bezel, a neck and a foot on the floor, its screen an iframe
  (`card.html?moment=anyscreen`, 1512 × 850, scaled by `MONITOR.scale`, about 1.35 to
  start). Left of the MacBook with a gap, its foot on the same floor line, its top above
  the MacBook's lid; out of frame in the `STUDIO` view (test below). The backdrop moves a
  little with the camera's x so the wall is not fixed to the frame while the camera
  travels. The monitor's iframe is drawn every frame at `max(0, t − anyscreen.from)`.
- **The camera** (`CAMERA` in `timeline.js`), from Calendar's view: pull out and left to
  `BOTH` (both screens in the frame, zoom about 0.22), push in to `CAPSULE` (the monitor's
  menu bar, about 420 monitor points across), hold while the song arrives and line 11 is
  spoken, then glide back into the MacBook's screen at `INSIDE` by `anyscreen.to`. Start
  with 42 → 44.2 `BOTH` → 45.8 `CAPSULE` → 49.0 hold → 51 `INSIDE`; if the no-jump test
  fails, the moment is made longer (up to 11 s, moving everything after it), never the
  test looser.
- **The end card:** `film.js` sets the subtitle line of the launch film's end card to
  "A Dynamic Island for your Mac".

- [ ] **Step 1: Tests first** (`timeline.test.mjs`):

```js
import { MONITOR, STUDIO_VIEW } from '../timeline.js';

test('the monitor is out of frame in the wide MacBook shots (the opening, the lid)', () => {
  for (const t of [0, AT.pullBack[1], AT.shut[0] + 1]) {
    const { zoom, x } = frameAt(t).camera;
    assert.ok(MONITOR.left + MONITOR.width * 1.05 < x - 540 / zoom, `at ${t}`);
  }
});

test('Any screen: the camera reaches the capsule and holds it while line 11 is spoken', () => {
  const line = VOICE.find((l) => l.file === '11-anyscreen.mp3');
  const capsuleX = MONITOR.left + MONITOR.width / 2;
  for (const t of [line.at, line.at + line.length]) {
    const { zoom, x, y } = frameAt(t).camera;
    assert.ok(Math.abs(x - capsuleX) < 1, `centred on the capsule at ${t}`);
    assert.ok(y - 540 / zoom < MONITOR.top && 1080 / zoom < 600 * MONITOR.scale, `close on the menu bar at ${t}`);
  }
});
```

`STUDIO_VIEW` is the existing `STUDIO` constant, exported for this test. The existing
no-jump test covers the new moves.

- [ ] **Step 2: Run, see them fail** (`MONITOR` missing).
- [ ] **Step 3: Build it**, with stills (`render.mjs` single frames, as in Part 2) shown to
the user: 43.5 s (leaving the MacBook), 44.2 s (both screens), 46.5 s (the capsule with
the song), 50.5 s (back at the MacBook), 67.5 s (the end card's words), and one still
from each other moment at its title (they now show 1.1's look: the tabs in the top row,
the smaller wing text). Adjust by the user's notes.
- [ ] **Step 4: Run all tests, see them pass.**
- [ ] **Step 5: Commit command:** the files above.

### Task 13: The voice, fitted

Once `01-meet.mp3` and `11-anyscreen.mp3` are in `<assets>/voice/` (the old 01 kept as
`01-meet-1.0.mp3`):

- [ ] Measure both as before (speech length, silence at the end trimmed; `ffmpeg
silencedetect`), set their `length` in `VOICE`; if 01 is longer than 4.0 s, or 11 longer
than the hold on the capsule, move the times (and the camera's hold) so every test passes.
- [ ] `node --test …` passes; the soundtrack again (`--sound-only`), the user listens.
- [ ] Commit command: `timeline.js` (and any test changed for a moved time).

### Task 14: The full render

- [ ] Rename the 1.0.2 cut's output in `<assets>`: `ember-features.mp4` →
`ember-features-1.0.mp4`, `ember-features.srt` → `ember-features-1.0.srt`,
`ember-features-thumbnail.png` → `ember-features-1.0-thumbnail.png`.
- [ ] `make.sh "<assets>" "<assets>/ember-features.mp4"` (about 13–16 min); ffprobe: 75.5 s,
60 fps, 2160 × 2160, H.264/AAC; 12 captions. Check the thumbnail (`-ss 15`, the Music
panel) still makes sense.
- [ ] The user watches it with sound and muted.
- [ ] Checkpoint: the spec's Key files, Gotchas, Tests and status; this plan's "Part 3
result"; roadmap; decisions (the phrase played twice, the monitor's staging); commit
command.

## Part 3 result (2026-12-19)

Built as tasks 10–14, with these changes from the plan, all in the spec:

- **16 bars played twice, not 8.** Measured again more closely: 129.7 BPM, the hit at
  30.084 s, a bar 1.8504 s. The music either side of a 16-bar jump matches at 0.98 (8 bars:
  0.86), and Any screen came out longer than 9 s, so 8 bars were too few anyway. The jump
  is at 0:38.7 in the film.
- **Any screen 42–54.3 (12.3 s), the film 1:18.8.** Line 11 measured 5.45 s and 01 3.73 s;
  each camera move is as long as the no-jump test allows. First built close on the
  capsule (14.3 s, 1:20.8); after watching it the user asked for the whole monitor
  instead, which needs shorter moves.
- **The opening glow:** the website's cards began fading the glow on the pill's light the
  same day (the iPhone fix), which the film's frame-by-frame glow did not turn off: the
  glow came in about a second late, after a flash. `card.css` now turns that fade off too.
- **The view inside the screen zoomed out** (`INSIDE` 1.1, `WIDE` 0.95, `CLOSE` 1.7,
  `HEADROOM` 150): three framings were shown as stills; the user chose B.
- The old 01 was overwritten, not kept as `01-meet-1.0.mp3`.
- Tests: 30 in `marketing/feature-film/tests/` (with the launch film's, 48), all passing.
  The MP4: 78.8 s, 2160 × 2160, 60 fps, H.264/AAC, 12 captions; the 1.0.2 cut's files
  renamed `ember-features-1.0*`. Watched and approved by the user.
