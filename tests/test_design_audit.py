"""Automated design-audit tests enforcing gemini-frontend-design rules on the root site."""

import os
import re


def _read_text(project_root: str, rel_path: str) -> str:
    full_path = os.path.join(project_root, rel_path)
    with open(full_path, "r", encoding="utf-8") as f:
        return f.read()


class TestGeminiDesignAudit:
    def test_no_em_dashes_in_root_html_and_js(self, project_root: str):
        for rel_path in ("index.html", "src/js/main.js"):
            content = _read_text(project_root, rel_path)
            assert "\u2014" not in content, f"Em-dash found in {rel_path}"
            assert " \u2013 " not in content, f"Spaced en-dash found in {rel_path}"

    def test_no_transition_all_and_reduced_motion_present(self, project_root: str):
        css = _read_text(project_root, "src/styles/style.css")
        assert "transition: all" not in css, "Forbidden 'transition: all' found in src/styles/style.css"
        assert "prefers-reduced-motion" in css, "Missing prefers-reduced-motion media query in src/styles/style.css"

    def test_no_eyebrows_or_fake_telemetry(self, project_root: str):
        html = _read_text(project_root, "index.html")
        assert 'class="eyebrow"' not in html
        assert 'class="kicker"' not in html
        assert ">LIVE<" not in html

    def test_hero_has_single_cta_and_concise_copy(self, project_root: str):
        html = _read_text(project_root, "index.html")
        hero_match = re.search(r'<section[^>]*class="hero"[^>]*>.*?</section>', html, re.DOTALL)
        assert hero_match is not None, "Expected <section class=\"hero\"> in index.html"
        hero_html = hero_match.group(0)

        cta_links = re.findall(r'<a\b[^>]*class="[^"]*btn-primary[^"]*"', hero_html)
        secondary_links = re.findall(r'<a\b[^>]*class="[^"]*btn-secondary[^"]*"', hero_html)
        assert len(cta_links) == 1, f"Expected 1 primary CTA in hero, found {len(cta_links)}"
        assert len(secondary_links) == 0, "Hero must not include a secondary button alongside the primary CTA"

        subtitle_match = re.search(r'<p[^>]*class="hero-subtitle"[^>]*>(.*?)</p>', hero_html, re.DOTALL)
        assert subtitle_match is not None, "Expected .hero-subtitle paragraph in hero"
        words = re.sub(r"\s+", " ", re.sub(r"<[^>]+>", "", subtitle_match.group(1))).strip().split(" ")
        assert len(words) <= 25, f"Hero supporting copy must be <= 25 words, got {len(words)}"

    def test_relative_subpage_links(self, project_root: str):
        html = _read_text(project_root, "index.html")
        for target in ("./drone-operations.html", "./4d-viewer/", "./4d-video/"):
            assert target in html, f"Expected relative subpage link '{target}' in index.html"
