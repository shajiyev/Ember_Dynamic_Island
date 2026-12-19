import { test } from 'node:test';
import assert from 'node:assert/strict';
import { FPS, DURATION, AT, MOMENTS, VOICE, TITLES, MUSIC, musicLevelAt, musicVolumeExpression, captions, trackTimeAt }
  from '../timeline.js';

const lineEnd = (line) => line.at + line.length;
const SPOKEN_IN = ['open', 'glow', 'music', 'volume', 'shelf', 'timer', 'calendar', 'anyscreen', 'awake', 'awake', 'awake', 'end'];

test('60 fps and about a minute and twenty seconds', () => {
  assert.equal(FPS, 60);
  assert.ok(DURATION >= 73 && DURATION <= 82);
});

test('the moments follow one another, from the start to the end, in the landing page\'s order', () => {
  assert.deepEqual(MOMENTS.map((moment) => moment.name),
    ['open', 'glow', 'music', 'volume', 'shelf', 'timer', 'calendar', 'anyscreen', 'awake', 'end']);
  assert.equal(MOMENTS[0].from, 0);
  MOMENTS.slice(1).forEach((moment, i) => assert.equal(moment.from, MOMENTS[i].to));
  assert.equal(MOMENTS.at(-1).to, DURATION);
});

test('each voice line is spoken inside its moment, with a breath around it, never over another', () => {
  assert.equal(VOICE.length, 12);
  VOICE.forEach((line, i) => {
    const moment = MOMENTS.find((m) => m.name === SPOKEN_IN[i]);
    assert.ok(line.at >= moment.from + 0.3, `${line.file} starts too soon`);
    assert.ok(lineEnd(line) <= moment.to - 0.3, `${line.file} runs into the next moment`);
    if (i > 0) assert.ok(line.at >= lineEnd(VOICE[i - 1]) + 0.5, `${line.file} follows too closely`);
  });
});

test('Keep awake: one line before the pull back; line 09 split, its halves as the lid closes and as it opens', () => {
  assert.ok(lineEnd(VOICE[8]) <= AT.pullBack[0]);
  const [closing, opening] = [VOICE[9], VOICE[10]];
  assert.equal(closing.file, '09-awake-after.mp3');
  assert.equal(opening.file, '09-awake-after.mp3');
  assert.ok(Math.abs(closing.at - AT.lidClose[0]) <= 0.3, 'the first half as the lid starts to close');
  assert.ok(opening.at >= AT.lidOpen[0] && opening.at <= AT.lidOpen[0] + 0.3, 'the second as it opens');
  assert.ok(opening.from >= (closing.from ?? 0) + closing.length, 'the halves do not overlap in the file');
  VOICE.forEach((line) => assert.ok(line.at < AT.shut[0] || line.at >= AT.shut[1], `${line.text} starts while shut`));
});

test('each title is on screen for the whole of its line; titles never overlap', () => {
  for (const title of TITLES.filter((t) => t.line)) {
    const line = VOICE.find((l) => l.file === title.line);
    assert.ok(title.from <= line.at && title.to >= lineEnd(line), title.text);
  }
  TITLES.slice(1).forEach((title, i) => assert.ok(title.from >= TITLES[i].to, title.text));
  const later = TITLES.find((t) => t.text === '50 minutes later');
  assert.ok(later.from > AT.shut[0] && later.to < AT.shut[1]);
});

test('Any screen: its title is on screen while line 11 is spoken', () => {
  const title = TITLES.find((t) => t.text === 'Any Mac, any screen.');
  const moment = MOMENTS.find((m) => m.name === 'anyscreen');
  assert.equal(title.line, '11-anyscreen.mp3');
  assert.ok(title.from >= moment.from && title.to <= moment.to);
});

test('the music: its hit on the glow, playing on through the lid, ending before the track does', () => {
  assert.ok(Math.abs(MUSIC.from + AT.glow - 30) < 1e-9);
  assert.ok(trackTimeAt(MUSIC.fadeOut[1]) <= MUSIC.length);
});

