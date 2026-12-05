// The Timer card: its scene's steps (timer-scene.js) applied to its screen. cards.js plays
// it; the look is in cards.css.
import { APP, SKIP, SONG, SONG_PLAYED, STEPS, TOTAL, secondsLeftAt, wingText } from './timer-scene.js';
import { macStage } from './mac-stage.js';

/** The tab's names, as the panel's top row writes them. */
const TAB_NAMES = { music: 'Music', timer: 'Timer' };

export function timerCard(card) {
  const screen = macStage(card);
  const { stage, pill, find } = screen;
  const panel = pill.querySelector('.timer-panel');
  const tabName = panel.querySelector('.panel-tab-name');
  const timerTab = panel.querySelector('.timer-tab');
  const minutes = timerTab.querySelector('.timer-minutes');
  const endsAt = timerTab.querySelector('.timer-ends');
  const leftTexts = pill.querySelectorAll('.timer-left');
  const played = panel.querySelector('.song-played');
  const essay = stage.querySelector('.essay');
  const skip = card.querySelector('.mac-skip');
  let tab = 'music';
  let isRunning = false;

  /** The glow the pill asks for: the open tab's (the song's on Music, the timer's orange on
      Timer), or the wings' (the song's, the timer's orange, amber for Time's up). */
  function paint() {
    const shows = pill.dataset.state === 'open' ? tab : pill.dataset.wings;
    const color = pill.dataset.alert === 'timesUp' ? APP.colors.timesUp
      : shows === 'song' || shows === 'music' ? SONG.glow : APP.colors.running;
    pill.style.setProperty('--song', color);
  }

  function showTab(name) {
    tab = name;
    panel.dataset.tab = name;
    tabName.textContent = TAB_NAMES[name];
    panel.querySelectorAll('.panel-rail [data-tab]').forEach((icon) => icon.classList.toggle('is-chosen', icon.dataset.tab === name));
    paint();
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

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setClockAhead(0);
      delete pill.dataset.alert;
      // The first moment: the song's wings, already there before the scene plays.
      pill.dataset.wings = 'song';
      screen.setState('active');
      showTab('music');
      showTimer('zero');
      essay.classList.remove('has-more');
      skip.classList.remove('is-shown');
    },
    state(step) {
      if (step.alert) pill.dataset.alert = step.alert;
      else delete pill.dataset.alert;
      screen.setState(step.state);
      paint();
    },
    wings(step) {
      pill.dataset.wings = step.show;
      paint();
    },
    tab(step) { showTab(step.tab); },
    timer(step) { showTimer(step.phase); },
    press(step) {
      const pressed = find(step.button);
      pressed.classList.add('is-pressed');
      setTimeout(() => pressed.classList.remove('is-pressed'), 150);
    },
    skip(step) { skip.classList.toggle('is-shown', step.on); },
    // Behind the dim, 25 minutes go by: the essay has grown and the clock moved on.
    jump() {
      essay.classList.add('has-more');
      screen.setClockAhead(SKIP.seconds);
    },
  };

  return {
    steps: STEPS,
    total: TOTAL,
    actions,
    mac: screen.mac,
    /** Each frame: the song's played time (seen before the skip), and the time left, in the
        wings and in the ring. */
    tick(now) {
      const seconds = SONG_PLAYED + now;
      played.textContent = `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;
      panel.style.setProperty('--played', `${(seconds / SONG.length) * 100}%`);
      if (!isRunning) return;
      const text = wingText(secondsLeftAt(now));
      leftTexts.forEach((element) => { element.textContent = text; });
    },
  };
}
