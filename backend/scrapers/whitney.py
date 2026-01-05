"""Whitney Museum scraper."""
import re
from typing import List, Tuple

from .base import BaseScraper
from .models import Event, Venue


class WhitneyScraper(BaseScraper):
    """Scraper for Whitney Museum of American Art exhibitions."""

    SOURCE_NAME = "whitney"
    BASE_URL = "https://whitney.org"

    def get_venue(self) -> Venue:
        """Get Whitney Museum venue information."""
        return Venue(
            name="Whitney Museum of American Art",
            slug="whitney-museum",
            source=self.SOURCE_NAME,
            address="99 Gansevoort Street, New York, NY 10014",
            neighborhood="Meatpacking District",
            borough="Manhattan",
            latitude=40.7396,
            longitude=-74.0089,
            website_url="https://whitney.org",
        )

    def scrape(self) -> Tuple[List[Venue], List[Event]]:
        """Scrape Whitney Museum exhibitions."""
        venue = self.get_venue()
        events = []

        soup = self.fetch_page(f"{self.BASE_URL}/exhibitions")

        # Find sections by ID
        for section_id, status in [
            ("current", "on_view"),
            ("upcoming", "upcoming"),
        ]:
            section = soup.find("section", id=section_id)
            if not section:
                continue

            for li in section.find_all("li"):
                link = li.find("a")
                if not link or not link.get("href"):
                    continue

                href = link.get("href", "")
                if not href.startswith("/exhibitions/"):
                    continue

                slug = href.replace("/exhibitions/", "")

                title_elem = li.find("h3")
                title = title_elem.get_text(strip=True) if title_elem else None
                if not title:
                    continue

                img = li.find("img")
                image_url = img.get("src") if img else None

                # Parse date from p tag
                date_elem = li.find("p")
                date_text = date_elem.get_text(strip=True) if date_elem else None

                events.append(
                    Event(
                        title=title,
                        slug=slug,
                        source=self.SOURCE_NAME,
                        source_url=f"{self.BASE_URL}/exhibitions/{slug}",
                        venue_slug=venue.slug,
                        status=status,
                        image_url=image_url,
                        external_id=slug,
                    )
                )

        return [venue], events