test('the music jumps back 16 bars, on a downbeat', () => {
  assert.ok(Math.abs(MUSIC.repeat.back / MUSIC.bar - 16) < 1e-6);
  const barsAfterHit = (MUSIC.repeat.at - MUSIC.downbeat) / MUSIC.bar;
  assert.ok(Math.abs(barsAfterHit - Math.round(barsAfterHit)) < 0.01, 'a whole number of bars after the hit');
});

test('the track plays straight up to the jump, then on from a phrase back, and fades before its own end', () => {
  const jump = MUSIC.repeat.at - MUSIC.from;   // the film's second of the jump
  assert.ok(Math.abs(trackTimeAt(jump - 1) - (MUSIC.repeat.at - 1)) < 1e-9);
  assert.ok(Math.abs(trackTimeAt(jump + 1) - (MUSIC.repeat.at - MUSIC.repeat.back + 1)) < 1e-9);
  assert.ok(trackTimeAt(MUSIC.fadeOut[1]) <= 90, 'before the track starts fading by itself');
});

test('the music stays at one low level under everything, then fades out at the end', () => {
  for (const t of [0.5, VOICE[1].at + 1, lineEnd(VOICE[0]) + 0.6, AT.lidClose[1], AT.shut[0] + 1, AT.lidOpen[1]]) {
    assert.equal(musicLevelAt(t), MUSIC.level, `at ${t}`);
  }
  assert.ok(MUSIC.level < 0.3, 'in the background');
  assert.equal(musicLevelAt(DURATION), 0);
});

test('ffmpeg is given the same level as musicLevelAt, in its own words', () => {
  assert.match(musicVolumeExpression(), /^[\d.t()+\-*/,a-z ]+$/);   // only numbers, t and ffmpeg's functions
});

test('captions: one numbered cue per line, at its times, with the web address written out', () => {
  const srt = captions();
  assert.ok(srt.startsWith(`1\n00:00:0${VOICE[0].at.toFixed(3).replace('.', ',')} --> `));
  assert.equal(srt.trim().split('\n\n').length, 12);
  assert.ok(srt.includes('Close the lid, walk away.\n'));
  assert.ok(srt.includes("When you're back, it's done.\n"));
  assert.ok(srt.includes('Meet Ember. It adds a Dynamic Island to your Mac.'));
  assert.ok(!srt.includes('MacBook'));
  assert.ok(srt.includes('No notch? Ember draws its own island, on any Mac and any screen.'));
  assert.ok(srt.includes('available now at getember.online.'));
  assert.ok(srt.trimEnd().endsWith('Ember. Free, and available now at getember.online.'));
});

// ---- The picture (Part 2) ----
import { HEADROOM, CAMERA, frameAt, SCREEN } from '../timeline.js';

const step = 1 / 60;
const seconds = (from, to) => Array.from({ length: Math.round((to - from) / step) }, (_, i) => from + i * step);

test('the camera never jumps: from one frame to the next it moves a little', () => {
  let last = frameAt(0).camera;
  for (const t of seconds(step, DURATION)) {
    const { zoom, x, y } = frameAt(t).camera;
    assert.ok(Math.abs(Math.log(zoom / last.zoom)) < 0.05, `zoom at ${t.toFixed(2)}`);
    assert.ok(Math.hypot((x - last.x) * zoom, (y - last.y) * zoom) < 30, `glide at ${t.toFixed(2)}`);
    last = { zoom, x, y };
  }
});

test('inside the screen, the frame shows the screen and, above it, only HEADROOM of the bezel', () => {
  const away = MOMENTS.find((m) => m.name === 'anyscreen');
  for (const t of [...seconds(AT.intoScreen[1], away.from), ...seconds(away.to, AT.pullBack[0])]) {
    const { zoom, x, y } = frameAt(t).camera;
    const half = 540 / zoom;
    assert.ok(y - half >= SCREEN.top - HEADROOM / zoom - 0.01 && x - half >= SCREEN.left && x + half <= SCREEN.left + SCREEN.width
      && y + half <= SCREEN.top + SCREEN.height, `at ${t.toFixed(2)}`);
  }
});

