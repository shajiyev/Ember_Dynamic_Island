// The feature film's timeline (docs/specs/feature-film.md): the moments, the voice, the
// titles and the music's level, as plain numbers. Pure, no DOM, so
// `node --test` runs it; film.js draws from it and mix.mjs makes the sound from it.
import { progress, easeInOut, easeOut, cameraAt } from '../launch-video/timeline.js';

export const FPS = 60;
export const DURATION = 78.8;

/** The story's turns, in seconds. Pairs are [start, end]. The glow lights on the music's
    hit; `shut` is while the lid is shut, the 50 minutes going by. */
export const AT = {
  glow: 1.6,
  intoScreen: [0, 6.5],   // one push, from the first frame into the screen
  pullBack: [58.8, 61.3],
  lidClose: [61.3, 62.5],
  shut: [62.5, 65.7],
  lidOpen: [65.7, 67.1],
  pushIn: [67.1, 69.1],
  endCard: 69.8,   // a second after the camera is back in the screen
  chime: 71.0,
  fadeOut: 77.8,
};

/** One after another, the whole film: the landing page's features in its order (Glow,
    Music, Shelf, Timer, Calendar, Any screen), Volume after Music, and Keep awake last, as
    the finale (the user's choice, 2026-12-10; Any screen, on a monitor beside the MacBook,
    added for the 1.1 cut, 2026-12-18). */
export const MOMENTS = [
  { name: 'open', from: 0, to: 6.5 },
  { name: 'glow', from: 6.5, to: 11 },
  { name: 'music', from: 11, to: 18 },
  { name: 'volume', from: 18, to: 22.5 },
  { name: 'shelf', from: 22.5, to: 30 },
  { name: 'timer', from: 30, to: 36 },
  { name: 'calendar', from: 36, to: 42 },
  { name: 'anyscreen', from: 42, to: 54.3 },
  { name: 'awake', from: 54.3, to: 69.8 },
  { name: 'end', from: 69.8, to: DURATION },
];

/** The voice (recorded 2026-12-09 in ElevenLabs; 01 again and 11 for the 1.1 cut,
    2026-12-18), in the order it is heard: each file,
    when its speech starts, and its speech's length in seconds, measured with the silence at
    its end trimmed; `from`, where in the file it starts, when not at 0; the text is the
    caption. Line 09 is cut at its pause: its halves go with the lid closing and opening. */
export const VOICE = [
  { file: '01-meet.mp3', at: 2.0, length: 3.73, text: 'Meet Ember. It adds a Dynamic Island to your Mac.' },
  { file: '07-glow.mp3', at: 7.3, length: 1.98, text: 'Your notch, your colour.' },
  { file: '02-music.mp3', at: 11.8, length: 5.15, text: 'Your music lives right in the notch. The cover, the controls, even the colour.' },
  { file: '03-volume.mp3', at: 18.5, length: 2.28, text: 'Volume and brightness show up here too.' },
  { file: '04-shelf.mp3', at: 23.1, length: 5.24, text: 'Drag a file to the notch to keep it close. Then drop it anywhere, or AirDrop it.' },
  { file: '05-timer.mp3', at: 30.6, length: 3.96, text: 'Set a timer right from the notch. The countdown stays in sight.' },
  { file: '06-calendar.mp3', at: 36.6, length: 4.16, text: 'Ember reminds you before your next meeting, and shows your whole day.' },
  { file: '11-anyscreen.mp3', at: 45.4, length: 5.45, text: 'No notch? Ember draws its own island, on any Mac and any screen.' },
  { file: '08-awake-before.mp3', at: 54.8, length: 3.23, text: 'Got something that takes a while? Keep your Mac awake.' },
  { file: '09-awake-after.mp3', at: 61.2, length: 1.9, text: 'Close the lid, walk away.' },
  { file: '09-awake-after.mp3', from: 2.29, at: 65.8, length: 1.45, text: "When you're back, it's done." },
  { file: '10-end.mp3', at: 71.2, length: 4.6, text: 'Ember. Free, and available now at getember.online.' },
];

/** The short lines on screen, each with the voice line it goes with; "50 minutes later" is
    shown while the lid is shut, and "Close the lid. Keep working." once it is open again. */
