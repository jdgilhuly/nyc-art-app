# Research Findings

## API Analysis

### Eventbrite API
- **Status**: Search API deprecated (Feb 2020)
- **Available endpoints**: Only organization/venue-specific queries
- **Verdict**: Not viable for discovering public events

### Meetup API
- **Status**: Requires Pro account ($)
- **API Type**: GraphQL
- **Auth**: OAuth2 with Bearer token
- **Rate limit**: 500 points per 60 seconds
- **Location**: Requires lat/lon coordinates
- **Verdict**: Not viable without paid account

## Scraping Targets

### Whitney Museum (whitney.org/exhibitions)
- **Rendering**: Server-rendered HTML
- **Structure**: `<li>` containers with `<h3>` titles, dates in `<p>` tags
- **Images**: CDN at whitneymedia.org
- **Sections**: #current, #upcoming, #online, #public-art
- **Verdict**: Easy to scrape

### Met Museum (metmuseum.org/exhibitions)
- **Rendering**: Next.js server-rendered
- **Structure**: `<article class="exhibition-card_exhibitionCard__I9gVC">`
- **Title**: `.exhibition-card_title__cZvmM` with `<h2>` and link
- **Dates**: `.exhibition-card_meta__T_lev`
- **Sections**: Featured, Recently Opened, Closing Soon, Ongoing, Upcoming
- **Verdict**: Easy to scrape (class names may change with builds)

### Guggenheim (guggenheim.org/exhibitions)
- **Rendering**: Server-side with embedded JSON
- **Structure**: `bootstrap.initial.main.posts.featuredExhibitions`
- **Data format**: JSON with on_view, upcoming, past
- **Fields**: title, dates (start/end), excerpt, featuredImage, slug
- **Verdict**: Easy - extract JSON from script tag

### Time Out NYC (timeout.com/newyork/art)
- **Rendering**: Server-rendered HTML
- **Structure**: Card-based with `<a>` containing `<img>` and `<h3>`
- **Images**: media.timeout.com CDN
- **Verdict**: Moderate - hub page structure, may need to follow links

### MoMA (moma.org)
- **Status**: Returns 403 Forbidden
- **Verdict**: Requires browser automation (Playwright) or different approach

## Recommended Data Sources (Priority Order)

1. **Whitney** - Clean HTML, easy parsing
2. **Guggenheim** - JSON data, cleanest extraction
3. **Met** - Next.js rendered, stable structure
4. **Time Out NYC** - Aggregator, good coverage
5. **MoMA** - Needs Playwright/Selenium

## NYC Coordinates for Location Queries

- Manhattan: 40.7831, -73.9712
- Brooklyn: 40.6782, -73.9442
- Queens: 40.7282, -73.7949
