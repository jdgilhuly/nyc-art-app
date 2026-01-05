-- NYC Art App Database Schema
-- Requires PostGIS extension

-- Enable PostGIS
CREATE EXTENSION IF NOT EXISTS postgis;

-- Venues table (museums, galleries, pop-up locations)
CREATE TABLE venues (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    address VARCHAR(500),
    neighborhood VARCHAR(100),
    borough VARCHAR(50),
    location GEOGRAPHY(POINT, 4326),
    website_url VARCHAR(500),
    source VARCHAR(50) NOT NULL, -- 'whitney', 'met', 'guggenheim', 'timeout', etc.
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Events/Exhibitions table
CREATE TABLE events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    venue_id UUID REFERENCES venues(id) ON DELETE CASCADE,
    title VARCHAR(500) NOT NULL,
    slug VARCHAR(500) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE,
    event_type VARCHAR(50) DEFAULT 'exhibition', -- 'exhibition', 'popup', 'event', 'workshop'
    status VARCHAR(20) DEFAULT 'upcoming', -- 'upcoming', 'on_view', 'closing_soon', 'past'
    image_url VARCHAR(1000),
    ticket_url VARCHAR(1000),
    source_url VARCHAR(1000) NOT NULL,
    source VARCHAR(50) NOT NULL,
    external_id VARCHAR(255), -- ID from source for deduplication
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(source, external_id)
);

-- User favorites (requires Supabase Auth)
CREATE TABLE favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
    event_id UUID REFERENCES events(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, event_id)
);

-- Indexes for performance
CREATE INDEX idx_events_venue_id ON events(venue_id);
CREATE INDEX idx_events_start_date ON events(start_date);
CREATE INDEX idx_events_end_date ON events(end_date);
CREATE INDEX idx_events_status ON events(status);
CREATE INDEX idx_events_source ON events(source);
CREATE INDEX idx_venues_location ON venues USING GIST(location);
CREATE INDEX idx_venues_neighborhood ON venues(neighborhood);
CREATE INDEX idx_favorites_user_id ON favorites(user_id);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers for updated_at
CREATE TRIGGER venues_updated_at
    BEFORE UPDATE ON venues
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER events_updated_at
    BEFORE UPDATE ON events
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at();

-- Row Level Security for favorites
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own favorites"
    ON favorites FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own favorites"
    ON favorites FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own favorites"
    ON favorites FOR DELETE
    USING (auth.uid() = user_id);

-- Public read access for venues and events
ALTER TABLE venues ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read access to venues"
    ON venues FOR SELECT
    TO authenticated, anon
    USING (true);

CREATE POLICY "Public read access to events"
    ON events FOR SELECT
    TO authenticated, anon
    USING (true);

-- View for events with venue info and distance calculation
CREATE OR REPLACE VIEW events_with_venues AS
SELECT
    e.*,
    v.name as venue_name,
    v.address as venue_address,
    v.neighborhood,
    v.borough,
    v.location,
    v.website_url as venue_website
FROM events e
JOIN venues v ON e.venue_id = v.id;

-- Function to get events near a location
CREATE OR REPLACE FUNCTION get_events_near_location(
    lat DOUBLE PRECISION,
    lon DOUBLE PRECISION,
    radius_meters INTEGER DEFAULT 5000,
    limit_count INTEGER DEFAULT 50
)
RETURNS TABLE (
    id UUID,
    title VARCHAR,
    description TEXT,
    start_date DATE,
    end_date DATE,
    status VARCHAR,
    image_url VARCHAR,
    venue_name VARCHAR,
    venue_address VARCHAR,
    neighborhood VARCHAR,
    distance_meters DOUBLE PRECISION
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        e.id,
        e.title,
        e.description,
        e.start_date,
        e.end_date,
        e.status,
        e.image_url,
        v.name,
        v.address,
        v.neighborhood,
        ST_Distance(v.location, ST_SetSRID(ST_MakePoint(lon, lat), 4326)::geography) as distance_meters
    FROM events e
    JOIN venues v ON e.venue_id = v.id
    WHERE ST_DWithin(v.location, ST_SetSRID(ST_MakePoint(lon, lat), 4326)::geography, radius_meters)
    AND e.status != 'past'
    ORDER BY distance_meters
    LIMIT limit_count;
END;
$$ LANGUAGE plpgsql;
