// The Any screen card: its scene's steps (anyscreen-scene.js) applied to its two screens, a
// monitor and a MacBook without a notch in the same place, one shown at a time, through
// black. cards.js plays it; the look is in cards.css.
import { APP, SONG, SONG_PLAYED, STEPS, TOTAL, secondsLeftAt } from './anyscreen-scene.js';
import { wingText } from './timer-scene.js';
import { macStage } from './mac-stage.js';

const TIMER_COLOR = '#FF7A1E';   // TimerLook.color: the timer's wings, glow and tab

const minutesAndSeconds = (seconds) => `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;

export function anyScreenCard(card) {
  const view = card.querySelector('.devices');
  const monitor = macStage(card.querySelector('.device-monitor'));
  const laptop = macStage(card.querySelector('.device-laptop'));
  const screens = { monitor, laptop };

  // The monitor: a song, paused until the pointer plays it.
  const playButton = monitor.find('play');
  const played = monitor.pill.querySelector('.song-played');
  let playingSince = null;
  /** What was last shown, so each changes once a second, as in the app, and nothing is
      redrawn in between. */
  let shownPlayed = null;
  let shownLeft = null;

  // The laptop: the Music tab with nothing played, then the Timer tab.
  const panel = laptop.pill.querySelector('.timer-panel');
  const timerTab = panel.querySelector('.timer-tab');
  const minutes = timerTab.querySelector('.timer-minutes');
  const endsAt = timerTab.querySelector('.timer-ends');
  const leftTexts = laptop.pill.querySelectorAll('.timer-left');
  let isRunning = false;

  function showTab(name) {
    panel.dataset.tab = name;
    panel.querySelectorAll('.panel-tabs [data-tab]').forEach((icon) => icon.classList.toggle('is-chosen', icon.dataset.tab === name));
    // The panel glows in its tab's colour: Ember rose on Music with nothing played.
    if (name === 'timer') laptop.pill.style.setProperty('--song', TIMER_COLOR);
    else laptop.pill.style.removeProperty('--song');
  }

  function showTimer(phase) {
    isRunning = phase === 'running';
    timerTab.dataset.phase = phase;
    minutes.textContent = phase === 'zero' ? '00' : String(APP.preset / 60);
    if (isRunning) {
      const end = new Date(Date.now() + APP.preset * 1000);
      endsAt.textContent = end.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' });
    }
  }

  function showDevice(name, animated) {
    view.classList.toggle('is-still', !animated);
    view.offsetWidth;   // apply the jump before letting transitions run again
    view.classList.toggle('on-laptop', name === 'laptop');
    view.offsetWidth;
    view.classList.remove('is-still');
  }

  const own = {
    press(step, screen) {
      const pressed = screen.find(step.button);
      pressed.classList.add('is-pressed');
      setTimeout(() => pressed.classList.remove('is-pressed'), 150);
    },
    state(step, screen) {
      if (step.wings) screen.pill.dataset.wings = step.wings;
      screen.setState(step.state);
    },
    play(_, __, now) {
      playingSince = now;
      playButton.querySelector('use').setAttribute('href', '#icon-pause');
    },
    tab(step) { showTab(step.tab); },
    timer(step) { showTimer(step.phase); },
  };

  const actions = {
    reset() {
      for (const screen of [monitor, laptop]) {
        screen.reset();
        screen.setState('rest');
        delete screen.pill.dataset.wings;
      }
      playingSince = null;
      playButton.querySelector('use').setAttribute('href', '#icon-play');
      showTab('music');
      showTimer('zero');
      showDevice('monitor', false);
      // The laptop waits with its screen dark, to light up once it is in view.
      laptop.actions.curtain({ on: true });
    },
    device(step) { showDevice(step.to, true); },
  };
  // A step on one Mac: its own action, else that Mac's shared one (move, state…).
  for (const name of ['move', 'state', 'press', 'play', 'tab', 'timer', 'curtain']) {
    actions[name] = (step, now) => {
      const screen = screens[step.screen];
      (own[name] ?? screen.actions[name])(step, screen, now);
    };
  }

  return {
    steps: STEPS,
    total: TOTAL,
    actions,
    mac: view,
    /** Each frame: the song's played time and bar, and the timer's time left. */
    tick(now) {
      const seconds = Math.floor(SONG_PLAYED + (playingSince === null ? 0 : now - playingSince));
      if (seconds !== shownPlayed) {
        shownPlayed = seconds;
        played.textContent = minutesAndSeconds(seconds);
        monitor.pill.style.setProperty('--played', `${(seconds / SONG.length) * 100}%`);
      }
      if (!isRunning) return;
      const text = wingText(secondsLeftAt(now));
      if (text === shownLeft) return;
      shownLeft = text;
      leftTexts.forEach((element) => { element.textContent = text; });
    },
  };
}
