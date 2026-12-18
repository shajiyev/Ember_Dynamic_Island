// The install demo (docs/specs/landing-page.md, "The install demo"): Ember is downloaded,
// dragged to Applications and opened; macOS blocks it, and it is let through in System
// Settings → Privacy & Security, as on macOS 15 and 26; then Ember says hello. Pure, so
// `node --test` can check it; install-card.js plays it, with Get started's fuse in step.
import { LOOP } from './hello.js';

export const APP = {
  /** How many screen points the demo shows across: closer than the cards, so the prompts'
      words can be read (mac-stage.js). */
  shows: { computer: 1000, phone: 560 },
  /** The password's dots. */
  password: 8,
  /** Ember's hello writing itself (HelloView.writingTime), as in the hero. */
  writing: LOOP.writing,
};

/** When Ember starts: the glow, its menu bar icon, step 3 lit. */
const EMBER = 15;
const HELLO = EMBER + 0.5;

/** The steps, in time order. A place is an element's `data-place` (or [x, y] in points). */
export const STEPS = [
  // 1. Download: the browser on Ember's page; the download arrow fills.
  { at: 0, action: 'fuse', step: 1 },
  { at: 0.6, action: 'move', to: 'download', seconds: 0.8 },
  { at: 1.5, action: 'press', button: 'download' },
  { at: 1.6, action: 'download' },
  // 2. Drag to Applications: the disk opens; Ember is carried onto Applications.
  { at: 3, action: 'window', name: 'browser', on: false },
  { at: 3, action: 'window', name: 'disk', on: true },
  { at: 3, action: 'fuse', step: 2 },
  { at: 3.4, action: 'move', to: 'disk-ember', seconds: 0.6 },
  { at: 4.1, action: 'carry', on: true },
  { at: 4.2, action: 'move', to: 'disk-applications', seconds: 0.9 },
  { at: 5.2, action: 'carry', on: false },
  { at: 5.9, action: 'window', name: 'disk', on: false },
  // 3. Open Anyway: Ember is opened from Applications; macOS stops it.
  { at: 6.1, action: 'window', name: 'apps', on: true },
  { at: 6.3, action: 'move', to: 'apps-ember', seconds: 0.7 },
  { at: 6.5, action: 'fuse', step: 3 },
  { at: 7.2, action: 'press', button: 'apps-ember', double: true },
  { at: 7.8, action: 'prompt', name: 'not-opened' },
  { at: 8.8, action: 'move', to: 'not-opened-done', seconds: 0.5 },
  { at: 9.4, action: 'press', button: 'not-opened-done' },
  { at: 9.5, action: 'prompt', name: null },
  // System Settings → Privacy & Security: "Ember" was blocked… Open Anyway.
  { at: 9.8, action: 'window', name: 'settings', on: true },
  { at: 10.3, action: 'move', to: 'settings-open', seconds: 0.7 },
  { at: 11.1, action: 'press', button: 'settings-open' },
  // Open "Ember"? → Open Anyway; then the password → OK.
  { at: 11.4, action: 'prompt', name: 'open-ember' },
  { at: 11.6, action: 'move', to: 'open-ember-open', seconds: 0.5 },
  { at: 12.4, action: 'press', button: 'open-ember-open' },
  { at: 12.5, action: 'prompt', name: null },
  { at: 12.8, action: 'prompt', name: 'password' },
  { at: 13, action: 'type', seconds: 0.6 },
  { at: 13.6, action: 'move', to: 'password-ok', seconds: 0.4 },
  { at: 14.1, action: 'press', button: 'password-ok' },
  { at: 14.2, action: 'prompt', name: null },
  // Ember starts: the windows go, the notch lights up and says hello.
  { at: 14.6, action: 'windows', on: false },
  { at: EMBER, action: 'ember' },
  { at: EMBER, action: 'fuse', step: 'lit' },
  { at: EMBER + 0.2, action: 'move', to: [900, 300], seconds: 0.8 },
  { at: HELLO, action: 'hello' },
  { at: HELLO + APP.writing, action: 'welcome' },
  { at: 20.3, action: 'curtain', on: true },
];

export const TOTAL = 21;
