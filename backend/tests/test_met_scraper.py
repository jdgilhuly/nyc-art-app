"""Tests for Met Museum scraper."""
import pytest
from pathlib import Path
import responses

from scrapers.met import MetScraper


@pytest.fixture
def met_html():
    """Load Met test fixture."""
    fixture_path = Path(__file__).parent / "fixtures" / "met_exhibitions.html"
    return fixture_path.read_text()


@pytest.fixture
def scraper():
    """Create a Met scraper instance."""
    return MetScraper()


class TestMetVenue:
    """Tests for Met venue information."""

    def test_get_venue_returns_correct_name(self, scraper):
        venue = scraper.get_venue()
        assert venue.name == "The Metropolitan Museum of Art"

    def test_get_venue_returns_correct_slug(self, scraper):
        venue = scraper.get_venue()
        assert venue.slug == "the-met"

    def test_get_venue_has_location(self, scraper):
        venue = scraper.get_venue()
        assert venue.latitude is not None
        assert venue.longitude is not None

    def test_get_venue_has_address(self, scraper):
        venue = scraper.get_venue()
        assert "1000 Fifth Avenue" in venue.address


class TestMetScraping:
    """Tests for scraping Met exhibitions."""

    @responses.activate
    def test_scrape_returns_venues_and_events(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        venues, events = scraper.scrape()
        assert len(venues) == 1
        assert len(events) >= 1

    @responses.activate
    def test_scrape_parses_exhibition_titles(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        titles = [e.title for e in events]
        assert "Ancient Egypt Reimagined" in titles
        assert "Modern Masters" in titles

    @responses.activate
    def test_scrape_parses_exhibition_slugs(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        slugs = [e.slug for e in events]
        assert "ancient-egypt" in slugs
        assert "modern-masters" in slugs

    @responses.activate
    def test_scrape_parses_image_urls(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if e.title == "Ancient Egypt Reimagined")
        assert "metmuseum.org" in event.image_url

    @responses.activate
    def test_scrape_sets_source_url(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if e.title == "Ancient Egypt Reimagined")
        assert "metmuseum.org/exhibitions/ancient-egypt" in event.source_url

    @responses.activate
    def test_scrape_identifies_on_view_exhibitions(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        on_view = [e for e in events if e.status == "on_view"]
        assert len(on_view) >= 2

    @responses.activate
    def test_scrape_identifies_upcoming_exhibitions(self, scraper, met_html):
        responses.add(
            responses.GET,
            "https://www.metmuseum.org/exhibitions",
            body=met_html,
            status=200
        )
        _, events = scraper.scrape()
        upcoming = [e for e in events if e.status == "upcoming"]
        assert len(upcoming) >= 1
        assert any("Spring Show" in e.title for e in upcoming)
