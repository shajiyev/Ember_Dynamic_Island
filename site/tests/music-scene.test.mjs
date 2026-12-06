import { test } from 'node:test';
import assert from 'node:assert/strict';
import { SONGS, STEPS, TOTAL, APP } from '../music-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const find = (match) => {
  const step = STEPS.find((s) => Object.entries(match).every(([key, value]) => s[key] === value));
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};

test("the app's own delays: open 0.1 after hover, close 0.2 after leaving, the strip 2.5", () => {
  near(APP.openDelay, 0.1);        // PillTiming
  near(APP.closeDelay, 0.2);
  near(APP.settleDelay, 0.3);      // NowPlayingModel.settleDelay
  near(APP.stripDuration, 2.5);    // NowPlayingLook.songStripDuration
});

const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));

test('the panel opens twice, each time 0.1 s after the pointer reaches the notch', () => {
  const toNotch = all({ action: 'move', to: 'notch' });
  const opens = all({ action: 'state', state: 'open' });
  assert.equal(toNotch.length, 2);
  assert.equal(opens.length, 2);
  toNotch.forEach((move, i) => near(opens[i].at, move.at + move.seconds + APP.openDelay));
});

test('each time it closes onto the wings 0.2 s after the pointer leaves the panel', () => {
  const aways = STEPS.filter((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const closes = all({ action: 'state', state: 'active' });
  assert.equal(aways.length, 2);
  assert.equal(closes.length, 2);
  aways.forEach((away, i) => near(closes[i].at, away.at + away.leavesPillAfter + APP.closeDelay));
});

test('after the new song, the panel opens again and jumps it 10 s forward, then closes', () => {
  const stripGone = find({ action: 'strip', on: false }).at;
  const [, secondOpen] = all({ action: 'state', state: 'open' });
  const [, secondClose] = all({ action: 'state', state: 'active' });
  const jump = find({ action: 'jump' });
  near(APP.jump, 10);   // MusicButton.forward10, on by default (MusicButtonRow.standard)
  near(jump.seconds, APP.jump);
  assert.ok(secondOpen.at > stripGone, 'opens once the name has gone back up');
  assert.ok(jump.at > secondOpen.at + 0.5 && jump.at < secondClose.at);
  assert.ok(find({ action: 'press', button: 'forward10' }).at < jump.at);
  assert.ok(find({ action: 'curtain', on: true }).at > secondClose.at + 1, 'the wings stay a while before the end');
});

test('play is pressed with the panel open, before the pointer leaves', () => {
  const open = find({ action: 'state', state: 'open' }).at;
  const play = find({ action: 'play' }).at;
  assert.ok(play > open + 0.5 && play < STEPS.find((s) => s.action === 'move' && s.leavesPillAfter !== undefined).at);
});

test('the next song plays once its notices settle after the key, and its name shows 2.5 s', () => {
  const keyUp = find({ action: 'key', phase: 'up' }).at;
  const next = find({ action: 'song', song: 'empireStateOfMind' }).at;
  assert.ok(next - keyUp >= APP.settleDelay && next - keyUp < APP.settleDelay + 0.2);
  near(find({ action: 'strip', on: true }).at, next);
  near(find({ action: 'strip', on: false }).at, next + APP.stripDuration);
  assert.ok(find({ action: 'key', phase: 'up' }).at > find({ action: 'state', state: 'active' }).at,
    'the key is pressed while the wings show, not with the panel open');
});

test("the glows are CoverColor's: soft white for the black-and-white cover, red for the other", () => {
  assert.equal(SONGS.ultraviolence.glow, '#E6E6E6');
  assert.equal(SONGS.empireStateOfMind.glow, '#FF4951');
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(STEPS.at(-1).at < TOTAL);
});