test('the opening: black lifts, the glow lights at AT.glow with a bloom, then hands back to the card', () => {
  assert.equal(frameAt(0).dark, 1);
  assert.equal(frameAt(1).dark, 0);
  assert.equal(frameAt(AT.glow - 0.01).glow.strength, 0);
  assert.ok(frameAt(AT.glow + 0.1).glow.bloom > 0.5);
  assert.ok(frameAt(AT.glow + 1).glow.strength > 0.99);
  assert.equal(frameAt(MOMENTS[1].from + 0.1).glow, null);
});

test('one card plays at a time, the next fading in over the last for 0.3 s', () => {
  const at = (t) => frameAt(t).shots.map((shot) => `${shot.moment}@${shot.opacity.toFixed(2)}`);
  assert.deepEqual(at(3), ['open@1.00']);
  assert.deepEqual(at(MOMENTS[1].from + 0.15), ['open@1.00', 'glow@0.50']);
  assert.deepEqual(at(MOMENTS[1].from + 0.4), ['glow@1.00']);
  const shot = frameAt(MOMENTS[1].from + 2).shots[0];
  assert.ok(Math.abs(shot.seconds - 2) < 1e-9);
});

test('through Any screen the MacBook keeps Calendar\'s card; Keep awake\'s fades in after it', () => {
  const moment = MOMENTS.find((m) => m.name === 'anyscreen');
  assert.deepEqual(frameAt(moment.from + 3).shots.map((s) => s.moment), ['calendar']);
  assert.deepEqual(frameAt(moment.to + 0.15).shots.map((s) => s.moment), ['calendar', 'awake']);
});

test('a title fades and rises in over 0.4 s, holds, and fades out over 0.3 s', () => {
  const [first] = TITLES;
  const title = (t) => frameAt(t).title;
  assert.equal(title(first.from - 0.1), null);
  assert.equal(title(first.from + 0.2).text, first.text);
  assert.ok(title(first.from + 0.2).opacity > 0 && title(first.from + 0.2).opacity < 1);
  assert.equal(title(first.from + 1).opacity, 1);
  assert.equal(title(first.from + 1).rise, 0);
  assert.ok(title(first.to - 0.1).opacity < 1);
  assert.equal(title(first.to + 0.01), null);
});

test('Keep awake: the lid closes, stays shut, then opens', () => {
  assert.equal(frameAt(AT.lidClose[0] - 0.1).lid, 0);
  assert.equal(frameAt(AT.lidClose[1]).lid, 1);
  for (const t of seconds(AT.shut[0], AT.shut[1])) assert.equal(frameAt(t).lid, 1, `at ${t}`);
  assert.equal(frameAt(AT.lidOpen[1]).lid, 0);
  assert.equal(frameAt(AT.shut[0] + 1).screenOff, 1);
  assert.equal(frameAt(AT.pushIn[1]).screenOff, 0);
});

test('while the lid is shut the studio dims and "50 minutes later" shows, quietly, over it', () => {
  const t = (AT.shut[0] + AT.shut[1]) / 2;
  assert.ok(frameAt(t).dark >= 0.5 && frameAt(t).dark < 1);
  assert.equal(frameAt(t).title.text, '50 minutes later');
  assert.equal(frameAt(t).title.quiet, true);
  assert.equal(frameAt(AT.pushIn[1]).dark, 0);
});

test('the end card fades in over the MacBook, its lines after it, and the film ends on black', () => {
  assert.equal(frameAt(AT.endCard - 0.1).endCard, 0);
  assert.equal(frameAt(AT.endCard + 1.5).endCard, 1);
  assert.deepEqual(frameAt(AT.endCard + 3).words, [1, 1, 1, 1]);
  assert.equal(frameAt(DURATION).dark, 1);
});

