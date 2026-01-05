"""Tests for Whitney Museum scraper."""
import pytest
from pathlib import Path
import responses

from scrapers.whitney import WhitneyScraper


@pytest.fixture
def whitney_html():
    """Load Whitney test fixture."""
    fixture_path = Path(__file__).parent / "fixtures" / "whitney_exhibitions.html"
    return fixture_path.read_text()


@pytest.fixture
def scraper():
    """Create a Whitney scraper instance."""
    return WhitneyScraper()


class TestWhitneyVenue:
    """Tests for Whitney venue information."""

    def test_get_venue_returns_correct_name(self, scraper):
        venue = scraper.get_venue()
        assert venue.name == "Whitney Museum of American Art"

    def test_get_venue_returns_correct_slug(self, scraper):
        venue = scraper.get_venue()
        assert venue.slug == "whitney-museum"

    def test_get_venue_has_location(self, scraper):
        venue = scraper.get_venue()
        assert venue.latitude is not None
        assert venue.longitude is not None

    def test_get_venue_has_address(self, scraper):
        venue = scraper.get_venue()
        assert "99 Gansevoort" in venue.address


class TestWhitneyScraping:
    """Tests for scraping Whitney exhibitions."""

    @responses.activate
    def test_scrape_returns_venues_and_events(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        venues, events = scraper.scrape()
        assert len(venues) == 1
        assert len(events) >= 1

    @responses.activate
    def test_scrape_parses_exhibition_titles(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        titles = [e.title for e in events]
        assert "Test Exhibition One" in titles
        assert "Test Exhibition Two" in titles

    @responses.activate
    def test_scrape_parses_exhibition_slugs(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        slugs = [e.slug for e in events]
        assert "test-exhibition-one" in slugs

    @responses.activate
    def test_scrape_parses_image_urls(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if e.title == "Test Exhibition One")
        assert "whitneymedia.org" in event.image_url

    @responses.activate
    def test_scrape_sets_source_url(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if e.title == "Test Exhibition One")
        assert "whitney.org/exhibitions/test-exhibition-one" in event.source_url

    @responses.activate
    def test_scrape_identifies_current_exhibitions(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        current = [e for e in events if e.status == "on_view"]
        assert len(current) >= 2

    @responses.activate
    def test_scrape_identifies_upcoming_exhibitions(self, scraper, whitney_html):
        responses.add(
            responses.GET,
            "https://whitney.org/exhibitions",
            body=whitney_html,
            status=200
        )
        _, events = scraper.scrape()
        upcoming = [e for e in events if e.status == "upcoming"]
        assert len(upcoming) >= 1
        assert any("Upcoming Show" in e.title for e in upcoming)
