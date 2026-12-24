// The Any screen card's scene: what happens when, in seconds (docs/specs/landing-page.md,
// "For 1.1: every Mac, and the top row"). Pure, so `node --test` checks it against the
// app's own values; anyscreen-card.js plays it. Two Macs without a notch, side by side: on
// a monitor the pointer opens the capsule's panel and plays a song, the capsule closes
// onto it; the screen fades to black and a MacBook without a notch takes the monitor's
// place, where the pointer sets a 25 minute timer and the capsule closes onto its countdown.
import { SONG, SONG_PLAYED } from './timer-scene.js';

export { SONG, SONG_PLAYED };

/** The app's values at its defaults, on a screen with a 24 pt menu bar. */
export const APP = {
  openDelay: 0.1,      // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,     // and has left it this long before it closes
  menuBar: 24,
  // PillMetrics.capsuleDefaultWidth; two thirds of the menu bar tall, the rest split above
  // and below (NotchGeometry, init(capsuleOn:)).
  capsule: { width: 60, height: 16, top: 4 },
  // A steady activity (a song playing, a timer running): PillMetrics.capsuleSteadyActivityWidth,
  // 73% of the menu bar tall, centred on the resting capsule; the cover or symbol
  // capsuleIconGap from its left end, the equalizer capsuleEndGap from its right.
  activity: { width: 96, height: 18, top: 3, iconGap: 3, endGap: 10 },
  // Open: the notch panel's black body (460 less its 19 pt flares each side),
  // PanelLayout.height, PillStyle's open capsule corners, TopRowLayout.capsuleRowInset.
  panel: { width: 422, height: 187, corners: 22, rowInset: 30 },
  preset: 25 * 60,     // the middle preset, 25m (TimerLook.presetMinutes)
};

/** Where the laptop's pointer ends, in screen points: each card's own, for variety. */
export const END = [860, 320];
/** Where the monitor's pointer ends. */
const MONITOR_END = [640, 380];

const CLICK = 0.1;   // from the pointer's arrival to its click

// The monitor: open, play, close onto the song.
const toCapsule = { at: 0.7, seconds: 0.9 };
const open = toCapsule.at + toCapsule.seconds + APP.openDelay;
const toPlay = { at: open + 0.6, seconds: 0.7 };
const press = toPlay.at + toPlay.seconds + 0.15;
const play = press + 0.15;
const away = { at: play + 0.5, seconds: 0.8, leavesPillAfter: 0.3 };
const songWings = away.at + away.leavesPillAfter + APP.closeDelay;
// Through black to the laptop: the monitor's screen fades out (the curtain's 0.5 s), the
// laptop takes its place (0.4 s), its screen fades in.
const dark = songWings + 1.6;
const swap = dark + 0.5;
const light = swap + 0.4;
// The laptop: open, the Timer tab, 25m, Start, close onto the countdown.
const toCapsule2 = { at: light + 0.8, seconds: 0.9 };
const open2 = toCapsule2.at + toCapsule2.seconds + APP.openDelay;
const toTab = { at: open2 + 0.4, seconds: 0.6 };
const tabClick = toTab.at + toTab.seconds + CLICK;
const toPreset = { at: tabClick + 0.4, seconds: 0.6 };
const presetClick = toPreset.at + toPreset.seconds + CLICK;
const toStart = { at: presetClick + 0.3, seconds: 0.6 };
const start = toStart.at + toStart.seconds + CLICK;
const away2 = { at: start + 0.5, seconds: 0.8, leavesPillAfter: 0.3 };
const timerWings = away2.at + away2.leavesPillAfter + APP.closeDelay;

/** The time left on the laptop's timer at a second of the scene: 25:00 until Start, then
    a second less each second. */
export function secondsLeftAt(now) {
  if (now < start) return APP.preset;
  return Math.max(0, APP.preset - Math.floor(now - start + 1e-9));
}

/** The scene, in time order. A step with a `screen` happens on that Mac: the pointer's
    `move` to a place over `seconds` (`leavesPillAfter`, when it leaves the open panel); the
    capsule's `state` (`wings`: what it shows while active); a `press` on a button; `play`;
    the panel's `tab`; the `timer`'s phase (zero, set, running); its screen's `curtain`.
    Without one: the `device` in view. Places: notch (the capsule), and the panels' play,
    tab-timer, preset-25 and start. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: toCapsule.at, screen: 'monitor', action: 'move', to: 'notch', seconds: toCapsule.seconds },
  { at: open, screen: 'monitor', action: 'state', state: 'open' },
  { at: toPlay.at, screen: 'monitor', action: 'move', to: 'play', seconds: toPlay.seconds },
  { at: press, screen: 'monitor', action: 'press', button: 'play' },
  { at: play, screen: 'monitor', action: 'play' },
  { at: away.at, screen: 'monitor', action: 'move', to: MONITOR_END, seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  { at: songWings, screen: 'monitor', action: 'state', state: 'active', wings: 'song' },
  { at: dark, screen: 'monitor', action: 'curtain', on: true },
  { at: swap, action: 'device', to: 'laptop' },
  { at: light, screen: 'laptop', action: 'curtain', on: false },
  { at: toCapsule2.at, screen: 'laptop', action: 'move', to: 'notch', seconds: toCapsule2.seconds },
  { at: open2, screen: 'laptop', action: 'state', state: 'open' },
  { at: toTab.at, screen: 'laptop', action: 'move', to: 'tab-timer', seconds: toTab.seconds },
  { at: tabClick, screen: 'laptop', action: 'press', button: 'tab-timer' },
  { at: tabClick, screen: 'laptop', action: 'tab', tab: 'timer' },
  { at: toPreset.at, screen: 'laptop', action: 'move', to: 'preset-25', seconds: toPreset.seconds },
  { at: presetClick, screen: 'laptop', action: 'press', button: 'preset-25' },
  { at: presetClick, screen: 'laptop', action: 'timer', phase: 'set' },
  { at: toStart.at, screen: 'laptop', action: 'move', to: 'start', seconds: toStart.seconds },
  { at: start, screen: 'laptop', action: 'press', button: 'start' },
  { at: start, screen: 'laptop', action: 'timer', phase: 'running' },
  { at: away2.at, screen: 'laptop', action: 'move', to: END, seconds: away2.seconds, leavesPillAfter: away2.leavesPillAfter },
  // Closed on Timer: the running timer shows on the capsule.
  { at: timerWings, screen: 'laptop', action: 'state', state: 'active', wings: 'timer' },
  { at: timerWings + 2.2, screen: 'laptop', action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = timerWings + 2.8;
