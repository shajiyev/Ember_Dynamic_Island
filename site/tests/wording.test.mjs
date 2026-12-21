import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

// Since 1.1 Ember works on every Mac, with a notch or without, and on external monitors:
// the lines that say what Ember is say "Mac", not "MacBook" (2026-12-20, with the feature
// film's 1.1 cut). The cards' descriptions of a drawn MacBook screen stay as they are.
const page = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');
const home = page('../index.html');

test('the page title says Ember is a free one, for your Mac', () => {
  assert.match(home, /<title>Ember – a free Dynamic Island for your Mac<\/title>/);
});

test('the link preview and the hero say Ember is for your Mac', () => {
  assert.match(home, /<meta property="og:description" content="A free, open-source Dynamic Island for your Mac\.">/);
  assert.match(home, /<span class="lede" data-reveal>A free, open-source Dynamic Island for your Mac\.<\/span>/);
});

test('the updates page says Ember is for your Mac', () => {
  const script = readFileSync(new URL('../../scripts/updates-page.mjs', import.meta.url), 'utf8');
  for (const source of [script, page('../updates/index.html')]) {
    assert.match(source, /Every version of Ember, the Dynamic Island for your Mac, and what changed in it\./);
  }
});
