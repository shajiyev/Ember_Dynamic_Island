// Sizes the hero's mock screen and runs its menu bar clock. The screen is drawn at 1280 px
// wide (styles.css) and scaled to fit, so the open panel keeps its true share of the width;
// on phones it zooms in on the notch instead (screen-scale.js), cropping the sides.
import { clockText } from './clock.js';
import { screenScale, SCREEN_WIDTH } from './screen-scale.js';

const screen = document.querySelector('.screen');
const clock = screen.querySelector('.menu-clock');

function fit() {
  const scale = screenScale(screen.clientWidth);
  screen.style.setProperty('--screen-scale', scale);
  // Zoomed in, the menus and the clock would be cut in half at the sides: styles.css hides them.
  screen.classList.toggle('is-zoomed', scale * SCREEN_WIDTH > screen.clientWidth + 0.5);
}

function showTime() {
  clock.textContent = clockText(new Date());
}

fit();
addEventListener('resize', fit);
showTime();
setInterval(showTime, 10 * 1000);
