// Renders Ember's films to PNG frames with headless Chrome, one exact frame at a time: the
// launch film (docs/specs/launch-video.md) and the feature film (docs/specs/feature-film.md).
// It serves the repo itself, so a film can import the website's files, and talks to Chrome
// over its debugging connection: no npm packages.
//   node marketing/launch-video/render.mjs <folder>                       every frame, 0000.png…
//   node marketing/launch-video/render.mjs <folder> --at 2.5,8.3          only those seconds
//   node marketing/launch-video/render.mjs <folder> --film feature-film   another film's page
import { createServer } from 'node:http';
import { spawn } from 'node:child_process';
import { mkdtemp, mkdir, readFile, writeFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { extname, join, normalize } from 'node:path';
import { fileURLToPath } from 'node:url';

const CHROME = process.env.CHROME ?? '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const ROOT = fileURLToPath(new URL('../../', import.meta.url));
/** The page is laid out at 1080 × 1080 and drawn at twice that: a 2160 × 2160 (4K) film. */
const SCALE = 2;
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css',
  '.svg': 'image/svg+xml', '.jpg': 'image/jpeg', '.png': 'image/png', '.woff2': 'font/woff2' };

const args = process.argv.slice(2);
const folder = args[0];
const option = (name) => (args.includes(name) ? args[args.indexOf(name) + 1] : undefined);
/** The film: its folder next to this one (launch-video or feature-film). */
const film = option('--film') ?? 'launch-video';
const at = option('--at');
if (!folder) {
  console.error('Usage: node render.mjs <folder> [--film feature-film] [--at 2.5,8.3]');
  process.exit(1);
}
const { DURATION, FPS } = at ? { DURATION: 0, FPS: 60 } : await import(`../${film}/timeline.js`);
const seconds = at ? at.split(',').map(Number) : Array.from({ length: Math.round(DURATION * FPS) }, (_, i) => i / FPS);

// The repo, served on a free port, to this Mac only.
const server = createServer(async (request, response) => {
  const path = normalize(join(ROOT, decodeURIComponent(new URL(request.url, 'http://local').pathname)));
  if (!path.startsWith(ROOT)) return response.writeHead(403).end();
  try {
    const body = await readFile(path);
    response.writeHead(200, { 'content-type': TYPES[extname(path)] ?? 'application/octet-stream' }).end(body);
  } catch {
    response.writeHead(404).end();
  }
});
await new Promise((ready) => server.listen(0, '127.0.0.1', ready));
const url = `http://127.0.0.1:${server.address().port}/marketing/${film}/index.html?t=0`;

// Headless Chrome with a throwaway profile; it prints its debugging address on stderr.
const profile = await mkdtemp(join(tmpdir(), 'ember-film-'));
const chrome = spawn(CHROME, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`,
  '--hide-scrollbars', '--force-color-profile=srgb', 'about:blank'], { stdio: ['ignore', 'ignore', 'pipe'] });
const address = await new Promise((found, failed) => {
  let said = '';
  chrome.stderr.on('data', (chunk) => {
    said += chunk;
    const match = said.match(/ws:\/\/\S+/);
    if (match) found(match[0]);
  });
  chrome.on('exit', () => failed(new Error(`Chrome quit: ${said}`)));
});

// Chrome's debugging connection: numbered commands, each answered once; and events.
const socket = new WebSocket(address);
await new Promise((open) => socket.addEventListener('open', open, { once: true }));
let lastId = 0;
const answers = new Map();
const events = new Map();
socket.addEventListener('message', ({ data }) => {
  const message = JSON.parse(data);
  if (message.method) events.get(message.method)?.(message.params);
  const answer = answers.get(message.id);
  if (!answer) return;
  answers.delete(message.id);
  if (message.error) answer.failed(new Error(message.error.message));
  else answer.found(message.result);
});
function send(method, params = {}, sessionId) {
  const id = ++lastId;
  socket.send(JSON.stringify({ id, method, params, sessionId }));
  return new Promise((found, failed) => answers.set(id, { found, failed }));
}

const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
const page = (method, params) => send(method, params, sessionId);
async function evaluate(expression) {
  const { result, exceptionDetails } = await page('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
  return result.value;
}

await page('Emulation.setDeviceMetricsOverride', { width: 1080, height: 1080, deviceScaleFactor: SCALE, mobile: false });
await page('Page.enable');
const loaded = new Promise((done) => events.set('Page.loadEventFired', done));
await page('Page.navigate', { url });
await loaded;
await evaluate('window.film.ready');

await mkdir(folder, { recursive: true });
for (const [index, second] of seconds.entries()) {
  // Draw, then wait for Chrome to paint it before taking the picture.
  await evaluate(`Promise.resolve(film.draw(${second})).then(() => film.painted ? film.painted()
    : new Promise((painted) => requestAnimationFrame(() => requestAnimationFrame(painted))))`);
  const { data } = await page('Page.captureScreenshot', { format: 'png', clip: { x: 0, y: 0, width: 1080, height: 1080, scale: 1 } });
  const name = at ? `at-${second}s.png` : `${String(index).padStart(4, '0')}.png`;
  await writeFile(join(folder, name), Buffer.from(data, 'base64'));
  if (index % FPS === 0) process.stdout.write(`\r${index + 1} / ${seconds.length}`);
}
console.log(`\n${seconds.length} frames in ${folder}`);

socket.close();
server.close();
// Chrome writes to its profile until it has quit: only then can the profile go.
const quit = new Promise((done) => chrome.once('exit', done));
chrome.kill();
await quit;
await rm(profile, { recursive: true, force: true });
