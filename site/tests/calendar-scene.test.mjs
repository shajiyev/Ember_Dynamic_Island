import { test } from 'node:test';
import assert from 'node:assert/strict';
import { APP, CLASSES, REMINDERS, CLOCK, STEPS, TOTAL, monthDays, eventTime } from '../calendar-scene.js';

const near = (actual, expected) => assert.ok(Math.abs(actual - expected) < 1e-6, `${actual} ≠ ${expected}`);
const all = (match) => STEPS.filter((s) => Object.entries(match).every(([key, value]) => s[key] === value));
const find = (match) => {
  const [step] = all(match);
  assert.ok(step, `no step ${JSON.stringify(match)}`);
  return step;
};
const arrival = (move) => move.at + move.seconds;

test("the app's own values: a 5-minute heads-up for 6 s, open 0.1 after hover, close 0.2 after leaving", () => {
  near(APP.openDelay, 0.1);            // PillTiming
  near(APP.closeDelay, 0.2);
  assert.equal(APP.leadMinutes, 5);    // HeadsUpTimes.standard
  near(APP.headsUpSeconds, 6);         // CalendarLook.headsUpDuration
  near(APP.doneDelay, 1);              // CalendarLook.completedReminderDelay
  assert.equal(APP.rose, '#D9776B');   // PillStyle.glowColor
});

test('the clock reads 9:54, then 9:55 as the heads-up comes, 5 minutes before the 10:00 class', () => {
  const headsUp = find({ action: 'state', state: 'active' });
  assert.deepEqual(CLOCK.start, [9, 54]);
  assert.equal(find({ action: 'clock' }).at, headsUp.at);
  assert.deepEqual(find({ action: 'clock' }).to, [9, 55]);
  const [first] = CLASSES;
  assert.equal(first.start[0] * 60 + first.start[1] - (9 * 60 + 55), APP.leadMinutes);
  assert.equal(CLASSES[1].start[0] * 60, 14 * 60, 'a second class later in the day');
});

test('the classes are in the purple University calendar; the heads-up glows in it', () => {
  for (const event of CLASSES) assert.equal(event.color, '#CC73E1');
  assert.equal(find({ action: 'state', state: 'active' }).glow, CLASSES[0].color);
});

test('hovering during the heads-up opens the panel on Calendar, before its 6 s are up', () => {
  const headsUp = find({ action: 'state', state: 'active' });
  const toPill = find({ action: 'move', to: 'notch' });
  const open = find({ action: 'state', state: 'open' });
  near(open.at, arrival(toPill) + APP.openDelay);
  assert.ok(open.at < headsUp.at + APP.headsUpSeconds, 'still showing');
  assert.ok(toPill.at > headsUp.at + 0.5, 'the heads-up is seen first');
});

test('a reminder is ticked once the pointer is on it, and moves to the end 1 s later', () => {
  const move = find({ action: 'move', to: 'reminder' });
  const tick = find({ action: 'reminder', done: 'ticked' });
  const moved = find({ action: 'reminder', done: 'moved' });
  assert.ok(tick.at > arrival(move) - 1e-9);
  near(moved.at, tick.at + APP.doneDelay);
  assert.ok(move.at > find({ action: 'state', state: 'open' }).at + 0.5, 'the panel is seen first');
  assert.equal(REMINDERS.length, 2);
});

test('it closes 0.2 s after the pointer leaves, and the pill rests', () => {
  const leave = STEPS.find((s) => s.action === 'move' && s.leavesPillAfter !== undefined);
  const rest = find({ action: 'state', state: 'rest', at: leave.at + leave.leavesPillAfter + APP.closeDelay });
  assert.ok(leave.at > find({ action: 'reminder', done: 'moved' }).at + 0.5, 'the moved reminder is seen');
  // A heads-up runs its 6 s even when seen (only Time's up ends when seen, EmberApp): closed
  // sooner, the wings would show it again for a moment.
  assert.ok(rest.at >= find({ action: 'state', state: 'active' }).at + APP.headsUpSeconds - 1e-9, 'the heads-up is over');
  assert.equal(STEPS.filter((s) => s.action === 'state').at(-1), rest);
});

test('the steps are in time order and end before the scene does', () => {
  STEPS.forEach((step, i) => i && assert.ok(step.at >= STEPS[i - 1].at, `step ${i} out of order`));
  assert.equal(STEPS[0].at, 0);
  assert.equal(find({ action: 'state', state: 'rest', at: 0 }).at, 0);
  assert.ok(find({ action: 'curtain', on: true }).at > STEPS.filter((s) => s.action === 'state').at(-1).at + 0.5);
  assert.ok(STEPS.at(-1).at < TOTAL);
});

test('the month grid: six weeks from the first weekday, today marked, the other months faint', () => {
  const today = new Date(2026, 11, 6);   // Sunday 6 December 2026
  const monday = monthDays(today, 1);
  assert.equal(monday.length, 42);
  assert.deepEqual([monday[0].number, monday[0].inMonth], [30, false]);   // Mon 30 Nov
  assert.deepEqual([monday[1].number, monday[1].inMonth], [1, true]);     // Tue 1 Dec
  assert.equal(monday.filter((d) => d.isToday).length, 1);
  assert.equal(monday.find((d) => d.isToday).number, 6);
  assert.ok(monday.find((d) => d.isToday).isWeekend);
  assert.deepEqual(monday.slice(0, 7).map((d) => d.isWeekend), [false, false, false, false, false, true, true]);
  const sunday = monthDays(today, 7);
  assert.deepEqual([sunday[0].number, sunday[1].number, sunday[2].number], [29, 30, 1]);   // Sun 29 Nov
  assert.deepEqual(sunday.slice(0, 7).map((d) => d.isWeekend), [true, false, false, false, false, false, true]);
});

test("an event's time as the app writes it, in the visitor's format", () => {
  assert.equal(eventTime(CLASSES[0], 'en-GB'), '10:00 – 11:30');
  assert.match(eventTime(CLASSES[0], 'en-US'), /^10:00\sAM – 11:30\sAM$/);
});
