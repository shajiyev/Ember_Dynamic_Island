// Builds the website's Updates page, site/updates/index.html (getember.online/updates),
// from what each release already has: its version and date in site/appcast.xml, and its
// notes in docs/releases/<version>.md (the GitHub Release's text). Sparkle's update window
// shows their summary and links here. Newest first. scripts/release.sh runs it after adding a version to the appcast;
// it can also be run by hand after a fix to the notes:
//
//   node scripts/updates-page.mjs
//
// The notes stop where Requirements, Install and Feedback begin: those stay on GitHub.

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

/** Headings from which a release's notes are for GitHub only. */
const GITHUB_ONLY = ['Requirements', 'Install', 'Feedback'];

/** Every version in the appcast, `{ version, date }`, newest first. */
export function releases(appcast) {
  const items = [...appcast.matchAll(/<item>([\s\S]*?)<\/item>/g)].map(([, item]) => ({
    version: item.match(/<sparkle:shortVersionString>(.*?)<\/sparkle:shortVersionString>/)[1],
    date: new Date(item.match(/<pubDate>(.*?)<\/pubDate>/)[1]),
  }));
  return items.sort((a, b) => b.date - a.date);
}

/** "7 December 2026", in UTC, as the appcast's dates are. */
export function dateText(date) {
  return date.toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' });
}

const escape = (text) => text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** One line of text: escaped, with **bold** and [links](url). */
function inline(text) {
  return escape(text)
    .replace(/\*\*(.+?)\*\*/g, '<b>$1</b>')
    .replace(/\[(.+?)\]\((.+?)\)/g, '<a href="$2" target="_blank" rel="noopener">$1</a>');
}

/** A release's notes (the small Markdown they are written in: paragraphs, ## headings,
    "- " lists, bold, links) as HTML, up to the first GitHub-only heading. The first
    paragraph is the summary. */
