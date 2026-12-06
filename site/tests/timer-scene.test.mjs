import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, SONG, SONG_PLAYED, STEPS, TOTAL, SKIP, secondsLeftAt, wingText } from '../timer-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};
const arrival = (move) => move.at + move.seconds;

test("the app's own values: open 0.1 after hover, close 0.2 after leaving, 25m", () => {
  near(APP.openDelay, 0.1);       // PillTiming
  near(APP.closeDelay, 0.2);
  assert.equal(APP.preset, 25 * 60);   // TimerLook.presetMinutes [5, 25, 45]
  assert.equal(APP.colors.running, '#FF7A1E');   // TimerLook.color
  assert.equal(APP.colors.timesUp, '#FFA826');   // TimerLook.timesUpColor
});

test('the panel opens on Music, then the Timer tab, 25m and Start are clicked in turn', () => {
  const [open] = all({ action: 'state', state: 'open' });
  near(open.at, arrival(find({ action: 'move', to: 'notch' })) + APP.openDelay);
  near(find({ action: 'tab', tab: 'music' }).at, 0);
  const clicks = ['tab-timer', 'preset-25', 'start'].map((place) => {
    const move = find({ action: 'move', to: place });
    return { move, click: find({ action: 'press', button: place }) };
  });
  clicks.forEach(({ move, click }, i) => {
    assert.ok(click.at > arrival(move) - 1e-9, `${move.to} is clicked once the pointer is there`);
    if (i) assert.ok(move.at > clicks[i - 1].click.at, 'one after the other');
  });
  near(find({ action: 'tab', tab: 'timer' }).at, clicks[0].click.at);
  near(find({ action: 'timer', phase: 'set' }).at, clicks[1].click.at);
  near(find({ action: 'timer', phase: 'running' }).at, clicks[2].click.at);
});

test("snowfall plays: its blue wings show first, 0:14 into its 2:04", () => {
  assert.equal(SONG.title, 'snowfall');
  assert.equal(SONG.glow, '#58B5F9');   // the app's colour for the real cover, read from its wings
  assert.equal(SONG.length, 124);
  assert.equal(SONG_PLAYED, 14);
  near(find({ action: 'state', state: 'active', at: 0 }).at, 0);
  near(find({ action: 'wings', show: 'song' }).at, 0);
});

test('the wings show the timer once it runs; at the end, with the song long over, the pill rests', () => {
  // LastingChoice at its default (the last tab used): the panel closed on Timer, so the
  // running timer comes first. 25 minutes later the 2:04 song has ended: once the timer is
  // done there is nothing to show.
  const shown = all({ action: 'wings' });
  assert.deepEqual(shown.map((s) => s.show), ['song', 'timer']);
  near(shown[1].at, find({ action: 'state', state: 'active', at: shown[1].at }).at);
  assert.ok(shown[1].at > find({ action: 'timer', phase: 'running' }).at);
  assert.ok(SONG_PLAYED + SKIP.seconds > SONG.length, 'the song is over by the end');
  assert.equal(STEPS.filter((s) => s.action === 'state').at(-1).state, 'rest');
});

test('each time it closes 0.2 s after the pointer leaves the panel', () => {
  const leaving = STEPS.filter((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const closes = STEPS.filter((s) => s.action === 'state' && s.state !== 'open' && s.at > 0 && !s.alert);
  assert.equal(leaving.length, 2);
  assert.deepEqual(closes.map((s) => s.state), ['active', 'rest']);
  leaving.forEach((move, i) => near(closes[i].at, move.at + move.leavesPillAfter + APP.closeDelay));
});

test('the time left: 25:00 at Start, a few seconds gone, then 25 minutes skipped while the screen is dimmed', () => {
  const start = find({ action: 'timer', phase: 'running' }).at;
  const skip = find({ action: 'skip', on: true });
  const timesUp = find({ action: 'state', alert: 'timesUp' });
  assert.equal(secondsLeftAt(start), APP.preset);
  assert.equal(secondsLeftAt(start + 1), APP.preset - 1);
  assert.ok(secondsLeftAt(skip.at) >= APP.preset - 5, 'only seconds gone before the skip');
  assert.ok(SKIP.jumpAt > skip.at && SKIP.jumpAt < find({ action: 'skip', on: false }).at, 'the jump is hidden by the dim');
  assert.equal(secondsLeftAt(find({ action: 'skip', on: false }).at), 2);
  assert.equal(secondsLeftAt(timesUp.at - 0.01), 1);
  assert.equal(secondsLeftAt(timesUp.at), 0);
  assert.ok(SKIP.seconds > 24 * 60 && SKIP.seconds < 25 * 60, '"25 minutes later", near enough');
});

test("the wings' text as the app writes it under an hour", () => {
  assert.equal(wingText(1500), '25:00');
  assert.equal(wingText(1497), '24:57');
  assert.equal(wingText(4), '0:04');
  assert.equal(wingText(0), '0:00');
});

test("Time's up stays in the wings until the pointer is on the pill, then it opens on Timer, back at 25:00", () => {
  const timesUp = find({ action: 'state', alert: 'timesUp' });
  const toPill = all({ action: 'move', to: 'notch' })[1];
  assert.ok(toPill.at > timesUp.at + 1, 'Time\'s up is seen for a while first');
  const [, openAgain] = all({ action: 'state', state: 'open' });
  near(openAgain.at, arrival(toPill) + APP.openDelay);
  const back = find({ action: 'timer', phase: 'set', after: 'timesUp' });
  assert.ok(back.at <= openAgain.at && back.at > timesUp.at);
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(STEPS.at(-1).at < TOTAL);
  assert.ok(find({ action: 'curtain', on: true }).at > STEPS.filter((s) => s.action === 'state').at(-1).at + 0.5);
});
