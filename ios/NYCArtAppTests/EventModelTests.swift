import XCTest
@testable import NYCArtApp

final class EventModelTests: XCTestCase {

    func testEventDecoding() throws {
        let json = """
        {
            "id": "550e8400-e29b-41d4-a716-446655440000",
            "title": "Test Exhibition",
            "slug": "test-exhibition",
            "description": "A test description",
            "start_date": "2025-01-15",
            "end_date": "2025-03-30",
            "event_type": "exhibition",
            "status": "on_view",
            "image_url": "https://example.com/image.jpg",
            "ticket_url": null,
            "source_url": "https://example.com/exhibition",
            "source": "whitney",
            "venue_name": "Whitney Museum",
            "venue_address": "99 Gansevoort Street",
            "neighborhood": "Meatpacking District",
            "latitude": 40.7396,
            "longitude": -74.0089
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let event = try decoder.decode(ArtEvent.self, from: json)

        XCTAssertEqual(event.title, "Test Exhibition")
        XCTAssertEqual(event.slug, "test-exhibition")
        XCTAssertEqual(event.status, .onView)
        XCTAssertEqual(event.eventType, .exhibition)
        XCTAssertEqual(event.venueName, "Whitney Museum")
        XCTAssertNotNil(event.coordinate)
        XCTAssertEqual(event.coordinate?.latitude, 40.7396, accuracy: 0.0001)
    }

    func testEventStatusDisplayNames() {
        XCTAssertEqual(EventStatus.onView.displayName, "On View")
        XCTAssertEqual(EventStatus.upcoming.displayName, "Upcoming")
        XCTAssertEqual(EventStatus.closingSoon.displayName, "Closing Soon")
        XCTAssertEqual(EventStatus.past.displayName, "Past")
    }

    func testEventTypeDisplayNames() {
        XCTAssertEqual(EventType.exhibition.displayName, "Exhibition")
        XCTAssertEqual(EventType.popup.displayName, "Pop-up")
        XCTAssertEqual(EventType.event.displayName, "Event")
        XCTAssertEqual(EventType.workshop.displayName, "Workshop")
    }

    func testDateRangeTextWithBothDates() {
        let event = makeEvent(
            startDate: makeDate(year: 2025, month: 1, day: 15),
            endDate: makeDate(year: 2025, month: 3, day: 30)
        )

        XCTAssertTrue(event.dateRangeText.contains("–"))
    }

    func testDateRangeTextWithEndDateOnly() {
        let event = makeEvent(
            startDate: nil,
            endDate: makeDate(year: 2025, month: 3, day: 30)
        )

        XCTAssertTrue(event.dateRangeText.hasPrefix("Through"))
    }

    func testDateRangeTextWithStartDateOnly() {
        let event = makeEvent(
            startDate: makeDate(year: 2025, month: 3, day: 8),
            endDate: nil
        )

        XCTAssertTrue(event.dateRangeText.hasPrefix("Opens"))
    }

    func testDateRangeTextWithNoDates() {
        let event = makeEvent(startDate: nil, endDate: nil)

        XCTAssertEqual(event.dateRangeText, "Ongoing")
    }

    func testCoordinateWithValidLocation() {
        let event = makeEvent(latitude: 40.7396, longitude: -74.0089)

        XCTAssertNotNil(event.coordinate)
        XCTAssertEqual(event.coordinate?.latitude, 40.7396, accuracy: 0.0001)
        XCTAssertEqual(event.coordinate?.longitude, -74.0089, accuracy: 0.0001)
    }

    func testCoordinateWithMissingLocation() {
        let event = makeEvent(latitude: nil, longitude: nil)

        XCTAssertNil(event.coordinate)
    }

    // MARK: - Helpers

    private func makeEvent(
        startDate: Date? = nil,
        endDate: Date? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil
    ) -> ArtEvent {
        ArtEvent(
            id: UUID(),
            title: "Test",
            slug: "test",
            description: nil,
            startDate: startDate,
            endDate: endDate,
            eventType: .exhibition,
            status: .onView,
            imageUrl: nil,
            ticketUrl: nil,
            sourceUrl: URL(string: "https://example.com")!,
            source: "test",
            venueName: "Test Venue",
            venueAddress: nil,
            neighborhood: nil,
            latitude: latitude,
            longitude: longitude
        )
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return Calendar.current.date(from: components)!
    }
}
