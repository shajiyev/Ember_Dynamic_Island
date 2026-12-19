import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mixGraph, INPUTS } from '../mix.mjs';
import { VOICE, MUSIC, DURATION } from '../timeline.js';

test('every voice line is trimmed to its speech and placed at its time', () => {
  const graph = mixGraph();
  VOICE.forEach((line, i) => {
    const input = INPUTS.voice + i;
    const from = line.from ?? 0;
    assert.ok(graph.includes(`[${input}:a]atrim=${from}:${(from + line.length).toFixed(2)}`), line.file);
    assert.ok(graph.includes(`adelay=${Math.round(line.at * 1000)}:all=1`), line.file);
  });
});

test('the music is two pieces of the track, the second a phrase back, joined with a short crossfade', () => {
  const graph = mixGraph();
  assert.equal(graph.match(/atrim=start=/g).length, 2);
  assert.ok(graph.includes(`atrim=start=${MUSIC.from}:end=${MUSIC.repeat.at}`));
  // The second piece starts as early as the crossfade is long, so the two blend the same beat.
  assert.ok(graph.includes(`atrim=start=${(MUSIC.repeat.at - MUSIC.repeat.back - 0.03).toFixed(3)}`));
  assert.ok(graph.includes('acrossfade=d=0.03'));
  assert.ok(!graph.includes('thud'));
});

test('the sound ends exactly with the film', () => {
  assert.ok(mixGraph().includes(`atrim=0:${DURATION}`));
});
