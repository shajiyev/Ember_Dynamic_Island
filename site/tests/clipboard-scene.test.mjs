import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { APP, COPIES, KEYS, LAST, STEPS, TOTAL, WANTED } from '../clipboard-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};
const arrival = (move) => move.at + move.seconds;
const page = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const card = page.match(/<article class="moment" data-scene="clipboard"[\s\S]*?<\/article>/)?.[0] ?? '';

test("the app's own times: open 0.1 after hover, close 0.2 after leaving, ✓ for 1.2 s", () => {
  near(APP.openDelay, 0.1);     // PillTiming
  near(APP.closeDelay, 0.2);
  near(APP.copiedMark, 1.2);    // ClipboardModel.copy
});

test('⌘V first pastes what was copied last, the newest in the list, and ⌘Z takes it back', () => {
  assert.equal(LAST, COPIES[0]);
  const wrong = find({ action: 'field', text: LAST });
  const undone = find({ action: 'field', text: '' });
  near(find({ action: 'keys', keys: 'paste', phase: 'down' }).at, wrong.at);
  near(find({ action: 'keys', keys: 'undo', phase: 'down' }).at, undone.at);
  assert.ok(undone.at - wrong.at >= 1.2, 'the wrong text can be read');
});

test('the panel opens 0.1 s after the pointer comes to the notch, once the wrong text is gone', () => {
  const open = find({ action: 'state', state: 'open' });
  near(open.at, arrival(find({ action: 'move', to: 'notch' })) + APP.openDelay);
  assert.ok(open.at > find({ action: 'field', text: '' }).at);
});

test('the address is further down the list: clicked once the pointer is on it, then ✓', () => {
  assert.ok(COPIES.indexOf(WANTED) > 0);
  const move = find({ action: 'move', to: 'clip-wanted' });
  const copied = find({ action: 'copied' });
  assert.ok(move.at > find({ action: 'state', state: 'open' }).at + 0.6, 'the list can be read');
  near(find({ action: 'hover', on: true }).at, arrival(move));
  assert.ok(copied.at >= arrival(move));
  // Closed before the app would take ✓ away again.
  const close = all({ action: 'state', state: 'rest' }).find((s) => s.at > 0);
  assert.ok(close.at - copied.at <= APP.copiedMark);
});

test('the panel closes 0.2 s after the pointer leaves it, before the address is pasted', () => {
  const leave = STEPS.find((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const close = all({ action: 'state', state: 'rest' }).find((s) => s.at > 0);
  near(close.at, leave.at + leave.leavesPillAfter + APP.closeDelay);
  const [, paste] = all({ action: 'keys', keys: 'paste', phase: 'down' });
  assert.ok(paste.at > close.at);
  near(find({ action: 'field', text: WANTED }).at, paste.at);
});

test('return sends the address, and the end stays a while', () => {
  const send = find({ action: 'send' });
  near(find({ action: 'keys', keys: 'return', phase: 'down' }).at, send.at);
  assert.ok(send.at > find({ action: 'field', text: WANTED }).at + 0.6);
  assert.ok(find({ action: 'curtain', on: true }).at > send.at + 1);
});

test('the keys are shown before they are pressed, let go, and gone at the end', () => {
  const phases = all({ action: 'keys' });
  assert.deepEqual([...new Set(phases.map((s) => s.keys))].sort(), Object.keys(KEYS).sort());
  phases.forEach((step, i) => {
    if (step.phase !== 'down') return;
    assert.deepEqual([phases[i - 1].phase, phases[i - 1].keys], ['shown', step.keys]);
    assert.deepEqual([phases[i + 1].phase, phases[i + 1].keys], ['up', step.keys]);
  });
  assert.equal(phases.at(-1).phase, 'hidden');
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(STEPS.at(-1).at < TOTAL);
});

test('the card shows the list in this order, and the count is no smaller than what shows', () => {
  const rows = [...card.matchAll(/class="clip-text">([^<]*)</g)].map((m) => m[1]);
  assert.deepEqual(rows, COPIES);
  assert.ok(Number(card.match(/class="clips-count">(\d+)</)?.[1]) >= COPIES.length);
  assert.match(card, new RegExp(`data-place="clip-wanted"[^\\n]*${WANTED}`));
});

test('the words say it is turned on in Settings: Clipboard is off by default', () => {
  assert.match(card, /Turn on Clipboard in Settings\./);
});
