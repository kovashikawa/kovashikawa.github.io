"""Verify the built blog: python tools/test_localized_blog.py BASELINE CANDIDATE."""
import sys
import unittest
from collections import Counter
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from xml.etree import ElementTree

from bs4 import BeautifulSoup

BASELINE, BUILD = map(Path, sys.argv[1:3])
HOST = 'https://kovashikawa.com'
ARTICLE = '/design/projects/lowercase-is-a-mood/'
LATEST = '/ai/e-means-vs-lloyd-in-lean/'
ARCHIVE = '/year-archive/'
ATOM = '{http://www.w3.org/2005/Atom}'


def english_post_urls():
    feed = ElementTree.parse(BASELINE / 'feed.xml').getroot()
    archive = read_page('/year-archive/', BASELINE)
    result = {a['href'].removeprefix(HOST) for a in archive.select('.archive__item-title a')}
    assert result and {x.find(ATOM + 'id').text.removeprefix(HOST).rstrip('/') + '/' for x in feed.findall(ATOM + 'entry')} <= result
    return result


def read_page(path, root=BUILD):
    file = root / (path.lstrip('/') + 'index.html')
    assert file.is_file(), f'Missing built page: {path}'
    return BeautifulSoup(file.read_text(), 'html.parser')


def locations(root):
    return Counter(e.text for e in ElementTree.parse(root / 'sitemap.xml').findall('.//{*}loc'))


PAIRS = {path: '/pt-br' + path for path in {'/', '/about/', ARCHIVE} | english_post_urls()}


