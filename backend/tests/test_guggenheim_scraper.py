"""Tests for Guggenheim Museum scraper."""
import pytest
from pathlib import Path
import responses

from scrapers.guggenheim import GuggenheimScraper


@pytest.fixture
def guggenheim_html():
    """Load Guggenheim test fixture."""
    fixture_path = Path(__file__).parent / "fixtures" / "guggenheim_exhibitions.html"
    return fixture_path.read_text()


@pytest.fixture
def scraper():
    """Create a Guggenheim scraper instance."""
    return GuggenheimScraper()


class TestGuggenheimVenue:
    """Tests for Guggenheim venue information."""

    def test_get_venue_returns_correct_name(self, scraper):
        venue = scraper.get_venue()
        assert venue.name == "Solomon R. Guggenheim Museum"

    def test_get_venue_returns_correct_slug(self, scraper):
        venue = scraper.get_venue()
        assert venue.slug == "guggenheim-museum"

    def test_get_venue_has_location(self, scraper):
        venue = scraper.get_venue()
        assert venue.latitude is not None
        assert venue.longitude is not None

    def test_get_venue_has_address(self, scraper):
        venue = scraper.get_venue()
        assert "1071 Fifth Avenue" in venue.address


class TestGuggenheimScraping:
    """Tests for scraping Guggenheim exhibitions."""

    @responses.activate
    def test_scrape_returns_venues_and_events(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        venues, events = scraper.scrape()
        assert len(venues) == 1
        assert len(events) >= 1

    @responses.activate
    def test_scrape_parses_on_view_exhibitions(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        _, events = scraper.scrape()
        on_view = [e for e in events if e.status == "on_view"]
        assert len(on_view) >= 1
        assert any("Rashid Johnson" in e.title for e in on_view)

    @responses.activate
    def test_scrape_parses_upcoming_exhibitions(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        _, events = scraper.scrape()
        upcoming = [e for e in events if e.status == "upcoming"]
        assert len(upcoming) >= 1
        assert any("Future Exhibition" in e.title for e in upcoming)

    @responses.activate
    def test_scrape_parses_image_urls(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if "Rashid Johnson" in e.title)
        assert "guggenheim.org" in event.image_url

    @responses.activate
    def test_scrape_parses_dates(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if "Rashid Johnson" in e.title)
        assert event.start_date is not None
        assert event.end_date is not None

    @responses.activate
    def test_scrape_sets_source_url(self, scraper, guggenheim_html):
        responses.add(
            responses.GET,
            "https://www.guggenheim.org/exhibitions",
            body=guggenheim_html,
            status=200
        )
        _, events = scraper.scrape()
        event = next(e for e in events if "Rashid Johnson" in e.title)
        assert "guggenheim.org/exhibitions/" in event.source_url
