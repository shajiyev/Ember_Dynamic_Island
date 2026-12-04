// Plays the moment cards' scenes (docs/specs/landing-page.md, "The moment cards"). A scene
// is a list of timed steps (music-scene.js); this file applies them to the card's screen
// as they come due, fills the current dot, and pauses: with the pause button, and while
// the card is off screen. The look is in cards.css. With Reduce Motion nothing plays and
// each card keeps the still moment drawn in index.html.
import { SONGS, STEPS, TOTAL } from './music-scene.js';
import { screenScale } from './screen-scale.js';
import { clockText } from './clock.js';

/** The cards' screen is a 14" MacBook Pro's, 1512 points wide (cards.css). */
const MAC_WIDTH = 1512;
/** Where the pointer goes, in screen points: the notch, and a resting place on the
    wallpaper that stays in view when phones zoom in. The Music tab's buttons are found by
    their name (`data-button`) and their place on the screen. */
const PLACES = { notch: [756, 14], away: [700, 330] };

const card = document.querySelector('.moment[data-scene="music"]');
const mac = card.querySelector('.mac');
const stage = mac.querySelector('.mac-stage');
const pill = stage.querySelector('.pill');
const pointer = stage.querySelector('.mac-pointer');
const key = mac.querySelector('.mac-key');
const curtain = mac.querySelector('.mac-curtain');
const button = (name) => pill.querySelector(`[data-button="${name}"]`);
const playButton = button('play');
const played = pill.querySelector('.song-played');
const dot = document.querySelector('.moments-dots .is-current');
const pauseButton = document.querySelector('.moments-pause');

// The screen's size, and its menu bar clock in the visitor's own format.
function fit() {
  const scale = screenScale(mac.clientWidth, MAC_WIDTH);
  mac.style.setProperty('--mac-scale', scale);
  // Zoomed in, the menus and the clock would be cut at the sides: cards.css hides them.
  mac.classList.toggle('is-zoomed', scale * MAC_WIDTH > mac.clientWidth + 0.5);
}
fit();
addEventListener('resize', fit);
const clock = stage.querySelector('.menu-clock');
const showTime = () => { clock.textContent = clockText(new Date()); };
showTime();
setInterval(showTime, 10 * 1000);

