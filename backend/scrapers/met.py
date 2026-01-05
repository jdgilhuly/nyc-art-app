"""Metropolitan Museum of Art scraper."""
from typing import List, Tuple

from .base import BaseScraper
from .models import Event, Venue


class MetScraper(BaseScraper):
    """Scraper for The Metropolitan Museum of Art exhibitions."""

    SOURCE_NAME = "met"
    BASE_URL = "https://www.metmuseum.org"

    def get_venue(self) -> Venue:
        """Get Met Museum venue information."""
        return Venue(
            name="The Metropolitan Museum of Art",
            slug="the-met",
            source=self.SOURCE_NAME,
            address="1000 Fifth Avenue, New York, NY 10028",
            neighborhood="Upper East Side",
            borough="Manhattan",
            latitude=40.7794,
            longitude=-73.9632,
            website_url="https://www.metmuseum.org",
        )

    def scrape(self) -> Tuple[List[Venue], List[Event]]:
        """Scrape Met Museum exhibitions."""
        venue = self.get_venue()
        events = []

        soup = self.fetch_page(f"{self.BASE_URL}/exhibitions")

        # Track current section to determine status
        current_status = "on_view"

        # Find all section headings and exhibition cards
        for element in soup.find_all(["h2", "article"]):
            # Check if this is a section heading
            if element.name == "h2":
                heading_class = element.get("class", [])
                if "exhibition-landing-page_sectionSubtitles__5fJIA" in heading_class:
                    text = element.get_text(strip=True).lower()
                    if "upcoming" in text:
                        current_status = "upcoming"
                    elif "closing" in text:
                        current_status = "closing_soon"
                    else:
                        current_status = "on_view"
                continue

            # Process exhibition cards
            card_class = element.get("class", [])
            if "exhibition-card_exhibitionCard__I9gVC" not in card_class:
                continue

            # Get title and link
            title_div = element.find(class_="exhibition-card_title__cZvmM")
            if not title_div:
                continue

            link = title_div.find("a")
            if not link:
                continue

            title = link.get_text(strip=True)
            href = link.get("href", "")
            slug = href.replace("/exhibitions/", "") if href else None

            if not title or not slug:
                continue

            # Get image
            figure = element.find(class_="exhibition-card_figure__7RnOq")
            img = figure.find("img") if figure else None
            image_url = img.get("src") if img else None

            # Fix relative image URLs
            if image_url and not image_url.startswith("http"):
                image_url = f"{self.BASE_URL}{image_url}"

            events.append(
                Event(
                    title=title,
                    slug=slug,
                    source=self.SOURCE_NAME,
                    source_url=f"{self.BASE_URL}/exhibitions/{slug}",
                    venue_slug=venue.slug,
                    status=current_status,
                    image_url=image_url,
                    external_id=slug,
                )
            )

        return [venue], events
