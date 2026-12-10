# Feature film

Date: 2026-12-09. Status: done (2026-12-10): the final render, from 1.0.2's look.

## Goal

The video for Ember's launch post on LinkedIn: a film of about 1 min 10 s that shows what
Ember does, told by a voice, with music underneath. It follows the "Coming soon" film
(docs/specs/launch-video.md), which showed one moment (the glow and hello). People have
seen that one, so this one answers "what does it actually do?" and ends on "Available now".

It is a separate film from the "Coming soon" one, not a re-cut: its own story, voice, sound
and source folder. It reuses that film's studio, MacBook, renderer and sound-maker.

## What the viewer sees and hears

Square, 2160 × 2160 (4K), 60 frames per second, 1:06.5. The moments are fitted to the
measured voice (timeline.js). The order is the landing page's features section (Glow,
Music, Shelf, Timer, Calendar), with Volume after Music and Keep awake last, as the finale
(the user's choice, 2026-12-10).

**Open: the studio (0:00–0:06.5).** The dark studio and space-black MacBook of the first
film, already open, seen whole and straight on, with no pointer on its screen; the camera
pushes in, one move from the first frame into the screen (slow at first, never pausing), and Ember's rose glow lights around the notch at 1.6 s with a bloom and
the swell, on the music's hit. Voice 01. No title.

**Into the screen.** The camera goes on into the screen until it fills the frame, keeping
100 of the frame's 1080 above the screen's top (the bezel and the lid's edge), so a
platform that trims or rounds the frame's edges never cuts the notch (Settings framed a
little wider, 820 points across; the panels 700; the volume strip close on the pill, 460); the moments play there, each the website's own card. The next
card fades in over the last in 0.3 s. Where the pointer goes to the notch it stops a little
left or right of its middle, never on the camera. Each moment has one short title, 58 px SF Pro
semibold, in the lower part of the frame over a soft shade, shown while its line is spoken.

| # | Moment | What happens | Voice | Title |
|---|---|---|---|---|
| 1 | Glow (6.5 s) | Settings → Glow (the redesigned window): blue, then white, then Ember rose again (the default, so the rose glow after it is not taken for white undone); the notch's glow, the page's glow and its controls follow each (Ember rose for white, as the app). | 07 | Make it yours. |
| 2 | Music (11 s) | The film's song comes into the wings (cover and equalizer, the glow in the cover's magenta); the pointer opens the panel on Music: cover, title, controls; it closes back to the wings. | 02 | Your music, in the notch. |
| 3 | Volume (18 s) | Close on the pill: the volume key (F12) is pressed three times; the strip grows below the wings, 56%, 63%, 69%, and goes 1.5 s after the last press. | 03 | Volume, right where you look. |
| 4 | Shelf (22.5 s) | The website's scene up to the drop, dressed differently so it is not the website's again: three made-up trip photos (Tram, Sunset, Tiles) in a "Lisbon trip" Finder window with its sidebar, selected, dragged to the notch, dropped on the Shelf tab, beside AirDrop and its receiving-mode button (Contacts Only, not clicked). | 04 | A shelf for your files. |
| 5 | Timer (30 s) | The panel opens on Music, the Timer tab, 25 minutes, Start; closed, the countdown takes the wings with its orange glow. | 05 | Timers at a glance. |
| 6 | Calendar (36 s) | The class's heads-up in the wings; the panel opens on Calendar; a reminder is ticked and moves to the end. | 06 | Your day, one hover away. |

**Keep awake: the close (0:42–0:57.5).**
1. On the screen, a video export window says "About 50 minutes left". The pointer opens
   the panel on Keep awake and sets 1 hour. Voice 08.
2. The camera pulls back to the whole MacBook and the lid closes as the voice says
   "Close the lid, walk away." (the first half of line 09). No sound from the lid; the
   music plays on. While it is shut the studio dims and a small title fades in:
   **50 minutes later**.
