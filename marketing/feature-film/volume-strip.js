// The app's volume strip (Ember/Pill/LevelStrip.swift and CapsuleBar.swift;
// docs/specs/volume-brightness.md), added to the website's Music card for the feature film
// (docs/specs/feature-film.md): the website has no volume card. Its look is in card.css.

/** Adds the strip to the card's pill and the volume key (F12) in place of its next-track
    key; returns the film's `level` action: a level 0-1 shown in the strip, or null for the
    strip gone. */
export function addVolumeStrip(card) {
  const pill = card.querySelector('.pill');
  const strip = document.createElement('div');
  strip.className = 'pill-frame level-strip';
  strip.innerHTML = '<svg class="level-symbol" viewBox="0 0 16 16"><use href="#icon-speaker"/></svg>'
    + `<span class="level-bar"><span class="level-fill"></span><span class="level-dots">${'<i></i>'.repeat(17)}</span></span>`
    + '<span class="level-text"></span>';
  pill.querySelector('.pill-body').prepend(strip);
  const key = card.querySelector('.mac-key');
  key.querySelector('use').setAttribute('href', '#icon-speaker');
  key.querySelector('small').textContent = 'F12';

  return {
    level(step) {
      pill.classList.toggle('with-level', step.level != null);
      if (step.level == null) return;
      strip.style.setProperty('--level', step.level);
      strip.querySelector('.level-text').textContent = `${Math.round(step.level * 100)}%`;
    },
  };
}
