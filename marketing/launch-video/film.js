// Draws Ember's launch film (docs/specs/launch-video.md) for any second: the numbers come
// from timeline.js, the look from film.css. ?t=8.5 shows one moment; without it the film
// plays on a loop. render.mjs calls window.film.draw(t) for each frame.
import { helloPath } from '../../site/hello.js';
import { frameAt, DURATION } from './timeline.js';
import { buildBaseSides, buildLidEdges, buildKeyboard } from './macbook.js';

const FRAME = 1080;
const $ = (selector) => document.querySelector(selector);
const camera = $('.camera');
const mac = $('.mac');
const lid = $('.lid');
buildBaseSides($('.base'));
buildLidEdges($('.lid-edges'));
buildKeyboard($('.keyboard'));
const screenOff = $('.screen-off');
const pill = $('.pill');
const light = $('.light');
const hello = $('.hello');
const line = $('.hello-line');
const welcome = $('.hello-welcome');
const endCard = $('.end-card');
const logo = $('.end-logo');
const words = [...document.querySelectorAll('.end-card .word')];
const soon = $('.soon');
const dark = $('.dark');
const backdrop = $('.backdrop');

line.setAttribute('d', helloPath());
const lineLength = line.getTotalLength();
line.style.strokeDasharray = `${lineLength} ${lineLength}`;

const lerp = (a, b, x) => a + (b - a) * x;

function draw(t) {
  const f = frameAt(t);
  const { zoom, x, y } = f.camera;
  camera.style.transform = `translate(${FRAME / 2}px, ${FRAME / 2}px) scale(${zoom}) translate(${-x}px, ${-y}px)`;
  dark.style.opacity = f.dark;
  backdrop.style.transform = `scale(${zoom ** 0.12})`;   // far away: it barely zooms
  mac.style.transform = `rotateX(${-f.turn.pitch}deg) rotateY(${f.turn.yaw}deg)`;
  // Closed, the lid lies on the base (8 above it, so the two never flicker).
  lid.style.transform = `translateY(-8px) rotateX(${-90 * f.lid}deg)`;
  mac.style.setProperty('--sweep', f.sweep);
  screenOff.style.opacity = 1 - f.screen;

  // The pill from rest (the notch) to the open panel, with the app's values for each.
  const p = f.panel;
  pill.style.width = `${lerp(185, 464, p)}px`;
  pill.style.height = `${lerp(32, 187, p)}px`;
  const corners = `0 0 ${lerp(14, 24, p)}px ${lerp(14, 24, p)}px`;
  pill.style.borderRadius = corners;
  light.style.borderRadius = corners;
  pill.style.setProperty('--flare', `${Math.max(0, 19 * p)}px`);
  // The glow comes in from nothing; the bloom adds light as it lights, then fades.
  const strength = Math.min(1, lerp(0.75, 0.8, p) * f.glow + 0.25 * f.bloom);
  pill.style.setProperty('--glow-strength', `${strength * 100}%`);
  pill.style.setProperty('--glow-spread', `${lerp(6, 10, p) * f.glow + 14 * f.bloom}px`);
  pill.style.setProperty('--glow-fade', lerp(0.55, 0.6, p));
  pill.style.setProperty('--line', `${Math.max(1, lerp(2, 1, p))}px`);

  hello.style.opacity = f.content;
  hello.style.filter = `blur(${3 * (1 - f.content)}px)`;
  line.style.strokeDashoffset = lineLength * (1 - f.write);
  line.style.visibility = f.write > 0 ? 'visible' : 'hidden';   // no round dot before it starts
  welcome.style.opacity = f.welcome;

  endCard.style.opacity = f.endCard;
  logo.style.opacity = f.logo;
  logo.style.transform = `scale(${0.94 + 0.06 * f.logo})`;
  words.forEach((word, i) => {
    word.style.opacity = f.words[i];
    word.style.transform = `translateY(${14 * (1 - f.words[i])}px)`;
  });
  // The two lines blur away as Coming soon rises into their place.
  words.slice(1).forEach((line, i) => {
    line.style.opacity = f.words[i + 1] * (1 - f.soon);
    line.style.filter = `blur(${4 * f.soon}px)`;
  });
  soon.style.opacity = f.soon;
  soon.style.transform = `translateY(${16 * (1 - f.soon)}px)`;
}

window.film = { draw, ready: document.fonts.ready.then(() => true) };

const still = new URLSearchParams(location.search).get('t');
if (still !== null) {
  draw(Number(still));
} else {
  const start = performance.now();
  const tick = (now) => {
    draw(((now - start) / 1000) % DURATION);
    requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}