3. The lid opens as the voice says "When you're back, it's done." (line 09's second
   half), the screen wakes, the camera pushes back in. The export window
   says "Done"; the panel opens again on Keep awake's ring, about 9:48 left of the hour.
   Voice 09. Title: **Close the lid. Keep working.**

**End card (0:57.5–1:06.5).** A second after the camera is back in the screen, one fade
from the MacBook to the first film's end card: the
glowing E logo, "Ember", "A Dynamic Island for your MacBook", "Free · Available now" and
"getember.online" on a line of its own; no "Coming soon". Voice 10. A soft chime; the
music fades out; the film ends on black.

No moment for tabs in a sidebar (dropped by the user). No charger alert.

## The script (voice files)

Made by the user in ElevenLabs (Starter plan, so the audio may be used in a promo; the
licence covers audio made while the plan is paid). One voice and the same settings for
every line; one file per line, kept in `~/Documents/Ember Assets/LinkedIn/voice/`, not in
the repo.

| File | Line |
|---|---|
| `01-meet.mp3` | Meet Ember. It makes the notch on your MacBook useful. |
| `02-music.mp3` | Your music lives right in the notch. The cover, the controls, even the colour. |
| `03-volume.mp3` | Volume and brightness show up here too. |
| `04-shelf.mp3` | Drag a file to the notch to keep it close. Then drop it anywhere, or AirDrop it. |
| `05-timer.mp3` | Set a timer right from the notch. The countdown stays in sight. (Re-recorded 2026-12-10: the film shows three clicks, not two.) |
| `06-calendar.mp3` | Ember reminds you before your next meeting, and shows your whole day. |
| `07-glow.mp3` | Your notch, your colour. (Re-recorded 2026-12-10, once Glow came first.) |
| `08-awake-before.mp3` | Got something that takes a while? Keep your Mac awake. |
| `09-awake-after.mp3` | Close the lid, walk away. When you're back, it's done. (Cut at its pause, 1.9–2.3 s: its halves go with the lid closing and opening.) |
| `10-end.mp3` | Ember. Free, and available now at getember.online. |

Line 10 is typed for ElevenLabs as "get ember dot online" so it is read right; the caption
shows getember.online.

Recorded 2026-12-09. Speech lengths, without the silence at the ends (the film trims it):
01 3.5 s · 02 5.1 s · 03 2.3 s · 04 5.2 s · 05 4.0 s · 06 4.2 s · 07 1.8 s · 08 3.2 s ·
09 3.7 s · 10 4.6 s; 37.6 s in all. Each moment is fitted to its line: the line plus at
least a breath, and the moment's own action.

## Sound

- **Music:** the first film's Pixabay track ("Brand Branding Product Music", lnplusmusic,
  612872; Pixabay Content License, promotional use, no credit needed), from the first
  frame to the fade-out at the end, through the lid too, at one low level under
  everything: it never swells between lines (the user's choice, 2026-12-10). It starts at
  0:28.4 in the track, so the track's hit (0:30) lands on the glow, and fades out before
  the track ends.
- **Effects,** made by the first film's script from sine waves and noise (no licence): the
  glow's swell (at 0.35, quieter than the first film's 0.9: it stood out over the low
  music) and the end card's chime. The lid makes no sound.
- No pointer clicks or app sounds.
- **The song on screen is not the soundtrack:** the Music moment shows a real song, the
  user's choice (2026-12-10): "Attention" by Charlie Puth, as the app showed it in the
  user's screenshots (its cover sharp, its red glow `#EA3E43`). Its cover belongs to its
  owner: the file stays in the user's Ember Assets folder (`song-cover.png`), is copied in
  at render time and is never committed, as the website serves only blurred covers.

## Sound off

LinkedIn starts videos muted. The titles carry the story without sound. The full
narration goes in a caption file (`.srt`) uploaded with the post, written by a script from
the lines above and the film's timings, so it always matches the cut.

## Faithful to the app

