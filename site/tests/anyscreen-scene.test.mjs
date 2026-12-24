import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, STEPS, TOTAL, END, secondsLeftAt } from '../anyscreen-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const find = (match) => {
  const step = STEPS.find((s) => Object.entries(match).every(([key, value]) => s[key] === value));
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};
const on = (screen) => STEPS.filter((s) => s.screen === screen);

test("the app's own values: the capsule at rest, with a steady activity, and its open panel", () => {
  assert.equal(APP.menuBar, 24);
  assert.deepEqual(APP.capsule, { width: 60, height: 16, top: 4 });   // PillMetrics, NotchGeometry
  assert.deepEqual(APP.activity, { width: 96, height: 18, top: 3, iconGap: 3, endGap: 10 });   // capsuleSteadyActivityWidth, 73% of 24
  assert.deepEqual(APP.panel, { width: 422, height: 187, corners: 22, rowInset: 30 });
  assert.equal(APP.preset, 25 * 60);
  near(APP.openDelay, 0.1);
  near(APP.closeDelay, 0.2);
});

for (const [screen, button, wings] of [['monitor', 'play', 'song'], ['laptop', 'start', 'timer']]) {
  test(`on the ${screen}, the pointer opens the panel, presses ${button}, and the capsule closes onto the ${wings}`, () => {
    const steps = on(screen);
    const toCapsule = steps.find((s) => s.action === 'move' && s.to === 'notch');
    const open = steps.find((s) => s.action === 'state' && s.state === 'open');
    near(open.at, toCapsule.at + toCapsule.seconds + APP.openDelay);
    const press = steps.find((s) => s.action === 'press' && s.button === button);
    assert.ok(press.at > open.at);
    const away = steps.filter((s) => s.action === 'move').at(-1);
    assert.ok(away.at > press.at && away.leavesPillAfter > 0);
    const active = steps.find((s) => s.action === 'state' && s.state === 'active');
    near(active.at, away.at + away.leavesPillAfter + APP.closeDelay);
    assert.equal(active.wings, wings);
  });
}

test('on the laptop the panel opens on Music, the Timer tab is clicked and 25m set before Start', () => {
  const steps = on('laptop');
  const order = ['tab-timer', 'preset-25', 'start'].map((button) => steps.find((s) => s.action === 'press' && s.button === button).at);
  assert.deepEqual(order, order.toSorted((a, b) => a - b));
  assert.equal(steps.find((s) => s.action === 'tab').tab, 'timer');
});

test('the monitor fades to black once the song shows, the laptop takes its place, and its screen fades in before its pointer moves', () => {
  const monitorDone = on('monitor').find((s) => s.action === 'state' && s.state === 'active');
  const dark = find({ action: 'curtain', screen: 'monitor', on: true });
  const swap = find({ action: 'device', to: 'laptop' });
  const light = find({ action: 'curtain', screen: 'laptop', on: false });
  assert.ok(dark.at > monitorDone.at + 1, 'the song is seen on the capsule for a while');
  assert.ok(swap.at >= dark.at + 0.5, 'the monitor is black before it goes');
  assert.ok(light.at > swap.at);
  assert.ok(on('laptop').find((s) => s.action === 'move').at >= light.at + 0.5, 'the screen is lit first');
});

test('the scene starts on the monitor, both capsules at rest, and ends behind the curtain', () => {
  assert.equal(STEPS[0].action, 'reset');
  const curtain = STEPS.filter((s) => s.action === 'curtain').at(-1);
  assert.ok(curtain.on && curtain.screen === 'laptop' && curtain.at < TOTAL);
  assert.deepEqual(STEPS.map((s) => s.at), STEPS.map((s) => s.at).toSorted((a, b) => a - b));
  assert.deepEqual(on('laptop').filter((s) => s.action === 'move').at(-1).to, END);
});

test('the timer counts down from 25:00 once started', () => {
  const start = on('laptop').find((s) => s.action === 'press' && s.button === 'start').at;
  assert.equal(secondsLeftAt(start - 1), 1500);
  assert.equal(secondsLeftAt(start + 0.5), 1500);
  assert.equal(secondsLeftAt(start + 1), 1499);
});
