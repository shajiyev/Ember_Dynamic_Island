// Draws Ember's feature film (docs/specs/feature-film.md) for any second: the studio and
// the MacBook from the launch film, drawn from timeline.js's numbers, and in its screen the
// moment's website card (card.html), moved on to the same second on the film's clock.
// ?t=8.5 shows one moment. render.mjs calls film.draw(t) for each frame, always forward.
import { frameAt, MOMENTS, MONITOR, MONITOR_FLOOR, SCREEN } from './timeline.js';
import { MOMENT_STEPS } from './moments.js';
import { buildBaseSides, buildLidEdges, buildKeyboard } from '../launch-video/macbook.js';

const FRAME = 1080;

// The launch film's studio and MacBook, from its own page: one drawing for both films.
const launch = new DOMParser().parseFromString(
  await (await fetch('/marketing/launch-video/index.html')).text(), 'text/html');
document.body.prepend(document.importNode(launch.querySelector('body > svg'), true));
const frame = document.importNode(launch.querySelector('.frame'), true);
document.body.prepend(frame);
const $ = (selector) => frame.querySelector(selector);
buildBaseSides($('.base'));
buildLidEdges($('.lid-edges'));
buildKeyboard($('.keyboard'));

// The screen: the launch film's wallpaper, menu bar and pill give way to the cards, which
// have their own; the camera's lens stays over them.
const screen = $('.screen');
screen.querySelectorAll('.wallpaper, .menubar, .pill').forEach((element) => element.remove());
const cards = {};
const lens = screen.querySelector('.lens');
for (const moment of MOMENTS.filter(({ name }) => MOMENT_STEPS[name])) {
  const card = document.createElement('iframe');
  card.className = 'card';
  card.src = `card.html?moment=${moment.name}`;
  screen.insertBefore(card, lens);   // in film order: each next card over the last, as it fades in
  cards[moment.name] = card;
}
// The 1.1 cut's monitor, left of the MacBook: on its screen the website's Any screen card,
// played from the Any screen moment on (at rest before it, out of frame).
const anyScreen = MOMENTS.find((moment) => moment.name === 'anyscreen');
const monitor = document.createElement('div');
monitor.className = 'monitor';
monitor.style.cssText = `left: ${MONITOR.left}px; top: ${MONITOR.top}px; width: ${MONITOR.width}px;`
  + `height: ${MONITOR.height}px; --scale: ${MONITOR.scale}; --floor: ${MONITOR_FLOOR - MONITOR.top}px`;
const monitorCard = document.createElement('iframe');
monitorCard.className = 'monitor-card';
monitorCard.src = 'card.html?moment=anyscreen';
monitor.append(monitorCard);
for (const part of ['monitor-neck', 'monitor-foot']) {
  const element = document.createElement('span');
  element.className = part;
  monitor.append(element);
}
$('.stage').append(monitor);
// The end card says Ember is out, on every Mac: the launch film's, without "Coming soon", with the
// address on a line of its own.
$('.soon').remove();
$('.tagline').textContent = 'A Dynamic Island for your Mac';
$('.site').textContent = 'Free  ·  Available now';
const address = document.createElement('p');
address.className = 'word site address';
address.textContent = 'getember.online';
$('.lines').append(address);

// The title, over everything: "50 minutes later" shows over the dimmed studio.
const title = document.createElement('div');
title.className = 'title';
title.append(document.createElement('p'));
frame.append(title);

const camera = $('.camera');
const dark = $('.dark');
const backdrop = $('.backdrop');
const lid = $('.lid');
const screenOff = $('.screen-off');
const endCard = $('.end-card');
const logo = $('.end-logo');
const words = [...endCard.querySelectorAll('.word')];

/** Each card, once its page has loaded and made its card. */
const ready = Promise.all([...Object.values(cards), monitorCard].map(async (card) => {
  while (!card.contentWindow?.card) await new Promise((wait) => setTimeout(wait, 20));
}));

async function draw(t) {
  await ready;
  const f = frameAt(t);
  const { zoom, x, y } = f.camera;
  camera.style.transform = `translate(${FRAME / 2}px, ${FRAME / 2}px) scale(${zoom}) translate(${-x}px, ${-y}px)`;
  // Far away, the wall barely zooms; past the MacBook's left edge (to the monitor) it
  // drifts a little the other way, so it is not fixed to the frame while the camera travels.
  backdrop.style.transform = `translateX(${-0.06 * Math.min(0, x - SCREEN.left)}px) scale(${zoom ** 0.12})`;
  dark.style.opacity = f.dark;
  // Shut, the lid lies on the base (8 above it, so the two never flicker), as in the launch film.
  lid.style.transform = `translateY(-8px) rotateX(${-90 * f.lid}deg)`;
  screenOff.style.opacity = f.screenOff;
  endCard.style.opacity = f.endCard;
  logo.style.opacity = f.logo;
  logo.style.transform = `scale(${0.94 + 0.06 * f.logo})`;
  words.forEach((word, i) => {
    word.style.opacity = f.words[i];
    word.style.transform = `translateY(${14 * (1 - f.words[i])}px)`;
  });

  title.style.setProperty('--shown', f.title?.opacity ?? 0);
  title.style.setProperty('--rise', f.title?.rise ?? 0);
  if (f.title) {
    title.firstChild.textContent = f.title.text;
    title.classList.toggle('is-quiet', f.title.quiet);
  }

  monitorCard.contentWindow.card.draw(Math.max(0, t - anyScreen.from), null);

  const shown = new Set(f.shots.map((shot) => shot.moment));
  for (const [name, card] of Object.entries(cards)) card.style.visibility = shown.has(name) ? 'visible' : 'hidden';
  for (const shot of f.shots) {
    const card = cards[shot.moment];
    card.style.opacity = shot.opacity;
    card.contentWindow.card.draw(shot.seconds, shot.moment === 'open' ? f.glow : null);
  }
}

window.film = {
  draw,
  ready: ready.then(() => document.fonts.ready).then(() => true),
  painted: () => new Promise((painted) => requestAnimationFrame(() => requestAnimationFrame(painted))),
};
const still = new URLSearchParams(location.search).get('t');
if (still !== null) await draw(Number(still));
