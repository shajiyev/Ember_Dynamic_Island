// Plays the install demo (docs/specs/landing-page.md, "The install demo") on the cards'
// Mac, shown closer, with Get started's fuse in step: its steps and times are in
// install-scene.js, its look in install.css. It plays while mostly on screen and not paused,
// and loops. With Reduce Motion nothing plays: the still drawn in index.html shows, with
// the pointer on Open Anyway.
import { macStage } from './mac-stage.js';
import { helloPath, LOOP } from './hello.js';
import { APP, STEPS, TOTAL } from './install-scene.js';
import { stepsDone, secondAt, LAST_MOMENT } from './scene-time.js';

const install = document.querySelector('.install');
const screen = macStage(install, { shows: APP.shows });
const { mac, stage, pill, find } = screen;
const fuse = document.querySelector('.fuse-steps');
const downloads = stage.querySelector('.install-downloads');
const carried = stage.querySelector('.install-carried');
const password = stage.querySelector('.install-password');
const hello = pill.querySelector('.hello');
const line = hello.querySelector('.hello-line');
const pauseButton = install.querySelector('.install-pause');
const timeline = install.querySelector('.install-timeline');
const windows = Object.fromEntries([...stage.querySelectorAll('[data-window]')].map((element) => [element.dataset.window, element]));
const prompts = Object.fromEntries([...stage.querySelectorAll('[data-prompt]')].map((element) => [element.dataset.prompt, element]));

// The hello's line, written as in the hero (demo.js).
line.setAttribute('d', helloPath());
hello.style.setProperty('--line-length', line.getTotalLength());
hello.style.setProperty('--write-delay', `${LOOP.writeDelay}s`);
hello.style.setProperty('--writing', `${LOOP.writing}s`);

const actions = {
  move: screen.actions.move,
  curtain: screen.actions.curtain,
  fuse(step) { fuse.dataset.fuse = step.step; },
  /** A click: the button darkens a moment (not when moving through the timeline). */
  press(step, { flashes = true } = {}) {
    // Choosing Ember in Applications highlights its name.
    if (step.button === 'apps-ember') windows.apps.classList.add('is-chosen');
    if (!flashes) return;
    const pressed = find(step.button);
    const click = () => {
      pressed.classList.add('is-pressed');
      setTimeout(() => pressed.classList.remove('is-pressed'), 120);
    };
    click();
    if (step.double) setTimeout(click, 200);
  },
  download() { downloads.classList.add('is-filling'); },
  window(step) { windows[step.name].classList.toggle('is-shown', step.on); },
  carry(step) {
    carried.classList.toggle('is-carrying', step.on);
    if (!step.on) windows.disk.classList.add('is-copied');
  },
  prompt(step) {
    for (const [name, element] of Object.entries(prompts)) element.classList.toggle('is-shown', name === step.name);
  },
  type(step) {
    password.style.setProperty('--typing', `${step.seconds}s`);
    password.classList.add('is-typed');
  },
  windows() { mac.classList.add('is-clearing'); },
  ember() {
    pill.classList.remove('is-off');
    mac.classList.add('is-ember');
  },
  hello() {
    pill.dataset.state = 'open';
    hello.classList.add('is-writing');
  },
  welcome() { hello.classList.add('is-welcome'); },
};

/** Back to the first moment: the browser, the notch plain black, the fuse unlit. */
function reset() {
  for (const [name, element] of Object.entries(windows)) element.classList.toggle('is-shown', name === 'browser');
  actions.prompt({ name: null });
  for (const element of [mac, ...Object.values(windows)]) element.classList.remove('is-clearing', 'is-ember', 'is-copied', 'is-chosen');
  downloads.classList.remove('is-filling');
  carried.classList.remove('is-carrying');
  password.classList.remove('is-typed');
  pill.classList.add('is-off');
  pill.dataset.state = 'rest';
  hello.className = 'hello is-playing';
  screen.reset();
  screen.move([900, 300], 0);
  fuse.dataset.fuse = '0';
  install.classList.add('has-pointer');
}

const playsScenes = !matchMedia('(prefers-reduced-motion: reduce)').matches;

