import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

// From the launch post on (2026-12-20), the site and the README say Ember is out: what was
// hidden on 2026-12-07 for the "coming soon" post is back (docs/decisions.md).
const read = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');
const home = read('../index.html');
const readme = read('../../README.md');
// GitHub's file in the latest release: every download counts in one number.
const DMG = 'https://github.com/shajiyev/Ember_Dynamic_Island/releases/latest/download/Ember.dmg';
const count = (text, part) => text.split(part).length - 1;

test('nothing on the site or in the README says Ember is coming soon', () => {
  for (const text of [home, readme]) assert.doesNotMatch(text, /coming soon|isn't out|almost ready/i);
  assert.doesNotMatch(home, /button-disabled|class="badge"/);
  assert.doesNotMatch(readme, /download-button-soon/);
});

test("the hero's Download leads to Get started, whose Download for macOS gets the DMG", () => {
  // The user's choice (2026-12-20): everyone passes the install steps and demo before the
  // download, since macOS's first warning is where people give up.
  const button = (label) => home.match(new RegExp(`<a class="button button-ember" href="([^"]+)">\\s*<svg[^>]*><use href="#icon-download"/></svg>\\s*<span>${label}</span>\\s*</a>`, 'g')) ?? [];
  assert.equal(button('Download').length, 1);
  assert.ok(button('Download')[0].includes('href="#download"'));
  assert.equal(button('Download for macOS').length, 1);
  assert.ok(button('Download for macOS')[0].includes(`href="${DMG}"`));
  const hero = home.slice(home.indexOf('<header class="hero"'), home.indexOf('</header>'));
  assert.ok(hero.includes('<span>Download</span>'));
});

test('the top bar has no Download button', () => {
  const nav = home.slice(home.indexOf('<nav class="nav"'), home.indexOf('</nav>'));
  assert.doesNotMatch(nav, /Download/);
});

test('Get started says Ember is out, and its first step and the install answer point to the DMG', () => {
  assert.match(home, /<p class="section-intro">Ember is out\./);
  assert.match(home, /<h3>Download<\/h3><p>Get Ember\.dmg with the button above\.<\/p>/);
  const faq = home.match(/<summary>How do I install it\?<\/summary>\s*<p>(.*?)<\/p>/s)[1];
  assert.ok(faq.includes(`<a href="${DMG}">here</a>`));
  assert.ok(faq.includes('<a class="section-link" href="#download">Light up your notch</a>'));
});

test('the top bar and the footer link to the Updates page', () => {
  assert.equal(count(home, '<a href="/updates/" target="_blank" rel="noopener">Updates</a>'), 2);
});

test('the README has the download button, the release notes link and the install steps', () => {
  assert.ok(readme.includes(`<a href="${DMG}"><img src="assets/download-button.svg"`));
  assert.ok(readme.includes('<a href="https://github.com/shajiyev/Ember_Dynamic_Island/releases/latest">Release notes and all versions</a>'));
  assert.match(readme, /^1\. Download \*\*Ember\.dmg\*\* from the$/m);
  assert.doesNotMatch(readme, /Hidden until launch|off for now/);
});
