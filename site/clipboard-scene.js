// The Clipboard card's scene: what happens when, in seconds (docs/specs/landing-page.md,
// "The Clipboard card"). Pure, so `node --test` checks the timing against the app's own
// delays; clipboard-card.js plays it.

/** The app's times at its defaults. */
export const APP = {
  openDelay: 0.1,     // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,    // and has left it this long before it closes
  copiedMark: 1.2,    // ClipboardModel.copy: how long a clicked row shows ✓
};

/** The list's first rows, newest first, as index.html draws them. */
export const COPIES = [
  'eggs, milk, coffee',
  'https://www.getember.online',
  '14 Garden Street, 2nd floor',
  'Meeting moved to 3 pm in room 204',
];
/** What ⌘V pastes at the start, and the text that is needed. */
export const LAST = COPIES[0];
export const WANTED = COPIES[2];

/** The keys drawn over the screen: one cap for each. */
export const KEYS = { paste: ['⌘', 'V'], undo: ['⌘', 'Z'], return: ['return'] };

const press = 0.3;     // from a key's cap showing to its press
const held = 0.15;
/** A press of `keys` at `at`, its caps shown just before. */
const pressed = (keys, at) => [
  { at: at - press, action: 'keys', keys, phase: 'shown' },
  { at, action: 'keys', keys, phase: 'down' },
  { at: at + held, action: 'keys', keys, phase: 'up' },
];

// Moments the steps are built from.
const wrongPaste = 1.2;
const undo = wrongPaste + 1.6;
const toNotch = { at: undo + 0.5, seconds: 0.9 };
const open = toNotch.at + toNotch.seconds + APP.openDelay;
const toRow = { at: open + 0.9, seconds: 0.6 };
const onRow = toRow.at + toRow.seconds;
const click = onRow + 0.1;
// Down to the chat, right of Maya's words and over none; the panel's edge is close below the row.
const leave = { at: click + 0.75, seconds: 0.8, leavesPillAfter: 0.2 };
const close = leave.at + leave.leavesPillAfter + APP.closeDelay;
const rightPaste = close + 0.6;
const send = rightPaste + 1.2;
const curtain = send + 1.4;

/** The scene, in time order. Each step is one change: the `keys` pressed; the chat `field`'s
    text; the pointer's `move` to a place over `seconds` (`leavesPillAfter`, when it leaves the
    open panel); the pill's `state`; `hover` on the wanted row; the row `copied`; the message
    `send`; the `curtain`. Places: notch, clip-wanted, chat-side. */
export const STEPS = [
  { at: 0, action: 'reset' },
  ...pressed('paste', wrongPaste),
  { at: wrongPaste, action: 'field', text: LAST },
  ...pressed('undo', undo),
  { at: undo, action: 'field', text: '' },
  { at: undo + 0.5, action: 'keys', keys: 'undo', phase: 'hidden' },
  { at: toNotch.at, action: 'move', to: 'notch', seconds: toNotch.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: toRow.at, action: 'move', to: 'clip-wanted', seconds: toRow.seconds },
  { at: onRow, action: 'hover', on: true },
  { at: click, action: 'copied' },
  { at: leave.at, action: 'move', to: 'chat-side', seconds: leave.seconds, leavesPillAfter: leave.leavesPillAfter },
  { at: leave.at + leave.leavesPillAfter, action: 'hover', on: false },
  { at: close, action: 'state', state: 'rest' },
  ...pressed('paste', rightPaste),
  { at: rightPaste, action: 'field', text: WANTED },
  ...pressed('return', send),
  { at: send, action: 'send' },
  { at: send + 0.5, action: 'keys', keys: 'return', phase: 'hidden' },
  { at: curtain, action: 'curtain', on: true },
].sort((a, b) => a.at - b.at);

/** The scene's length; then the next card. */
export const TOTAL = curtain + 0.6;
