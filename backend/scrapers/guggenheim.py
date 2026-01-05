"""Guggenheim Museum scraper."""
import json
import re
from datetime import date, datetime
from typing import List, Optional, Tuple

from .base import BaseScraper
from .models import Event, Venue


class GuggenheimScraper(BaseScraper):
    """Scraper for Solomon R. Guggenheim Museum exhibitions."""

    SOURCE_NAME = "guggenheim"
    BASE_URL = "https://www.guggenheim.org"

    MONTH_MAP = {
        "Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4,
        "May": 5, "Jun": 6, "Jul": 7, "Aug": 8,
        "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12,
    }

    def get_venue(self) -> Venue:
        """Get Guggenheim Museum venue information."""
        return Venue(
            name="Solomon R. Guggenheim Museum",
            slug="guggenheim-museum",
            source=self.SOURCE_NAME,
            address="1071 Fifth Avenue, New York, NY 10128",
            neighborhood="Upper East Side",
            borough="Manhattan",
            latitude=40.7830,
            longitude=-73.9590,
            website_url="https://www.guggenheim.org",
        )

    def _parse_date(self, date_obj: dict) -> Optional[date]:
        """Parse date from Guggenheim's JSON format."""
        if not date_obj:
            return None
        try:
            day = int(date_obj.get("day", 1))
            month = self.MONTH_MAP.get(date_obj.get("month"), 1)
            year = int(date_obj.get("year", datetime.now().year))
            return date(year, month, day)
        except (ValueError, TypeError):
            return None

    def _parse_exhibition(self, data: dict, status: str) -> Optional[Event]:
        """Parse a single exhibition from JSON data."""
        title = data.get("title")
        slug = data.get("slug")
        if not title or not slug:
            return None

        dates = data.get("dates", {})
        start_date = self._parse_date(dates.get("start"))
        end_date = self._parse_date(dates.get("end"))

        # Get image URL
        featured_image = data.get("featuredImage", {})
        image_url = featured_image.get("sourceUrl")

        # Clean HTML from excerpt
        excerpt = data.get("excerpt", "")
        description = re.sub(r"<[^>]+>", "", excerpt) if excerpt else None

        return Event(
            title=title,
            slug=slug,
            source=self.SOURCE_NAME,
            source_url=f"{self.BASE_URL}/exhibitions/{slug}",
            venue_slug="guggenheim-museum",
            description=description,
            start_date=start_date,
            end_date=end_date,
            status=status,
            image_url=image_url,
            external_id=slug,
        )

    def scrape(self) -> Tuple[List[Venue], List[Event]]:
        """Scrape Guggenheim Museum exhibitions."""
        venue = self.get_venue()
        events = []

        soup = self.fetch_page(f"{self.BASE_URL}/exhibitions")

        # Find the bootstrap script containing JSON data
        for script in soup.find_all("script"):
            script_text = script.string or ""
            if "bootstrap" not in script_text:
                continue

            # Extract the bootstrap object
            match = re.search(r"var\s+bootstrap\s*=\s*(\{.*?\});", script_text, re.DOTALL)
            if not match:
                continue

            try:
                bootstrap = json.loads(match.group(1))
                exhibitions = (
                    bootstrap.get("initial", {})
                    .get("main", {})
                    .get("posts", {})
                    .get("featuredExhibitions", {})
                )

                # Parse on_view exhibitions
                for data in exhibitions.get("on_view", []):
                    event = self._parse_exhibition(data, "on_view")
                    if event:
                        events.append(event)

                # Parse upcoming exhibitions
                for data in exhibitions.get("upcoming", []):
                    event = self._parse_exhibition(data, "upcoming")
                    if event:
                        events.append(event)

            except json.JSONDecodeError:
                continue

        return [venue], events
