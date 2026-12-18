import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, STEPS, TOTAL, END } from '../anyscreen-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const find = (match) => {
  const step = STEPS.find((s) => Object.entries(match).every(([key, value]) => s[key] === value));
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};

test("the app's own values: a 60 pt capsule two thirds of a 24 pt menu bar, the open panel's body and corners", () => {
  assert.equal(APP.menuBar, 24);
  assert.equal(APP.capsule.width, 60);                 // PillMetrics.capsuleDefaultWidth
  assert.equal(APP.capsule.height, 16);                // two thirds of the menu bar
  assert.equal(APP.capsule.top, 4);                    // the rest split above and below
  assert.equal(APP.panel.width, 460 - 2 * 19);         // the notch panel's black body
  assert.equal(APP.panel.height, 187);                 // PanelLayout.height
  assert.equal(APP.panel.corners, 22);                 // PillStyle open, on a capsule
  near(APP.openDelay, 0.1);                            // PillTiming
  near(APP.closeDelay, 0.2);
});

test('the pointer reaches the capsule, the panel opens after the open delay, and closes after it leaves', () => {
  const toCapsule = find({ action: 'move', to: 'notch' });
  const open = find({ action: 'state', state: 'open' });
  near(open.at, toCapsule.at + toCapsule.seconds + APP.openDelay);
  const away = find({ action: 'move', to: END });
  assert.ok(away.at > open.at + 1.5, 'the open panel is seen for a while');
  const rest = STEPS.filter((s) => s.action === 'state' && s.state === 'rest').at(-1);
  near(rest.at, away.at + away.leavesPillAfter + APP.closeDelay);
});

test('the scene starts at rest and ends behind the curtain', () => {
  assert.deepEqual(STEPS.slice(0, 2).map((s) => s.action), ['reset', 'state']);
  assert.equal(STEPS[1].state, 'rest');
  const curtain = find({ action: 'curtain' });
  assert.ok(curtain.at < TOTAL);
  assert.deepEqual(STEPS.map((s) => s.at), STEPS.map((s) => s.at).toSorted((a, b) => a - b));
});
