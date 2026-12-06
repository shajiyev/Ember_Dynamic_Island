// The Keep awake card's scene: what happens when, in seconds (docs/specs/landing-page.md,
// "The Keep awake card"). Pure, so `node --test` checks the timing against the app's own
// values; keepawake-card.js plays it.

/** The app's values at its defaults. */
export const APP = {
  openDelay: 0.1,                // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,               // and has left it this long before it closes
  times: [30, 60, 120, 180],     // KeepAwakeTimes.standard: the tab's buttons, then ∞
};
/** The time clicked: 1 h. */
export const CHOSEN = 60;
/** The export's time left at the start, in minutes ("About 50 minutes left"). */
export const EXPORT_LEFT = 50;

// Moments the steps are built from.
// The pointer's waits were halved on 2026-12-06 (the user's request); its moves, the app's
// times and the dark keep their pace.
const toNotch = { at: 0.6, seconds: 0.9 };
const open = toNotch.at + toNotch.seconds + APP.openDelay;
const toTime = { at: open + 0.5, seconds: 0.6 };
const CLICK = 0.1;   // from the pointer's arrival to its click
const start = toTime.at + toTime.seconds + CLICK;
/** Where the pointer goes after starting Keep awake: down and left, beside the export
    window, a place of its own (not its starting corner, nor its end). */
const ASIDE = [480, 300];
const away = { at: start + 0.6, seconds: 0.8, leavesPillAfter: 0.3 };
const closed = away.at + away.leavesPillAfter + APP.closeDelay;
const dark = { at: closed + 0.45, seconds: 2 };
const toPill = { at: dark.at + dark.seconds + 0.6, seconds: 0.9 };
const openAgain = toPill.at + toPill.seconds + APP.openDelay;
const toStop = { at: openAgain + 0.6, seconds: 0.6 };
const stop = toStop.at + toStop.seconds + CLICK;
/** Where the pointer ends, in screen points: each card's own, for variety. */
export const END = [1030, 200];   // above and right of the export window
const awayAgain = { at: stop + 0.6, seconds: 0.8, leavesPillAfter: 0.3 };
const rest = awayAgain.at + awayAgain.leavesPillAfter + APP.closeDelay;

/** "Lid closed · 50 minutes later": while the screen is dark the clock moves on, the export
    finishes and the session's time left drops by `minutes`. */
export const SKIP = { minutes: 50, jumpAt: dark.at + dark.seconds / 2 };

/** The session's time left at a second of the scene, in whole seconds: the hour from the
    click, counting down, the skip included. */
export function secondsLeftAt(now) {
  const gone = now - start + (now >= SKIP.jumpAt ? SKIP.minutes * 60 : 0);
  return Math.max(0, CHOSEN * 60 - Math.floor(Math.max(0, gone) + 1e-9));
}

/** Inside the ring, as the Timer writes it (NowPlayingLook.timeText): "1:00:00", "9:59". */
export function ringText(seconds) {
  const hours = Math.floor(seconds / 3600);
  const minutes = Math.floor((seconds % 3600) / 60);
  const rest = String(seconds % 60).padStart(2, '0');
  return hours ? `${hours}:${String(minutes).padStart(2, '0')}:${rest}` : `${minutes}:${rest}`;
}

/** The scene, in time order. Each step is one change: the pointer's `move` to a place over
    `seconds` (`leavesPillAfter`, when it leaves the open panel); a `press` on a button; the
    pill's `state`; Keep awake `awake` on or off; the `skip`'s dark and its `jump`; the
    `curtain`. Places: notch, ASIDE, END, and the panel's
    time-60 and stop. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: 0, action: 'state', state: 'rest' },
  // The last tab used: the panel opens on Keep awake.
  { at: toNotch.at, action: 'move', to: 'notch', seconds: toNotch.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: toTime.at, action: 'move', to: 'time-60', seconds: toTime.seconds },
  { at: start, action: 'press', button: 'time-60' },
  { at: start, action: 'awake', on: true },
  { at: away.at, action: 'move', to: ASIDE, seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  // Keep awake shows nothing on the pill: it rests.
  { at: closed, action: 'state', state: 'rest' },
  { at: dark.at, action: 'skip', on: true },
  { at: SKIP.jumpAt, action: 'jump' },
  { at: dark.at + dark.seconds, action: 'skip', on: false },
  { at: toPill.at, action: 'move', to: 'notch', seconds: toPill.seconds },
  { at: openAgain, action: 'state', state: 'open' },
  { at: toStop.at, action: 'move', to: 'stop', seconds: toStop.seconds },
  { at: stop, action: 'press', button: 'stop' },
  { at: stop, action: 'awake', on: false },
  { at: awayAgain.at, action: 'move', to: END, seconds: awayAgain.seconds, leavesPillAfter: awayAgain.leavesPillAfter },
  { at: rest, action: 'state', state: 'rest' },
  { at: rest + 0.65, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = rest + 1.25;
