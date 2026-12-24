// The Clipboard card: its scene's steps (clipboard-scene.js) applied to its screen. cards.js
// plays it; the look is in cards.css.
import { KEYS, STEPS, TOTAL } from './clipboard-scene.js';
import { macStage } from './mac-stage.js';

/** Where the pointer starts: above the chat's corner, on the wallpaper. */
const START = [980, 192];

export function clipboardCard(card) {
  const screen = macStage(card);
  const { stage, mac } = screen;
  const chat = stage.querySelector('.chat');
  const field = chat.querySelector('.chat-field-text');
  const wanted = screen.find('clip-wanted');
  const keys = mac.querySelector('.mac-keys');
  const caps = [...keys.querySelectorAll('.mac-key')];

  function showText(text) {
    field.textContent = text;
    chat.classList.toggle('has-text', text !== '');
  }

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.move(START, 0);
      screen.setState('rest');
      showText('');
      chat.classList.remove('is-sent');
      wanted.classList.remove('is-hovered', 'is-copied');
      keys.classList.remove('is-shown', 'is-down');
    },
    keys(step) {
      const names = KEYS[step.keys];
      caps.forEach((cap, index) => {
        cap.textContent = names[index] ?? '';
        cap.hidden = index >= names.length;
      });
      keys.classList.toggle('is-wide', names.length === 1);
      keys.classList.toggle('is-shown', step.phase !== 'hidden');
      keys.classList.toggle('is-down', step.phase === 'down');
    },
    field(step) { showText(step.text); },
    hover(step) { wanted.classList.toggle('is-hovered', step.on); },
    copied() { wanted.classList.add('is-copied'); },
    send() {
      showText('');
      chat.classList.add('is-sent');
    },
  };

  return { steps: STEPS, total: TOTAL, actions, mac };
}
