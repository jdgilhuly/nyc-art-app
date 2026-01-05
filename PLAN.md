# NYC Art App - Implementation Plan

## Phase 1: Research & Discovery

### 1.1 API Documentation Research
- [ ] Explore Eventbrite API docs (endpoints, auth, rate limits)
- [ ] Explore Meetup API docs (endpoints, auth, rate limits)

### 1.2 Scraping Target Analysis
- [ ] Analyze Time Out NYC page structure for event data
- [ ] Analyze MoMA exhibition pages
- [ ] Analyze Whitney exhibition pages
- [ ] Analyze Met exhibition pages
- [ ] Analyze Guggenheim exhibition pages

---

## Phase 2: Backend Infrastructure

### 2.1 Database Design
- [ ] Design PostGIS-enabled schema for events, venues, favorites
- [ ] Set up Supabase project
- [ ] Configure PostGIS extension for geo queries
- [ ] Create tables and indexes

### 2.2 Data Ingestion (TDD)
- [ ] Write tests for Eventbrite API client
- [ ] Implement Eventbrite API client
- [ ] Write tests for Meetup API client
- [ ] Implement Meetup API client
- [ ] Write tests for Time Out NYC scraper
- [ ] Implement Time Out NYC scraper
- [ ] Write tests for MoMA scraper
- [ ] Implement MoMA scraper
- [ ] Write tests for Whitney scraper
- [ ] Implement Whitney scraper

### 2.3 Cloud Functions
- [ ] Set up GCP Cloud Functions project
- [ ] Create scraping orchestrator function
- [ ] Configure cron schedule for daily runs
- [ ] Set up error monitoring/alerts

---

## Phase 3: iOS App Foundation

### 3.1 Project Setup
- [ ] Create SwiftUI project
- [ ] Configure Supabase Swift SDK
- [ ] Set up tab navigation (Feed, Map, Favorites)
- [ ] Configure CoreLocation permissions

### 3.2 Data Layer (TDD)
- [ ] Write tests for event model
- [ ] Implement event model with Codable
- [ ] Write tests for Supabase repository
- [ ] Implement feed data fetching with geo filters

---

## Phase 4: Core Features (TDD)

### 4.1 Feed View
- [ ] Write tests for FeedViewModel
- [ ] Implement FeedViewModel
- [ ] Build feed list UI
- [ ] Add filters (date, neighborhood, event type)

### 4.2 Map View
- [ ] Write tests for MapViewModel
- [ ] Implement MapViewModel
- [ ] Build map view with MapKit
- [ ] Implement pin clustering
- [ ] Add tap-to-preview functionality

### 4.3 Event Details
- [ ] Build event detail screen
- [ ] Add directions integration (Apple Maps)
- [ ] Add ticket/website link handling

---

## Phase 5: User Features

### 5.1 Favorites
- [ ] Implement local favorites storage
- [ ] Add cloud sync via Supabase
- [ ] Build favorites list view

### 5.2 Notifications
- [ ] Configure push notification entitlements
- [ ] Implement new event notifications
- [ ] Add reminder scheduling for saved events

---

## Tech Stack Reference

| Component | Technology |
|-----------|------------|
| Frontend | SwiftUI + Combine |
| Maps | MapKit |
| Location | CoreLocation |
| Backend | Supabase (Postgres + PostGIS) |
| Auth | Supabase Auth |
| Scraping | Python + GCP Cloud Functions |

---

## Development Principles

1. **TDD Always**: Red → Green → Refactor
2. **Research First**: Use browser to verify APIs/page structures before coding
3. **Minimal Implementation**: Only build what's needed for current phase

---

## Git Workflow (Per Feature/Phase)

### 1. Create Feature Branch
```bash
git checkout -b feature/<phase>-<description>
# Example: git checkout -b feature/phase2-eventbrite-scraper
```

### 2. Implement with TDD
- Write failing tests first
- Implement minimal code to pass
- Refactor as needed
- Commit frequently with clear messages

### 3. Verify Before PR
```bash
# Run all tests and ensure they pass
# (Swift tests, Python tests, etc. as applicable)
```

### 4. Create Pull Request
```bash
gh pr create --title "<descriptive title>" --body "<summary of changes>"
```

### 5. Code Review
- Run `/review-pr` to get automated code review
- Address all feedback and suggestions
- Make necessary changes in follow-up commits

### 6. Final Verification
- [ ] All tests passing
- [ ] Code review feedback addressed
- [ ] No linting/type errors
- [ ] PR description updated if scope changed

### 7. Merge
- Squash and merge once approved
- Delete feature branch after merge
