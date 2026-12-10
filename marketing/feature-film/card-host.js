// Brings one of the website's moment cards into the film page (docs/specs/feature-film.md):
// its markup and the icons it uses come from site/index.html itself, so the film shows the
// card exactly as the site does. Its look is site/cards.css, linked by the page.
export async function hostCard(scene, into) {
  const page = new DOMParser().parseFromString(await (await fetch('/site/index.html')).text(), 'text/html');
  if (!document.querySelector('.site-icons')) {
    const icons = document.importNode(page.querySelector('svg symbol').closest('svg'), true);
    icons.classList.add('site-icons');
    document.body.prepend(icons);
  }
  const card = document.importNode(page.querySelector(`.moment[data-scene="${scene}"]`), true);
  // Pictures named from the site's folder.
  card.querySelectorAll('[src]').forEach((element) => {
    element.src = new URL(element.getAttribute('src'), `${location.origin}/site/`).href;
  });
  into.append(card);
  return card;
}
