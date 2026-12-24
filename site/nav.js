// The top bar on phones: hides as the page scrolls down and comes back as it scrolls up
// (nav-scroll.js). The look, and which widths it is for, are in styles.css.

import { atRest, scrolled } from './nav-scroll.js';

const nav = document.querySelector('.nav');
let bar = atRest(scrollY);

addEventListener('scroll', () => {
  bar = scrolled(bar, scrollY, document.documentElement.scrollHeight - innerHeight);
  nav.classList.toggle('is-away', bar.hidden);
}, { passive: true });