export function notesHtml(markdown) {
  const lines = markdown.replace(/<!--[\s\S]*?-->/g, '').split('\n');
  const html = [];
  let paragraph = [];
  let item = null;
  let inList = false;
  const flushItem = () => { if (item) html.push(`<li>${inline(item.join(' '))}</li>`); item = null; };
  const closeList = () => { flushItem(); if (inList) html.push('</ul>'); inList = false; };
  const flushParagraph = () => {
    if (!paragraph.length) return;
    const summary = !html.length ? ' class="release-summary"' : '';
    html.push(`<p${summary}>${inline(paragraph.join(' '))}</p>`);
    paragraph = [];
  };
  for (const raw of lines) {
    const line = raw.trim();
    const heading = line.match(/^##\s+(.*)/);
    if (heading && GITHUB_ONLY.includes(heading[1])) break;
    if (heading) {
      flushParagraph(); closeList();
      html.push(`<h3>${inline(heading[1])}</h3>`);
    } else if (line.startsWith('- ')) {
      flushParagraph(); flushItem();
      if (!inList) html.push('<ul>');
      inList = true;
      item = [line.slice(2)];
    } else if (!line) {
      flushParagraph(); flushItem();
    } else if (item) {
      item.push(line);
    } else {
      closeList();
      paragraph.push(line);
    }
  }
  flushParagraph(); closeList();
  return html.join('\n');
}

/** The icons the page uses, taken from the main page so they are drawn in one place. */
function symbols(indexHtml) {
  return ['sun', 'moon', 'github'].map((name) => {
    const start = indexHtml.indexOf(`<symbol id="icon-${name}"`);
    return indexHtml.slice(start, indexHtml.indexOf('</symbol>', start) + '</symbol>'.length);
  }).join('\n    ');
}

/** The whole page: the main page's look, top bar and footer, then every release. */
export function page(list, notesOf, indexHtml) {
  const articles = list.map(({ version, date }) => `
        <article class="release" id="v${version}">
          <header class="release-header">
            <h2>Ember ${version}</h2>
            <time datetime="${date.toISOString().slice(0, 10)}">${dateText(date)}</time>
          </header>
          ${notesHtml(notesOf(version)).split('\n').join('\n          ')}
        </article>`).join('\n');
  return `<!doctype html>
<!-- Built by scripts/updates-page.mjs from site/appcast.xml and docs/releases/: change
     those, then run it again, rather than editing this file. -->
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Updates – Ember</title>
  <meta name="description" content="Every version of Ember, the Dynamic Island for your Mac, and what changed in it.">
  <link rel="canonical" href="https://www.getember.online/updates/">
  <link rel="icon" type="image/png" href="/assets/icon-64.png">
  <link rel="apple-touch-icon" href="/assets/icon-180.png">
  <link rel="stylesheet" href="/styles.css">
  <script>
    try { const theme = localStorage.getItem('theme'); if (theme === 'dark' || theme === 'light') document.documentElement.dataset.theme = theme; } catch {}
  </script>
  <script src="/theme.js" defer></script>
  <script type="module" src="/nav.js"></script>
  <script defer src="/_vercel/insights/script.js"></script>
</head>
<body class="updates-page">
  <svg width="0" height="0" style="position: absolute" aria-hidden="true">
    ${symbols(indexHtml)}
  </svg>

  <nav class="nav" aria-label="Main">
    <div class="container nav-inner">
      <a class="nav-brand" href="/">
        <img src="/assets/icon-192.png" width="60" height="60" alt="">
        Ember
      </a>
      <div class="nav-actions">
        <button class="theme-switch" type="button" role="switch" aria-checked="false" aria-label="Dark mode" hidden>
          <svg class="theme-sun" width="16" height="16" aria-hidden="true"><use href="#icon-sun"/></svg>
          <svg class="theme-moon" width="16" height="16" aria-hidden="true"><use href="#icon-moon"/></svg>
        </button>
        <a class="button button-small button-ember" href="/#download">Get Ember</a>
      </div>
    </div>
  </nav>

  <main>
    <section class="section">
      <div class="container">
        <p class="eyebrow">Updates</p>
        <h1 class="updates-title">What's new in Ember</h1>
        <p class="section-intro">Every version, newest first. Ember checks for new ones once a day if you let it, and installs nothing until you click. Found a bug or have an idea? <a class="section-link" href="mailto:ember.share.feedback@gmail.com?subject=Ember%20feedback">Send feedback</a></p>
        <div class="releases">${articles}
        </div>
      </div>
    </section>
  </main>

  <footer class="footer">
    <div class="container footer-inner">
      <a class="footer-brand" href="/">
        <img src="/assets/icon-192.png" width="60" height="60" alt="">
        Ember
      </a>
      <nav class="footer-links" aria-label="Footer">
        <a href="https://github.com/shajiyev/Ember_Dynamic_Island" target="_blank" rel="noopener">
          <svg width="16" height="16" aria-hidden="true"><use href="#icon-github"/></svg>
          GitHub
        </a>
        <a href="mailto:ember.share.feedback@gmail.com?subject=Ember%20feedback">Send feedback</a>
        <a href="/#privacy">Privacy</a>
        <a href="/#faq">FAQ</a>
      </nav>
      <div class="footer-legal">
        <p>© 2026 Ember contributors. GPL-3.0 licence.</p>
        <p>Not affiliated with Apple.</p>
      </div>
    </div>
  </footer>
</body>
</html>
`;
}

// Run as a script: write the page.
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const root = join(dirname(fileURLToPath(import.meta.url)), '..');
  const read = (path) => readFileSync(join(root, path), 'utf8');
  const html = page(releases(read('site/appcast.xml')), (version) => read(`docs/releases/${version}.md`), read('site/index.html'));
  mkdirSync(join(root, 'site/updates'), { recursive: true });
  writeFileSync(join(root, 'site/updates/index.html'), html);
  console.log('Wrote site/updates/index.html.');
}
