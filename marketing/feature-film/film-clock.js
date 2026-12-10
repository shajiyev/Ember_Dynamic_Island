// The feature film's clock (docs/specs/feature-film.md): stands in for the page's own
// clocks, so the website's moment cards, which move with CSS transitions,
// requestAnimationFrame, timers and Date, play exactly the same on every render. Import it
// before anything else. Each frame: advance(ms), apply the film's steps, holdAnimations().
const realFrame = window.requestAnimationFrame.bind(window);
/** The menu bar's time at the film's start. */
const START = new Date(2026, 11, 9, 9, 41).getTime();

let now = 0;           // film time, ms
let frames = [];       // requestAnimationFrame callbacks waiting for the next frame
let timers = [];       // { id, at, run }
let lastId = 0;
/** When each CSS transition or animation started, in film time. */
const born = new WeakMap();

const RealDate = Date;
class FilmDate extends RealDate {
  constructor(...args) { super(...(args.length ? args : [START + now])); }
  static now() { return START + now; }
}
window.Date = FilmDate;
performance.now = () => now;
window.requestAnimationFrame = (run) => { frames.push({ id: ++lastId, run }); return lastId; };
window.cancelAnimationFrame = (id) => { frames = frames.filter((frame) => frame.id !== id); };
window.setTimeout = (run, ms = 0, ...args) => {
  timers.push({ id: ++lastId, at: now + ms, run: () => run(...args) });
  return lastId;
};
window.setInterval = (run, ms, ...args) => {
  const id = ++lastId;
  const again = () => { timers.push({ id, at: now + ms, run: again }); run(...args); };
  timers.push({ id, at: now + ms, run: again });
  return id;
};
window.clearTimeout = (id) => { timers = timers.filter((timer) => timer.id !== id); };
window.clearInterval = window.clearTimeout;

export const filmNow = () => now;

/** Film time moves on by `ms`: the timers due run in time order, then the frame's
    requestAnimationFrame callbacks. */
export function advance(ms) {
  now += ms;
  for (;;) {
    const due = timers.filter((timer) => timer.at <= now).sort((a, b) => a.at - b.at)[0];
    if (!due) break;
    timers = timers.filter((timer) => timer !== due);
    due.run();
  }
  const waiting = frames;
  frames = [];
  waiting.forEach(({ run }) => run(now));
}

/** Every CSS transition and animation set to where film time has brought it: new ones
    start now; finished ones end, so their end values apply. */
export function holdAnimations() {
  document.body.offsetWidth;   // style the page now, so this frame's changes start their transitions
  for (const animation of document.getAnimations()) {
    if (!born.has(animation)) born.set(animation, now);
    const since = now - born.get(animation);
    const end = animation.effect?.getComputedTiming().endTime ?? Infinity;
    if (since >= end) animation.finish();
    else {
      animation.pause();
      animation.currentTime = since;
    }
  }
}

/** The next real paint, for the renderer to wait on (the page's own is the film's). */
export const paint = () => new Promise((painted) => realFrame(() => realFrame(painted)));
