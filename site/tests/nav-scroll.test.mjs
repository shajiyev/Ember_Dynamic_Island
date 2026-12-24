import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { atRest, scrolled } from '../nav-scroll.js';

const END = 5000;   // how far the page can scroll

/** The bar after the page has been at each of these places in turn. */
const after = (...places) => places.reduce((bar, y) => scrolled(bar, y, END), atRest(places[0])).hidden;

test('scrolling down hides the bar', () => {
  assert.equal(after(0, 60, 200), true);
});

test('scrolling up brings it back, from anywhere on the page', () => {
  assert.equal(after(0, 3000, 2990), false);
  assert.equal(after(0, END, END - 10), false);
});

test('it follows every change of direction', () => {
  assert.equal(after(0, 500, 480, 500), true);
  assert.equal(after(0, 500, 480, 500, 480), false);
});

test('a slow scroll counts as much as a fast one', () => {
  const down = Array.from({ length: 20 }, (_, i) => 500 + i);
  assert.equal(after(...down), true);
  assert.equal(after(0, 520, ...down.toReversed()), false);
});

test('a resting thumb moves nothing', () => {
  assert.equal(after(500, 505, 499, 504, 500), false);
  assert.equal(after(0, 500, 495, 501, 496), true);
});

test('at the top the bar always shows, also while the page bounces', () => {
  assert.equal(after(0, 40, 76), false);
  assert.equal(after(0, 500, 70), false);
  assert.equal(after(0, -80, -30, 0), false);
});

test("the bounce at the page's end does not bring it back", () => {
  assert.equal(after(0, END, END + 90, END + 40, END), true);
});

test('both pages load it', () => {
  for (const page of ['index.html', 'updates/index.html']) {
    const html = readFileSync(new URL(`../${page}`, import.meta.url), 'utf8');
    assert.match(html, /<script type="module" src="\/?nav\.js"><\/script>/, page);
  }
});
