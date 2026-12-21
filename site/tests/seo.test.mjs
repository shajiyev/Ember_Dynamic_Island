import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

// What search engines read: robots.txt, the sitemap, each page's real address and the
// structured data (docs/specs/landing-page.md, "Found in search").
const read = (path) => readFileSync(new URL(path, import.meta.url), 'utf8');
const SITE = 'https://www.getember.online/';
const DMG = 'https://github.com/shajiyev/Ember_Dynamic_Island/releases/latest/download/Ember.dmg';
const home = read('../index.html');
const updates = read('../updates/index.html');
const jsonLd = () => JSON.parse(home.match(/<script type="application\/ld\+json">(.*?)<\/script>/s)[1]);
const node = (type) => jsonLd()['@graph'].find((item) => item['@type'] === type);

test('robots.txt lets everything be crawled and names the sitemap', () => {
  const robots = read('../robots.txt');
  assert.match(robots, /^User-agent: \*$/m);
  assert.match(robots, /^Allow: \/$/m);
  assert.doesNotMatch(robots, /Disallow/);
  assert.match(robots, new RegExp(`^Sitemap: ${SITE}sitemap\\.xml$`, 'm'));
});

test('the sitemap lists the two pages and nothing else', () => {
  const sitemap = read('../sitemap.xml');
  assert.match(sitemap, /^<\?xml version="1\.0" encoding="UTF-8"\?>/);
  const urls = [...sitemap.matchAll(/<loc>(.*?)<\/loc>/g)].map((match) => match[1]);
  assert.deepEqual(urls, [SITE, `${SITE}updates/`]);
});

test('each page names its own address as the real one', () => {
  assert.ok(home.includes(`<link rel="canonical" href="${SITE}">`));
  assert.ok(updates.includes(`<link rel="canonical" href="${SITE}updates/">`));
});

test('the structured data names the site Ember and the app as free, for macOS 14', () => {
  assert.deepEqual(node('WebSite'), { '@type': 'WebSite', name: 'Ember', url: SITE });
  const app = node('SoftwareApplication');
  assert.equal(app.name, 'Ember');
  assert.ok(home.includes(`<meta name="description" content="${app.description}">`));
  assert.equal(app.applicationCategory, 'UtilitiesApplication');
  assert.equal(app.operatingSystem, 'macOS 14 or later');
  assert.deepEqual(app.offers, { '@type': 'Offer', price: '0', priceCurrency: 'USD' });
  assert.equal(app.downloadUrl, DMG);
  assert.equal(app.url, SITE);
  assert.equal(app.license, 'https://www.gnu.org/licenses/gpl-3.0.html');
  assert.deepEqual(app.sameAs, ['https://github.com/shajiyev/Ember_Dynamic_Island']);
  // Never invented, and nothing that goes stale each release (the spec).
  for (const key of ['aggregateRating', 'review', 'softwareVersion']) assert.equal(app[key], undefined);
});

test('the headline and the line under it are one heading, each line revealed on its own', () => {
  const headings = home.match(/<h1[\s\S]*?<\/h1>/g);
  assert.equal(headings.length, 1);
  assert.match(headings[0], /^<h1 class="hero-heading">\s*<span class="hero-title" data-reveal>Every Mac needs a /);
  assert.match(headings[0], /<span class="lede" data-reveal>A free, open-source Dynamic Island for your Mac\.<\/span>\s*<\/h1>$/);
});
