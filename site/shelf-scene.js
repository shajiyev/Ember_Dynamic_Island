// The File shelf card's scene: what happens when, in seconds (docs/specs/landing-page.md,
// "The File shelf card"). Pure, so `node --test` checks the timing against the app's own
// delays; shelf-card.js plays it.

/** The app's times at its defaults. */
export const APP = {
  openDelay: 0.1,     // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,    // and has left it this long before it closes
  shelfHold: 5,       // AppSettings.shelfCooldown: after a drop the panel opens on Shelf
};

/** The project's files, in the Finder window's order: dragged together, they land on the
    shelf in this order (ShelfList.add keeps a drop's order, in front of what was there). */
export const FILES = [
  { id: 'essay', name: 'Essay.pdf' },
  { id: 'slides', name: 'Slides.key' },
  { id: 'chart', name: 'Chart.png' },
];

// Moments the steps are built from.
// The pointer's waits were halved on 2026-12-06 (the user's request); its moves keep their pace.
const toFiles = { at: 0.6, seconds: 0.7 };
const band = { at: toFiles.at + toFiles.seconds + 0.1, seconds: 0.8 };   // a selection box over the three
const toSlides = { at: band.at + band.seconds + 0.15, seconds: 0.4 };
const dragIn = { at: toSlides.at + toSlides.seconds + 0.1, seconds: 1.1 };
const open = dragIn.at + dragIn.seconds;               // a file drag opens it at once
const intoShelf = { at: open + 0.1, seconds: 0.5 };
const drop = intoShelf.at + intoShelf.seconds + 0.15;
// Then Finder is closed and a new Mail message opens: the files reach it only through the
// shelf (the user's request, 2026-12-06: with both windows open the shelf had no reason).
const CLICK = 0.1;   // from the pointer's arrival to its click
const toClose = { at: drop + 0.5, seconds: 0.7, leavesPillAfter: 0.35 };
const close = toClose.at + toClose.leavesPillAfter + APP.closeDelay;
const finderClosed = toClose.at + toClose.seconds + CLICK;
const mailOpens = finderClosed + 0.5;
const toNotch = { at: mailOpens + 0.6, seconds: 0.9 };
const openAgain = toNotch.at + toNotch.seconds + APP.openDelay;
const toItem = { at: openAgain + 0.4, seconds: 0.6 };
const dragOut = { at: toItem.at + toItem.seconds + 0.3, seconds: 1.2, leavesPillAfter: 0.35 };
const closeAgain = dragOut.at + dragOut.leavesPillAfter + APP.closeDelay;
const attach = dragOut.at + dragOut.seconds + 0.1;
// The pointer stays in the draft: it has nothing to leave.
const curtain = attach + 1.2;

/** The scene, in time order. Each step is one change: the pointer's `move` to a place
    over `seconds` (`carrying` what it drags; `leavesPillAfter`, when it leaves the open
    panel); the selection `band`; a file's `select` in Finder; the pill's `state`; the
    shelf's `target` light; the `drop`; a `window` closed or opened; `hover` on a shelf
    item; `attach` in the draft; the `curtain`. Places: away, band-start, band-end,
    file-slides, notch, shelf, finder-close, item-slides, draft. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: toFiles.at, action: 'move', to: 'band-start', seconds: toFiles.seconds },
  { at: band.at, action: 'band', on: true, seconds: band.seconds },
  { at: band.at, action: 'move', to: 'band-end', seconds: band.seconds, linear: true },
  { at: band.at + band.seconds * 0.35, action: 'select', file: 'essay' },
  { at: band.at + band.seconds * 0.6, action: 'select', file: 'slides' },
  { at: band.at + band.seconds * 0.85, action: 'select', file: 'chart' },
  { at: band.at + band.seconds + 0.1, action: 'band', on: false },
  { at: toSlides.at, action: 'move', to: 'file-slides', seconds: toSlides.seconds },
  { at: dragIn.at, action: 'move', to: 'notch', seconds: dragIn.seconds, carrying: 'three' },
  { at: open, action: 'state', state: 'open' },
  { at: open, action: 'target', on: true },
  { at: intoShelf.at, action: 'move', to: 'shelf', seconds: intoShelf.seconds, carrying: 'three' },
  { at: drop, action: 'drop' },
  { at: drop, action: 'target', on: false },
  { at: toClose.at, action: 'move', to: 'finder-close', seconds: toClose.seconds, leavesPillAfter: toClose.leavesPillAfter },
  { at: close, action: 'state', state: 'rest' },
  { at: finderClosed, action: 'window', window: 'finder', open: false },
  { at: mailOpens, action: 'window', window: 'mail', open: true },
  { at: toNotch.at, action: 'move', to: 'notch', seconds: toNotch.seconds },
  { at: openAgain, action: 'state', state: 'open' },
  { at: toItem.at, action: 'move', to: 'item-slides', seconds: toItem.seconds },
  { at: toItem.at + toItem.seconds, action: 'hover', item: 'slides', on: true },
  { at: dragOut.at, action: 'hover', item: 'slides', on: false },
  { at: dragOut.at, action: 'move', to: 'draft', seconds: dragOut.seconds, carrying: 'slides',
    leavesPillAfter: dragOut.leavesPillAfter },
  { at: closeAgain, action: 'state', state: 'rest' },
  { at: attach, action: 'attach' },
  { at: curtain, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = curtain + 0.6;
