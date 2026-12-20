# Launch video

Date: 2026-12-06. Status: built and approved by the user (2026-12-06).

## Goal

A short, Apple-style film announcing that Ember is coming, posted on Ember's LinkedIn
page (and usable anywhere else later). Not a feature tour: one moment, done beautifully. A MacBook
opens, the camera finds the notch, Ember's glow lights it, and Ember says hello, as it
does on first launch.

## What the viewer sees

Square, 2160 × 2160 (4K), 60 frames per second, 21.5 seconds. All animated (no screen
recordings), in a dark studio of black, grey and white. No words on screen except the
app's own "hello" / "Welcome to Ember" and the end card. Type is SF Pro, as on Apple's
films.

| Time | Picture | Sound |
|---|---|---|
| 0–0.8 s | Fade up on a closed space-black MacBook Pro, seen from above and to the right: the lid's back, with its logo. | Music fades in |
| 1.06–2.84 s | The lid opens; a band of light slides across the aluminium; the camera turns to straight on as the lid finishes. | |
| 2.84–3.9 s | The screen wakes to the wallpaper. | |
| 3.9–6.4 s | The camera pushes into the notch. | The music's quiet break |
| 6.4–6.9 s | It rests on the dark notch for half a second. | A rush of air rises |
| 6.9 s | The glow lights around the pill, in Ember rose, with a brief bloom. | The music's hit, a thump and a shimmer |
| 8.4–10.4 s | The camera pulls back to the whole screen. | |
| 11 s | The panel opens out of the notch; "hello" is written (from 11.3 s). | The music lifts |
| 13.5 s | "Welcome to Ember" fades in under it (2.5 s after the panel opens, as in the app). | A soft chime |
| 15–16.7 s | The camera pulls far away while the end card fades in over the MacBook, in one fade. | The music fades out from 16.7 s |
| 16.2–17.5 s | End card: the glowing E logo, "Ember", "A Dynamic Island for your MacBook", "Free · getember.online". | |
| 18.5–19.1 s | The two lines blur away; "Coming soon" rises into their place. | |
| 20.3–21.3 s | Everything fades to black; the film ends on black. | |

The camera ends each move straight on to the MacBook; only the opening shot is from the
side, to show the lid's back.

**The MacBook.** A 14" MacBook Pro in space black, after Apple's product photo (shared by
the user): rounded aluminium edges with thickness, lit by the way they face; a keyboard
with legends, Touch ID and arrows; speaker grilles; the trackpad; the hinge; the camera
in the notch; the Apple logo on the lid's back. **The logo is the system font's own
character (U+F8FF), drawn by macOS**, not a drawing of ours; using it was the user's
decision, made knowing that Apple's trademark rules restrict its use in others' adverts
(docs/decisions.md).

**The wallpaper and studio.** The film's own wallpaper, in the style of macOS 26's dark
wallpapers but not a copy of any: black above, two glassy grey folds below whose edges
catch a white light. The menu bar is transparent, as on macOS 26. Behind the MacBook,
the same wallpaper, blurred, on a softly lit graphite wall, and a dark floor with the
MacBook's shadow. Black, grey and white only, so Ember's rose glow and the hello are the
only colours.

## Faithful to the app

The notch, pill, glow, panel and the hello use the app's default sizes, colours and
timings, read from the code, as the website's demos do: Ember rose `#D9776B`, the hello
path (`Ember/Onboarding/HelloPath.swift`, already ported to `site/hello.js`) and its
timing (`HelloView`: the panel opens, 0.3 s, 2.5 s of writing, then "Welcome to Ember").
The end card uses the logo (`assets/Ember_logo.svg`). The MacBook, the wallpaper and the
camera moves are the film's own.

The video is a snapshot of Ember 1.0's look. It is not a website demo, so it is not
re-rendered when the app's look changes.

## Sound

- **Music:** "Brand Branding Product Music" by lnplusmusic on Pixabay (track 612872,
  Pixabay Content License: free for promotional use, no credit needed), kept next to the
  video, not in the repo. 1 min 36 s, rhythmic and loud from the start, except for a
  near-silent break from 0:27.4 that ends in a strong hit at exactly 0:30.0. The film
  starts it at **0:30 minus the glow's time** (0:23.1), so the break falls on the push into
  the notch and **the hit lands as the glow lights**. It fades in over 1.5 s, lifts by 30%
  as the panel opens, and fades out from the end card to the last black.
