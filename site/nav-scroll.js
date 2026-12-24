// When the top bar hides on phones: scrolling down hides it, scrolling up brings it back.
// Pure, no DOM, so `node --test` can run it; nav.js feeds it the page's scrolling.

const BAR = 76;    // the bar's height: this close to the top it always shows
const NUDGE = 8;   // how far a scroll must go one way to count, so a resting thumb doesn't

/** The bar on a page that has not moved yet. `turn` is where the page last turned round:
    each scroll is measured from there, so a slow one counts as much as a fast one. */
export const atRest = (y) => ({ hidden: false, turn: y });

/** The bar once the page is at `y`, of the `end` it can scroll to. An iPhone's page bounces
    past both ends and back; that is not the visitor scrolling, so it is left out. */
export function scrolled({ hidden, turn }, y, end) {
  y = Math.max(0, Math.min(y, end));
  if (y <= BAR) return atRest(y);
  turn = hidden ? Math.max(turn, y) : Math.min(turn, y);
  return Math.abs(y - turn) < NUDGE ? { hidden, turn } : { hidden: !hidden, turn: y };
}
