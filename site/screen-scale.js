// How much a mock screen is scaled, for a box `width` px wide. Pure, so `node --test` can
// run it; screen.js (the hero) and cards.js (the moment cards) apply it.

/** The hero's screen is drawn at 1280 px wide (styles.css); the cards' at a 14" MacBook
    Pro's 1512 (cards.css). */
export const SCREEN_WIDTH = 1280;
/** The open panel on a fresh install (AppSettings.panelSize). */
const PANEL_WIDTH = 460;
/** On phones the whole screen would make the panel tiny, so the screen zooms in on the
    notch (the sides are cropped) until the open panel is this wide. */
const MIN_PANEL = 230;

/** The whole screen fitted to the box (never above 1:1), or, on narrow boxes, zoomed in
    so the panel is at least MIN_PANEL wide. With `zooms` false it always shows whole: a
    moment card whose words sit beside the screen (cards.css), on computers. */
export function screenScale(width, screenWidth = SCREEN_WIDTH, { zooms = true } = {}) {
  const whole = width / screenWidth;
  return Math.min(1, zooms ? Math.max(whole, MIN_PANEL / PANEL_WIDTH) : whole);
}

/** A screen shown closer, `shown` points across the box (the install demo, so its prompts
    can be read), never above 1:1. */
export function shownScale(width, shown) {
  return Math.min(1, width / shown);
}
