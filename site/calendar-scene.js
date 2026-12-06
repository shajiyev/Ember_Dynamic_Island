// The Calendar card's scene: what happens when, in seconds (docs/specs/landing-page.md, "The
// Calendar card"), and its month grid. Pure, so `node --test` checks them against the app's
// own values; calendar-card.js plays it.

/** The app's values at its defaults. */
export const APP = {
  openDelay: 0.1,       // PillTiming: the pointer rests on the pill this long before it opens
  closeDelay: 0.2,      // and has left it this long before it closes
  leadMinutes: 5,       // HeadsUpTimes.standard: the heads-up 5 minutes before an event
  headsUpSeconds: 6,    // CalendarLook.headsUpDuration
  doneDelay: 1,         // CalendarLook.completedReminderDelay: a ticked reminder then moves to the end
  rose: '#D9776B',      // PillStyle.glowColor: today's circle, ticked reminders, the open panel's glow
};

/** Today's classes, in the University calendar (macOS Calendar's purple); hours and minutes. */
const UNIVERSITY = '#CC73E1';
export const CLASSES = [
  { title: 'Biology', start: [10, 0], end: [11, 30], color: UNIVERSITY },
  { title: 'Maths', start: [14, 0], end: [15, 0], color: UNIVERSITY },
];
/** Today's reminders, without a time; the first is ticked. */
export const REMINDERS = ['Print notes', 'Read ch. 4'];
/** The menu bar's time: 9:54 at the start, 9:55 as the heads-up comes (today's date). */
export const CLOCK = { start: [9, 54], headsUp: [9, 55] };

// Moments the steps are built from.
// The pointer's waits were halved on 2026-12-06 (the user's request); its moves and the
// app's times keep their pace.
const headsUp = 0.75;
const toPill = { at: headsUp + 0.75, seconds: 0.9 };
const open = toPill.at + toPill.seconds + APP.openDelay;
const toReminder = { at: open + 0.7, seconds: 0.7 };
const CLICK = 0.1;   // from the pointer's arrival to its click
const tick = toReminder.at + toReminder.seconds + CLICK;
// It leaves once the moved reminder is seen, but closes no sooner than the heads-up's 6 s
// end: a heads-up runs its time even when seen, so closed sooner the wings would show it again.
const leaves = { seconds: 0.8, leavesPillAfter: 0.3 };
/** Where the pointer ends, in screen points: each card's own, for variety. */
export const END = [880, 410];
const away = { ...leaves, at: Math.max(tick + APP.doneDelay + 0.65,
  headsUp + APP.headsUpSeconds - leaves.leavesPillAfter - APP.closeDelay) };
const rest = away.at + away.leavesPillAfter + APP.closeDelay;

/** The scene, in time order. Each step is one change: the pointer's `move` to a place over
    `seconds` (`leavesPillAfter`, when it leaves the open panel); the pill's `state` (with
    the heads-up's `glow`); the menu bar's `clock`; the `reminder` ticked, then moved to the
    end; the `curtain`. Places: notch, END, and the panel's reminder. */
export const STEPS = [
  { at: 0, action: 'reset' },
  { at: 0, action: 'state', state: 'rest' },
  { at: headsUp, action: 'clock', to: CLOCK.headsUp },
  { at: headsUp, action: 'state', state: 'active', glow: CLASSES[0].color },
  // Hovering while the heads-up shows opens the panel on Calendar, today selected.
  { at: toPill.at, action: 'move', to: 'notch', seconds: toPill.seconds },
  { at: open, action: 'state', state: 'open' },
  { at: toReminder.at, action: 'move', to: 'reminder', seconds: toReminder.seconds },
  { at: tick, action: 'reminder', done: 'ticked' },
  { at: tick + APP.doneDelay, action: 'reminder', done: 'moved' },
  { at: away.at, action: 'move', to: END, seconds: away.seconds, leavesPillAfter: away.leavesPillAfter },
  // The heads-up's 6 s ended while the panel was open: nothing left to show.
  { at: rest, action: 'state', state: 'rest' },
  { at: rest + 0.65, action: 'curtain', on: true },
];

/** The scene's length; then the next card. */
export const TOTAL = rest + 1.25;

/** The month grid (MonthGridView): six weeks starting on `firstDay` (1 Monday … 7 Sunday,
    as Intl's week info), each day with its number, whether it is in today's month, is
    today, or falls on a weekend. */
export function monthDays(today, firstDay) {
  const first = new Date(today.getFullYear(), today.getMonth(), 1);
  const back = (first.getDay() - (firstDay % 7) + 7) % 7;
  return Array.from({ length: 42 }, (_, i) => {
    const day = new Date(first.getFullYear(), first.getMonth(), 1 - back + i);
    return {
      number: day.getDate(),
      inMonth: day.getMonth() === today.getMonth(),
      isToday: day.toDateString() === today.toDateString(),
      isWeekend: day.getDay() === 0 || day.getDay() === 6,
    };
  });
}

/** An event's start and end in the visitor's time format, as CalendarLook.eventTime:
    "10:00 – 11:30". `locale` left out means the visitor's own. */
export function eventTime(event, locale) {
  const text = ([hour, minute]) =>
    new Date(2026, 0, 1, hour, minute).toLocaleTimeString(locale, { hour: 'numeric', minute: '2-digit' });
  return `${text(event.start)} – ${text(event.end)}`;
}
