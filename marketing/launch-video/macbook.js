// Builds the film's MacBook parts that are easier made than written out
// (docs/specs/launch-video.md): the base's and the lid's rounded aluminium edges, lit by
// which way each part faces, and the keyboard. World units are the screen's points.

export const MAC = { width: 1560, depth: 1046, corner: 40, base: 48, lid: 22 };

const LIGHT = { x: -0.45, z: 0.89 };   // from the front left, as the studio light

/** Points around a rounded rectangle, clockwise on screen, corners as short straight steps. */
function roundedOutline(width, height, r, steps = 8) {
  const corners = [
    [width - r, height - r, 0], [r, height - r, 90], [r, r, 180], [width - r, r, 270],
  ];
  const points = [];
  for (const [cx, cy, from] of corners) {
    for (let i = 0; i <= steps; i++) {
      const a = ((from + (90 * i) / steps) * Math.PI) / 180;
      points.push([cx + r * Math.cos(a), cy + r * Math.sin(a)]);
    }
  }
  return points;
}

/** Aluminium: darker facing away from the light, brighter facing it. */
function shade(facing) {
  const lit = Math.max(0, facing);
  const c = Math.round(20 + 44 * lit);
  return `linear-gradient(rgb(255 255 255 / ${0.06 + 0.22 * lit}) 0 1.5px, rgb(${c} ${c} ${c + 3}) 3px, rgb(${c - 8} ${c - 8} ${c - 5}))`;
}

/** One strip of edge from (x0, y0) to (x1, y1) of an outline. */
function strip(x0, y0, x1, y1, height) {
  const el = document.createElement('div');
  el.className = 'edge';
  el.style.width = `${Math.hypot(x1 - x0, y1 - y0) + 0.6}px`;   // a hair long: no seams
  el.style.height = `${height}px`;
  el.style.left = `${x0}px`;
  el.style.top = `${y0}px`;
  return el;
}

/** The base's sides: standing down from the deck's outline (in the deck's x–z plane). */
export function buildBaseSides(parent) {
  const { width, depth, corner, base } = MAC;
  // The deck's outline seen from above: x across, z towards the viewer.
  const points = roundedOutline(width, depth, corner).reverse();
  points.forEach(([x0, z0], i) => {
    const [x1, z1] = points[(i + 1) % points.length];
    const el = strip(x0, 0, x1, 0, base);
    const angle = Math.atan2(-(z1 - z0), x1 - x0);
    el.style.transform = `translateZ(${z0}px) rotateY(${angle}rad)`;
    // Its outward normal is (−dz, dx); how much of it faces the light.
    const len = Math.hypot(x1 - x0, z1 - z0);
    el.style.background = shade((-(z1 - z0) * LIGHT.x + (x1 - x0) * LIGHT.z) / len);
    if (Math.abs(z0 - depth) < 0.5 && Math.abs(z1 - depth) < 0.5 && x0 < width / 2 && x1 > width / 2) {
      el.append(Object.assign(document.createElement('span'), { className: 'scoop' }));
    }
    parent.append(el);
  });
}

/** The lid's edge: standing back from its outline (in the lid's own x–y plane). */
export function buildLidEdges(parent) {
  const { width, depth, corner, lid } = MAC;
  const points = roundedOutline(width, depth, corner).reverse();
  points.forEach(([x0, y0], i) => {
    const [x1, y1] = points[(i + 1) % points.length];
    const el = strip(x0, y0, x1, y1, lid);
    el.style.transform = `rotateZ(${Math.atan2(y1 - y0, x1 - x0)}rad) rotateX(-90deg)`;
    parent.append(el);
  });
}

/** A US MacBook keyboard: each row's keys as [legend, width in keys, kind]. */
const ROWS = [
  [['esc', 1.5, 'word'], ...Array.from({ length: 12 }, () => ['', 1]), ['', 1, 'touch-id']],
  [['~\n`', 1, 'two'], ...'!1 @2 #3 $4 %5 ^6 &7 *8 (9 )0 _- +='.split(' ').map((k) => [`${k[0]}\n${k[1]}`, 1, 'two']), ['delete', 1.5, 'word right']],
  [['tab', 1.5, 'word'], ...'QWERTYUIOP'.split('').map((k) => [k, 1]), ['{\n[', 1, 'two'], ['}\n]', 1, 'two'], ['|\n\\', 1, 'two']],
  [['caps lock', 1.8, 'word'], ...'ASDFGHJKL'.split('').map((k) => [k, 1]), [':\n;', 1, 'two'], ['"\n\'', 1, 'two'], ['return', 1.8, 'word right']],
  [['shift', 2.3, 'word'], ...'ZXCVBNM'.split('').map((k) => [k, 1]), ['<\n,', 1, 'two'], ['>\n.', 1, 'two'], ['?\n/', 1, 'two'], ['shift', 2.3, 'word right']],
  [['fn', 1, 'word'], ['control', 1, 'word'], ['option', 1, 'word'], ['command', 1.3, 'word'], ['', 5.2], ['command', 1.3, 'word right'], ['option', 1, 'word right'], ['', 3, 'arrows']],
];

export function buildKeyboard(parent) {
  for (const row of ROWS) {
    const rowEl = document.createElement('div');
    rowEl.className = 'key-row';
    for (const [legend, width, kind = ''] of row) {
      const key = document.createElement('div');
      key.className = `key ${kind}`;
      key.style.flexGrow = width;
      if (kind === 'arrows') {
        key.innerHTML = '<i>◀</i><span><i>▲</i><i>▼</i></span><i>▶</i>';
      } else {
        key.textContent = legend;
      }
      rowEl.append(key);
    }
    parent.append(rowEl);
  }
}
