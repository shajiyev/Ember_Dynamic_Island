// The Music card's scene: what happens when, in seconds (docs/specs/landing-page.md, "The
// Music card"). Pure, so `node --test` checks the timing against the app's own delays;
// cards.js plays it.

/** The app's delays at its defaults. */
export const APP = {
  openDelay: 0.1,       // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,      // and has left it this long before it closes
  settleDelay: 0.3,     // NowPlayingModel.settleDelay: a player's notices settle, then it is read
  stripDuration: 2.5,   // NowPlayingLook.songStripDuration: the new song's name below the pill
  jump: 10,             // Forward 10 Seconds, on by default (MusicButtonRow.standard)
};

/** The songs, with the glow the app's CoverColor gives their real covers: none in
    Ultraviolence's black and white, so soft white (0.9); Empire State Of Mind's red. The
    covers shown are blurred (site/assets/covers/). Lengths in seconds. */
export const SONGS = {
  ultraviolence: { title: 'Ultraviolence', artist: 'Lana Del Rey', length: 251, glow: '#E6E6E6',
    cover: 'assets/covers/ultraviolence.jpg' },
  empireStateOfMind: { title: 'Empire State Of Mind', artist: 'JAY-Z, Alicia Keys', length: 276, glow: '#FF4951',
    cover: 'assets/covers/empire-state-of-mind.jpg' },
};

/** How long Ember takes to read a player after its notices settle. */
const READ = 0.05;

// Moments the steps are built from.
// The pointer's waits were halved on 2026-12-06 (the user's request); its moves, the press
// and the app's own times keep their pace.
const toNotch = { at: 0.7, seconds: 0.9 };
const open = toNotch.at + toNotch.seconds + APP.openDelay;
const toPlay = { at: open + 0.6, seconds: 0.7 };
const press = toPlay.at + toPlay.seconds + 0.15;
const play = press + 0.15;
const away = { at: play + 0.5, seconds: 0.8, leavesPillAfter: 0.3 };
const wings = away.at + away.leavesPillAfter + APP.closeDelay;
const keyShown = wings + 1.5;
const keyDown = keyShown + 0.3;
const keyUp = keyDown + 0.15;
const next = keyUp + APP.settleDelay + READ;
const stripGone = next + APP.stripDuration;
const toNotchAgain = { at: stripGone + 0.375, seconds: 0.9 };
const openAgain = toNotchAgain.at + toNotchAgain.seconds + APP.openDelay;
const toForward = { at: openAgain + 0.6, seconds: 0.7 };
const pressForward = toForward.at + toForward.seconds + 0.15;
const jump = pressForward + 0.15;
/** Where the pointer ends, in screen points: each card's own, for variety. */
export const END = [560, 270];
const awayAgain = { at: jump + 0.625, seconds: 0.8, leavesPillAfter: 0.3 };
const wingsAgain = awayAgain.at + awayAgain.leavesPillAfter + APP.closeDelay;

/** The scene, in time order. Each step is one change: the pill's `state` (rest, active
    for the wings, open); the pointer's `move` to a place over `seconds`; a `press` on a
    button (`hover` while the pointer is on it); `play`; the `key`'s phase; a new `song`;
    the name's `strip`; a `jump` in the song; the `curtain`. Places and buttons:
    notch, away, END, and the Music tab's buttons by name (play, forward10). */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: toNotch.at, action: 'move', to: 'notch', seconds: toNotch.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: toPlay.at, action: 'move', to: 'play', seconds: toPlay.seconds },
  { at: press, action: 'press', button: 'play' },
  { at: play, action: 'play' },
  { at: away.at, action: 'move', to: 'away', seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  { at: wings, action: 'state', state: 'active' },
  { at: keyShown, action: 'key', phase: 'shown' },
  { at: keyDown, action: 'key', phase: 'down' },
  { at: keyUp, action: 'key', phase: 'up' },
  { at: next, action: 'song', song: 'empireStateOfMind' },
  { at: next, action: 'strip', on: true },
  { at: next + 0.6, action: 'key', phase: 'hidden' },
  { at: stripGone, action: 'strip', on: false },
  { at: toNotchAgain.at, action: 'move', to: 'notch', seconds: toNotchAgain.seconds },
  { at: openAgain, action: 'state', state: 'open' },
  { at: toForward.at, action: 'move', to: 'forward10', seconds: toForward.seconds },
  { at: toForward.at + toForward.seconds, action: 'hover', button: 'forward10', on: true },
  { at: pressForward, action: 'press', button: 'forward10' },
  { at: jump, action: 'jump', seconds: APP.jump },
  { at: awayAgain.at, action: 'move', to: END, seconds: awayAgain.seconds, leavesPillAfter: awayAgain.leavesPillAfter },
  { at: awayAgain.at + 0.1, action: 'hover', button: 'forward10', on: false },
  { at: wingsAgain, action: 'state', state: 'active' },
  { at: wingsAgain + 1.4, action: 'curtain', on: true },
];

/** The scene's length; then it plays again. */
export const TOTAL = wingsAgain + 2;
