"""Data models for scraped events and venues."""
from dataclasses import dataclass
from datetime import date
from typing import Optional


@dataclass
class Venue:
    """Represents a museum, gallery, or event location."""
    name: str
    slug: str
    source: str
    address: Optional[str] = None
    neighborhood: Optional[str] = None
    borough: Optional[str] = None
    latitude: Optional[float] = None
    longitude: Optional[float] = None
    website_url: Optional[str] = None


@dataclass
class Event:
    """Represents an exhibition or art event."""
    title: str
    slug: str
    source: str
    source_url: str
    venue_slug: str
    description: Optional[str] = None
    start_date: Optional[date] = None
    end_date: Optional[date] = None
    event_type: str = "exhibition"
    status: str = "upcoming"
    image_url: Optional[str] = None
    ticket_url: Optional[str] = None
    external_id: Optional[str] = None
