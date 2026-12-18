import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, STEPS, TOTAL } from '../install-scene.js';

const ACTIONS = ['fuse', 'move', 'press', 'download', 'window', 'carry', 'prompt', 'type', 'windows',
  'ember', 'hello', 'welcome', 'curtain'];
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};

test('the steps come in order, inside the 21 s loop, and are all ones the player knows', () => {
  assert.equal(TOTAL, 21);
  STEPS.forEach((step, index) => {
    assert.ok(ACTIONS.includes(step.action), `unknown action ${step.action}`);
    assert.ok(step.at >= 0 && step.at < TOTAL, `${step.action} at ${step.at}`);
    if (index > 0) assert.ok(step.at >= STEPS[index - 1].at, `${step.action} at ${step.at} is out of order`);
  });
});

test('the screen is shown closer than the cards: 1000 points across on computers, 560 on phones', () => {
  assert.deepEqual(APP.shows, { computer: 1000, phone: 560 });
});

test('the fuse goes 1, 2, 3, then lit, each with what the screen shows', () => {
  assert.deepEqual(all({ action: 'fuse' }).map((s) => s.step), [1, 2, 3, 'lit']);
  assert.equal(find({ action: 'fuse', step: 1 }).at, 0);
  assert.equal(find({ action: 'fuse', step: 2 }).at, find({ action: 'window', name: 'disk', on: true }).at);
  const three = find({ action: 'fuse', step: 3 }).at;
  assert.ok(three >= find({ action: 'window', name: 'apps', on: true }).at);
  assert.ok(three < find({ action: 'prompt', name: 'not-opened' }).at);
  assert.equal(find({ action: 'fuse', step: 'lit' }).at, find({ action: 'ember' }).at);
});

test("the prompts come in macOS 15's real order, each closed before the next", () => {
  const prompts = all({ action: 'prompt' });
  assert.deepEqual(prompts.map((s) => s.name), ['not-opened', null, 'open-ember', null, 'password', null]);
  // Settings opens between the first prompt and the second.
  const settings = find({ action: 'window', name: 'settings', on: true }).at;
  assert.ok(settings > prompts[1].at && settings < prompts[2].at);
});

test('every click lands once the pointer has got there', () => {
  for (const press of all({ action: 'press' })) {
    const move = STEPS.filter((s) => s.action === 'move' && s.to === press.button && s.at < press.at).at(-1);
    assert.ok(move, `no move to ${press.button}`);
    assert.ok(move.at + move.seconds <= press.at + 1e-9, `${press.button} is clicked before the pointer arrives`);
  }
  assert.ok(find({ action: 'press', button: 'apps-ember' }).double, 'Ember is opened with a double-click');
});

test('Ember is dragged onto Applications while carried', () => {
  const lift = find({ action: 'carry', on: true });
  const drop = find({ action: 'carry', on: false });
  const drag = find({ action: 'move', to: 'disk-applications' });
  assert.ok(lift.at <= drag.at && drop.at >= drag.at + drag.seconds - 1e-9);
});

test("the password is typed before OK, and Ember starts only after it", () => {
  const typed = find({ action: 'type' });
  const ok = find({ action: 'press', button: 'password-ok' });
  assert.ok(typed.at > find({ action: 'prompt', name: 'password' }).at && typed.at + typed.seconds <= ok.at);
  assert.equal(APP.password, 8);
  const ember = find({ action: 'ember' }).at;
  assert.ok(ember > ok.at && ember > find({ action: 'windows', on: false }).at);
});

test("Ember says hello as on its first launch, and it is read before the fade", () => {
  const hello = find({ action: 'hello' }).at;
  const welcome = find({ action: 'welcome' }).at;
  const curtain = find({ action: 'curtain', on: true }).at;
  assert.ok(hello > find({ action: 'ember' }).at);
  assert.ok(Math.abs(welcome - (hello + APP.writing)) < 1e-9, 'the welcome after the writing');
  assert.ok(curtain - welcome >= 2, 'time to read it');
  assert.ok(TOTAL - curtain >= 0.5, 'the fade finishes before the loop');
});

test("the pointer ends on the wallpaper a phone shows, clear of the open panel", () => {
  const { to } = STEPS.filter((s) => s.action === 'move').at(-1);
  assert.ok(Array.isArray(to));
  const [x, y] = to;
  // Phones show 560 points around the notch (x 756) and 420 down; the panel reaches y 190.
  assert.ok(x > 476 + 20 && x < 1036 - 40 && y > 220 && y < 380, `ends at ${to}`);
});
