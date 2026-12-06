// The File shelf card: its scene's steps (shelf-scene.js) applied to its screen. cards.js
// plays it; the look is in cards.css.
import { STEPS, TOTAL } from './shelf-scene.js';
import { macStage } from './mac-stage.js';

export function shelfCard(card) {
  const screen = macStage(card);
  const { stage, pill } = screen;
  const finder = stage.querySelector('.finder');
  const band = stage.querySelector('.finder-band');
  const carried = stage.querySelector('.mac-carried');
  const shelf = pill.querySelector('.shelf');
  const draft = stage.querySelector('.mail');
  const menubar = stage.querySelector('.menubar');

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setState('rest');
      finder.querySelectorAll('.is-selected').forEach((file) => file.classList.remove('is-selected'));
      band.classList.remove('is-drawing', 'is-shown');
      carried.dataset.carrying = '';
      shelf.classList.remove('has-files', 'is-lit');
      shelf.querySelectorAll('.is-hovered').forEach((item) => item.classList.remove('is-hovered'));
      draft.classList.remove('has-attachment');
      finder.classList.remove('is-closed');
      draft.classList.add('is-closed');
      menubar.dataset.front = 'finder';
    },
    // Finder closed from its red button; then a new Mail message opens.
    // Mail's menus come with its message.
    window(step) {
      (step.window === 'finder' ? finder : draft).classList.toggle('is-closed', !step.open);
      if (step.window === 'mail' && step.open) menubar.dataset.front = 'mail';
    },
    // A selection box from where the pointer is, growing with it as it moves.
    band(step) {
      band.style.setProperty('--draw', `${step.seconds ?? 0}s`);
      band.classList.toggle('is-shown', step.on);
      requestAnimationFrame(() => band.classList.toggle('is-drawing', step.on));
    },
    select(step) { finder.querySelector(`[data-file="${step.file}"]`).classList.add('is-selected'); },
    move(step) {
      carried.dataset.carrying = step.carrying ?? '';
      screen.move(step.to, step.seconds, step.linear);
    },
    target(step) { shelf.classList.toggle('is-lit', step.on); },
    drop() {
      carried.dataset.carrying = '';
      shelf.classList.add('has-files');   // the files stay selected in Finder, as they do
    },
    hover(step) { shelf.querySelector(`[data-item="${step.item}"]`).classList.toggle('is-hovered', step.on); },
    attach() {
      carried.dataset.carrying = '';
      draft.classList.add('has-attachment');
    },
  };

  return { steps: STEPS, total: TOTAL, actions, mac: screen.mac };
}
