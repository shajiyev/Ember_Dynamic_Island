import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, CHOSEN, EXPORT_LEFT, SKIP, STEPS, TOTAL, secondsLeftAt, ringText } from '../keepawake-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};
const arrival = (move) => move.at + move.seconds;

test("the app's own values: the four times, open 0.1 after hover, close 0.2 after leaving", () => {
  assert.deepEqual(APP.times, [30, 60, 120, 180]);   // KeepAwakeTimes.standard, then ∞
  near(APP.openDelay, 0.1);                           // PillTiming
  near(APP.closeDelay, 0.2);
  assert.equal(CHOSEN, 60, 'the 1 h button');
  assert.ok(APP.times.includes(CHOSEN));
});

test('the panel opens on Keep awake, then 1 h is clicked once the pointer is on it', () => {
  const [open] = all({ action: 'state', state: 'open' });
  near(open.at, arrival(find({ action: 'move', to: 'notch' })) + APP.openDelay);
  const move = find({ action: 'move', to: 'time-60' });
  const press = find({ action: 'press', button: 'time-60' });
  assert.ok(move.at > open.at && press.at > arrival(move) - 1e-9);
  near(find({ action: 'awake', on: true }).at, press.at);
});

test('the lid is closed for 50 minutes: the export (about 50 left) is done, the 1 h session still on', () => {
  const dark = find({ action: 'skip', on: true });
  const light = find({ action: 'skip', on: false });
  assert.equal(SKIP.minutes, 50);
  assert.ok(SKIP.jumpAt > dark.at && SKIP.jumpAt < light.at, 'the jump is hidden by the dark');
  assert.ok(EXPORT_LEFT <= SKIP.minutes, 'the export is finished');
  assert.ok(SKIP.minutes < CHOSEN, 'the session has not ended');
  assert.ok(dark.at > STEPS.filter((s) => s.action === 'state' && s.state === 'rest' && s.at > 0)[0].at, 'closed first');
  near(find({ action: 'jump' }).at, SKIP.jumpAt);
});

test('the time left: the whole hour at the click, about 10 minutes when the panel opens again, never below 0', () => {
  const start = find({ action: 'awake', on: true }).at;
  const [, again] = all({ action: 'state', state: 'open' });
  assert.equal(secondsLeftAt(start), CHOSEN * 60);
  assert.equal(secondsLeftAt(start + 1), CHOSEN * 60 - 1);
  const left = secondsLeftAt(again.at);
  assert.ok(left > 9 * 60 && left <= 10 * 60, `${left} s left`);
  assert.equal(secondsLeftAt(1e6), 0);
});

test('Stop is clicked in the open panel and ends the session', () => {
  const [, again] = all({ action: 'state', state: 'open' });
  const move = find({ action: 'move', to: 'stop' });
  const press = find({ action: 'press', button: 'stop' });
  assert.ok(move.at > again.at + 0.5 && press.at > arrival(move) - 1e-9);
  near(find({ action: 'awake', on: false }).at, press.at);
});

test('each time it closes 0.2 s after the pointer leaves, and it rests: Keep awake shows nothing on the pill', () => {
  const leaving = STEPS.filter((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const closes = STEPS.filter((s) => s.action === 'state' && s.at > 0 && s.state !== 'open');
  assert.equal(leaving.length, 2);
  assert.deepEqual(closes.map((s) => s.state), ['rest', 'rest']);
  leaving.forEach((move, i) => near(closes[i].at, move.at + move.leavesPillAfter + APP.closeDelay));
});

test("the ring's text in the Timer's format", () => {
  assert.equal(ringText(3600), '1:00:00');
  assert.equal(ringText(3599), '59:59');
  assert.equal(ringText(599), '9:59');
  assert.equal(ringText(0), '0:00');
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(find({ action: 'curtain', on: true }).at > STEPS.filter((s) => s.action === 'state').at(-1).at + 0.5);
  assert.ok(STEPS.at(-1).at < TOTAL);
});

test("the pointer leaves the panel each time to a place of its own, never its starting corner", () => {
  const leaves = STEPS.filter((s) => s.action === 'move' && s.leavesPillAfter !== undefined).map((s) => JSON.stringify(s.to));
  assert.equal(new Set(leaves).size, leaves.length, leaves.join(' '));
  assert.ok(!leaves.includes('"away"'), leaves.join(' '));
});
