// The feature film's Shelf moment (docs/specs/feature-film.md) on the website's Shelf card,
// dressed so it is not the website's scene again: three photos from a trip, in a Finder
// window with its sidebar, in place of the group project's files. The actions are the
// card's own; the look is in card.css (.trip).

/** The photos, in the card's file order (site/shelf-scene.js FILES: essay, slides, chart),
    each drawn on a 44 × 44 thumbnail, landscape. Made up for the film. */
const PHOTOS = [
  { symbol: 'thumb-essay', name: 'Tram.jpg', drawing:
    '<defs><linearGradient id="trip-sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5aa9e6"/><stop offset="1" stop-color="#bfe0f5"/></linearGradient></defs>'
    + '<rect x="0" y="7" width="44" height="30" rx="1.5" fill="url(#trip-sky)"/>'
    + '<path d="M0 29h44v6.5a1.5 1.5 0 0 1-1.5 1.5h-41A1.5 1.5 0 0 1 0 35.5z" fill="#8c8378"/>'
    + '<path d="M22 12v5" stroke="#333" stroke-width=".6"/>'
    + '<rect x="9" y="17" width="26" height="13" rx="2" fill="#f2c230"/>'
    + '<g fill="#e8f2fa"><rect x="11.5" y="19.5" width="4.5" height="4" rx=".5"/><rect x="18" y="19.5" width="4.5" height="4" rx=".5"/><rect x="24.5" y="19.5" width="4.5" height="4" rx=".5"/></g>'
    + '<rect x="9" y="26" width="26" height="1.2" fill="#c0392b"/>' },
  { symbol: 'thumb-slides', name: 'Sunset.jpg', drawing:
    '<defs><linearGradient id="trip-dusk" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5b3a8c"/><stop offset=".55" stop-color="#f08a5d"/><stop offset="1" stop-color="#ffd38a"/></linearGradient></defs>'
    + '<rect x="0" y="7" width="44" height="30" rx="1.5" fill="url(#trip-dusk)"/>'
    + '<circle cx="22" cy="24" r="5" fill="#fff1c9"/>'
    + '<path d="M0 25h44v10.5a1.5 1.5 0 0 1-1.5 1.5h-41A1.5 1.5 0 0 1 0 35.5z" fill="#2c3e66"/>'
    + '<g stroke="#ffd38a" stroke-width=".8" opacity=".8"><path d="M17 27.5h10"/><path d="M19 30h6"/><path d="M20.5 32.5h3"/></g>' },
  { symbol: 'thumb-chart', name: 'Tiles.jpg', drawing:
    '<defs><pattern id="trip-tile" width="11" height="10" patternUnits="userSpaceOnUse" x="0" y="7"><rect width="11" height="10" fill="#f3f1ea"/><circle cx="5.5" cy="5" r="3.2" fill="none" stroke="#1f5fae" stroke-width="1.2"/><path d="M5.5 1.2v7.6M1.7 5h7.6" stroke="#1f5fae" stroke-width=".8"/><circle cx="0" cy="0" r="1.6" fill="#1f5fae"/><circle cx="11" cy="0" r="1.6" fill="#1f5fae"/><circle cx="0" cy="10" r="1.6" fill="#1f5fae"/><circle cx="11" cy="10" r="1.6" fill="#1f5fae"/></pattern></defs>'
    + '<rect x="0" y="7" width="44" height="30" rx="1.5" fill="url(#trip-tile)"/>' },
];

/** The Finder sidebar's places, in macOS's order (as many as the short window shows); the
    trip's folder is in Pictures. */
const SIDEBAR = ['Recents', 'Desktop', 'Documents', 'Downloads', 'Pictures'];

/** Dresses the card: the photos' thumbnails, names and window. */
export function dressShelfAsTrip(card) {
  for (const photo of PHOTOS) document.getElementById(photo.symbol).innerHTML = photo.drawing;
  card.querySelectorAll('.finder-file').forEach((file, i) => { file.querySelector('.finder-name').textContent = PHOTOS[i].name; });
  card.querySelectorAll('.shelf-item span').forEach((label, i) => { label.textContent = PHOTOS[i].name; });
  const finder = card.querySelector('.finder');
  finder.classList.add('trip');
  finder.querySelector('.window-bar b').textContent = 'Lisbon trip';
  const sidebar = document.createElement('div');
  sidebar.className = 'finder-sidebar';
  sidebar.innerHTML = '<small>Favorites</small>'
    + SIDEBAR.map((place) => `<span${place === 'Pictures' ? ' class="is-chosen"' : ''}><i></i>${place}</span>`).join('');
  finder.prepend(sidebar);
}
