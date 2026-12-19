// The feature film's moments on the website's cards (docs/specs/feature-film.md): for each,
// the card it plays on and the film's own steps, in the website's step format (seconds
// from the moment's start; see site/*-scene.js for each action). Shorter than the site's
// scenes, and fitted to the voice (timeline.js).
import { STEPS as SHELF_STEPS } from '/site/shelf-scene.js';
import { STEPS as CALENDAR_STEPS } from '/site/calendar-scene.js';

/** The song the Music card shows: a real one, the user's choice (2026-12-10), as the app
    showed it in the user's screenshots: its title, artist and length, and the glow the app
    gave its cover (read from the wings' equalizer). The cover is the record's artwork, not
    ours: it is kept in the user's Ember Assets folder and copied in at render time
    (make.sh), never committed (.gitignore). */
export const FILM_SONG = {
  title: 'Attention',
  artist: 'Charlie Puth',
  length: 208,
  glow: '#EA3E43',
  cover: '/marketing/feature-film/song-cover.png',
};

/** Where the pointer rests on the notch, in screen points: a little left or right of its
    middle (756), never on the camera there (the user's request, 2026-12-10). */
const NOTCH_LEFT = [712, 14];
const NOTCH_RIGHT = [800, 14];
/** A website scene's steps with its moves to the notch sent to `point` instead. */
const aside = (steps, point) => steps.map((step) => (step.to === 'notch' ? { ...step, to: point } : step));

