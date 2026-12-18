// The Music card: its scene's steps (music-scene.js) applied to its screen. cards.js plays
// it; the look is in cards.css.
import { SONGS, STEPS, TOTAL } from './music-scene.js';
import { macStage } from './mac-stage.js';

export function musicCard(card) {
  const screen = macStage(card);
  const { pill, find } = screen;
  const key = card.querySelector('.mac-key');
  const playButton = find('play');
  const played = pill.querySelector('.song-played');

  const time = (seconds) => `${Math.floor(seconds / 60)}:${String(Math.floor(seconds % 60)).padStart(2, '0')}`;
  let playingSince = 0;
  let isPlaying = false;
  /** The second last shown: the time and bar change once a second, as in the app (its
      TimelineView ticks every second), and nothing is redrawn in between. */
  let shownSecond = null;

  function showSong(name) {
    const song = SONGS[name];
    pill.style.setProperty('--song', song.glow);
    pill.querySelectorAll('.song-title').forEach((element) => { element.textContent = song.title; });
    pill.querySelectorAll('.song-artist').forEach((element) => { element.textContent = song.artist; });
    pill.querySelectorAll('.song-cover').forEach((element) => { element.style.backgroundImage = `url('${song.cover}')`; });
    pill.querySelector('.song-length').textContent = time(song.length);
    pill.dataset.length = song.length;
  }

  function setPlaying(on, now) {
    isPlaying = on;
    playingSince = now;
    playButton.querySelector('use').setAttribute('href', on ? '#icon-pause' : '#icon-play');
  }

  const actions = {
    ...screen.actions,
    reset(_, now) {
      screen.reset();
      showSong('ultraviolence');
      setPlaying(false, now);
      screen.setState('rest');
      pill.classList.remove('with-strip');
      key.classList.remove('is-shown', 'is-down');
      pill.querySelectorAll('.is-hovered').forEach((element) => element.classList.remove('is-hovered'));
    },
    press(step) {
      const pressed = find(step.button);
      pressed.classList.add('is-pressed');
      setTimeout(() => pressed.classList.remove('is-pressed'), 150);
    },
    hover(step) { find(step.button).classList.toggle('is-hovered', step.on); },
    // A 10-second jump: the song is that much further along, never past its end
    // (NowPlayingLook.jumpTarget).
    jump(step, now) { playingSince = Math.max(now - Number(pill.dataset.length), playingSince - step.seconds); },
    play(_, now) { setPlaying(true, now); },
    key(step) {
      key.classList.toggle('is-shown', step.phase !== 'hidden');
      key.classList.toggle('is-down', step.phase === 'down');
    },
    song(step, now) { showSong(step.song); setPlaying(true, now); },
    strip(step) { pill.classList.toggle('with-strip', step.on); },
  };

  return {
    steps: STEPS,
    total: TOTAL,
    actions,
    mac: screen.mac,
    /** Each frame: the song's played time and bar, when its second changes. */
    tick(now) {
      const second = Math.floor(isPlaying ? now - playingSince : 0);
      const shown = `${second}/${pill.dataset.length}`;
      if (shown === shownSecond) return;
      shownSecond = shown;
      played.textContent = time(second);
      pill.style.setProperty('--played', `${(second / pill.dataset.length) * 100}%`);
    },
  };
}
