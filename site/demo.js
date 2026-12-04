// Plays the hero's hello: the panel opens by itself and Ember says hello, as on its first
// launch, then closes, again and again. The line and the times are in hello.js; the look is
// in styles.css.
import { helloPath, LOOP } from './hello.js';

const pill = document.querySelector('.screen .pill');
const hello = pill.querySelector('.hello');
const line = hello.querySelector('.hello-line');

line.setAttribute('d', helloPath());
// The line's length, so its dash can uncover it from start to end; and the writing's times.
hello.style.setProperty('--line-length', line.getTotalLength());
hello.style.setProperty('--write-delay', `${LOOP.writeDelay}s`);
hello.style.setProperty('--writing', `${LOOP.writing}s`);

const at = (seconds, action) => setTimeout(action, seconds * 1000);

function play() {
  hello.className = 'hello is-playing';
  pill.dataset.state = 'rest';
  at(LOOP.open, () => {
    pill.dataset.state = 'open';
    hello.classList.add('is-writing');
  });
  at(LOOP.open + LOOP.welcome, () => hello.classList.add('is-welcome'));
  at(LOOP.close, () => { pill.dataset.state = 'rest'; });
  at(LOOP.total, playAgain);
}

// Off screen it finishes its hello, then waits for the visitor to come back to say it again.
let isOnScreen = false;
let isWaiting = true;
function playAgain() {
  if (isOnScreen) play();
  else isWaiting = true;
}

if (matchMedia('(prefers-reduced-motion: reduce)').matches) {
  // Still: the panel open with the greeting whole, as the app shows it with Reduce Motion.
  pill.dataset.state = 'open';
} else {
  // Starts once half the screen is in view (on phones it begins below the first
  // screenful), so the hello is seen from its start.
  new IntersectionObserver((entries) => {
    isOnScreen = entries.at(-1).isIntersecting;
    if (isOnScreen && isWaiting) {
      isWaiting = false;
      play();
    }
  }, { threshold: 0.5 }).observe(document.querySelector('.screen'));
}
