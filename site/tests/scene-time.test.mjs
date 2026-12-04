import { test } from 'node:test';
import assert from 'node:assert/strict';
import { stepsDone, secondAt, LAST_MOMENT } from '../scene-time.js';
import { STEPS, TOTAL } from '../music-scene.js';

test('the steps done by a second: all of them at or before it, ties included', () => {
  const steps = [{ at: 0 }, { at: 1 }, { at: 2 }, { at: 2 }, { at: 3 }];
  assert.equal(stepsDone(steps, 0), 1);
  assert.equal(stepsDone(steps, 1.5), 2);
  assert.equal(stepsDone(steps, 2), 4);
  assert.equal(stepsDone(steps, 99), 5);
});

test('on a real scene: dragged to a step, it counts that step and the ones at the same time', () => {
  const songAt = STEPS.find((step) => step.action === 'song').at;
  const done = stepsDone(STEPS, songAt);
  assert.equal(STEPS[done - 1].at, songAt);
  assert.ok(done === STEPS.length || STEPS[done].at > songAt);
});

test('a place on the timeline gives its second, never quite the end', () => {
  assert.equal(secondAt(0, TOTAL), 0);
  assert.equal(secondAt(-0.3, TOTAL), 0);
  assert.equal(secondAt(0.5, TOTAL), TOTAL / 2);
  assert.equal(secondAt(1, TOTAL), TOTAL - LAST_MOMENT);
  assert.equal(secondAt(1.4, TOTAL), TOTAL - LAST_MOMENT);
  assert.ok(LAST_MOMENT > 0 && LAST_MOMENT < 0.2);
});
