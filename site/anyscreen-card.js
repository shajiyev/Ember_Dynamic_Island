// The Any screen card: its scene's steps (anyscreen-scene.js) applied to its screen, a
// monitor with the capsule in its menu bar. cards.js plays it; the look is in cards.css.
import { STEPS, TOTAL } from './anyscreen-scene.js';
import { macStage } from './mac-stage.js';

export function anyScreenCard(card) {
  const screen = macStage(card);
  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setState('rest');
    },
  };
  return { steps: STEPS, total: TOTAL, actions, mac: screen.mac };
}
