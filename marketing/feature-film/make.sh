#!/bin/sh
# Makes Ember's feature film (docs/specs/feature-film.md): every frame, the sounds, the
# mix, the caption file and a thumbnail: 2160 × 2160, 60 fps.
#   marketing/feature-film/make.sh <assets folder> <out.mp4> [--sound-only]
# <assets folder> (the user's Ember Assets/LinkedIn/Film sources) holds the music
# (lnplusmusic-brand-branding-product-music-612872.mp3), voice/01-meet.mp3 … voice/11-anyscreen.mp3 and song-cover.png (the Music moment's cover, a
# record's artwork: copied in for the frames, never committed). --sound-only makes <out>.m4a, the soundtrack
# alone, to listen to before any frame is drawn.
# Needs Google Chrome, Node and ffmpeg (brew install ffmpeg).
set -eu
here=$(cd "$(dirname "$0")" && pwd)
assets=$1
out=$2
music="$assets/lnplusmusic-brand-branding-product-music-612872.mp3"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

node "$here/../launch-video/sounds.mjs" "$work"
(cd "$here" && node --input-type=module -e "import { captions } from './timeline.js'; process.stdout.write(captions());") > "${out%.*}.srt"

cp "$assets/song-cover.png" "$here/song-cover.png"

if [ "${3:-}" = "--sound-only" ]; then
  node "$here/mix.mjs" "$music" "$assets/voice" "$work" "${out%.*}.m4a"
  echo "Made ${out%.*}.m4a and ${out%.*}.srt"
  exit 0
fi

node "$here/../launch-video/render.mjs" "$work/frames" --film feature-film
node "$here/mix.mjs" "$music" "$assets/voice" "$work" "$out" "$work/frames"
# The thumbnail: the Music panel open on the film's song, its title in.
ffmpeg -loglevel error -y -ss 15 -i "$out" -frames:v 1 "${out%.mp4}-thumbnail.png"
echo "Made $out, ${out%.*}.srt and the thumbnail"