The pill, glow, wings, panel, tabs, volume strip, Settings → Glow and Keep awake use the
app's default sizes, colours and timings, as the website's moment cards do; the middle's
moments are those cards' scenes and look, shortened for the film. The volume strip has no
website card yet; it is drawn from the app's own look (docs/specs/volume-brightness.md).
Like the first film, this film is a snapshot of Ember's look at launch: it is not a website
demo, so it is not re-rendered when the app's look changes.

## Out of scope

- The LinkedIn post's text (separately).
- Other formats (16:9, vertical); the source can render them later.
- Burned-in subtitles of the whole narration.
- A moment for tabs in a sidebar, the charger alert, or the hello (the first film's).

## Design

- `marketing/feature-film/`: the film's page, timeline and tests. Like the first film, one
  clock: `frameAt(t)` gives every value the picture needs at time `t`, and the whole film
  is numbers in `timeline.js` (moments, voice start times, titles, camera, the lid).
- The studio, MacBook and wallpaper come from `marketing/launch-video/` (imported, not
  copied). The middle's moments come from the website's moment cards (`site/*-scene.js`,
  `site/*-card.js`, `site/cards.css`): the film gives them its own shorter steps in the
  same step format.
- The cards animate on the browser's own clock (CSS transitions), not from `t`. Frames are
  made exact with Chrome's virtual time, so each frame is the same every render. This is
  proved first, on one card, before anything else is built; if it cannot be made exact,
  the moments are drawn the first film's way, from `t`, using the cards' step timings.
- The first film's renderer (`render.mjs`) and sound-maker (`sounds.mjs`) are shared, not
  copied: the renderer is told which film's page to open.
- ffmpeg joins the frames with the voice files (a line cut in two where `timeline.js`
  says), the music (at its one level, from times in `timeline.js`) and the effects into an H.264/AAC
  MP4, and writes the `.srt`.
- Output, not committed, in `~/Documents/Ember Assets/LinkedIn/`: `ember-features.mp4`,
  `ember-features.srt` and a thumbnail.
- Order of work: key stills (the glow, the Music moment, the lid in the dark, the end card)
  are shown to the user first; then the voice files are measured and the timeline fitted
  to them; then the full render.

## Key files
<!-- Kept current at every checkpoint: describes the feature AS BUILT. -->
- `marketing/feature-film/timeline.js`: the film as numbers: `AT` (the story's turns),
  `MOMENTS`, `VOICE` (each file, its start and measured length, its caption), `TITLES`,
  `MUSIC` (where the track starts, its level, its fade-out); `musicVolumeExpression()`
  (ffmpeg's level of the music over time), `musicLevelAt(t)` (read from that same text) and
  `captions()` (the `.srt`). Change timing here.
- `marketing/feature-film/film-clock.js`: replaces the page's clocks (Date,
  performance.now, requestAnimationFrame, timers) and holds every CSS animation at film
  time, so the website's cards play the same on every render.
- `marketing/feature-film/card-host.js`: brings a moment card from `site/index.html`
  (markup and icons) into the film page.
- `marketing/feature-film/index.html`, `film.css`, `film.js`: the film page: the launch
  film's studio and MacBook (fetched from its `index.html`), one `iframe` per moment on the
  MacBook's screen, the titles, the lid and the end card; `draw(t)` sets them all from
  `frameAt(t)`.
- `marketing/feature-film/card.html`, `card.css`, `card.js`: one website moment card, as
  big as the MacBook's screen (1512 × 982), played at a moment's second. Each card has its
  own page because the two films' class names (`.mac`, `.screen`, `.pill`) clash.
- `marketing/feature-film/moments.js`: each moment's card and steps (the website's,
  shortened or retimed to the voice, the pointer's stops on the notch moved beside its
  camera: `NOTCH_LEFT`, `NOTCH_RIGHT`), and the film's song (`FILM_SONG`, "Attention" by
  Charlie Puth, the user's choice; its cover `song-cover.png` copied in from the assets
  folder, never committed), shown in place of the website's songs (on the Timer card
  `card.js` also writes it into the card's markup).
