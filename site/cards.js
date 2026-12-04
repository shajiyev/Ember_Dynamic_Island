// Plays the moment cards (docs/specs/landing-page.md, "The moment cards"): one card at a
// time in a row that scrolls sideways, each with its scene (glow-card.js, music-card.js,
// shelf-card.js). A scene plays from its start while its card is the current one and its
// Mac screen is on screen; at its end the next card slides in, and after the last, the
// first. The dots go to a card and the current one fills as its scene plays; pause holds
// it all. The look is in cards.css. With Reduce Motion nothing plays and each card keeps
// the still moment drawn in index.html; the row still scrolls.
import { glowCard } from './glow-card.js';
import { musicCard } from './music-card.js';
import { shelfCard } from './shelf-card.js';

const SCENES = { glow: glowCard, music: musicCard, shelf: shelfCard };

const track = document.querySelector('.moments');
const cards = [...track.querySelectorAll('.moment')];
const dots = [...document.querySelectorAll('.moments-dots button')];
const pauseButton = document.querySelector('.moments-pause');
const playsScenes = !matchMedia('(prefers-reduced-motion: reduce)').matches;
// Each card's screen is sized and its clock set even when nothing plays.
const scenes = cards.map((card) => SCENES[card.dataset.scene](card));

// ---- Which card is current ----
let current = 0;          // the card in view
let inView = 0;           // the card mostly in the row's view, as it scrolls
/** The card the row is sliding to, sent by a dot, a click or a scene's end: the cards it
    passes on the way don't become current. */
let heading = null;

function showCurrent() {
  dots.forEach((dot, index) => {
    dot.classList.toggle('is-current', index === current);
    dot.setAttribute('aria-current', index === current ? 'true' : 'false');
  });
  cards.forEach((card, index) => card.classList.toggle('is-current', index === current));
}
showCurrent();

/** Once the row has settled on a card that isn't the current one, it becomes current and
    its scene plays from the start. */
function settle() {
  if (heading !== null || inView === current) return;
  dots[current].style.removeProperty('--progress');
  cards[current].classList.remove('is-playing');
  current = inView;
  showCurrent();
  restart();
}

/** Slides the row to a card. If the visitor scrolls elsewhere meanwhile, the card the row
    stops on wins. */
function go(index) {
  if (index === current) return;
  heading = index;
  track.scrollTo({ left: cards[index].offsetLeft - cards[0].offsetLeft, behavior: playsScenes ? 'smooth' : 'auto' });
  setTimeout(() => {
    if (heading !== index) return;
    heading = null;
    settle();
    update();
  }, 1500);
}
dots.forEach((dot, index) => dot.addEventListener('click', () => go(index)));
// The next card, peeking in at the side, goes there when clicked.
cards.forEach((card, index) => card.addEventListener('click', () => go(index)));

const inRow = new IntersectionObserver((entries) => {
  for (const entry of entries) {
    const index = cards.indexOf(entry.target);
    if (entry.intersectionRatio >= 0.6) {
      inView = index;
      if (index === heading) heading = null;
    }
    // A card out of view goes back to its first moment, ready for next time.
    if (entry.intersectionRatio === 0 && index !== current && playsScenes) rewind(scenes[index]);
  }
  settle();
  update();
}, { root: track, threshold: [0, 0.6] });
cards.forEach((card) => inRow.observe(card));

// ---- Playing: a clock that only runs while the current scene plays ----
let elapsed = 0;          // seconds into the current scene
let next = 0;             // its next step to apply
let lastFrame = null;     // the last frame's time, while the clock runs
let isTicking = false;    // a frame is asked for
let isPausedByVisitor = false;
const isOnScreen = cards.map(() => false);

const isRunning = () => playsScenes && isOnScreen[current] && !isPausedByVisitor && heading === null;

/** A scene back at its first moment, ready to play from its start. */
function rewind(scene) {
  scene.actions.reset(scene.steps[0], 0);
  scene.tick?.(0);
}

function restart() {
  elapsed = 0;
  next = 0;
}

function frame(timestamp) {
  isTicking = false;
  if (!isRunning()) { lastFrame = null; return; }
  const scene = scenes[current];
  if (lastFrame !== null) elapsed += (timestamp - lastFrame) / 1000;
  lastFrame = timestamp;
  if (elapsed >= scene.total) {
    // The end: the next card, or the scene again when there is only one.
    if (scenes.length > 1) {
      lastFrame = null;
      go((current + 1) % scenes.length);
      return;
    }
    restart();
  }
  while (next < scene.steps.length && scene.steps[next].at <= elapsed) {
    scene.actions[scene.steps[next].action](scene.steps[next], elapsed);
    next += 1;
  }
  scene.tick?.(elapsed);
  dots[current].style.setProperty('--progress', `${(elapsed / scene.total) * 100}%`);
  isTicking = true;
  requestAnimationFrame(frame);
}

function update() {
  cards.forEach((card, index) => card.classList.toggle('is-paused', index !== current || !isRunning()));
  if (!isRunning() || isTicking) return;
  cards[current].classList.add('is-playing');
  lastFrame = null;
  isTicking = true;
  requestAnimationFrame(frame);
}

if (playsScenes) {
  scenes.forEach(rewind);

  // Plays while most of the current card's Mac screen is on screen (on phones the words
  // come first), so the scene is seen from its start.
  const onScreen = new IntersectionObserver((entries) => {
    for (const entry of entries) isOnScreen[scenes.findIndex((scene) => scene.mac === entry.target)] = entry.isIntersecting;
    update();
  }, { threshold: 0.6 });
  scenes.forEach((scene) => onScreen.observe(scene.mac));

  pauseButton.addEventListener('click', () => {
    isPausedByVisitor = !isPausedByVisitor;
    pauseButton.setAttribute('aria-label', isPausedByVisitor ? 'Play' : 'Pause');
    pauseButton.querySelector('use').setAttribute('href', isPausedByVisitor ? '#icon-play' : '#icon-pause');
    update();
  });
}
