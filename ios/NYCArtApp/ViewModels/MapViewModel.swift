import Foundation
import MapKit
import Combine

@MainActor
class MapViewModel: ObservableObject {
    @Published var events: [ArtEvent] = []
    @Published var isLoading = false
    @Published var error: Error?
    @Published var selectedEvent: ArtEvent?
    @Published var region: MKCoordinateRegion

    private let supabaseService: SupabaseService
    private var loadTask: Task<Void, Never>?

    // Default to NYC Manhattan
    static let defaultRegion = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 40.7580, longitude: -73.9855),
        span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
    )

    init(supabaseService: SupabaseService = .shared) {
        self.supabaseService = supabaseService
        self.region = Self.defaultRegion
    }

    func scheduleLoadEvents() {
        loadTask?.cancel()
        loadTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }
            await loadEventsForRegion()
        }
    }

    func loadEventsForRegion() async {
        isLoading = true
        error = nil

        do {
            events = try await supabaseService.fetchEventsNearLocation(
                latitude: region.center.latitude,
                longitude: region.center.longitude,
                radiusMeters: Int(region.span.latitudeDelta * 111000) // Approximate meters per degree
            )
        } catch {
            self.error = error
        }

        isLoading = false
    }

    func selectEvent(_ event: ArtEvent?) {
        selectedEvent = event
    }

    func centerOnEvent(_ event: ArtEvent) {
        guard let coordinate = event.coordinate else { return }
        region = MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
        )
        selectedEvent = event
    }
}
