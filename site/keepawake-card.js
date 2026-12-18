// The Keep awake card: its scene's steps (keepawake-scene.js) applied to its screen.
// cards.js plays it; the look is in cards.css.
import { CHOSEN, SKIP, STEPS, TOTAL, secondsLeftAt, ringText } from './keepawake-scene.js';
import { macStage } from './mac-stage.js';

/** The ring's arc: a circle of radius 35 (TimerRing: 96 less 13 each side, a 6 pt line). */
const ARC = 2 * Math.PI * 35;

/** "until 10:55", as KeepAwakeTimes.untilText, in the visitor's time format. */
const untilText = (date) => `until ${date.toLocaleTimeString(undefined, { hour: 'numeric', minute: '2-digit' })}`;

export function keepAwakeCard(card) {
  const screen = macStage(card);
  const { stage, pill } = screen;
  const tab = pill.querySelector('.awake-tab');
  const arc = tab.querySelector('.awake-arc');
  const time = tab.querySelector('.awake-time');
  const until = tab.querySelector('.awake-until');
  const icon = stage.querySelector('.menu-ember');
  const exporting = stage.querySelector('.export');
  const skip = card.querySelector('.mac-skip');
  let isOn = false;

  /** The ring for a time left: its arc the share of the hour, the time inside. */
  /** The seconds last shown: the ring and its time change once a second, and nothing is
      redrawn in between. */
  let shownLeft = null;
  function showLeft(seconds) {
    if (seconds === shownLeft) return;
    shownLeft = seconds;
    arc.style.strokeDashoffset = ARC * (1 - seconds / (CHOSEN * 60));
    time.textContent = ringText(seconds);
    time.classList.toggle('is-long', time.textContent.length > 5);
  }

  /** On: the ring sweeps full, "Awake until …", Lid closed too and Stop; the 1 h button
      lit, the tab's cup filled, the menu bar icon's dot. Off: back to the cup. */
  function showAwake(on) {
    isOn = on;
    pill.dataset.awake = on;
    icon.classList.toggle('is-awake', on);
    if (on) until.textContent = untilText(new Date(Date.now() + CHOSEN * 60 * 1000));
    if (!on) {
      arc.style.strokeDashoffset = ARC;
      shownLeft = null;   // the ring is empty: the next start sweeps it full again
    }
  }

  // The still drawn in index.html (Reduce Motion) is the hour just started, ending an hour
  // from the visitor's now.
  until.textContent = untilText(new Date(Date.now() + CHOSEN * 60 * 1000));
  arc.style.strokeDasharray = ARC;
  showLeft(CHOSEN * 60);

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setClockAhead(0);
      screen.setState('rest');
      showAwake(false);
      exporting.classList.remove('is-done');
      skip.classList.remove('is-shown');
    },
    awake(step) {
      showAwake(step.on);
      if (step.on) showLeft(CHOSEN * 60);
    },
    press(step) {
      const pressed = screen.find(step.button);
      pressed.classList.add('is-pressed');
      setTimeout(() => pressed.classList.remove('is-pressed'), 150);
    },
    skip(step) { skip.classList.toggle('is-shown', step.on); },
    // Behind the dark, 50 minutes go by: the export is done and the clock moved on.
    jump() {
      exporting.classList.add('is-done');
      screen.setClockAhead(SKIP.minutes * 60);
    },
  };

  return {
    steps: STEPS,
    total: TOTAL,
    actions,
    mac: screen.mac,
    /** Each frame, while on: the time left, in the ring. */
    tick(now) {
      if (isOn) showLeft(secondsLeftAt(now));
    },
  };
}
