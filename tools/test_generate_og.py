"""Regression checks for social-card source metadata and rendering inputs."""

import pathlib
import re
import unittest

import generate_og


ROOT = pathlib.Path(__file__).resolve().parent.parent
SITE_CARD_FALLBACKS = {
    "2026-10-14-lowercase-is-a-mood-chrome-extension.md",
    "2026-12-08-no-caps-chrome-extension-alternatives.md",
}


class CardSourceTests(unittest.TestCase):
    def test_every_shared_page_has_its_own_card(self):
        used = {}
        for section in ("_posts", "_pages", "_projects"):
            for path in sorted((ROOT / section).glob("*.md")):
                with self.subTest(path=path.name):
                    source = path.read_text(encoding="utf-8")
                    metadata, end, _ = (source + "\n").partition("\n---\n")
                    self.assertTrue(source.startswith("---\n") and end, f"{path}: missing front matter")
                    values = re.findall(r"^[ \t]+og_image:[ \t]*(.*)$", metadata, re.MULTILINE)
                    if not values and section == "_posts" and path.name in SITE_CARD_FALLBACKS:
                        continue  # These existing posts use the tested site-wide card.
                    self.assertEqual(len(values), 1, f"{path}: expected one og_image")
                    match = re.fullmatch(
                        r"(?P<quote>['\"]?)(?P<card>/assets/images/og/[\w-]+\.jpg)(?P=quote)",
                        values[0].strip(),
                    )
                    self.assertIsNotNone(match, f"{path}: expected a local JPEG card")
                    card = match["card"]
                    self.assertTrue((ROOT / card.lstrip("/")).is_file(), f"{path}: missing {card}")
                    self.assertNotIn(card, used, f"{path}: {card} is already used by {used.get(card)}")
                    used[card] = path

    def test_homepage_card_has_new_asset_url(self):
        config = (ROOT / "_config.yml").read_text(encoding="utf-8")
        self.assertTrue('og_image                 : "/assets/images/og/site-card-v2.jpg"' in config)
        self.assertTrue((ROOT / "assets/images/og/site-card-v2.jpg").is_file())

    def test_card_title_matches_rendered_smart_apostrophe(self):
        title, _ = generate_og.parse_front_matter(
            ROOT / "_posts" / "2025-10-09-architecs-anthill-ai.md"
        )
        self.assertIn("Prize’s Lesson", title)

    def test_project_title_without_trailing_newline(self):
        title, date = generate_og.parse_front_matter(
            ROOT / "_projects" / "volatility-smile.md"
        )
        self.assertEqual(title, "Volatility Smile Explorer")
        self.assertEqual(date, "July 25, 2025")


if __name__ == "__main__":
    unittest.main()
