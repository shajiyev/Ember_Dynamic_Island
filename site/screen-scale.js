// How much the hero's mock screen is scaled, for a screen box `width` px wide. Pure, so
// `node --test` can run it; screen.js applies it.

/** The screen is drawn at 1280 px wide (styles.css). */
export const SCREEN_WIDTH = 1280;
/** The welcome panel on a fresh install (AppSettings.panelSize). */
const PANEL_WIDTH = 502;
/** On phones the whole strip would make the panel tiny, so the screen zooms in on the notch
    (the sides are cropped) until the open panel is this wide. */
const MIN_PANEL = 230;

/** The whole 1280 px strip fitted to the box (never above 1:1), or, on narrow boxes, zoomed
    in so the panel is at least MIN_PANEL wide. */
export function screenScale(width) {
  return Math.min(1, Math.max(width / SCREEN_WIDTH, MIN_PANEL / PANEL_WIDTH));
}
