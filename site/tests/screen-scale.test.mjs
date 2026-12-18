import { test } from 'node:test';
import assert from 'node:assert/strict';
import { screenScale, shownScale } from '../screen-scale.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-3, `${actual} ≠ ${expected}`);

test('wide windows show the whole 1280 px strip, never larger than 1:1', () => {
  near(screenScale(1280), 1);
  near(screenScale(1600), 1);
  near(screenScale(1024), 0.8);
  near(screenScale(768), 0.6);
});

test('phones zoom in on the notch so the open panel is at least 230 px wide', () => {
  near(screenScale(358) * 460, 230);   // a 390 px iPhone
  near(screenScale(288) * 460, 230);   // a 320 px phone
});

test("the cards' 1512 px screen fits whole on computers and zooms to the same 230 px panel on phones", () => {
  near(screenScale(756, 1512), 0.5);
  near(screenScale(358, 1512) * 460, 230);
});

test('the zoom takes over smoothly, with no jump', () => {
  const at = 230 / 460 * 1280;   // where the whole strip's panel would be 230 px wide
  near(screenScale(at - 1), screenScale(at));
  near(screenScale(at + 1), (at + 1) / 1280);
});

test("with the words beside it, a card's screen shows whole however narrow (no zoom from 901 to 1300 px windows)", () => {
  near(screenScale(690, 1512, { zooms: false }), 690 / 1512);   // a 1280 px window
  near(screenScale(516, 1512, { zooms: false }), 516 / 1512);   // a 1024 px window
  near(screenScale(2000, 1512, { zooms: false }), 1);
  near(screenScale(358, 1512, { zooms: true }) * 460, 230);     // stacked on a phone: zoomed
});

test('the install demo shows a set number of points across, never larger than 1:1', () => {
  near(shownScale(500, 1000), 0.5);
  near(shownScale(358, 560), 358 / 560);   // a 390 px iPhone
  near(shownScale(1400, 1000), 1);
});
