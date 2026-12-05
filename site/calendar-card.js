// The Calendar card: its scene's steps (calendar-scene.js) applied to its screen, and the
// Calendar tab's month and day drawn for the visitor's today. cards.js plays it; the look
// is in cards.css.
import { APP, CLASSES, CLOCK, STEPS, TOTAL, monthDays, eventTime } from './calendar-scene.js';
import { macStage } from './mac-stage.js';

/** The visitor's first weekday (1 Monday … 7 Sunday), as their Mac's calendar starts its
    weeks; Monday where the browser cannot tell. */
function firstWeekday() {
  try {
    const locale = new Intl.Locale(navigator.language);
    return (locale.getWeekInfo?.() ?? locale.weekInfo)?.firstDay ?? 1;
  } catch {
    return 1;
  }
}

/** The month grid (MonthGridView) for today: its name and year, the weekday letters and
    six weeks of days. */
function drawMonth(month, today) {
  const first = firstWeekday();
  month.querySelector('.month-name').textContent = today.toLocaleDateString(undefined, { month: 'long' });
  month.querySelector('.month-year').textContent = today.toLocaleDateString(undefined, { year: 'numeric' });
  const letters = Array.from({ length: 7 }, (_, i) =>
    // 4 January 2026 is a Sunday: day 7 of the week, as Intl counts.
    new Date(2026, 0, 4 + ((first + i) % 7)).toLocaleDateString(undefined, { weekday: 'narrow' }));
  const cells = [
    ...letters.map((letter) => `<span class="month-letter">${letter}</span>`),
    ...monthDays(today, first).map((day) => {
      const kind = day.isToday ? 'is-today' : !day.inMonth ? 'is-other' : day.isWeekend ? 'is-weekend' : '';
      return `<span class="month-day ${kind}">${day.number}</span>`;
    }),
  ];
  month.querySelector('.month-days').innerHTML = cells.join('');
}

export function calendarCard(card) {
  const screen = macStage(card);
  const { pill } = screen;
  const panel = pill.querySelector('.calendar-panel');
  const ticked = panel.querySelector('.reminder[data-place="reminder"]').closest('.reminder-row');
  drawMonth(panel.querySelector('.month'), new Date());
  panel.querySelectorAll('.event-time').forEach((time, i) => { time.textContent = eventTime(CLASSES[i]); });
  // The still drawn in index.html (Reduce Motion) is the heads-up, at 9:55; playing, the
  // scene starts from 9:54.
  screen.setClockAt(CLOCK.headsUp);

  const actions = {
    ...screen.actions,
    reset() {
      screen.reset();
      screen.setClockAt(CLOCK.start);
      screen.setState('rest');
      ticked.classList.remove('is-ticked', 'is-done');
    },
    // The heads-up glows in its event's colour; open, the Calendar tab asks for no colour
    // of its own: the pill's Ember rose.
    state(step) {
      pill.style.setProperty('--song', step.glow ?? APP.rose);
      screen.setState(step.state);
    },
    clock(step) { screen.setClockAt(step.to); },
    reminder(step) { ticked.classList.add(step.done === 'ticked' ? 'is-ticked' : 'is-done'); },
  };

  return { steps: STEPS, total: TOTAL, actions, mac: screen.mac };
}