if (!playsScenes) {
  // The still: Privacy & Security, the pointer on Open Anyway.
  screen.move('settings-open', 0);
  install.classList.add('has-pointer');
} else {
  fuse.classList.add('is-driven');
  reset();

  let elapsed = 0;
  let next = 0;
  let lastFrame = null;
  let isOnScreen = false;
  let isPaused = false;
  let isScrubbing = false;   // the visitor is dragging the timeline

  const isRunning = () => isOnScreen && !isPaused && !isScrubbing;

  /** The timeline's fill, and its value for screen readers. */
  function showProgress() {
    timeline.style.setProperty('--progress', `${(elapsed / TOTAL) * 100}%`);
    timeline.setAttribute('aria-valuenow', Math.floor(elapsed));
    timeline.setAttribute('aria-valuetext', `${Math.floor(elapsed)} of ${TOTAL} seconds`);
  }

  /** The demo at `seconds`: back to its start, then every step up to then applied at once,
      with the animations held (install.css, .is-scrubbing), so it shows that moment as it
      stands; clicks don't flash. */
  function seek(seconds) {
    install.classList.add('is-scrubbing');
    fuse.classList.add('is-scrubbing');
    reset();
    next = stepsDone(STEPS, seconds);
    for (const step of STEPS.slice(0, next)) actions[step.action](step, { flashes: false });
    elapsed = seconds;
    showProgress();
    if (!isScrubbing) letAnimate();
  }
  function letAnimate() {
    install.offsetWidth;   // apply the moment before letting the animations go again
    install.classList.remove('is-scrubbing');
    fuse.classList.remove('is-scrubbing');
  }

  function frame(timestamp) {
    if (!isRunning()) { lastFrame = null; return; }
    if (lastFrame !== null) elapsed += (timestamp - lastFrame) / 1000;
    lastFrame = timestamp;
    if (elapsed >= TOTAL) {
      elapsed = 0;
      next = 0;
      reset();
    }
    while (next < STEPS.length && STEPS[next].at <= elapsed) {
      actions[STEPS[next].action](STEPS[next]);
      next += 1;
    }
    showProgress();
    requestAnimationFrame(frame);
  }
  const run = () => { if (isRunning()) requestAnimationFrame(frame); };

  new IntersectionObserver((entries) => {
    const wasRunning = isRunning();
    isOnScreen = entries.at(-1).isIntersecting;
    if (!wasRunning) run();
  }, { threshold: 0.4 }).observe(mac);

  // The timeline: dragged (or clicked), the demo follows, and plays on from where it is
  // let go (or stays, if paused); the arrow keys move a second, Home and End to the ends.
  const placeOnTrack = (event) => {
    const box = timeline.querySelector('.install-track').getBoundingClientRect();
    return secondAt((event.clientX - box.left) / box.width, TOTAL);
  };
  timeline.addEventListener('pointerdown', (event) => {
    event.preventDefault();
    timeline.setPointerCapture(event.pointerId);
    isScrubbing = true;
    seek(placeOnTrack(event));
  });
  timeline.addEventListener('pointermove', (event) => {
    if (isScrubbing) seek(placeOnTrack(event));
  });
  const letGo = () => {
    if (!isScrubbing) return;
    isScrubbing = false;
    letAnimate();
    run();
  };
  timeline.addEventListener('pointerup', letGo);
  timeline.addEventListener('pointercancel', letGo);
  timeline.addEventListener('keydown', (event) => {
    const to = { ArrowRight: elapsed + 1, ArrowUp: elapsed + 1, ArrowLeft: elapsed - 1, ArrowDown: elapsed - 1,
      Home: 0, End: TOTAL }[event.key];
    if (to === undefined) return;
    event.preventDefault();
    seek(Math.min(Math.max(to, 0), TOTAL - LAST_MOMENT));
  });

  pauseButton.addEventListener('click', () => {
    const wasRunning = isRunning();
    isPaused = !isPaused;
    install.classList.toggle('is-paused', isPaused);
    pauseButton.setAttribute('aria-label', isPaused ? 'Play the install demo' : 'Pause the install demo');
    pauseButton.querySelector('use').setAttribute('href', isPaused ? '#icon-play' : '#icon-pause');
    if (!wasRunning) run();
  });
}
