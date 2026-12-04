// The Glow card's scene: what happens when, in seconds (docs/specs/landing-page.md, "The
// Glow card"). Pure, so `node --test` checks it against the app's defaults; glow-card.js
// plays it.

/** The app's glow at its defaults, and the colours Settings → Glow offers that the scene
    picks (GlowColors.presets). */
export const APP = {
  colors: { emberRose: '#D9776B', blue: '#5AA9F0', white: '#F2F2F2' },
  restStrength: 0.75,   // GlowSettings: the resting glow's Strength
  strengthStep: 0.05,   // StrengthRow: the slider moves in 5% steps, 10-100%
};

// Moments the steps are built from.
const toBlue = { at: 1.2, seconds: 0.8 };
const blue = toBlue.at + toBlue.seconds + 0.3;
const toWhite = { at: blue + 1.1, seconds: 0.6 };
const white = toWhite.at + toWhite.seconds + 0.3;
const toKnob = { at: white + 1.1, seconds: 0.6 };
const drag = { at: toKnob.at + toKnob.seconds + 0.3, seconds: 1.0 };
const pan = drag.at + drag.seconds + 1.0;                    // phones only
const toIcon = { at: pan, seconds: 0.9 };
const menu = toIcon.at + toIcon.seconds + 0.3;
const toGlow = { at: menu + 0.5, seconds: 0.5 };
const off = toGlow.at + toGlow.seconds + 0.4;
const panBack = off + 0.4;

/** The scene, in time order. Each step is one change: the pointer's `move` to a place over
    `seconds`; a colour's `pick` in Settings; the resting glow's `strength`, dragged from
    `from` to `to` over `seconds`; the view's `pan` on phones (to the menu bar's right end,
    or back to the notch); Ember's `menu` opening or closing; the `hover` on a menu item;
    the `glow` turned off; the `curtain`. Places: away, color-blue, color-white,
    strength-knob, strength-end, ember-icon, menu-glow. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: toBlue.at, action: 'move', to: 'color-blue', seconds: toBlue.seconds },
  { at: blue, action: 'pick', color: 'blue' },
  { at: toWhite.at, action: 'move', to: 'color-white', seconds: toWhite.seconds },
  { at: white, action: 'pick', color: 'white' },
  { at: toKnob.at, action: 'move', to: 'strength-knob', seconds: toKnob.seconds },
  { at: drag.at, action: 'strength', from: APP.restStrength, to: 1, seconds: drag.seconds },
  { at: drag.at, action: 'move', to: 'strength-end', seconds: drag.seconds, linear: true },
  { at: pan, action: 'pan', to: 'menu' },
  { at: toIcon.at, action: 'move', to: 'ember-icon', seconds: toIcon.seconds },
  { at: menu, action: 'menu', open: true },
  { at: toGlow.at, action: 'move', to: 'menu-glow', seconds: toGlow.seconds },
  { at: toGlow.at + toGlow.seconds, action: 'hover', on: true },
  { at: off, action: 'glow', on: false },
  { at: off, action: 'menu', open: false },
  { at: panBack, action: 'pan', to: 'notch' },
  { at: panBack + 0.2, action: 'move', to: 'away', seconds: 0.8 },
  { at: off + 3.2, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = off + 3.8;
