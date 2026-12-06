// The Timer card's scene: what happens when, in seconds (docs/specs/landing-page.md, "The
// Timer card"). Pure, so `node --test` checks the timing against the app's own values;
// timer-card.js plays it.

/** The app's values at its defaults. */
export const APP = {
  openDelay: 0.1,     // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,    // and has left it this long before it closes
  preset: 25 * 60,    // the middle preset, 25m (TimerLook.presetMinutes)
  colors: {
    running: '#FF7A1E',   // TimerLook.color: the wings' symbol, their glow and the Timer tab's
    timesUp: '#FFA826',   // TimerLook.timesUpColor
  },
};

// Moments the steps are built from.
// The pointer's waits were halved on 2026-12-06 (the user's request); its moves, the app's
// times and the dim keep their pace.
const CLICK = 0.1;   // from the pointer's arrival to its click
const toNotch = { at: 0.6, seconds: 0.9 };
const open = toNotch.at + toNotch.seconds + APP.openDelay;
const toTab = { at: open + 0.4, seconds: 0.6 };
const tabClick = toTab.at + toTab.seconds + CLICK;
const toPreset = { at: tabClick + 0.4, seconds: 0.6 };
const presetClick = toPreset.at + toPreset.seconds + CLICK;
const toStart = { at: presetClick + 0.3, seconds: 0.6 };
const start = toStart.at + toStart.seconds + CLICK;
const away = { at: start + 0.5, seconds: 0.8, leavesPillAfter: 0.3 };
const wings = away.at + away.leavesPillAfter + APP.closeDelay;
const dim = { at: wings + 1.35, seconds: 1.4 };
// The last seconds count down after the dim: 0:02, 0:01, Time's up.
const timesUp = dim.at + dim.seconds + 2;
const toPill = { at: timesUp + 1.3, seconds: 0.9 };
const openAgain = toPill.at + toPill.seconds + APP.openDelay;
const awayAgain = { at: openAgain + 0.7, seconds: 0.8, leavesPillAfter: 0.3 };
const rest = awayAgain.at + awayAgain.leavesPillAfter + APP.closeDelay;

/** "25 minutes later": while the screen is dimmed the timer (and the menu bar's clock)
    jump on by `seconds`, so it shows 0:02 as the dim lifts and reaches 0:00 exactly at
    Time's up. */
export const SKIP = { jumpAt: dim.at + dim.seconds / 2, seconds: APP.preset - (timesUp - start) };

/** The time left on the timer at a second of the scene: the preset until Start, then
    counting down a second at a time, the skip included. */
export function secondsLeftAt(now) {
  if (now < start) return APP.preset;
  const gone = now - start + (now >= SKIP.jumpAt ? SKIP.seconds : 0);
  return Math.max(0, APP.preset - Math.floor(gone + 1e-9));
}

/** The right wing's text under an hour, as the app writes it: "24:59", "0:04". */
export function wingText(seconds) {
  return `${Math.floor(seconds / 60)}:${String(seconds % 60).padStart(2, '0')}`;
}

/** The song playing, as the user's screenshots show it (2026-12-05), with the glow the app
    gives its real cover (read from its wings); the cover shown is blurred
    (site/assets/covers/). Its length and how far into it the scene starts, in seconds. */
export const SONG = { title: 'snowfall', artist: 'Øneheart', length: 124, glow: '#58B5F9',
  cover: 'assets/covers/snowfall.jpg' };
export const SONG_PLAYED = 14;

/** The scene, in time order. Each step is one change: the pointer's `move` to a place
    over `seconds` (`leavesPillAfter`, when it leaves the open panel); a `press` on a
    button; the panel's `tab`; the `timer`'s phase (zero, set, running); the pill's
    `state` (`alert` for Time's up in the wings); what the `wings` show (the song or the
    timer, LastingChoice at its default: the last tab used); the `skip`'s dim and its
    `jump`; the `curtain`. Places: notch, essay, and the panel's tab-timer, preset-25,
    start. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: 0, action: 'state', state: 'active' },
  { at: 0, action: 'wings', show: 'song' },
  { at: 0, action: 'tab', tab: 'music' },
  { at: toNotch.at, action: 'move', to: 'notch', seconds: toNotch.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: toTab.at, action: 'move', to: 'tab-timer', seconds: toTab.seconds },
  { at: tabClick, action: 'press', button: 'tab-timer' },
  { at: tabClick, action: 'tab', tab: 'timer' },
  { at: toPreset.at, action: 'move', to: 'preset-25', seconds: toPreset.seconds },
  { at: presetClick, action: 'press', button: 'preset-25' },
  { at: presetClick, action: 'timer', phase: 'set' },
  { at: toStart.at, action: 'move', to: 'start', seconds: toStart.seconds },
  { at: start, action: 'press', button: 'start' },
  { at: start, action: 'timer', phase: 'running' },
  { at: away.at, action: 'move', to: 'essay', seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  // Closed on Timer: the running timer comes first in the wings.
  { at: wings, action: 'state', state: 'active' },
  { at: wings, action: 'wings', show: 'timer' },
  { at: dim.at, action: 'skip', on: true },
  { at: SKIP.jumpAt, action: 'jump' },
  { at: dim.at + dim.seconds, action: 'skip', on: false },
  { at: timesUp, action: 'state', state: 'active', alert: 'timesUp' },
  { at: toPill.at, action: 'move', to: 'notch', seconds: toPill.seconds },
  // Back in setup with the last time set, seen as the panel opens on the alert's tab.
  { at: openAgain, action: 'timer', phase: 'set', after: 'timesUp' },
  { at: openAgain, action: 'state', state: 'open' },
  { at: awayAgain.at, action: 'move', to: 'essay', seconds: awayAgain.seconds, leavesPillAfter: awayAgain.leavesPillAfter },
  // The song ended long ago and the timer is done: nothing to show, the pill rests.
  { at: rest, action: 'state', state: 'rest' },
  { at: rest + 0.65, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = rest + 1.25;