- **Glow swell and chime:** made by a script from sine waves and noise, so they carry no
  licence.
- LinkedIn plays videos muted until tapped, so the film must work silent.

## Out of scope

- The LinkedIn post's text (next, separately).
- A version for after the launch (without "Coming soon"): change the end card and re-render.
- Other formats (16:9, vertical); the source can render them later.
- Voice-over, captions, feature-by-feature demos.

## Design

- `marketing/launch-video/`: a page that draws the film for any time `t` from one clock
  (no CSS transitions that run on their own), so every frame is exact and repeatable.
  It imports the website's hello path instead of copying it.
- A Node script drives headless Chrome frame by frame through Chrome's debugging
  connection (no npm packages) and saves the frames.
- ffmpeg (installed on the Mac with Homebrew, not part of the project) joins the frames
  and mixes the music and sounds into an H.264/AAC MP4.
- Output, not committed: `~/Documents/Ember Assets/LinkedIn/Launch film/ember-launch.mp4` and
  a thumbnail still. Frames and sound files are written to a temporary folder.
- Key stills (lid half open, the glow, "hello" mid-write, the end card) are shown to the
  user before the full render.

## Key files
<!-- Kept current at every checkpoint: describes the feature AS BUILT. -->
- `marketing/launch-video/timeline.js`: the whole film as numbers. `AT` holds the story's
  moments, `CAMERA` the camera's keys, `SIDE_VIEW` the opening angle, `FPS` and
  `DURATION`; `frameAt(t)` gives every value the picture needs at a time. Change timing here.
- `marketing/launch-video/index.html` + `film.css`: the scene. The wallpaper (an inline
  SVG symbol, used on the screen and as the studio wall), the MacBook, the pill with its
  glow and the panel, the hello and "Welcome to Ember", and the end card with "Coming soon".
- `marketing/launch-video/macbook.js`: builds the MacBook's rounded edges (lit by facing)
  and its keyboard.
- `marketing/launch-video/film.js`: draws `frameAt(t)` onto the scene. With `?t=8.3` it
  shows one moment; without it, it plays the film on a loop (no sound).
- `marketing/launch-video/render.mjs`: opens the page in headless Chrome and saves every
  frame as a PNG at 2160 × 2160 (`--at 8.3` saves one still). Node 24, no packages.
- `marketing/launch-video/sounds.mjs`: the glow's swell and the chime, written as WAVs.
- `marketing/launch-video/make.sh <music.mp3> <out.mp4>`: frames, sounds and music into
  one MP4 (H.264, AAC) and a thumbnail. Reads its sound times from `timeline.js`. Needs
  Chrome, Node and ffmpeg (`brew install ffmpeg`). About 35 minutes at 4K, 60 fps.
- Output, not committed: `~/Documents/Ember Assets/LinkedIn/Launch film/ember-launch.mp4` and
  its thumbnails. The music is in `~/Documents/Ember Assets/LinkedIn/Film sources/`.

## Gotchas
- The hello path is imported from `site/hello.js`, so the page must be served from the
  repo root (render.mjs does this itself; for a browser preview, run a local server there).
- The glow must stay on the music's hit: make.sh starts the music at `30 − AT.glow`.
  Moving `AT.glow` moves the music with it; a different track needs a new start time.
- The camera is a 2D zoom on top of the 3D MacBook. Zoom moves in equal ratios; pushing
  in, the point it heads for glides evenly to the frame's middle (pulling out, the point
  it leaves glides away), so a push never whips across the screen in its middle.
- The lens is long (perspective 7000px) with the eye well above the MacBook: a short lens
  made the base look huge; a low eye hid the keyboard.
- The Apple logo is a font character: it only shows on a Mac (macOS fonts). Rendering
  elsewhere would show a blank box.
- render.mjs must wait for Chrome to exit before deleting its profile folder, or the
  delete fails.

## Tests
- `node --test marketing/launch-video/tests/*.test.mjs` (18): the timeline (the opening's
  speed and angle, the rest at the notch, the glow on 6.9 s, camera framing and no jumps on
  screen, the panel's spring, hello, the one-fade ending, Coming soon, the end on black,
  60 fps) and the sounds (the WAV format, the glow's shape, the chime's decay).
- The picture is checked by eye: render stills with `render.mjs --at`, and the user
  watches the MP4.

## Last updated
2026-12-06: built and approved: 4K, 60 fps, 21.5 s, with "Coming soon".
