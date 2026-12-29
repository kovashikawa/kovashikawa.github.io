(() => {
  const key = 'blog-language';
  const switcher = document.querySelector('.language-switcher');
  if (!switcher) return;

  switcher.addEventListener('click', (event) => {
    const language = event.target.closest('a[hreflang]')?.hreflang;
    if (event.defaultPrevented || event.button !== 0 || event.metaKey ||
        event.ctrlKey || event.shiftKey || event.altKey ||
        !['en', 'pt-BR'].includes(language)) return;
    try { localStorage.setItem(key, language); } catch (_) { /* Links work without storage. */ }
  });

  const resume = document.querySelector('[data-language-return]');
  if (!resume) return;
  window.addEventListener('pageshow', () => {
    try { resume.hidden = localStorage.getItem(key) !== 'pt-BR'; } catch (_) { resume.hidden = true; }
  });
})();