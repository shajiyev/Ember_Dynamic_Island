import { test } from 'node:test';
import assert from 'node:assert/strict';
import { frameAt, cameraAt, spring, AT, DURATION, FPS } from '../timeline.js';

const near = (a, b, within = 1e-6) => assert.ok(Math.abs(a - b) <= within, `${a} is not ${b}`);

test('it starts in black, the lid closed and the screen off', () => {
  const frame = frameAt(0);
  assert.equal(frame.dark, 1);
  assert.equal(frame.lid, 1);
  assert.equal(frame.screen, 0);
  assert.equal(frame.glow, 0);
});

test('the opening is quick: the lid is open by 2.9 s and the screen awake by 3.9 s', () => {
  assert.ok(AT.lidEnd <= 2.9 && AT.wakeEnd === 3.9);
  assert.equal(frameAt(AT.lidEnd).lid, 0);
  assert.equal(frameAt(AT.wakeEnd).screen, 1);
});

test('it opens seen from above and to the right, and is straight on as the lid finishes', () => {
  assert.ok(frameAt(0).turn.yaw < -20, 'from the right');
  assert.ok(frameAt(0).turn.pitch > 15, 'from above');
  assert.ok(frameAt(AT.lidStart).dark < 0.05, 'the closed lid is in view before it opens');
  assert.equal(frameAt(AT.lidStart - 0.01).lid, 1);
  assert.deepEqual(frameAt(AT.lidEnd).turn, { yaw: 0, pitch: 0 });
  assert.deepEqual(frameAt(15).turn, { yaw: 0, pitch: 0 });
});

test("the glow lights on the music's hit at 6.9 s, with a bloom that fades", () => {
  assert.equal(frameAt(6.89).glow, 0);
  assert.equal(frameAt(6.89).bloom, 0);
  assert.equal(frameAt(6.9).bloom, 1);
  assert.equal(frameAt(7.9).glow, 1);
  assert.ok(frameAt(8.9).bloom < 0.02);
});

test("the push into the notch takes 2.5 s, then it rests there 0.5 s before the glow", () => {
  near(cameraAt(AT.wakeEnd).zoom, 0.56);
  near(cameraAt(AT.atNotch).zoom, 3.6);
  near(cameraAt(AT.atNotch).y, 64);
  near(AT.atNotch - AT.wakeEnd, 2.5);
  near(AT.glow - AT.atNotch, 0.5);
  // Resting: only a slow drift, as after the glow.
  assert.ok(cameraAt(AT.glow).zoom / cameraAt(AT.atNotch).zoom < 1.03);
});

test('it pulls back at 10.4 s to show the whole screen, hello at its top', () => {
  near(cameraAt(10.4).zoom, 0.68);
  near(cameraAt(10.4).y, 330);
});

test('60 frames a second, so the panel and the camera move smoothly', () => {
  assert.equal(FPS, 60);
});

test('the camera never jumps between frames', () => {
  for (let i = 1; i < DURATION * FPS; i++) {
    const a = cameraAt((i - 1) / FPS);
    const b = cameraAt(i / FPS);
    assert.ok(Math.abs(Math.log(b.zoom / a.zoom)) < 0.1, `zoom jumps at frame ${i}`);
    // On screen: a world unit is `zoom` pixels.
    assert.ok(Math.abs(b.y - a.y) * Math.min(a.zoom, b.zoom) < 30, `y jumps at frame ${i}`);
  }
});

test("the panel opens at 11 s, soon after the pull back, with the app's spring", () => {
  near(AT.open, 11);
  assert.equal(frameAt(AT.open).panel, 0);
  const values = Array.from({ length: 60 }, (_, i) => frameAt(AT.open + i / FPS).panel);
  const most = Math.max(...values);
  assert.ok(most > 1.01 && most < 1.1, `peak ${most}`);
  near(frameAt(13).panel, 1, 0.005);
});

test('a spring with damping 1 never overshoots', () => {
  for (let s = 0; s < 2; s += 0.01) assert.ok(spring(s, { response: 0.38, damping: 1 }) <= 1);
});

test('hello writes from 11.3 to 13.8 s; Welcome to Ember fades in from 13.5 s', () => {
  assert.equal(frameAt(11.3).write, 0);
  assert.equal(frameAt(13.8).write, 1);
  assert.equal(frameAt(13.5).welcome, 0);
  assert.equal(frameAt(14).welcome, 1);
});

test('after hello the camera pulls far back while the end card fades in over it, in one fade', () => {
  assert.ok(cameraAt(AT.endCard).zoom < cameraAt(AT.outro).zoom / 2, 'pulled back');
  const halfway = (AT.outro + AT.endCard) / 2;
  assert.ok(frameAt(halfway).endCard < 0.3, 'halfway through the pull back, the MacBook is still seen');
  for (let t = AT.outro; t <= AT.fadeOut; t += 1 / FPS) assert.equal(frameAt(t).dark, 0, `no black at ${t}`);
  for (let t = AT.outro; t < AT.endCard; t += 1 / FPS) {
    assert.ok(frameAt(t + 1 / FPS).endCard >= frameAt(t).endCard, `the fade only rises, at ${t}`);
  }
});

test('the end card is in at 16.7 s, its logo and words coming in as it fades in', () => {
  assert.equal(frameAt(AT.outro).endCard, 0);
  assert.equal(frameAt(AT.endCard).endCard, 1);
  assert.ok(frameAt(AT.endCard).logo > 0.3, 'the logo is already coming in');
  assert.deepEqual(frameAt(AT.endCard + 1).words, [1, 1, 1]);
});

test('after a beat to read them, the lines under Ember change to Coming soon', () => {
  assert.ok(AT.soon - (AT.endCard + 0.8) >= 0.9, 'the lines are read first');
  assert.equal(frameAt(AT.soon).soon, 0);
  assert.equal(frameAt(AT.soon + 0.6).soon, 1);
});

test('Coming soon stays about a second, then it all fades to black and the film ends', () => {
  assert.ok(AT.fadeOut - (AT.soon + 0.6) >= 1, 'Coming soon is held');
  assert.equal(frameAt(AT.fadeOut).dark, 0);
  assert.equal(frameAt(DURATION).dark, 1);
  near(DURATION, 21.5);
});