export const TITLES = [
  { text: 'Make it yours.', from: 7.1, to: 10.7, line: '07-glow.mp3' },
  { text: 'Your music, in the notch.', from: 11.6, to: 17.7, line: '02-music.mp3' },
  { text: 'Volume, right where you look.', from: 18.3, to: 22.2, line: '03-volume.mp3' },
  { text: 'A shelf for your files.', from: 22.9, to: 29.7, line: '04-shelf.mp3' },
  { text: 'Timers at a glance.', from: 30.4, to: 35.7, line: '05-timer.mp3' },
  { text: 'Your day, one hover away.', from: 36.4, to: 41.7, line: '06-calendar.mp3' },
  { text: 'Any Mac, any screen.', from: 45.2, to: 51.1, line: '11-anyscreen.mp3' },
  { text: '50 minutes later', from: 63.1, to: 65.1, quiet: true },
  { text: 'Close the lid. Keep working.', from: 67.7, to: 69.7 },   // once back on the screen
];

/** The music: the first film's Pixabay track (96.5 s), in the background the whole film,
    through the lid too. It starts in the track's quiet break, so its hit (0:30) lands on
    the glow, and fades out before the track ends. One level throughout, a little above the
    0.12 it used to dip to under the voice (the user's choice, 2026-12-10: no swelling
    between lines). Tuned by ear. */
export const MUSIC = {
  length: 96.49,
  from: 30 - AT.glow,
  level: 0.16,
  fadeOut: [74.8, 77.8],
  // The 1.1 cut is 12 s longer than the track allows (it fades by itself from about 1:30),
  // so 16 bars of it play twice (the user's choice, 2026-12-18: a few bars repeated; 8
  // bars were too few once Any screen took 12 s). Measured from the track's loudness every
  // millisecond: the hit's downbeat; the 16 bars, the lag near 29.6 s at which 32–56 s best
  // matches itself (129.7 BPM); the jump, the downbeat 62–76 s where the 2 s around it best
  // match the 2 s 16 bars earlier (bar 20 after the hit, 0.98 alike, under the Calendar
  // line). The track repeats in 16-bar sections: 8 bars back matched only 0.86.
  downbeat: 30.084,
  bar: 29.606 / 16,
  repeat: { at: 30.084 + 20 * (29.606 / 16), back: 29.606 },
};

/** Where in the track the music is at the film's second `t`: straight on from
    MUSIC.from, then, past the jump, a phrase back. */
export function trackTimeAt(t) {
  const track = MUSIC.from + t;
  return track < MUSIC.repeat.at ? track : track - MUSIC.repeat.back;
}

/** The music's level over the film as ffmpeg's `volume` expression of `t`: one level, faded
    out at the end. The same text gives musicLevelAt. */
export function musicVolumeExpression() {
  const [outFrom, outTo] = MUSIC.fadeOut;
  return `${MUSIC.level}*clip((${outTo}-t)/${(outTo - outFrom).toFixed(2)},0,1)`;
}

const levelOf = new Function('t', 'clip', `return ${musicVolumeExpression()};`);
const clip = (x, low, high) => Math.min(Math.max(x, low), high);

/** The music's level at a second, read from the very expression ffmpeg is given. */
export const musicLevelAt = (t) => Math.round(levelOf(t, clip) * 1000) / 1000;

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

// ---- The picture ----

/** The studio MacBook's screen in world units (the launch film's stage: the lid is
    1560 × 1046, its screen 1512 × 982 points, 24 in from its corner). */
export const SCREEN = { left: 24, top: 24, width: 1512, height: 982 };

/** Inside the screen, the frame keeps this much room (of its 1080) above the screen's top,
    showing the bezel and the lid's edge, so a platform that trims or rounds the frame's
    edges never cuts the notch. */
export const HEADROOM = 150;
/** A view inside the screen at `zoom`, the notch at the top middle, HEADROOM above it.
    The frame is 1080 square, so 1080 / zoom points show across. */
const inside = (zoom) => ({ zoom, x: 780, y: SCREEN.top + (540 - HEADROOM) / zoom });
/** For the panels: about two thirds of the screen across, its menu bar's ends in view, so
    the frame reads as a Mac's screen and not only a panel (the user's choice, 2026-12-19:
    the closer view put the notch too high and showed too little). */
