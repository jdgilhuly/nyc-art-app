# Development Methodology (All Projects)

## Test-Driven Development (TDD)
All code should follow TDD:
1. **Red:** Write a failing test first
2. **Green:** Write minimal code to pass the test
3. **Refactor:** Clean up while keeping tests green

Benefits: Better design, fewer bugs, confident refactoring, living documentation.

## Research with Claude Code Browser
Use Claude Code's browser capabilities to:
- Navigate API documentation and find endpoints
- Understand data structures from source websites
- Explore SDK/library docs for implementation patterns
- Verify current API availability and rate limits

---

# Create NYC Art Museums/Pop-ups iPhone App

## Overview
iOS app that aggregates and displays newest art exhibitions, museum shows, and pop-up events in NYC.

## Tech Stack
- **Frontend:** SwiftUI (native performance, best iOS integration)
- **Maps:** MapKit (free, native)
- **Backend:** Supabase (Postgres + PostGIS + Auth + Realtime)
- **Scraping:** Python Cloud Functions on GCP

## Data Sources
- **APIs:** Eventbrite, Meetup
- **Scraping:** Time Out NYC, MoMA, Whitney, Guggenheim, Met, smaller galleries
- **Social:** Instagram gallery accounts (manual curation to start)

## Features
1. **Feed View:** Chronological events, filters (date, neighborhood, type)
2. **Map View:** Pins with clustering, tap for preview
3. **Event Details:** Title, dates, location, directions, ticket link
4. **Favorites:** Save/bookmark events
5. **Notifications:** New events, reminders

## Architecture
- SwiftUI + Combine for reactive UI
- MapKit for native maps
- CoreLocation for user location
- Supabase Swift SDK for backend

## Tasks
- [ ] Use Claude browser to explore Eventbrite and Meetup API docs
- [ ] Use Claude browser to analyze Time Out NYC structure for scraping
- [ ] Use Claude browser to find MoMA/Whitney/Met exhibition page structures
- [ ] Write tests for each data source scraper
- [ ] Build scrapers for top 5 sources (TDD)
- [ ] Design PostGIS-enabled database schema
- [ ] Set up Supabase project with geo queries
- [ ] Write tests for feed data fetching
- [ ] Create SwiftUI project with tab navigation (TDD)
- [ ] Write tests for feed view model
- [ ] Build feed view with filters (TDD)
- [ ] Write tests for map annotations
- [ ] Implement map view with clustering (TDD)
- [ ] Build event detail screen
- [ ] Implement favorites with local + cloud sync
- [ ] Set up push notifications
- [ ] Create Cloud Function cron for daily scraping
