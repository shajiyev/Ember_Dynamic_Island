// Plays one moment of the feature film (docs/specs/feature-film.md) on a website moment
// card: the card's own look and actions, the film's steps (moments.js), on the film's
// clock, so every frame is exact. The film page calls card.draw(seconds into the moment),
// always forward; ?t=3 shows that second when the page is opened on its own.
import { advance, holdAnimations, filmNow, paint } from './film-clock.js';
import { hostCard } from './card-host.js';
import { MOMENT_STEPS, FILM_SONG } from './moments.js';

/** Each card's maker, in the website's files. */
const CARDS = {
  music: ['/site/music-card.js', 'musicCard'],
  shelf: ['/site/shelf-card.js', 'shelfCard'],
  timer: ['/site/timer-card.js', 'timerCard'],
  calendar: ['/site/calendar-card.js', 'calendarCard'],
  glow: ['/site/glow-card.js', 'glowCard'],
  keepawake: ['/site/keepawake-card.js', 'keepAwakeCard'],
  anyscreen: ['/site/anyscreen-card.js', 'anyScreenCard'],
};
const STEP = 1000 / 60;

const query = new URLSearchParams(location.search);
const { card: name, steps, pointer = true, volume = false, trip = false, jumpAt } = MOMENT_STEPS[query.get('moment')];
// The film's own song, for the Music card (its covers are the site's real songs).
const { SONGS } = await import('/site/music-scene.js');
SONGS.film = FILM_SONG;
SONGS.ultraviolence = FILM_SONG;   // what the card shows before the film's song is set
Object.assign((await import('/site/timer-scene.js')).SONG, FILM_SONG);   // the Timer card's song
// Keep awake's 50 minutes go by when the film's lid is shut, not at the website's second.
if (jumpAt !== undefined) (await import('/site/keepawake-scene.js')).SKIP.jumpAt = jumpAt;
const [file, maker] = CARDS[name];
const element = await hostCard(name, document.querySelector('.screen'));
element.classList.add('is-current');
element.classList.toggle('is-playing', pointer);   // cards.css shows the pointer while a scene plays
if (trip) (await import('./trip-photos.js')).dressShelfAsTrip(element);
// The Glow moment ends on Ember rose: its circle, a place the pointer can go.
if (name === 'glow') element.querySelector('[data-color="emberRose"]').dataset.place = 'color-rose';
// The Timer and Any screen cards draw their song in their markup: the film's song there
// too (cover, title, artist, length, and on the capsule its glow), so the website's real
// song never shows.
if (name === 'anyscreen') element.querySelector('.device-monitor .pill').style.setProperty('--song', FILM_SONG.glow);
if (name === 'timer' || name === 'anyscreen') {
  element.querySelectorAll('.wing-cover, .now-playing-cover')
    .forEach((cover) => { cover.style.backgroundImage = `url('${FILM_SONG.cover}')`; });
  element.querySelector('.song-title').textContent = FILM_SONG.title;
  element.querySelector('.song-artist').textContent = FILM_SONG.artist;
  element.querySelector('.song-length').textContent =
    `${Math.floor(FILM_SONG.length / 60)}:${String(FILM_SONG.length % 60).padStart(2, '0')}`;
}
const scene = (await import(file))[maker](element);
const pill = element.querySelector('.pill');
if (volume) Object.assign(scene.actions, (await import('./volume-strip.js')).addVolumeStrip(element));
scene.actions.reset(steps[0], 0);
let next = 1;
// The moment starts settled: its steps at 0 are applied and their animations done, so it
// begins as the moment before it ended.
while (next < steps.length && steps[next].at <= 0) {
  scene.actions[steps[next].action](steps[next], 0);
  next += 1;
}
document.body.offsetWidth;
for (const animation of document.getAnimations()) {
  if (animation.effect.getComputedTiming().endTime !== Infinity) animation.finish();
}

/** The resting glow lit by the film: `strength` 0-1 of the app's, plus `bloom`; null hands
    the glow back to the card. */
function light(glow) {
  pill.classList.toggle('film-glow', glow != null);
  if (glow == null) {
    pill.style.removeProperty('--glow-strength');
    pill.style.removeProperty('--glow-spread');
    return;
  }
  pill.style.setProperty('--glow-strength', `${Math.min(100, 75 * glow.strength + 25 * glow.bloom)}%`);
  pill.style.setProperty('--glow-spread', `${6 * glow.strength + 34 * glow.bloom}px`);
}

function draw(t, glow) {
  if (t * 1000 < filmNow() - STEP / 2) throw new Error('A card only goes forward: ask for seconds in order.');
  while (filmNow() + STEP / 2 <= t * 1000) {
    advance(STEP);
    const seconds = filmNow() / 1000;
    while (next < steps.length && steps[next].at <= seconds) {
      scene.actions[steps[next].action](steps[next], seconds);
      next += 1;
    }
    scene.tick?.(seconds);
    holdAnimations();
  }
  light(glow);
  holdAnimations();
}

window.card = { draw, painted: paint };
const still = query.get('t');
if (still !== null) draw(Number(still));