const INSIDE = inside(1.1);
/** A little wider, for a window as big as Settings, with the title below it. */
const WIDE = inside(0.95);

/** The whole MacBook in the studio, straight on: the opening's first view. */
const STUDIO = { zoom: 0.5, x: 780, y: 760 };
export const STUDIO_VIEW = STUDIO;

/** The monitor's screen in world units, left of the MacBook (Any screen, the 1.1 cut): the
    website's Any screen card's monitor screen, 1512 × 850 points, drawn at `scale` world
    units a point, a little smaller than true, as if it stood further back. Out of frame in
    the STUDIO view. */
export const MONITOR = { left: -2260, top: -300, width: 1512 * 1.2, height: 850 * 1.2, scale: 1.2 };
/** Both screens in the frame: the monitor and the MacBook. */
const BOTH = { zoom: 0.258, x: -360, y: 420 };
/** The line the MacBook and the monitor stand on (the launch film's base), in world units. */
export const MONITOR_FLOOR = 1046;
/** The whole monitor, stand and all, with a little room round it (the user's choice,
    2026-12-18: not close on the capsule); a little low, so the title falls on its stand. */
const WHOLE_MONITOR = { zoom: 1080 / (MONITOR.width * 1.12), x: MONITOR.left + MONITOR.width / 2, y: 400 };

/** Closer on the notch, for what happens in the pill alone (the volume strip): 635 points
    of the screen across. */
const CLOSE = inside(1.7);

/** The moment named, from the timeline. */
const moment = (name) => MOMENTS.find((m) => m.name === name);

/** Where the camera looks: the world point at the frame's middle and the zoom, from each
    key to the next (`inOut` for a push or a pull, `linear` for a slow drift). */
export const CAMERA = [
  { at: 0, ...STUDIO },                                         // the open MacBook in the studio, straight on
  { at: AT.intoScreen[1], ...WIDE, ease: 'inOut' },            // into the screen: Settings → Glow
  { at: moment('glow').to, ...WIDE, ease: 'linear' },
  { at: moment('music').from + 0.6, ...INSIDE, ease: 'inOut' }, // a little closer for the panels
  { at: moment('volume').from, ...INSIDE, ease: 'linear' },
  { at: moment('volume').from + 0.6, ...CLOSE, ease: 'inOut' }, // close on the pill for the strip
  { at: moment('volume').to - 0.6, ...CLOSE, ease: 'linear' },
  { at: moment('volume').to, ...INSIDE, ease: 'inOut' },        // back out for the Shelf
  // Any screen: out of the MacBook to both screens, in to the whole monitor, held while the
  // song arrives and line 11 is spoken, and back the same way into the MacBook's screen.
  // Each move as long as the no-jump test allows (the ease peaks at 3× its average speed).
  { at: moment('anyscreen').from, ...INSIDE, ease: 'linear' },
  { at: moment('anyscreen').from + 1.9, ...BOTH, ease: 'inOut' },
  { at: moment('anyscreen').from + 3.1, ...WHOLE_MONITOR, ease: 'inOut' },
  { at: moment('anyscreen').from + 9.2, ...WHOLE_MONITOR, ease: 'linear' },
  { at: moment('anyscreen').from + 10.4, ...BOTH, ease: 'inOut' },
  { at: moment('anyscreen').from + 12.3, ...INSIDE, ease: 'inOut' },
  { at: AT.pullBack[0], ...INSIDE, ease: 'linear' },
  { at: AT.pullBack[1], ...STUDIO, ease: 'inOut' },            // back to the MacBook for the lid
  { at: AT.pushIn[0], ...STUDIO, ease: 'linear' },
  { at: AT.pushIn[1], ...INSIDE, ease: 'inOut' },              // and in again once it opens
  { at: DURATION, ...INSIDE, ease: 'linear' },
];

/** The camera at `t`; while inside the MacBook's screen, kept within its sides and bottom,
    and no higher than HEADROOM above its top, so a push from one view to another never
    shows more of the bezel. Not while it is away at the monitor (Any screen). */
