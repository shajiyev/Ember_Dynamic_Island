// The Any screen card's scene: what happens when, in seconds (docs/specs/landing-page.md,
// "For 1.1: every Mac, and the top row"). Pure, so `node --test` checks it against the
// app's own values; anyscreen-card.js plays it. A short scene, no story: on a monitor, the
// pointer opens the capsule's panel and leaves it again.

/** The app's values at its defaults, on a monitor with a 24 pt menu bar. */
export const APP = {
  openDelay: 0.1,      // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,     // and has left it this long before it closes
  menuBar: 24,
  // PillMetrics.capsuleDefaultWidth; two thirds of the menu bar tall, the rest split above
  // and below (NotchGeometry, init(capsuleOn:)).
  capsule: { width: 60, height: 16, top: 4 },
  // Open: the notch panel's black body (the default 460 less its 19 pt flares on each
  // side), PanelLayout.height, the four corners of PillStyle's open capsule.
  panel: { width: 422, height: 187, corners: 22 },
};

/** Where the pointer ends, in screen points: each card's own, for variety. */
export const END = [640, 380];

// Moments the steps are built from.
const toCapsule = { at: 0.9, seconds: 0.9 };
const open = toCapsule.at + toCapsule.seconds + APP.openDelay;
const away = { at: open + 2.4, seconds: 0.8, leavesPillAfter: 0.25 };
const rest = away.at + away.leavesPillAfter + APP.closeDelay;

/** The scene, in time order: the pointer's `move` to a place over `seconds`
    (`leavesPillAfter`, when it leaves the open panel); the capsule's `state`; the
    `curtain`. Places: notch (the capsule, where the notch would be) and END. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: 0, action: 'state', state: 'rest' },
  { at: toCapsule.at, action: 'move', to: 'notch', seconds: toCapsule.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: away.at, action: 'move', to: END, seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  { at: rest, action: 'state', state: 'rest' },
  { at: rest + 1.2, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = rest + 1.8;
