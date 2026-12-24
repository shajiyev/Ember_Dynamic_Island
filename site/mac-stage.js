// One moment card's Mac screen (docs/specs/landing-page.md, "The moment cards"): its size,
// menu bar clock, pointer and pill, shared by every card's scene (glow-card.js,
// music-card.js, shelf-card.js, clipboard-card.js, timer-card.js, calendar-card.js, keepawake-card.js). The
// look is in cards.css.
import { screenScale, shownScale } from './screen-scale.js';
import { clockText } from './clock.js';

/** The cards' screen is a 14" MacBook Pro's, 1512 points wide (cards.css). */
const MAC_WIDTH = 1512;
/** Places every scene's pointer can go, in screen points: the notch, and a resting place
    on the wallpaper that stays in view when phones zoom in. A scene's other places are
    elements marked `data-place`, found where they are on the screen, or a point of its own
    given as [x, y] (where its pointer ends). */
const PLACES = { notch: [756, 14], away: [700, 330] };

/** `shows`: for a screen shown closer than the cards (the install demo), how many points it
    shows across, `{ computer, phone }`, centred on the notch. */
export function macStage(card, { shows } = {}) {
  const mac = card.querySelector('.mac');
  const stage = mac.querySelector('.mac-stage');
  const pill = stage.querySelector('.pill');
  const pointer = stage.querySelector('.mac-pointer');
  const curtain = mac.querySelector('.mac-curtain');
  /** What the pointer carries in a drag (a file's picture), moved with it. */
  const carried = stage.querySelector('.mac-carried');

  /** The card's words above the screen (cards.css's 900 px breakpoint): only then, on
      tablets and phones, may the screen zoom in on the notch. */
  const stacked = matchMedia('(max-width: 900px)');

  // The screen's size, and its menu bar clock in the visitor's own format.
  function fit() {
    const scale = shows
      ? shownScale(mac.clientWidth, stacked.matches ? shows.phone : shows.computer)
      : screenScale(mac.clientWidth, MAC_WIDTH, { zooms: stacked.matches });
    mac.style.setProperty('--mac-scale', scale);
    // How many screen points the box shows across, for drawings that fit themselves to it.
    mac.style.setProperty('--shown', mac.clientWidth / scale);
    // Zoomed in, the menus and the clock would be cut at the sides: cards.css hides them.
    mac.classList.toggle('is-zoomed', scale * MAC_WIDTH > mac.clientWidth + 0.5);
  }
  fit();
  addEventListener('resize', fit);
  const clock = stage.querySelector('.menu-clock');
  /** How far ahead of the visitor's time the clock is, in seconds: a scene can skip ahead. */
  let ahead = 0;
  /** Or a time of its own, today: a scene set at 9:55. */
  let fixed = null;
  const showTime = () => { clock.textContent = clockText(fixed ?? new Date(Date.now() + ahead * 1000)); };
  showTime();
  setInterval(showTime, 10 * 1000);

  const find = (name) => stage.querySelector(`[data-place="${name}"]`);

  /** The middle of an element on the stage, in screen points. */
  function placeOf(element) {
    const box = stage.getBoundingClientRect();
    const scale = box.width / MAC_WIDTH;
    const rect = element.getBoundingClientRect();
    return [(rect.left + rect.width / 2 - box.left) / scale, (rect.top + rect.height / 2 - box.top) / scale];
  }

  /** Moves the pointer (and what it carries) to a place over `seconds`; `linear` for a
      steady drag, like drawing a selection box. */
  function move(to, seconds, linear = false) {
    const [x, y] = Array.isArray(to) ? to : PLACES[to] ?? placeOf(find(to));
    for (const element of [pointer, carried]) {
      if (!element) continue;
      element.style.setProperty('--move', `${seconds}s`);
      element.style.setProperty('--move-curve', linear ? 'linear' : '');
      element.style.translate = `${x}px ${y}px`;
    }
  }

  /** On phones the view is zoomed in on the notch: a scene can pan it to the menu bar's
      right end (`menu`) and back (`notch`). Elsewhere the whole screen shows: no pan. */
  function pan(to) {
    const scale = parseFloat(mac.style.getPropertyValue('--mac-scale')) || 1;
    const shown = mac.clientWidth / scale;
    const shift = to === 'menu' ? Math.max(0, (MAC_WIDTH - shown) / 2) : 0;
    mac.style.setProperty('--pan', shift);
    mac.classList.toggle('is-panned', shift > 0);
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

  /** The steps every scene shares. */
  const actions = {
    move(step) { move(step.to, step.seconds, step.linear); },
    state(step) { setState(step.state); },
    pan(step) { pan(step.to); },
    curtain(step) { curtain.classList.toggle('is-shown', step.on); },
  };

  /** The clock moved on by a scene's skip ("25 minutes later"), or back with 0. */
  function setClockAhead(seconds) {
    ahead = seconds;
    showTime();
  }

  /** The clock at a time of today's ([hours, minutes]), or back to the visitor's with null. */
  function setClockAt(time) {
    fixed = time && new Date(new Date().setHours(time[0], time[1], 0, 0));
    showTime();
  }

  return { mac, stage, pill, find, move, setState, setClockAhead, setClockAt, actions,
    /** Back to the scene's first moment's shared parts: no curtain, the pointer away. */
    reset() {
      curtain.classList.remove('is-shown');
      move('away', 0);
      pan('notch');
    } };
}
