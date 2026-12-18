// The Glow card: its scene's steps (glow-scene.js) applied to its screen. cards.js plays
// it; the look is in cards.css.
import { APP, STEPS, TOTAL } from './glow-scene.js';
import { macStage } from './mac-stage.js';

/** The resting glow's Strength slider: 10-100% (GlowSettings.strengthRange). */
const STRENGTH = { min: 0.1, max: 1 };

export function glowCard(card) {
  const screen = macStage(card);
  const { stage, pill } = screen;
  const settings = stage.querySelector('.settings');
  const slider = settings.querySelector('.settings-slider[data-slider="strength"]');
  const value = slider.querySelector('.strength-value');
  const icon = stage.querySelector('.menu-ember');
  const menu = stage.querySelector('.ember-menu');
  let drag = null;   // the Strength drag under way: { at, seconds, from, to }
  let isGlowOn = true;

  /** The resting glow's strength: the slider's knob and number, and the pill's glow (none
      while Glow is off, even if a drag's last moment comes after: a seek applies it so). */
  /** The strength last shown: a drag moves in 5% steps, so most frames change nothing. */
  let shownStrength = null;
  function showStrength(strength) {
    if (strength === shownStrength) return;
    shownStrength = strength;
    slider.style.setProperty('--value', (strength - STRENGTH.min) / (STRENGTH.max - STRENGTH.min));
    value.textContent = `${Math.round(strength * 100)}%`;
    pill.style.setProperty('--glow-strength', isGlowOn ? `${Math.round(strength * 100)}%` : '0%');
  }

  function pick(name) {
    settings.querySelectorAll('.settings-color').forEach((circle) => circle.classList.toggle('is-chosen', circle.dataset.color === name));
    pill.style.setProperty('--glow', APP.colors[name]);
    settings.style.setProperty('--page-glow', APP.colors[name]);
    // Settings' controls take the glow colour, but Ember rose for White (GlowColors.controlTint).
    settings.style.setProperty('--control', APP.colors[name === 'white' ? 'emberRose' : name]);
  }

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setState('rest');
      drag = null;
      isGlowOn = true;
      pick('emberRose');
      shownStrength = null;   // the glow may have been off: show the strength again
      showStrength(APP.restStrength);
      settings.classList.remove('is-glow-off');
      menu.classList.remove('is-open');
      icon.classList.remove('is-open');
      menu.querySelector('.is-hovered')?.classList.remove('is-hovered');
    },
    pick(step) { pick(step.color); },
    strength(step, now) { drag = { ...step, at: now }; },
    menu(step) {
      menu.classList.toggle('is-open', step.open);
      icon.classList.toggle('is-open', step.open);
    },
    hover(step) { menu.querySelector('[data-place="menu-glow"]').classList.toggle('is-hovered', step.on); },
    // Glow off: nothing glows (Settings → Glow's switch, here from the menu); the Glow page
    // shows it too, its switch off and the rest greyed out.
    glow(step) {
      isGlowOn = step.on;
      pill.style.setProperty('--glow-strength', step.on ? value.textContent : '0%');
      settings.classList.toggle('is-glow-off', !step.on);
    },
  };

  return {
    steps: STEPS,
    total: TOTAL,
    actions,
    mac: screen.mac,
    /** Each frame of a drag: the slider moves in its 5% steps, and the glow with it. */
    tick(now) {
      if (!drag) return;
      const progress = Math.min(1, (now - drag.at) / drag.seconds);
      const strength = drag.from + (drag.to - drag.from) * progress;
      showStrength(Math.round(strength / APP.strengthStep) * APP.strengthStep);
      if (progress === 1) drag = null;
    },
  };
}
