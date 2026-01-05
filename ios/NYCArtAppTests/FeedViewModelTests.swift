import XCTest
@testable import NYCArtApp

final class FeedViewModelTests: XCTestCase {

    @MainActor
    func testInitialState() {
        let viewModel = FeedViewModel()

        XCTAssertTrue(viewModel.events.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.error)
        XCTAssertNil(viewModel.selectedStatus)
        XCTAssertNil(viewModel.selectedNeighborhood)
        XCTAssertNil(viewModel.selectedEventType)
    }

    @MainActor
    func testHasActiveFiltersWhenStatusSet() {
        let viewModel = FeedViewModel()
        viewModel.selectedStatus = .onView

        XCTAssertTrue(viewModel.hasActiveFilters)
    }

    @MainActor
    func testHasActiveFiltersWhenNeighborhoodSet() {
        let viewModel = FeedViewModel()
        viewModel.selectedNeighborhood = "Chelsea"

        XCTAssertTrue(viewModel.hasActiveFilters)
    }

    @MainActor
    func testHasActiveFiltersWhenEventTypeSet() {
        let viewModel = FeedViewModel()
        viewModel.selectedEventType = .popup

        XCTAssertTrue(viewModel.hasActiveFilters)
    }

    @MainActor
    func testHasNoActiveFiltersInitially() {
        let viewModel = FeedViewModel()

        XCTAssertFalse(viewModel.hasActiveFilters)
    }

    @MainActor
    func testNeighborhoodsReturnsUniqueValues() {
        let viewModel = FeedViewModel()
        viewModel.events = [
            makeEvent(neighborhood: "Chelsea"),
            makeEvent(neighborhood: "Chelsea"),
            makeEvent(neighborhood: "SoHo"),
            makeEvent(neighborhood: nil)
        ]

        let neighborhoods = viewModel.neighborhoods

        XCTAssertEqual(neighborhoods.count, 2)
        XCTAssertTrue(neighborhoods.contains("Chelsea"))
        XCTAssertTrue(neighborhoods.contains("SoHo"))
    }

    @MainActor
    func testNeighborhoodsAreSorted() {
        let viewModel = FeedViewModel()
        viewModel.events = [
            makeEvent(neighborhood: "SoHo"),
            makeEvent(neighborhood: "Chelsea"),
            makeEvent(neighborhood: "Tribeca")
        ]

        let neighborhoods = viewModel.neighborhoods

        XCTAssertEqual(neighborhoods, ["Chelsea", "SoHo", "Tribeca"])
    }

    // MARK: - Helpers

    private func makeEvent(neighborhood: String?) -> ArtEvent {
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
            neighborhood: neighborhood,
            latitude: nil,
            longitude: nil
        )
    }
}
