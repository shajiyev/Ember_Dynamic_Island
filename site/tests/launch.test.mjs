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

test('both Download for macOS buttons, in the hero and in Get started, get the DMG', () => {
  // The user's choice (2026-12-21): the hero's button downloads, as its label says; the top
  // bar's Get Ember leads to the install steps for those who want them first.
  const buttons = home.match(/<a class="button button-ember" href="([^"]+)">\s*<svg[^>]*><use href="#icon-download"\/><\/svg>\s*<span>Download for macOS<\/span>\s*<\/a>/g) ?? [];
  assert.equal(buttons.length, 2);
  for (const button of buttons) assert.ok(button.includes(`href="${DMG}"`));
  const hero = home.slice(home.indexOf('<header class="hero"'), home.indexOf('</header>'));
  assert.ok(hero.includes('<span>Download for macOS</span>'));
  assert.doesNotMatch(home, /<span>Download<\/span>/);
});

test("the top bars' Get Ember, with no icon, leads to Get started", () => {
  const nav = home.slice(home.indexOf('<nav class="nav"'), home.indexOf('</nav>'));
  assert.ok(nav.includes('<a class="button button-small button-ember" href="#download">Get Ember</a>'));
  assert.doesNotMatch(nav, /Download|icon-download/);
  const updates = read('../updates/index.html');
  const updatesNav = updates.slice(updates.indexOf('<nav class="nav"'), updates.indexOf('</nav>'));
  assert.ok(updatesNav.includes('<a class="button button-small button-ember" href="/#download">Get Ember</a>'));
  assert.doesNotMatch(updatesNav, /Download/);
});

test('Get started says Ember is out, and its first step and the install answer point to the DMG', () => {
  assert.match(home, /<p class="section-intro">Ember is out\./);
  assert.match(home, /<h3>Download<\/h3><p>Get Ember\.dmg with the button above\.<\/p>/);
  const faq = home.match(/<summary>How do I install it\?<\/summary>\s*<p>(.*?)<\/p>/s)[1];
  assert.ok(faq.includes(`Download <a href="${DMG}">Ember.dmg</a>,`));
  assert.doesNotMatch(faq, />here</);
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

test('What is Ember? names Macs without a notch too, as the page description does', () => {
  const answer = home.match(/<summary>What is Ember\?<\/summary>\s*<p>(.*?)<\/p>/s)[1];
  assert.ok(answer.includes('turns the notch, or the top of any screen, into'));
});

test('the headline says Mac, with its lowercase spark, and so does the shared title', () => {
  // The user's choices (2026-12-21): Ember is for every Mac now, notch or not; spark is
  // lowercase again the same day, since a capital S read as Readdle's Spark mail app.
  assert.match(home, /<span class="hero-title" data-reveal>Every Mac needs a <span class="sheen">spark</);
  assert.ok(home.includes('<meta property="og:title" content="Ember: every Mac needs a spark">'));
  assert.doesNotMatch(home, /needs a (<span class="sheen">)?Spark/);
  assert.doesNotMatch(home, /every notch needs/i);
});

test('Explore everything says what waits for the user to allow it', () => {
  assert.ok(home.includes('<span>Files one drop away. New screenshots can land there too.</span>'));
  assert.ok(home.includes('<span>Checks for new versions daily if you let it; one click installs them.</span>'));
});

test("the Timer demo's essay title is not one of the page's headings", () => {
  assert.doesNotMatch(home, /<h4>/);
  assert.ok(home.includes('<p class="essay-title">The Industrial Revolution</p>'));
});