test('the opening push is one move: it speeds up, then slows into the screen, never pausing between', () => {
  const zooms = seconds(0, AT.intoScreen[1]).map((t) => Math.log(frameAt(t).camera.zoom));
  const speeds = zooms.slice(1).map((z, i) => z - zooms[i]);
  const fastest = speeds.indexOf(Math.max(...speeds));
  speeds.slice(1, fastest).forEach((s, i) => assert.ok(s >= speeds[i] - 1e-9, `slowed at ${(i * step).toFixed(2)} s`));
  speeds.slice(fastest + 1).forEach((s, i) => assert.ok(s <= speeds[fastest + i] + 1e-9, `sped up at ${((fastest + i) * step).toFixed(2)} s`));
});

test('the end card comes about a second after the camera is back in the screen', () => {
  assert.ok(AT.endCard - AT.pushIn[1] <= 1);
  assert.ok(AT.endCard - AT.pushIn[1] >= 0.5);
});

// ---- The 1.1 cut: Any screen on a monitor beside the MacBook ----
import { MONITOR, MONITOR_FLOOR, STUDIO_VIEW } from '../timeline.js';

test('the monitor stands left of the MacBook, out of frame in the wide MacBook shots', () => {
  assert.ok(MONITOR.left + MONITOR.width < SCREEN.left);
  for (const t of [0, AT.pullBack[1], AT.shut[0] + 1]) {
    const { zoom, x } = frameAt(t).camera;
    assert.deepEqual(frameAt(0).camera, STUDIO_VIEW);
    assert.ok(MONITOR.left + MONITOR.width * 1.05 < x - 540 / zoom, `the monitor shows at ${t}`);
  }
});

test('Any screen: the camera holds the whole monitor, stand and all, while line 11 is spoken', () => {
  const line = VOICE.find((l) => l.file === '11-anyscreen.mp3');
  const bezel = 17;
  for (const t of seconds(line.at, line.at + line.length)) {
    const { zoom, x, y } = frameAt(t).camera;
    const half = 540 / zoom;
    assert.ok(Math.abs(x - (MONITOR.left + MONITOR.width / 2)) < 1, `centred on the monitor at ${t.toFixed(2)}`);
    assert.ok(x - half <= MONITOR.left - bezel && x + half >= MONITOR.left + MONITOR.width + bezel,
      `its sides in view at ${t.toFixed(2)}`);
    assert.ok(y - half <= MONITOR.top - bezel && y + half >= MONITOR_FLOOR, `its top and foot in view at ${t.toFixed(2)}`);
    assert.ok(2 * half < MONITOR.width * 1.25, `not much more than the monitor at ${t.toFixed(2)}`);
  }
});

test('Any screen: both screens are in the frame on the way from the MacBook to the monitor', () => {
  const moment = MOMENTS.find((m) => m.name === 'anyscreen');
  const both = seconds(moment.from, moment.from + 3).some((t) => {
    const { zoom, x } = frameAt(t).camera;
    return x - 540 / zoom <= MONITOR.left && x + 540 / zoom >= SCREEN.left + SCREEN.width;
  });
  assert.ok(both);
});

test('inside the MacBook the frame shows the screen as a screen: wide, with room above the notch', () => {
  for (const name of ['glow', 'music', 'timer', 'shelf', 'calendar']) {
    const { from, to } = MOMENTS.find((m) => m.name === name);
    for (const t of seconds(from + 1, to - 0.7)) {
      const { zoom, y } = frameAt(t).camera;
      assert.ok(1080 / zoom >= 900, `${name}: ${Math.round(1080 / zoom)} points across at ${t.toFixed(2)}`);
      const above = (SCREEN.top - (y - 540 / zoom)) * zoom;
      assert.ok(above >= 140, `${name}: ${Math.round(above)} px above the screen at ${t.toFixed(2)}`);
    }
  }
});
