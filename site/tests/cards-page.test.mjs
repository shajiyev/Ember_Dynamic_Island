import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

// The moment cards as index.html draws them (docs/specs/landing-page.md, "The moment cards").
const page = readFileSync(new URL('../index.html', import.meta.url), 'utf8');
const texts = (pattern) => [...page.matchAll(pattern)].map((match) => match[1].trim());

test('each card has its dot, by its name, in the same order', () => {
  const names = texts(/class="moment-name">([^<]*)</g);
  const dots = page.match(/<div class="moments-dots">([\s\S]*?)<\/div>/)[1];
  assert.deepEqual([...dots.matchAll(/aria-label="([^"]*)"/g)].map((m) => m[1]), names);
});

test('Clipboard follows File shelf, as in the app', () => {
  const names = texts(/class="moment-name">([^<]*)</g);
  assert.equal(names[names.indexOf('File shelf') + 1], 'Clipboard');
});

test("the Glow card's Settings lists the app's pages, in the app's order", () => {
  const app = readFileSync(new URL('../../Ember/Settings/SettingsPage.swift', import.meta.url), 'utf8');
  const titles = app.match(/var title: String \{([\s\S]*?)\n    \}/)[1];
  // The window ends before the Help group (Feedback, About).
  const pages = [...titles.matchAll(/case \.(\w+): return "([^"]*)"/g)].map((m) => m[2])
    .filter((title) => !['Feedback', 'About'].includes(title));
  const list = page.match(/<ul class="settings-pages">([\s\S]*?)<\/ul>/)[1].replaceAll('&amp;', '&');
  const shown = [...list.matchAll(/<\/i>([^<]*)<\/li>/g)].map((m) => m[1]);
  assert.deepEqual([...shown].sort(), [...pages].sort());
  assert.equal(shown[shown.indexOf('Shelf') + 1], 'Clipboard');
});

test("the Glow card's menu has Clipboard after Shelf, without a tick: it is off by default", () => {
  const menu = page.match(/<ul class="ember-menu"[^>]*>([\s\S]*?)<\/ul>/)[1];
  const items = [...menu.matchAll(/<li[^>]*>([\s\S]*?)<\/li>/g)].map((m) => m[1]);
  const names = items.map((item) => item.replace(/<[^>]*>/g, '').trim());
  assert.equal(names[names.indexOf('Shelf') + 1], 'Clipboard');
  assert.doesNotMatch(items[names.indexOf('Clipboard')], /<svg/);
  assert.match(items[names.indexOf('Shelf')], /<svg/);
});
