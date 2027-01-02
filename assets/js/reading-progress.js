(() => {
  const article = document.querySelector('main article > .content');
  const main = document.getElementById('main-wrapper');
  if (!article || !main) return;

  const bar = document.createElement('div');
  bar.id = 'reading-progress';
  bar.setAttribute('role', 'progressbar');
  bar.setAttribute('aria-label', 'Reading progress');
  bar.hidden = true;
  document.body.append(bar);

  // Finish when the last paragraph is visible, before related posts and comments.
  let pending = false;
  function update() {
    pending = false;
    const offset = window.scrollY;
    const distance = article.getBoundingClientRect().bottom + offset - window.innerHeight;
    bar.hidden = distance <= 0 || !article.getClientRects().length || document.body.hasAttribute('sidebar-display');
    if (bar.hidden) return;
    const fraction = Math.max(0, Math.min(1, offset / distance));
    bar.style.left = main.getBoundingClientRect().left + 'px';
    bar.style.transform = 'scaleX(' + fraction + ')';
    bar.setAttribute('aria-valuenow', Math.round(fraction * 100));
  }

  function schedule() {
    if (!pending) requestAnimationFrame(update);
    pending = true;
  }

  window.addEventListener('scroll', schedule, { passive: true });
  window.addEventListener('resize', schedule);
  window.addEventListener('pageshow', schedule);
  const observer = new ResizeObserver(schedule);
  observer.observe(article);
  observer.observe(article.parentElement);
  update();
})();