class Localization(unittest.TestCase):
    def test_portuguese_pages_render_without_javascript(self):
        expected = ['mercados', 'Nasci e cresci no Rio', 'minúsculas']
        for path, body in zip((PAIRS[x] for x in ('/', '/about/', ARTICLE)), expected):
            with self.subTest(path=path):
                page = read_page(path)
                self.assertEqual(page.html['lang'], 'pt-BR')
                self.assertEqual(page.select_one('meta[property="og:locale"]')['content'], 'pt_BR')
                self.assertIn(body, page.select_one('#main').get_text(' ', strip=True))
                self.assertEqual(page.select_one('meta[property="og:url"]')['content'], HOST + path)
                nav = page.select_one('.masthead nav')
                self.assertEqual([a['href'] for a in nav.select('a')], ['/pt-br/about/', '/pt-br/'])
                self.assertEqual(nav.select('a')[1].select_one('.masthead-quiet__label').text, 'Início')

    def test_language_pairs_keep_canonicals_and_direct_footer_links(self):
        for en, pt in sorted(PAIRS.items()):
            baseline_canonical = read_page(en, BASELINE).select_one('head link[rel=canonical]')['href']
            expected = {'en': HOST + en, 'pt-BR': HOST + pt, 'x-default': HOST + en}
            if baseline_canonical != HOST + en:
                expected = {}
            versions = ((en, baseline_canonical, 'en-US', 'en_US'),
                        (pt, HOST + pt, 'pt-BR', 'pt_BR'))
            for route, canonical, lang, locale in versions:
                with self.subTest(route=route):
                    page = read_page(route)
                    tags = page.select('head link[hreflang]')
                    self.assertEqual(len(tags), len(expected))
                    self.assertEqual({x['hreflang']: x['href'] for x in tags}, expected)
                    self.assertEqual([x['href'] for x in page.select('head link[rel=canonical]')], [canonical])
                    self.assertEqual(page.html['lang'], lang)
                    self.assertEqual(page.select_one('meta[property="og:locale"]')['content'], locale)
                    switch = page.select_one('#footer nav.language-switcher')
                    self.assertIsNotNone(switch)
                    self.assertEqual([a['href'] for a in switch.select('a')], [en, pt])
                    self.assertEqual(switch.select_one('[aria-current="page"]')['href'], route)
                    self.assertIsNone(page.select_one('.masthead .language-switcher'))

    def test_language_pairs_share_the_english_social_image(self):
        old_fallback = HOST + '/assets/images/og/site-card-v2.jpg'
        new_fallback = HOST + '/assets/images/og/site-card-v3.jpg'
        for en, pt in sorted(PAIRS.items()):
            original = read_page(en, BASELINE).select_one('head meta[property="og:image"]')['content']
            expected = new_fallback if original == old_fallback else original
            for route in (en, pt):
                with self.subTest(route=route):
                    page = read_page(route)
                    for selector, content in (
                        ('meta[property="og:image"]', expected),
                        ('meta[property="og:image:width"]', '1200'),
                        ('meta[property="og:image:height"]', '630'),
                        ('meta[name="twitter:image"]', expected),
                        ('meta[name="twitter:card"]', 'summary_large_image'),
                    ):
                        self.assertEqual([tag['content'] for tag in page.select('head ' + selector)], [content])
                    self.assertTrue(expected.startswith(HOST + '/'))
                    self.assertTrue((BUILD / expected.removeprefix(HOST + '/')).is_file())

    def test_no_switcher_or_hreflang_on_untranslated_content(self):
        for route in ('/page2/', '/page3/', '/page4/'):
            with self.subTest(route=route):
                page = read_page(route)
                self.assertFalse(page.select('.language-switcher, head [hreflang], [data-language-return]'))
                self.assertEqual(page.select_one('link[rel=canonical]')['href'], HOST + route)

    def test_sitemap_and_english_home_list_are_additive(self):
        self.assertEqual(locations(BUILD), locations(BASELINE) + Counter(HOST + p for p in PAIRS.values()))
        self.assertEqual([a['href'] for a in read_page('/').select('.home-quiet__list a')],
                         [a['href'] for a in read_page('/', BASELINE).select('.home-quiet__list a')])
        pt_home = read_page('/pt-br/')
        self.assertEqual(pt_home.select_one('.home-quiet__list a')['href'], PAIRS[LATEST])
        self.assertEqual(pt_home.select_one('.home-quiet__all a')['href'], PAIRS[ARCHIVE])
        pt_archive = read_page(PAIRS[ARCHIVE])
        self.assertEqual(Counter(a['href'] for a in pt_archive.select('.archive__item-title a')),
                         Counter(PAIRS[path] for path in english_post_urls()))
        def feed_without_build_timestamp(root):
            feed = ElementTree.parse(root / 'feed.xml').getroot()
            feed.remove(feed.find('{*}updated'))
            return ElementTree.tostring(feed)
        self.assertEqual(feed_without_build_timestamp(BASELINE), feed_without_build_timestamp(BUILD))

    def test_original_article_content_is_unchanged(self):
        for en in sorted(english_post_urls()):
            with self.subTest(route=en):
                old_content = read_page(en, BASELINE).select_one('.page__content')
                new_content = read_page(en).select_one('.page__content')
                self.assertIsNotNone(old_content)
                self.assertEqual(new_content, old_content)

    def test_latest_post_keeps_the_checked_lean_statement_and_figure(self):
        en, pt = read_page(LATEST, BASELINE), read_page(PAIRS[LATEST])
        self.assertEqual([x.get_text() for x in en.select('pre code')], [x.get_text() for x in pt.select('pre code')])
        self.assertIn('0 < γ < 1', pt.select_one('.page__content').get_text(' ', strip=True))
        original = en.select_one('figure img')
        localized = pt.select_one('figure img')
        self.assertEqual(localized['src'], original['src'])
        graphic = original['src'].lstrip('/')
        self.assertEqual((BUILD / graphic).read_bytes(), (BASELINE / graphic).read_bytes())
        self.assertTrue(localized['alt'].startswith('Perda total'))
        self.assertIn('γ = 1/2', localized['alt'])
        rows = {cells[0]: cells[1:] for row in pt.select('.page__content table tr')
                if (cells := [cell.get_text(strip=True) for cell in row.select('td')])}
        self.assertEqual(rows['EMA, A e depois B'], ['1', '2,5', '8,5'])
        self.assertEqual(rows['EMA, B e depois A'], ['3', '1,5', '8,5'])
        self.assertTrue(pt.select_one('a[href$="/EmeansVsLloyd.lean"]'))

    def test_browser_remembers_explicit_choice_without_redirecting_direct_links(self):
        from playwright.sync_api import expect, sync_playwright

        class QuietHandler(SimpleHTTPRequestHandler):
            def log_message(self, *_):
                pass

        handler = partial(QuietHandler, directory=str(BUILD))
        with self.enterContext(ThreadingHTTPServer(('127.0.0.1', 0), handler)) as server:
            thread = Thread(target=server.serve_forever, daemon=True)
            thread.start()
            self.addCleanup(thread.join, 5)
            self.addCleanup(server.shutdown)
            origin = f'http://127.0.0.1:{server.server_port}'
            with sync_playwright() as pw, pw.chromium.launch(channel='chrome', timeout=15000) as browser:
                ctx = browser.new_context(locale='pt-BR', viewport={'width': 320, 'height': 720})
                pg = ctx.new_page()
                pg.set_default_timeout(5000)
                pg.route('**/*', lambda route: route.continue_() if route.request.url.startswith(origin + '/') else route.abort())
                pg.goto(origin + PAIRS['/about/'])
                self.assertIsNone(pg.evaluate("localStorage.getItem('blog-language')"))
                pg.goto(origin + '/')
                self.assertEqual(pg.url, origin + '/')
                expect(pg.locator('main.home-quiet')).to_have_css('animation-name', 'none', timeout=500)
                expect(pg.locator('[data-language-return]')).to_be_hidden()
                pg.locator('.language-switcher [hreflang="pt-BR"]').press('Enter')
                pg.wait_for_url(origin + '/pt-br/')
                expect(pg.locator('html')).to_have_attribute('lang', 'pt-BR')
                expect(pg.locator('main.home-quiet')).to_have_css('animation-name', 'none', timeout=500)
                self.assertEqual(pg.evaluate("localStorage.getItem('blog-language')"), 'pt-BR')
                for path in (PAIRS['/'], PAIRS['/about/'], PAIRS[ARTICLE], PAIRS[LATEST]):
                    pg.goto(origin + path)
                    self.assertEqual(pg.evaluate('document.documentElement.scrollWidth'), 320, path)
                for path in (ARTICLE, '/ai/mcp-notes/', '/about/', '/'):
                    pg.goto(origin + path)
                    self.assertEqual(pg.url, origin + path)
                expect(pg.locator('[data-language-return]')).to_be_visible()
                pg.locator('[data-language-return] a').click()
                pg.wait_for_url(origin + '/pt-br/')
                pg.locator('.language-switcher [hreflang=en]').click()
                pg.wait_for_url(origin + '/')
                expect(pg.locator('[data-language-return]')).to_be_hidden()
                self.assertEqual(pg.evaluate("localStorage.getItem('blog-language')"), 'en')
                with browser.new_context(java_script_enabled=False) as no_js:
                    alt = no_js.new_page()
                    alt.route('**/*', lambda route: route.continue_() if route.request.url.startswith(origin + '/') else route.abort())
                    alt.goto(origin + ARTICLE)
                    alt.locator('.language-switcher [hreflang="pt-BR"]').click()
                    alt.wait_for_url(origin + PAIRS[ARTICLE])


if __name__ == '__main__':
    unittest.main(argv=[sys.argv[0], *sys.argv[3:]])
