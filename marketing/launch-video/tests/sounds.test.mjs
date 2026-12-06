import { test } from 'node:test';
import assert from 'node:assert/strict';
import { wav, glowSound, chimeSound, RATE, GLOW_HIT } from '../sounds.mjs';

const loudest = (samples, from, to) =>
  samples.subarray(Math.round(from * RATE), Math.round(to * RATE)).reduce((most, s) => Math.max(most, Math.abs(s)), 0);

test('wav: 16-bit stereo at 48 kHz, every sample written', () => {
  const bytes = wav(new Float32Array([0, 1]), new Float32Array([0, -1]));
  assert.equal(bytes.toString('ascii', 0, 4), 'RIFF');
  assert.equal(bytes.toString('ascii', 8, 12), 'WAVE');
  assert.equal(bytes.readUInt16LE(22), 2);
  assert.equal(bytes.readUInt32LE(24), 48000);
  assert.equal(bytes.readUInt16LE(34), 16);
  assert.equal(bytes.readUInt32LE(40), 8);
  assert.equal(bytes.readInt16LE(48), 32767);
  assert.equal(bytes.readInt16LE(50), -32767);
});

test('the glow is quiet at first, loudest just after its hit, and fades out', () => {
  const [left] = glowSound();
  assert.equal(left.length, 4 * RATE);
  assert.ok(loudest(left, 0, 0.2) < 0.02);
  assert.ok(loudest(left, GLOW_HIT, GLOW_HIT + 0.2) > 0.7);
  assert.ok(loudest(left, 3.8, 4) < 0.05);
});

test('the chime starts at once and dies away to silence', () => {
  const [left] = chimeSound();
  assert.ok(loudest(left, 0, 0.1) > 0.5);
  assert.ok(Math.abs(left.at(-1)) < 0.001);
});