- `marketing/feature-film/volume-strip.js`: the volume strip and the F12 key, added to the
  Music card for the Volume moment (the website has no volume card).
- `marketing/feature-film/trip-photos.js`: dresses the Shelf card for the film: the trip's
  photos (drawn in place of the card's file thumbnails, so the drag and the shelf show them
  too), their names, and the Finder window's title and sidebar (its look in `card.css`).
- `marketing/feature-film/mix.mjs`: the ffmpeg mix from the timeline: the music at its
  one level; each voice line from where it starts in its file, raised 4 dB (`VOICE_GAIN`);
  the glow and the chime. With frames, the MP4.
- `marketing/feature-film/make.sh <assets folder> <out.mp4> [--sound-only]`: sounds,
  captions, frames and mix in one go; `--sound-only` makes `<out>.m4a` to listen to first.
- Shared with the launch film: `marketing/launch-video/render.mjs` (`--film
  feature-film`) and `marketing/launch-video/sounds.mjs` (the glow and the chime).

## Gotchas
- The voice decides the timing: a moment is never shorter than its line plus a breath.
  Re-recording a line means re-measuring it and re-rendering.
- The film's song cover (`marketing/feature-film/song-cover.png`) is ignored by git: a
  record's artwork must not land in the public repo. `make.sh` copies it from the assets
  folder; for stills alone, copy it in by hand.
- The voice files are about 4 dB quieter than the track: the voice is raised ×1.6 and the
  music kept at 0.16 throughout (at first 0.6 between lines and 0.12 under them, which
  pumped). Measured: the music alone −28 dB, with the voice −18 to −19 dB; −17.1 LUFS in all.
- A line cut in two (09) is given twice in `VOICE`, the second with `from`; the mix takes
  the file once per line and fades a cut half in over 0.03 s so it starts clean.
- The film page's clock only goes forward: a still is made by playing each card from its
  moment's start up to it, so it matches the same frame in a full render.
- Nothing in `site/` changes for the film: what the film needs (its song, the volume strip,
  the glow's bloom, Keep awake's later jump) is set in `card.js` and `moments.js`. A change
  to a website card shows in the film at its next render: check its stills.
- The cards are stacked on the screen in film order, so each next card fades in over the
  last; in the other order the cross-fades are hard cuts.
- The picture takes about 10 s to render per film second at 4K (about 14 min in all, with
  the mix).
- The opening's bloom reaches past the app's 40 pt glow margin, so `card.css` widens the
  margin to 120 while the film lights the glow (`.film-glow`); without it the bloom is cut
  off in a box.

## Tests
- `node --test marketing/feature-film/tests/*.test.mjs` (20): the moments in order,
  each voice line inside its moment and no two overlapping, each title shown while its
  line plays, line 09's halves with the lid closing and opening, the music at one level
  throughout (through the lid too) and faded out before the track ends, the `.srt`
  matching the lines and times, the end on black, 60 fps; the mix's graph (each line cut
  and placed, the music in one piece, no lid sound, the end); the camera (no jumps,
  inside the screen between the push in and the pull back, with no more than `HEADROOM`
  above it), the opening glow, the cross-fades, the titles; the lid shut and the screen
  dark, the studio dimmed under "50 minutes later", the end card's fade; the opening push
  as one move (speeding up, then slowing, never pausing); the end card a second after the
  camera is back in the screen.
- The picture is checked by eye: stills first, then the user watches the MP4.

## Last updated
2026-12-09: designed with the user. Same day: the voice recorded (line 03 shortened by the
user), and the Shelf moment shows the new AirDrop receiving-mode button. 2026-12-10: the
clock proved exact; the timeline, thud, mix and captions built; the soundtrack made. Same
day: the moments reordered to the landing page's order (Keep awake last, Volume after
Music); the picture built with the website's cards in iframes; the first full render.
