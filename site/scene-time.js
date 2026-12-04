// Moving through a scene by its timeline (cards.js): pure, tested in site/tests/.

/** How close to its end a drag can take a scene: the end itself would move on to the next
    card. */
export const LAST_MOMENT = 0.05;

/** The number of a scene's steps done by `seconds`: every step at or before it, steps at
    the same time together. */
export function stepsDone(steps, seconds) {
  let done = 0;
  while (done < steps.length && steps[done].at <= seconds) done += 1;
  return done;
}

/** The second a place along the timeline points at, `fraction` 0-1 of the way: from the
    start to just before the end. */
export function secondAt(fraction, total) {
  return Math.min(Math.max(fraction, 0) * total, total - LAST_MOMENT);
}
