#!/bin/sh
# Makes Ember's launch film (docs/specs/launch-video.md): every frame, the two sounds, then
# one MP4 with the music, for LinkedIn, and a thumbnail beside it: 2160 × 2160, 60 fps.
#   marketing/launch-video/make.sh <music.mp3> <out.mp4>
# Needs Google Chrome, Node and ffmpeg (brew install ffmpeg).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
music=$1
out=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The film's moments, from timeline.js, so the sound follows any change to the timing.
eval "$(cd "$here" && node --input-type=module -e "
import { AT, DURATION, FPS } from './timeline.js';
import { GLOW_HIT } from './sounds.mjs';
console.log([
  'duration=' + DURATION,
  'fps=' + FPS,
  'music_start=' + (30 - AT.glow).toFixed(2),       // the music's hit, at 0:30, on the glow
  'glow_at=' + Math.round((AT.glow - GLOW_HIT) * 1000),
  'chime_at=' + Math.round((AT.open + 2.5) * 1000), // with Welcome to Ember
  'lift_at=' + AT.open,                             // the music lifts for hello
  'end_at=' + AT.endCard,
  'end_fade=' + (DURATION - AT.endCard).toFixed(2), // out with the last fade to black
  'thumb_at=' + (AT.open + 3.4),                    // hello whole, Welcome to Ember in
].join('\n'));
")"

node "$here/render.mjs" "$work/frames"
node "$here/sounds.mjs" "$work"

# The music: in over 1.5 s (the track starts loud), a little louder for hello, out under
# the end card. The glow's swell lands on the hit; the chime on "Welcome to Ember".
ffmpeg -loglevel error -y \
  -framerate "$fps" -i "$work/frames/%04d.png" \
  -ss "$music_start" -t "$duration" -i "$music" \
  -i "$work/glow.wav" -i "$work/chime.wav" \
  -filter_complex "\
[1:a]aresample=48000,volume='0.8*(1+0.3*min(max((t-$lift_at)/1.5,0),1))':eval=frame,afade=t=in:d=1.5,afade=t=out:st=$end_at:d=$end_fade[music];\
[2:a]adelay=$glow_at|$glow_at,volume=0.9[glow];\
[3:a]adelay=$chime_at|$chime_at,volume=0.5[chime];\
[music][glow][chime]amix=inputs=3:normalize=0:duration=first,alimiter=limit=0.95[audio]" \
  -map 0:v -map "[audio]" \
  -c:v libx264 -preset slow -crf 15 -profile:v high -level 5.2 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart -t "$duration" "$out"

ffmpeg -loglevel error -y -ss "$thumb_at" -i "$out" -frames:v 1 "${out%.mp4}-thumbnail.png"
echo "Made $out"
