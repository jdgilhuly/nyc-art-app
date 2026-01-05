import XCTest
import MapKit
@testable import NYCArtApp

final class MapViewModelTests: XCTestCase {

    @MainActor
    func testInitialRegionIsNYC() {
        let viewModel = MapViewModel()

        // Should be centered around Manhattan
        XCTAssertEqual(viewModel.region.center.latitude, 40.7580, accuracy: 0.01)
        XCTAssertEqual(viewModel.region.center.longitude, -73.9855, accuracy: 0.01)
    }

    @MainActor
    func testInitialState() {
        let viewModel = MapViewModel()

        XCTAssertTrue(viewModel.events.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
        XCTAssertNil(viewModel.selectedEvent)
    }

    @MainActor
    func testSelectEvent() {
        let viewModel = MapViewModel()
        let event = makeEvent()

        viewModel.selectEvent(event)

        XCTAssertEqual(viewModel.selectedEvent?.id, event.id)
    }

    @MainActor
    func testDeselectEvent() {
        let viewModel = MapViewModel()
        let event = makeEvent()

        viewModel.selectEvent(event)
        viewModel.selectEvent(nil)

        XCTAssertNil(viewModel.selectedEvent)
    }

    @MainActor
    func testCenterOnEventUpdatesRegion() {
        let viewModel = MapViewModel()
        let event = makeEvent(latitude: 40.7794, longitude: -73.9632)

        viewModel.centerOnEvent(event)

        XCTAssertEqual(viewModel.region.center.latitude, 40.7794, accuracy: 0.0001)
        XCTAssertEqual(viewModel.region.center.longitude, -73.9632, accuracy: 0.0001)
        XCTAssertEqual(viewModel.selectedEvent?.id, event.id)
    }

    @MainActor
    func testCenterOnEventWithoutCoordinateDoesNothing() {
        let viewModel = MapViewModel()
        let originalRegion = viewModel.region
        let event = makeEvent(latitude: nil, longitude: nil)

        viewModel.centerOnEvent(event)

        XCTAssertEqual(viewModel.region.center.latitude, originalRegion.center.latitude, accuracy: 0.0001)
    }

    // MARK: - Helpers

    private func makeEvent(latitude: Double? = 40.7396, longitude: Double? = -74.0089) -> ArtEvent {
        ArtEvent(
            id: UUID(),
            title: "Test",
            slug: "test",
            description: nil,
            startDate: nil,
            endDate: nil,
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
}
