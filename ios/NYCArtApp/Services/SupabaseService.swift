import Foundation

actor SupabaseService {
    static let shared = SupabaseService()

    private let baseURL: URL
    private let apiKey: String
    private let session: URLSession

    private init() {
        // These should be loaded from environment/config in production
        self.baseURL = URL(string: ProcessInfo.processInfo.environment["SUPABASE_URL"] ?? "https://your-project.supabase.co")!
        self.apiKey = ProcessInfo.processInfo.environment["SUPABASE_ANON_KEY"] ?? ""
        self.session = URLSession.shared
    }

    private func makeRequest(endpoint: String, query: [String: String] = [:]) async throws -> Data {
        var components = URLComponents(url: baseURL.appendingPathComponent("rest/v1").appendingPathComponent(endpoint), resolvingAgainstBaseURL: false)!
        components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }

        var request = URLRequest(url: components.url!)
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw SupabaseError.requestFailed
        }

        return data
    }

    func fetchEvents(
        status: EventStatus? = nil,
        neighborhood: String? = nil,
        eventType: EventType? = nil,
        limit: Int = 50
    ) async throws -> [ArtEvent] {
        var query: [String: String] = [
            "select": "*",
            "order": "start_date.asc",
            "limit": String(limit)
        ]

        if let status = status {
            query["status"] = "eq.\(status.rawValue)"
        }

        if let neighborhood = neighborhood {
            query["neighborhood"] = "eq.\(neighborhood)"
        }

        if let eventType = eventType {
            query["event_type"] = "eq.\(eventType.rawValue)"
        }

        let data = try await makeRequest(endpoint: "events_with_venues", query: query)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([ArtEvent].self, from: data)
    }

    func fetchEventsNearLocation(
        latitude: Double,
        longitude: Double,
        radiusMeters: Int = 5000,
        limit: Int = 50
    ) async throws -> [ArtEvent] {
        var components = URLComponents(url: baseURL.appendingPathComponent("rest/v1/rpc/get_events_near_location"), resolvingAgainstBaseURL: false)!

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "apikey")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "lat": latitude,
            "lon": longitude,
            "radius_meters": radiusMeters,
            "limit_count": limit
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw SupabaseError.requestFailed
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([ArtEvent].self, from: data)
    }
}

enum SupabaseError: Error {
    case requestFailed
    case decodingFailed
}
