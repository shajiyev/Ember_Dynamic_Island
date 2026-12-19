// Mixes the feature film's sound (docs/specs/feature-film.md) from timeline.js: the music,
// low in the background throughout, one phrase of it played twice; the voice lines; the glow's swell and the chime. With
// frames it makes the MP4; without, the soundtrack alone.
//   node mix.mjs <music.mp3> <voice folder> <sounds folder> <out> [frames folder]
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { VOICE, AT, MUSIC, DURATION, FPS, musicVolumeExpression } from './timeline.js';
import { GLOW_HIT } from '../launch-video/sounds.mjs';

/** ffmpeg's inputs, in order: the music, the voice lines (a file once per line it gives),
    the two sounds, then the frames. */
export const INPUTS = { music: 0, voice: 1, glow: 1 + VOICE.length, chime: 2 + VOICE.length, frames: 3 + VOICE.length };

const ms = (seconds) => Math.round(seconds * 1000);
/** How long the music's two pieces overlap at the jump. */
const JOIN = 0.03;
/** The voice files come in about 4 dB quieter than the music: raised to sit over it. */
const VOICE_GAIN = 1.6;

export function mixGraph() {
  const { at, back } = MUSIC.repeat;
  const parts = [
    // The track up to the jump, then on from a phrase back, joined on the beat.
    `[${INPUTS.music}:a]asplit=2[track1][track2]`,
    `[track1]atrim=start=${MUSIC.from}:end=${at},asetpts=PTS-STARTPTS[piece1]`,
    // It starts as early as the crossfade is long, so the overlap blends the same beat twice.
    `[track2]atrim=start=${(at - back - JOIN).toFixed(3)},asetpts=PTS-STARTPTS[piece2]`,
    `[piece1][piece2]acrossfade=d=${JOIN}:c1=tri:c2=tri,atrim=0:${DURATION},aresample=48000,`
      + `volume='${musicVolumeExpression()}':eval=frame[music]`,
    // Each line from where it starts in its file (a cut half fades in, so it starts clean).
    ...VOICE.map(({ from = 0, length, at }, i) => `[${INPUTS.voice + i}:a]atrim=${from}:${(from + length).toFixed(2)},`
      + `asetpts=PTS-STARTPTS,${from ? 'afade=t=in:d=0.03,' : ''}`
      + `afade=t=out:st=${(length - 0.05).toFixed(2)}:d=0.05,aresample=48000,`
      + `adelay=${ms(at)}:all=1,volume=${VOICE_GAIN}[v${i}]`),
    // The glow's swell, quieter than the first film's (0.9): it stood out over the low music.
    `[${INPUTS.glow}:a]adelay=${ms(AT.glow - GLOW_HIT)}:all=1,volume=0.35[glow]`,
    `[${INPUTS.chime}:a]adelay=${ms(AT.chime)}:all=1,volume=0.5[chime]`,
    `[music]${VOICE.map((_, i) => `[v${i}]`).join('')}[glow][chime]`
      + `amix=inputs=${VOICE.length + 3}:normalize=0:duration=longest,apad,atrim=0:${DURATION},`
      + 'alimiter=limit=0.95[audio]',
  ];
  return parts.join(';');
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const [music, voices, sounds, out, frames] = process.argv.slice(2);
  const args = ['-loglevel', 'error', '-y', '-i', music,
    ...VOICE.flatMap((line) => ['-i', join(voices, line.file)]),
    '-i', join(sounds, 'glow.wav'), '-i', join(sounds, 'chime.wav')];
  if (frames) args.push('-framerate', String(FPS), '-i', join(frames, '%04d.png'));
  args.push('-filter_complex', mixGraph(), '-map', '[audio]');
  if (frames) {
    args.push('-map', `${INPUTS.frames}:v`, '-c:v', 'libx264', '-preset', 'slow', '-crf', '15',
      '-profile:v', 'high', '-level', '5.2', '-pix_fmt', 'yuv420p');
  }
  args.push('-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', '-t', String(DURATION), out);
  const run = spawnSync('ffmpeg', args, { stdio: 'inherit' });
  process.exit(run.status ?? 1);
}