function cameraIn(t) {
  const camera = cameraAt(t, CAMERA);
  const away = moment('anyscreen');
  if (t < AT.intoScreen[1] || t > AT.pullBack[0] || (t > away.from && t < away.to)) return camera;
  const half = 540 / camera.zoom;
  const within = (value, from, to) => Math.min(Math.max(value, from + half), to - half);
  return {
    zoom: camera.zoom,
    x: within(camera.x, SCREEN.left, SCREEN.left + SCREEN.width),
    y: within(camera.y, SCREEN.top - HEADROOM / camera.zoom, SCREEN.top + SCREEN.height),
  };
}

/** The moments shown on a card in the MacBook's screen: not the end card, and not Any
    screen, whose card is on the monitor; through it the MacBook keeps Calendar's. */
const ON_CARDS = MOMENTS.filter((moment) => !['end', 'anyscreen'].includes(moment.name));
/** How long the next card takes to fade in over the last. */
const CROSSFADE = 0.3;

/** The cards on screen at `t`, bottom first: the current moment's (fading in over its first
    0.3 s) over the one before it while it does. `seconds` is the time into each moment. */
function shotsAt(t) {
  const index = ON_CARDS.findLastIndex((moment) => moment.from <= t);
  if (index < 0) return [];
  const current = ON_CARDS[index];
  const shot = (moment, opacity) => ({ moment: moment.name, seconds: t - moment.from, opacity });
  const fade = index === 0 ? 1 : progress(t, current.from, current.from + CROSSFADE);
  return fade < 1 ? [shot(ON_CARDS[index - 1], 1), shot(current, fade)] : [shot(current, 1)];
}

/** The title on screen at `t`, or null: fading and rising in over 0.4 s, out over 0.3 s. */
function titleAt(t) {
  const title = TITLES.find(({ from, to }) => t >= from && t <= to);
  if (!title) return null;
  const into = easeOut(progress(t, title.from, title.from + 0.4));
  return { text: title.text, quiet: title.quiet ?? false,
    opacity: Math.min(into, progress(t, title.to, title.to - 0.3)), rise: 1 - into };
}

/** Everything the picture needs at `t`. */
export function frameAt(t) {
  const sinceGlow = t - AT.glow;
  const opening = t < MOMENTS[1].from;
  return {
    // Black over all: lifting at the start, and back at the very end; while the lid is shut
    // the studio dims under "50 minutes later".
    dark: Math.max(1 - easeOut(progress(t, 0, 0.6)), easeInOut(progress(t, AT.fadeOut, DURATION)),
      0.6 * Math.min(easeOut(progress(t, AT.shut[0], AT.shut[0] + 0.5)),
        1 - easeInOut(progress(t, AT.lidOpen[0] - 0.5, AT.lidOpen[0])))),
    // The lid: 0 open, 1 shut on the base; it stays shut while the 50 minutes go by.
    lid: easeInOut(progress(t, AT.lidClose[0], AT.lidClose[1])) - easeInOut(progress(t, AT.lidOpen[0], AT.lidOpen[1])),
    // The screen goes dark as the lid meets the base and wakes as it finishes opening.
    screenOff: Math.min(progress(t, AT.lidClose[1] - 0.4, AT.lidClose[1]), 1 - progress(t, AT.lidOpen[1] - 0.3, AT.lidOpen[1] + 0.3)),
    // One fade from the MacBook to the end card; the logo, then its lines, as it ends.
    endCard: easeInOut(progress(t, AT.endCard, AT.endCard + 1.2)),
    logo: easeOut(progress(t, AT.endCard + 0.7, AT.endCard + 1.6)),
    words: [0, 1, 2, 3].map((n) => easeOut(progress(t, AT.endCard + 1 + 0.15 * n, AT.endCard + 1.7 + 0.15 * n))),
    camera: cameraIn(t),
    // In the opening the film lights the resting glow, with a bloom; then the card has it.
    glow: opening ? {
      strength: easeOut(progress(t, AT.glow, AT.glow + 0.6)),
      // Bigger and slower than the card's own, to read in the wide shot.
      bloom: sinceGlow >= 0 ? Math.exp(-sinceGlow / 0.8) : 0,
    } : null,
    shots: shotsAt(t),
    title: titleAt(t),
  };
}
