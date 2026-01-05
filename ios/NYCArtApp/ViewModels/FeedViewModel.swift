import Foundation
import Combine

@MainActor
class FeedViewModel: ObservableObject {
    @Published var events: [ArtEvent] = []
    @Published var isLoading = false
    @Published var error: Error?
    @Published var selectedStatus: EventStatus?
    @Published var selectedNeighborhood: String?
    @Published var selectedEventType: EventType?

    private let supabaseService: SupabaseService

    init(supabaseService: SupabaseService = .shared) {
        self.supabaseService = supabaseService
    }

    func loadEvents() async {
        isLoading = true
        error = nil

        do {
            events = try await supabaseService.fetchEvents(
                status: selectedStatus,
                neighborhood: selectedNeighborhood,
                eventType: selectedEventType
            )
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func applyFilters(status: EventStatus?, neighborhood: String?, eventType: EventType?) async {
        selectedStatus = status
        selectedNeighborhood = neighborhood
        selectedEventType = eventType
        await loadEvents()
    }

    func clearFilters() async {
        selectedStatus = nil
        selectedNeighborhood = nil
        selectedEventType = nil
        await loadEvents()
    }

    var neighborhoods: [String] {
        Array(Set(events.compactMap { $0.neighborhood })).sorted()
    }

    var hasActiveFilters: Bool {
        selectedStatus != nil || selectedNeighborhood != nil || selectedEventType != nil
    }
}
