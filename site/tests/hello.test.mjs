import { test } from 'node:test';
import assert from 'node:assert/strict';
import { helloPath, LOOP } from '../hello.js';

test('the path is the app\'s line: it starts where HelloPath starts and has its 23 curves', () => {
  const path = helloPath();
  assert.ok(path.startsWith('M2 33 '), path.slice(0, 20));
  assert.equal(path.match(/C/g).length, 23);
});

test('the path ends in the o\'s flourish', () => {
  assert.ok(helloPath().endsWith('C78 21 82 22 86 20'));
});

test('the loop: rest, open, write, welcome, close', () => {
  assert.equal(LOOP.open, 2.5);
  assert.equal(LOOP.writeDelay, 0.3);
  assert.equal(LOOP.writing, 2.5);
  assert.equal(LOOP.welcome, 2.5);
  assert.equal(LOOP.close, 9);
  assert.equal(LOOP.total, 9.45);
});

test('no Get Started in the demo: only hello and the welcome line', () => {
  assert.equal(LOOP.button, undefined);
});

test('everything is shown well before the panel closes', () => {
  const written = LOOP.open + LOOP.writeDelay + LOOP.writing;
  const welcomeShown = LOOP.open + LOOP.welcome + 0.5;
  assert.ok(written < LOOP.close - 3, `written at ${written}`);
  assert.ok(welcomeShown < LOOP.close - 3, `welcome at ${welcomeShown}`);
});
