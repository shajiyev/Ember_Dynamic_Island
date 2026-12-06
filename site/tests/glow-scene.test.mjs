import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, STEPS, TOTAL } from '../glow-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};

test("the glow starts at the app's defaults: Ember rose, the resting glow at 75%", () => {
  assert.equal(APP.colors.emberRose, '#D9776B');   // PillStyle.glowColor
  near(APP.restStrength, 0.75);                    // GlowSettings().restStrength
  near(APP.strengthStep, 0.05);                    // StrengthRow: 5% steps
});

test("Blue, then White, from Settings' own colours, the glow following each click", () => {
  assert.equal(APP.colors.blue, '#5AA9F0');        // GlowColors.presets
  assert.equal(APP.colors.white, '#F2F2F2');
  const picks = all({ action: 'pick' });
  assert.deepEqual(picks.map((s) => s.color), ['blue', 'white']);
  picks.forEach((pick) => near(find({ action: 'move', to: `color-${pick.color}` }).at + find({ action: 'move', to: `color-${pick.color}` }).seconds + 0.15, pick.at));
});

test('Strength is dragged from 75% to 100%, the most it goes', () => {
  const drag = find({ action: 'strength' });
  near(drag.from, APP.restStrength);
  near(drag.to, 1);
  assert.ok(drag.at > all({ action: 'pick' }).at(-1).at);
});

test("Glow is unchecked in Ember's menu: the menu opens on the icon's click, the glow goes off", () => {
  const menu = find({ action: 'menu', open: true });
  const off = find({ action: 'glow', on: false });
  assert.ok(menu.at > find({ action: 'strength' }).at + find({ action: 'strength' }).seconds);
  assert.ok(off.at > menu.at + 0.5);
  near(find({ action: 'menu', open: false }).at, off.at);
  assert.ok(find({ action: 'curtain', on: true }).at > off.at + 1, 'the plain black notch stays a while');
});

test("on phones the view pans to the menu bar's right first, and back to the notch after", () => {
  const [there, back] = all({ action: 'pan' });
  assert.equal(there.to, 'menu');
  assert.equal(back.to, 'notch');
  assert.ok(there.at < find({ action: 'move', to: 'ember-icon' }).at + 0.01);
  assert.ok(back.at > find({ action: 'glow', on: false }).at);
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.ok(STEPS.at(-1).at < TOTAL);
});

test('with Glow off the panel opens once more, without a glow, then closes to rest', () => {
  const off = find({ action: 'glow', on: false });
  const toNotch = find({ action: 'move', to: 'notch' });
  const open = find({ action: 'state', state: 'open' });
  const leave = STEPS.filter((s) => s.action === 'move').at(-1);
  const rest = find({ action: 'state', state: 'rest' });
  assert.ok(toNotch.at > off.at, 'after the glow went off');
  near(open.at, toNotch.at + toNotch.seconds + APP.openDelay);
  assert.ok(leave.at > open.at + 0.6, 'the open panel is seen');
  near(rest.at, leave.at + leave.leavesPillAfter + APP.closeDelay);
  assert.equal(all({ action: 'glow', on: true }).length, 0, 'the glow stays off');
  assert.ok(find({ action: 'curtain', on: true }).at > rest.at + 0.5);
});
