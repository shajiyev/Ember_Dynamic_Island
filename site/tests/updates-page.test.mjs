import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { releases, notesHtml, dateText } from '../../scripts/updates-page.mjs';

const read = (path) => readFileSync(new URL(`../../${path}`, import.meta.url), 'utf8');

const APPCAST = `<rss><channel>
    <item>
      <title>Version 1.0</title>
      <pubDate>Fri, 04 Dec 2026 18:42:48 +0000</pubDate>
      <sparkle:shortVersionString>1.0</sparkle:shortVersionString>
    </item>
    <item>
      <title>Version 1.0.1</title>
      <pubDate>Mon, 07 Dec 2026 08:08:50 +0000</pubDate>
      <sparkle:shortVersionString>1.0.1</sparkle:shortVersionString>
    </item>
</channel></rss>`;

test('every released version comes from the appcast, newest first', () => {
  assert.deepEqual(releases(APPCAST).map((r) => r.version), ['1.0.1', '1.0']);
});

test('the date is written out in words, as on the page', () => {
  const [newest] = releases(APPCAST);
  assert.equal(dateText(newest.date), '7 December 2026');
});

test('the notes stop where Requirements, Install and Feedback begin: those stay on GitHub', () => {
  const html = notesHtml('Summary.\n\n## Fixed\n\n- One\n\n## Requirements\n\n- A Mac\n\n## Install\n\n1. Download');
  assert.match(html, /One/);
  assert.doesNotMatch(html, /Requirements|A Mac|Download/);
});

test('a summary, headings and list items, an item running over several lines', () => {
  const html = notesHtml('Small fixes.\n\n## Improved\n\n- **Calendar:** a time now\n  shows under its name.\n- Two');
  assert.equal(html, [
    '<p class="release-summary">Small fixes.</p>',
    '<h3>Improved</h3>',
    '<ul>',
    '<li><b>Calendar:</b> a time now shows under its name.</li>',
    '<li>Two</li>',
    '</ul>',
  ].join('\n'));
});

test('links become links that open in a new tab; comments are left out; text is escaped', () => {
  const html = notesHtml('<!-- a note for us -->\nSee the [README](https://example.com/a) & more <b>.');
  assert.doesNotMatch(html, /a note for us/);
  assert.match(html, /<a href="https:\/\/example.com\/a" target="_blank" rel="noopener">README<\/a>/);
  assert.match(html, /&amp; more &lt;b&gt;\./);
});

test('the update window shows the summary and a link to the Updates page, not the notes', () => {
  const newest = [...read('site/appcast.xml').matchAll(/<item>([\s\S]*?)<\/item>/g)].at(-1)[1];
  const version = /shortVersionString>([^<]+)/.exec(newest)[1];
  const summary = read(`docs/releases/${version}.md`).split('\n\n')[0].trim().replaceAll('\n', ' ')
    .replaceAll('&', '&amp;').replaceAll('<', '&lt;');
  const text = (summary, version) => `<description sparkle:format="markdown">${summary}

[See what's new in Ember ${version}](https://www.getember.online/updates/)</description>`;
  assert.ok(newest.includes(text(summary, version)));
  assert.ok(!newest.includes('releaseNotesLink'));   // Sparkle would show it instead
  assert.ok(read('scripts/release.sh').replaceAll('\\"', '"').includes(text('$SUMMARY', '$VERSION')));
});
