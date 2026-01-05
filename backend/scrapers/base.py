"""Base scraper class with common functionality."""
from abc import ABC, abstractmethod
from typing import List, Tuple
import requests
from bs4 import BeautifulSoup

from .models import Event, Venue


class BaseScraper(ABC):
    """Abstract base class for all scrapers."""

    SOURCE_NAME: str = ""
    BASE_URL: str = ""

    def __init__(self, session: requests.Session = None):
        self.session = session or requests.Session()
        self.session.headers.update({
            "User-Agent": "NYCArtApp/1.0 (https://github.com/nyc-art-app)"
        })

    def fetch_page(self, url: str) -> BeautifulSoup:
        """Fetch and parse a web page."""
        response = self.session.get(url, timeout=30)
        response.raise_for_status()
        return BeautifulSoup(response.text, "lxml")

    @abstractmethod
    def scrape(self) -> Tuple[List[Venue], List[Event]]:
        """Scrape venues and events from the source.

        Returns:
            Tuple of (venues, events)
        """
        pass

    @abstractmethod
    def get_venue(self) -> Venue:
        """Get the venue information for this source."""
        pass
