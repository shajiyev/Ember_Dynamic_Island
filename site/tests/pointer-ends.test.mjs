import { test } from 'node:test';
import assert from 'node:assert/strict';
import * as glow from '../glow-scene.js';
import * as music from '../music-scene.js';
import * as shelf from '../shelf-scene.js';
import * as clipboard from '../clipboard-scene.js';
import * as timer from '../timer-scene.js';
import * as calendar from '../calendar-scene.js';
import * as keepAwake from '../keepawake-scene.js';
import * as anyScreen from '../anyscreen-scene.js';

const scenes = { glow, music, shelf, clipboard, timer, calendar, keepAwake, anyScreen };
const lastMove = (scene) => scene.STEPS.filter((s) => s.action === 'move').at(-1);

test("each card's pointer ends in a place of its own, for variety (the user's request)", () => {
  const ends = Object.values(scenes).map((scene) => JSON.stringify(lastMove(scene).to));
  assert.equal(new Set(ends).size, ends.length, ends.join(' '));
});

test('an end given in screen points is on the wallpaper a phone shows, away from the notch', () => {
  // Phones zoom in on the notch (x 756): about 310 points either side and 470 down show
  // (measured at 390 px), and the pointer is 35 tall.
  for (const [name, scene] of Object.entries(scenes)) {
    const { to } = lastMove(scene);
    if (!Array.isArray(to)) continue;
    const [x, y] = to;
    assert.ok(x > 470 && x < 1040 && y > 180 && y < 440, `${name} ends at ${to}`);
  }
});
