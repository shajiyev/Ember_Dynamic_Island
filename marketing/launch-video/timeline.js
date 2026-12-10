// The launch film's timeline (docs/specs/launch-video.md): everything on screen as plain
// numbers for any second `t`, so each frame is drawn exactly, and the same every time.
// Pure, no DOM, so `node --test` can run it; film.js draws what it returns.

export const FPS = 60;
export const DURATION = 21.5;

/** The storyboard's moments, in seconds. The glow is on the music's hit (spec, Sound). */
export const AT = {
  lidStart: 1.06, lidEnd: 2.84, wakeEnd: 3.9, atNotch: 6.4, glow: 6.9, open: 11, outro: 15, endCard: 16.7,
  soon: 18.5, fadeOut: 20.3,
};

/** The opening view: from above and to the right, so the lid's back shows, turning to
    straight on as the lid finishes opening. Degrees, applied to the MacBook. */
export const SIDE_VIEW = { yaw: -38, pitch: 24 };

const clamp01 = (x) => Math.min(Math.max(x, 0), 1);
const lerp = (a, b, x) => a + (b - a) * x;
/** How far `t` has come from `start` to `end`, 0–1. */
export const progress = (t, start, end) => clamp01((t - start) / (end - start));
export const easeInOut = (x) => (x < 0.5 ? 4 * x ** 3 : 1 - (-2 * x + 2) ** 3 / 2);
export const easeOut = (x) => 1 - (1 - x) ** 3;

/** SwiftUI's spring from 0 to 1, `seconds` after it starts. */
export function spring(seconds, { response, damping }) {
  if (seconds <= 0) return 0;
  const w = (2 * Math.PI) / response;
  if (damping >= 1) return 1 - Math.exp(-w * seconds) * (1 + w * seconds);
  const wd = w * Math.sqrt(1 - damping ** 2);
  return 1 - Math.exp(-damping * w * seconds)
    * (Math.cos(wd * seconds) + ((damping * w) / wd) * Math.sin(wd * seconds));
}

/** The panel opens with the app's spring at the default speed (PillTiming). */
export const OPEN_SPRING = { response: 0.38, damping: 0.8 };

/** Where the camera looks: from each key to the next, the zoom and the world point at the
    frame's middle. `inOut` moves are the push and the pull; `linear` ones a slow drift. */
export const CAMERA = [
  { at: 0, zoom: 0.47, x: 700, y: 1000 },                  // the closed MacBook, from the side
  { at: AT.wakeEnd, zoom: 0.56, x: 780, y: 660, ease: 'inOut' }, // tilting up as the lid opens
  { at: AT.atNotch, zoom: 3.6, x: 780, y: 64, ease: 'inOut' },    // the push into the notch
  { at: 8.4, zoom: 3.75, x: 780, y: 64, ease: 'linear' },        // resting there; the glow
  { at: 10.4, zoom: 0.68, x: 780, y: 330, ease: 'inOut' },       // back to the whole screen
  { at: AT.outro, zoom: 0.71, x: 780, y: 330, ease: 'linear' },
  { at: AT.endCard, zoom: 0.3, x: 780, y: 760, ease: 'inOut' }, // away, into the dark
  { at: DURATION, zoom: 0.3, x: 780, y: 760, ease: 'linear' },
];

/** The camera at `t`, from a list of keys like CAMERA (the feature film has its own). */
export function cameraAt(t, keys = CAMERA) {
  const next = keys.findIndex((key) => key.at > t);
  if (next <= 0) {
    const { zoom, x, y } = next === 0 ? keys[0] : keys.at(-1);
    return { zoom, x, y };
  }
  const from = keys[next - 1];
  const to = keys[next];
  const raw = progress(t, from.at, to.at);
  const way = to.ease === 'inOut' ? easeInOut(raw) : raw;
  // The zoom moves evenly in steps of ×, so a big push feels as steady as a small one.
  // Pushing in, the point it heads for glides evenly on screen to the frame's middle;
  // pulling out, the point it leaves glides evenly away (the same move, backwards).
  const zoom = from.zoom * (to.zoom / from.zoom) ** way;
  const glide = to.zoom >= from.zoom
    ? (a, b) => b - ((b - a) * from.zoom * (1 - way)) / zoom
    : (a, b) => a + ((b - a) * to.zoom * way) / zoom;
  return { zoom, x: glide(from.x, to.x), y: glide(from.y, to.y) };
}

export function frameAt(t) {
  const sinceGlow = t - AT.glow;
  const turn = 1 - easeInOut(progress(t, 0, AT.lidEnd));
  return {
    // Black over all: lifting at the start, and back at the very end.
    dark: Math.max(1 - easeOut(progress(t, 0, 0.8)), easeInOut(progress(t, AT.fadeOut, AT.fadeOut + 1))),
    turn: { yaw: SIDE_VIEW.yaw * turn + 0, pitch: SIDE_VIEW.pitch * turn + 0 }, // + 0: no −0
    lid: 1 - easeInOut(progress(t, AT.lidStart, AT.lidEnd)),
    sweep: progress(t, AT.lidStart, AT.lidEnd),          // light across the aluminium
    screen: easeOut(progress(t, AT.lidEnd, AT.wakeEnd)),
    camera: cameraAt(t),
    glow: easeOut(progress(t, AT.glow, AT.glow + 0.6)),  // the resting glow, 0 → the app's
    bloom: sinceGlow >= 0 ? Math.exp(-sinceGlow / 0.5) : 0, // extra light as it lights up
    panel: spring(t - AT.open, OPEN_SPRING),
    content: progress(t, AT.open + 0.1, AT.open + 0.4),
    write: easeInOut(progress(t, AT.open + 0.3, AT.open + 2.8)),
    welcome: easeOut(progress(t, AT.open + 2.5, AT.open + 3)),
    // One fade from the MacBook, pulling away, to the end card; late, so the pull is seen.
    endCard: easeInOut(progress(t, AT.outro + 0.5, AT.endCard)),
    // The logo and the words come in as the fade ends, not after it.
    logo: easeOut(progress(t, AT.endCard - 0.5, AT.endCard + 0.4)),
    words: [0, 1, 2].map((n) => easeOut(progress(t, AT.endCard - 0.2 + 0.15 * n, AT.endCard + 0.5 + 0.15 * n))),
    // The lines under Ember give way to Coming soon.
    soon: easeInOut(progress(t, AT.soon, AT.soon + 0.6)),
  };
}
