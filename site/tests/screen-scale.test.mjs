import { test } from 'node:test';
import assert from 'node:assert/strict';
import { screenScale } from '../screen-scale.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-3, `${actual} ≠ ${expected}`);

test('wide windows show the whole 1280 px strip, never larger than 1:1', () => {
  near(screenScale(1280), 1);
  near(screenScale(1600), 1);
  near(screenScale(1024), 0.8);
  near(screenScale(768), 0.6);
});

test('phones zoom in on the notch so the open panel is at least 230 px wide', () => {
  near(screenScale(358) * 502, 230);   // a 390 px iPhone
  near(screenScale(288) * 502, 230);   // a 320 px phone
});

test("the cards' 1512 px screen fits whole on computers and zooms to the same 230 px panel on phones", () => {
  near(screenScale(756, 1512), 0.5);
  near(screenScale(358, 1512) * 502, 230);
});

test('the zoom takes over smoothly, with no jump', () => {
  const at = 230 / 502 * 1280;   // where the whole strip's panel would be 230 px wide
  near(screenScale(at - 1), screenScale(at));
  near(screenScale(at + 1), (at + 1) / 1280);
});
