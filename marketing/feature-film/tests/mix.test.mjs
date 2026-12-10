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

test('the music plays straight through, in one piece, and the lid makes no sound', () => {
  const graph = mixGraph();
  assert.ok(graph.includes(`[${INPUTS.music}:a]atrim=start=${MUSIC.from}:duration=${DURATION}`));
  assert.equal(graph.match(/atrim=start=/g).length, 1);
  assert.ok(!graph.includes('thud'));
});

test('the sound ends exactly with the film', () => {
  assert.ok(mixGraph().includes(`atrim=0:${DURATION}`));
});
