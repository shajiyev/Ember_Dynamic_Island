// The launch film's own sounds (docs/specs/launch-video.md): the glow's swell and the chime
// under "Welcome to Ember", made from sine waves and noise, so they need no licence. Run as
// a script it writes glow.wav and chime.wav:  node marketing/launch-video/sounds.mjs <folder>
import { writeFile } from 'node:fs/promises';
import { join } from 'node:path';

export const RATE = 48000;
/** When the glow's light comes on inside glow.wav: make.sh places the file so it lands on
    the film's glow (timeline.js AT.glow), the music's hit. Before it, a rush of air rises. */
export const GLOW_HIT = 1.5;

/** High notes over the glow, each [hertz, loudness]: E6, B6, E7, B7. */
const SHIMMER = [[1318.5, 0.06], [1975.5, 0.05], [2637, 0.04], [3951, 0.025]];
/** The chime's partials on C6, a soft bell: [× the note, loudness, seconds to die away]. */
const BELL = [[1, 0.3, 1.6], [2, 0.12, 1], [2.76, 0.08, 0.7], [4.07, 0.04, 0.4], [0.5, 0.1, 1.2]];

const clamp = (x) => Math.min(Math.max(x, -1), 1);

/** 16-bit stereo WAV bytes from two channels of samples in -1…1. */
export function wav(left, right) {
  const bytes = Buffer.alloc(44 + left.length * 4);
  bytes.write('RIFF', 0);
  bytes.writeUInt32LE(36 + left.length * 4, 4);
  bytes.write('WAVEfmt ', 8);
  bytes.writeUInt32LE(16, 16);
  bytes.writeUInt16LE(1, 20);          // plain PCM
  bytes.writeUInt16LE(2, 22);          // stereo
  bytes.writeUInt32LE(RATE, 24);
  bytes.writeUInt32LE(RATE * 4, 28);
  bytes.writeUInt16LE(4, 32);
  bytes.writeUInt16LE(16, 34);
  bytes.write('data', 36);
  bytes.writeUInt32LE(left.length * 4, 40);
  for (let i = 0; i < left.length; i++) {
    bytes.writeInt16LE(Math.round(clamp(left[i]) * 32767), 44 + i * 4);
    bytes.writeInt16LE(Math.round(clamp(right[i]) * 32767), 46 + i * 4);
  }
  return bytes;
}

/** Makes `seconds` of stereo from `sample(t) → [left, right]`, faded out over its last
    0.3 s, its loudest sample scaled to `peak`. */
function make(seconds, peak, sample) {
  const length = Math.round(seconds * RATE);
  const left = new Float32Array(length);
  const right = new Float32Array(length);
  let most = 0;
  for (let i = 0; i < length; i++) {
    const t = i / RATE;
    const tail = Math.min(1, (seconds - t) / 0.3);
    const [l, r] = sample(t);
    left[i] = l * tail;
    right[i] = r * tail;
    most = Math.max(most, Math.abs(left[i]), Math.abs(right[i]));
  }
  for (let i = 0; i < length; i++) {
    left[i] *= peak / most;
    right[i] *= peak / most;
  }
  return [left, right];
}

export function glowSound() {
  let seed = 1;
  const noise = () => (seed = (seed * 1664525 + 1013904223) >>> 0) / 2 ** 31 - 1;
  let airLeft = 0;
  let airRight = 0;
  return make(4, 0.8, (t) => {
    const since = t - GLOW_HIT;
    if (since < 0) {
      // A soft rush of air rising into the hit, its filter opening as it rises.
      const rise = (t / GLOW_HIT) ** 3;
      const open = 0.01 + 0.2 * rise;
      airLeft += open * (noise() - airLeft);
      airRight += open * (noise() - airRight);
      return [1.2 * rise * airLeft, 1.2 * rise * airRight];
    }
    // A low thump falling from 90 to 45 Hz…
    const phase = 2 * Math.PI * (45 * since + 45 * 0.15 * (1 - Math.exp(-since / 0.15)));
    const thump = 0.8 * Math.sin(phase) * Math.exp(-since / 0.7) * Math.min(1, since / 0.005);
    // …under high notes, a little apart in each ear, that shimmer and fade.
    const swell = Math.min(1, since / 0.12) * Math.exp(-since / 1.1);
    let left = 0;
    let right = 0;
    for (const [hertz, loudness] of SHIMMER) {
      left += loudness * Math.sin(2 * Math.PI * (hertz - 1.5) * since);
      right += loudness * Math.sin(2 * Math.PI * (hertz + 1.5) * since);
    }
    return [thump + swell * left, thump + swell * right];
  });
}

export function chimeSound() {
  return make(3.5, 0.6, (t) => {
    const strike = Math.min(1, t / 0.004);
    let left = 0;
    let right = 0;
    for (const [times, loudness, decay] of BELL) {
      const hertz = 1046.5 * times;
      const fade = loudness * Math.exp(-t / decay);
      left += fade * Math.sin(2 * Math.PI * (hertz - 0.8) * t);
      right += fade * Math.sin(2 * Math.PI * (hertz + 0.8) * t);
    }
    return [strike * left, strike * right];
  });
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const folder = process.argv[2];
  await writeFile(join(folder, 'glow.wav'), wav(...glowSound()));
  await writeFile(join(folder, 'chime.wav'), wav(...chimeSound()));
  console.log(`glow.wav and chime.wav in ${folder}`);
}