const time = (seconds) => `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;

// ---- The Music scene's changes ----
let isPlaying = false;
let playingSince = 0;

function showSong(name) {
  const song = SONGS[name];
  pill.style.setProperty('--song', song.glow);
  pill.querySelectorAll('.song-title').forEach((element) => { element.textContent = song.title; });
  pill.querySelectorAll('.song-artist').forEach((element) => { element.textContent = song.artist; });
  pill.querySelectorAll('.song-cover').forEach((element) => { element.style.backgroundImage = `url('${song.cover}')`; });
  pill.querySelector('.song-length').textContent = time(song.length);
  pill.dataset.length = song.length;
}

function setPlaying(on, now) {
  isPlaying = on;
  playingSince = now;
  playButton.querySelector('use').setAttribute('href', on ? '#icon-pause' : '#icon-play');
}

/** The song's played time and bar, at `now` seconds into the scene. */
function showPlayed(now) {
  const seconds = isPlaying ? now - playingSince : 0;
  played.textContent = time(seconds);
  pill.style.setProperty('--played', `${(seconds / pill.dataset.length) * 100}%`);
}

/** The middle of a button on the stage, in screen points. */
function placeOf(element) {
  const box = stage.getBoundingClientRect();
  const scale = box.width / MAC_WIDTH;
  const rect = element.getBoundingClientRect();
  return [(rect.left + rect.width / 2 - box.left) / scale, (rect.top + rect.height / 2 - box.top) / scale];
}

function movePointer([x, y], seconds) {
  pointer.style.setProperty('--move', `${seconds}s`);
  pointer.style.translate = `${x}px ${y}px`;
}

function setState(state) {
  // Closing onto the wings, they come in from the open panel's edges.
  if (pill.dataset.state === 'open' && state === 'active') {
    pill.classList.add('wings-from-panel');
    pill.offsetWidth;   // apply the start before letting go
    pill.classList.remove('wings-from-panel');
  }
  pill.dataset.state = state;
}

const ACTIONS = {
  reset(_, now) {
    showSong('ultraviolence');
    setPlaying(false, now);
    setState('rest');
    pill.classList.remove('with-strip');
    key.classList.remove('is-shown', 'is-down');
    pill.querySelectorAll('.is-hovered').forEach((element) => element.classList.remove('is-hovered'));
    curtain.classList.remove('is-shown');
    movePointer(PLACES.away, 0);
  },
  move(step) { movePointer(PLACES[step.to] ?? placeOf(button(step.to)), step.seconds); },
  state(step) { setState(step.state); },
  press(step) {
    const pressed = button(step.button);
    pressed.classList.add('is-pressed');
    setTimeout(() => pressed.classList.remove('is-pressed'), 150);
  },
  hover(step) { button(step.button).classList.toggle('is-hovered', step.on); },
  // A 10-second jump: the song is that much further along, never past its end
  // (NowPlayingLook.jumpTarget).
  jump(step, now) { playingSince = Math.max(now - Number(pill.dataset.length), playingSince - step.seconds); },
  play(_, now) { setPlaying(true, now); },
  key(step) {
    key.classList.toggle('is-shown', step.phase !== 'hidden');
    key.classList.toggle('is-down', step.phase === 'down');
  },
  song(step, now) { showSong(step.song); setPlaying(true, now); },
  strip(step) { pill.classList.toggle('with-strip', step.on); },
  curtain(step) { curtain.classList.toggle('is-shown', step.on); },
};

// ---- Playing: a clock that only runs while the scene plays ----
let elapsed = 0;          // seconds into the scene
let next = 0;             // the next step to apply
let lastFrame = null;
let isOnScreen = false;
let isPausedByVisitor = false;
let hasStarted = false;

function frame(timestamp) {
  if (lastFrame !== null) elapsed += (timestamp - lastFrame) / 1000;
  lastFrame = timestamp;
  if (elapsed >= TOTAL) { elapsed = 0; next = 0; }
  while (next < STEPS.length && STEPS[next].at <= elapsed) {
    ACTIONS[STEPS[next].action](STEPS[next], elapsed);
    next += 1;
  }
  showPlayed(elapsed);
  dot.style.setProperty('--progress', `${(elapsed / TOTAL) * 100}%`);
  if (isRunning()) requestAnimationFrame(frame);
  else lastFrame = null;
}

const isRunning = () => isOnScreen && !isPausedByVisitor;

function update() {
  card.classList.toggle('is-paused', !isRunning());
  if (!isRunning() || lastFrame !== null) return;
  if (!hasStarted) { hasStarted = true; card.classList.add('is-playing'); }
  requestAnimationFrame(frame);
}

if (!matchMedia('(prefers-reduced-motion: reduce)').matches) {
  // Until it plays, the card shows the scene's first moment, not the still in index.html
  // (the scene's end), so the scene doesn't jump back to rest as it starts.
  ACTIONS.reset(STEPS[0], 0);
  showPlayed(0);

  // Plays while most of its Mac screen is on screen (on phones the words come first), so
  // the scene is seen from its start.
  new IntersectionObserver((entries) => {
    isOnScreen = entries.at(-1).isIntersecting;
    update();
  }, { threshold: 0.6 }).observe(mac);

  pauseButton.addEventListener('click', () => {
    isPausedByVisitor = !isPausedByVisitor;
    pauseButton.setAttribute('aria-label', isPausedByVisitor ? 'Play' : 'Pause');
    pauseButton.querySelector('use').setAttribute('href', isPausedByVisitor ? '#icon-play' : '#icon-pause');
    update();
  });
}
