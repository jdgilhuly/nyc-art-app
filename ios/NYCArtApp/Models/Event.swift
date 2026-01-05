import Foundation
import CoreLocation

struct ArtEvent: Identifiable, Codable, Equatable {
    let id: UUID
    let title: String
    let slug: String
    let description: String?
    let startDate: Date?
    let endDate: Date?
    let eventType: EventType
    let status: EventStatus
    let imageUrl: URL?
    let ticketUrl: URL?
    let sourceUrl: URL
    let source: String
    let venueName: String
    let venueAddress: String?
    let neighborhood: String?
    let latitude: Double?
    let longitude: Double?

    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    var dateRangeText: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium

        if let start = startDate, let end = endDate {
            return "\(formatter.string(from: start)) – \(formatter.string(from: end))"
        } else if let end = endDate {
            return "Through \(formatter.string(from: end))"
        } else if let start = startDate {
            return "Opens \(formatter.string(from: start))"
        }
        return "Ongoing"
    }

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case slug
        case description
        case startDate = "start_date"
        case endDate = "end_date"
        case eventType = "event_type"
        case status
        case imageUrl = "image_url"
        case ticketUrl = "ticket_url"
        case sourceUrl = "source_url"
        case source
        case venueName = "venue_name"
        case venueAddress = "venue_address"
        case neighborhood
        case latitude
        case longitude
    }
}

enum EventType: String, Codable, CaseIterable {
    case exhibition
    case popup
    case event
    case workshop

    var displayName: String {
        switch self {
        case .exhibition: return "Exhibition"
        case .popup: return "Pop-up"
        case .event: return "Event"
        case .workshop: return "Workshop"
        }
    }
}

enum EventStatus: String, Codable, CaseIterable {
    case upcoming
    case onView = "on_view"
    case closingSoon = "closing_soon"
    case past

    var displayName: String {
        switch self {
        case .upcoming: return "Upcoming"
        case .onView: return "On View"
        case .closingSoon: return "Closing Soon"
        case .past: return "Past"
        }
    }
}
