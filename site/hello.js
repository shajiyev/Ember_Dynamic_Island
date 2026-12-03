// The hero's hello: Ember's first-launch greeting (Ember/Onboarding/HelloView.swift). Pure,
// no DOM, so `node --test` can run it; site/demo.js plays it. Times are in docs/specs/
// landing-page.md ("The hero's hello").

// HelloPath.swift: "hello" in joined handwriting as one line of curves in a 100 × 40 box,
// y down. Where the line starts, then each curve's two control points and its end.
const START = [2, 33];
const CURVES = [
  // h
  [7, 31, 15, 25, 15, 14], [15, 1, 9, 1, 9, 7], [9, 15, 10, 24, 10, 32],
  [11, 25, 14, 20, 18, 20], [22, 20, 22, 25, 22, 29], [22, 33, 26, 33, 29, 29],
  // e
  [32, 26, 37, 23, 37, 20], [37, 17, 31, 17, 31, 23], [31, 29, 34, 32, 38, 32], [41, 32, 43, 29, 45, 26],
  // l
  [48, 21, 52, 13, 52, 7], [52, 1, 45, 1, 45, 7], [45, 15, 46, 26, 47, 30], [48, 33, 52, 32, 55, 27],
  // l
  [58, 21, 62, 13, 62, 7], [62, 1, 55, 1, 55, 7], [55, 15, 56, 26, 57, 30], [58, 33, 62, 32, 65, 27],
  // o, ending in a flourish
  [67, 23, 70, 20, 73, 20], [77, 20, 78, 25, 77, 28], [76, 32, 71, 33, 69, 30], [67, 27, 69, 21, 74, 21],
  [78, 21, 82, 22, 86, 20],
];

/** The line as SVG path data, in the app's 100 × 40 box. */
export function helloPath() {
  return `M${START.join(' ')} ` + CURVES.map((curve) => `C${curve.join(' ')}`).join(' ');
}

/** The loop, in seconds. `open` and `close` are from the loop's start; `writeDelay` and
    `welcome` from the panel opening, as in HelloView.play(). The app's Get Started button
    is left out: in a picture it would only invite a click that does nothing. */
export const LOOP = {
  open: 2.5,          // rest first
  writeDelay: 0.3,    // a moment for the panel to open
  writing: 2.5,       // HelloView.writingTime
  welcome: 2.5,       // "Welcome to Ember" fades in
  close: 9,           // after a pause to read it
  total: 9.45,        // the panel has closed; again from rest
};
