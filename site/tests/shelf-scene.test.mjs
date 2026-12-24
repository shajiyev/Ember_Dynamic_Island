import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { APP, FILES, STEPS, TOTAL } from '../shelf-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};

test("the app's own times: open 0.1 after hover, close 0.2 after leaving, Shelf held 5 s", () => {
  near(APP.openDelay, 0.1);     // PillTiming
  near(APP.closeDelay, 0.2);
  near(APP.shelfHold, 5);       // AppSettings.shelfCooldown, default 5
});

test('files dragged to the notch open the panel at once, on Shelf, the shelf lit', () => {
  const drag = find({ action: 'move', to: 'notch', carrying: 'three' });
  const [open] = all({ action: 'state', state: 'open' });
  near(open.at, drag.at + drag.seconds);   // a file drag opens it, whatever the hover delay (PillState)
  near(find({ action: 'target', on: true }).at, open.at);
  assert.ok(find({ action: 'drop' }).at > open.at, 'dropped once the panel is open');
  assert.ok(find({ action: 'target', on: false }).at >= find({ action: 'drop' }).at);
});

test('the three files land in the order they were dragged, newest first as one group', () => {
  assert.deepEqual(FILES.map((file) => file.name), ['Essay.pdf', 'Slides.key', 'Chart.png']);
  assert.equal(all({ action: 'select' }).length, 3);
});

test('each time it closes 0.2 s after the pointer (or the dragged file) leaves the panel', () => {
  const leaving = STEPS.filter((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const closes = all({ action: 'state', state: 'rest' }).filter((s) => s.at > 0);
  assert.equal(leaving.length, 2);
  assert.equal(closes.length, 2);
  leaving.forEach((move, i) => near(closes[i].at, move.at + move.leavesPillAfter + APP.closeDelay));
});

test('hovering again opens it 0.1 s later, still on Shelf: within 5 s of the drop', () => {
  const [, secondOpen] = all({ action: 'state', state: 'open' });
  const toNotch = all({ action: 'move', to: 'notch' }).find((s) => s.carrying === undefined);
  near(secondOpen.at, toNotch.at + toNotch.seconds + APP.openDelay);
  assert.ok(secondOpen.at < find({ action: 'drop' }).at + APP.shelfHold, 'the Shelf tab is still held');
});

test('Slides.key is dragged out: the panel closes, then it attaches in the draft', () => {
  const out = find({ action: 'move', to: 'draft', carrying: 'slides' });
  const [, secondClose] = all({ action: 'state', state: 'rest' }).filter((s) => s.at > 0);
  const attach = find({ action: 'attach' });
  assert.ok(find({ action: 'hover', item: 'slides', on: true }).at < out.at);
  assert.ok(secondClose.at < attach.at && attach.at >= out.at + out.seconds);
  assert.ok(find({ action: 'curtain', on: true }).at > attach.at + 1, 'the end stays a while');
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(STEPS.at(-1).at < TOTAL);
});

test('the pointer stays where it ends, in the draft: nothing to leave, so no move back', () => {
  const attach = find({ action: 'attach' });
  assert.equal(STEPS.filter((s) => s.action === 'move' && s.at > attach.at).length, 0);
});

test("Finder is closed after the drop and only then Mail opens: the files reach it through the shelf", () => {
  const drop = find({ action: 'drop' });
  const toClose = find({ action: 'move', to: 'finder-close' });
  const closed = find({ action: 'window', window: 'finder', open: false });
  const opened = find({ action: 'window', window: 'mail', open: true });
  const [, secondOpen] = all({ action: 'state', state: 'open' });
  assert.ok(toClose.at > drop.at, 'the panel left for Finder\'s close button');
  assert.ok(closed.at >= toClose.at + toClose.seconds, 'clicked once the pointer is on it');
  assert.ok(opened.at > closed.at + 0.2, 'Mail opens once Finder has gone');
  assert.ok(secondOpen.at > opened.at + 0.5, 'the new message is seen before the shelf opens again');
  // At the start only Finder shows: the reset closes Mail and opens Finder.
  assert.equal(all({ action: 'window' }).length, 2);
});

test('the number beside Clear all is how many files are on the shelf', () => {
  const page = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
  assert.equal(Number(page.match(/class="shelf-count">(\d+)</)?.[1]), FILES.length);   // PanelCount
});