export const MOMENT_STEPS = {
  // The opening: the screen at rest, no pointer, the glow lit by the film (card.draw's glow).
  open: { card: 'music', pointer: false, steps: [
    { at: 0, action: 'reset' },
  ] },
  // Glow: Settings → Glow, blue and white picked, then Ember rose again, the default, so
  // the rose glow in the moments after it is not taken for the last colour undone. The
  // notch's glow follows each. (card.js marks Ember rose's circle as a place.)
  glow: { card: 'glow', steps: [
    { at: 0, action: 'reset' },
    { at: 0.3, action: 'move', to: 'color-blue', seconds: 0.6 },
    { at: 1.0, action: 'pick', color: 'blue' },
    { at: 1.5, action: 'move', to: 'color-white', seconds: 0.6 },
    { at: 2.2, action: 'pick', color: 'white' },
    { at: 2.7, action: 'move', to: 'color-rose', seconds: 0.65 },
    { at: 3.45, action: 'pick', color: 'emberRose' },
  ] },
  // Music: the film's song comes into the wings; the pointer opens the panel on Music
  // (cover, title, controls, the glow in the cover's colour), then leaves it to the wings.
  // The app's delays: open 0.1 s after the pointer arrives, close 0.2 s after it leaves.
  music: { card: 'music', steps: [
    { at: 0, action: 'reset' },
    { at: 0, action: 'song', song: 'film' },
    { at: 0, action: 'jump', seconds: 72 },   // already playing: a minute and a bit in
    { at: 0.4, action: 'state', state: 'active' },
    { at: 1.2, action: 'move', to: NOTCH_RIGHT, seconds: 0.9 },
    { at: 2.2, action: 'state', state: 'open' },
    { at: 4.6, action: 'move', to: 'away', seconds: 0.8, leavesPillAfter: 0.3 },
    { at: 5.1, action: 'state', state: 'active' },
  ] },
  // Volume: the song in the wings; the volume key pressed three times, the strip growing
  // below with the level a step up each time (1/16, LevelStep), and gone 1.5 s after the
  // last press (LevelLook.duration).
  volume: { card: 'music', volume: true, pointer: false, steps: [
    { at: 0, action: 'reset' },
    { at: 0, action: 'song', song: 'film' },
    { at: 0, action: 'jump', seconds: 79 },
    { at: 0, action: 'state', state: 'active' },
    { at: 0.5, action: 'key', phase: 'shown' },
    { at: 0.9, action: 'key', phase: 'down' },
    { at: 0.95, action: 'level', level: 9 / 16 },
    { at: 1.05, action: 'key', phase: 'up' },
    { at: 1.5, action: 'key', phase: 'down' },
    { at: 1.55, action: 'level', level: 10 / 16 },
    { at: 1.65, action: 'key', phase: 'up' },
    { at: 2.1, action: 'key', phase: 'down' },
    { at: 2.15, action: 'level', level: 11 / 16 },
    { at: 2.25, action: 'key', phase: 'up' },
    { at: 2.9, action: 'key', phase: 'hidden' },
    { at: 3.65, action: 'level', level: null },
  ] },
  // Shelf: the website's scene up to the drop, dressed as a trip's photos so it is not the
  // website's again (trip-photos.js): three photos selected in Finder, dragged to the
  // notch, dropped on the shelf (beside AirDrop and its mode button). The panel stays.
  shelf: { card: 'shelf', trip: true, steps: aside(SHELF_STEPS.filter((step) => step.at <= 4.9), NOTCH_LEFT) },
  // Timer: the website's steps, quicker: the panel opens, the Timer tab, 25 minutes,
  // Start; closed, the countdown takes the wings with its orange glow. The song in the
  // wings at first is the film's (card.js), not the website's.
  timer: { card: 'timer', steps: [
    { at: 0, action: 'reset' },
    { at: 0, action: 'state', state: 'active' },
    { at: 0, action: 'wings', show: 'song' },
    { at: 0, action: 'tab', tab: 'music' },
    { at: 0.2, action: 'move', to: NOTCH_LEFT, seconds: 0.7 },
    { at: 1.0, action: 'state', state: 'open' },
    { at: 1.3, action: 'move', to: 'tab-timer', seconds: 0.5 },
    { at: 1.9, action: 'press', button: 'tab-timer' },
    { at: 1.9, action: 'tab', tab: 'timer' },
    { at: 2.2, action: 'move', to: 'preset-25', seconds: 0.5 },
    { at: 2.8, action: 'press', button: 'preset-25' },
    { at: 2.8, action: 'timer', phase: 'set' },
    { at: 3.05, action: 'move', to: 'start', seconds: 0.5 },
    { at: 3.65, action: 'press', button: 'start' },
    { at: 3.65, action: 'timer', phase: 'running' },
    { at: 4.0, action: 'move', to: 'essay', seconds: 0.8, leavesPillAfter: 0.3 },
    { at: 4.5, action: 'state', state: 'active' },
    { at: 4.5, action: 'wings', show: 'timer' },
  ] },
  // Calendar: the website's scene while the moment lasts: the class's heads-up in the
  // wings, the panel opened on Calendar, a reminder ticked and moved to the end.
  calendar: { card: 'calendar', steps: aside(CALENDAR_STEPS.filter((step) => step.at < 6), NOTCH_RIGHT) },
  // Any screen (the 1.1 cut): on the monitor beside the MacBook, the capsule at rest; once
  // the camera has the whole monitor (3.1 s, timeline.js), the film's song arrives and the
  // capsule grows onto its cover and equalizer. No pointer, no panel: only the song (the
  // user's choice).
  anyscreen: { card: 'anyscreen', pointer: false, steps: [
    { at: 0, action: 'reset' },
    { at: 3.2, screen: 'monitor', action: 'play' },
    { at: 3.2, screen: 'monitor', action: 'state', state: 'active', wings: 'song' },
  ] },
  // Keep awake: an export running ("About 50 minutes left"); the panel opens on Keep awake
  // and 1 h is pressed at 2.8 s, the website's own second for it, so the card's ring counts
  // right. The lid shuts (film.js); while it is shut, at `jumpAt`, 50 minutes go by: the
  // export is done and the clock moves on. Once the lid is open the panel opens again on
  // the ring, about 10 minutes left of the hour.
  awake: { card: 'keepawake', jumpAt: 9.5, steps: [
    { at: 0, action: 'reset' },
    { at: 0, action: 'state', state: 'rest' },
    { at: 0.4, action: 'move', to: NOTCH_LEFT, seconds: 0.9 },
    { at: 1.4, action: 'state', state: 'open' },
    { at: 2.1, action: 'move', to: 'time-60', seconds: 0.6 },
    { at: 2.8, action: 'press', button: 'time-60' },
    { at: 2.8, action: 'awake', on: true },
    { at: 3.3, action: 'move', to: [480, 300], seconds: 0.8, leavesPillAfter: 0.3 },
    { at: 3.8, action: 'state', state: 'rest' },
    { at: 9.5, action: 'jump' },
    { at: 13.2, action: 'move', to: NOTCH_RIGHT, seconds: 0.9 },
    { at: 14.2, action: 'state', state: 'open' },
  ] },
};
