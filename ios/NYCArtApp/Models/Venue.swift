import Foundation
import CoreLocation

struct Venue: Identifiable, Codable, Equatable {
    let id: UUID
    let name: String
    let slug: String
    let address: String?
    let neighborhood: String?
    let borough: String?
    let latitude: Double?
    let longitude: Double?
    let websiteUrl: URL?
    let source: String

    var coordinate: CLLocationCoordinate2D? {
        guard let lat = latitude, let lon = longitude else { return nil }
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case slug
        case address
        case neighborhood
        case borough
        case latitude
        case longitude
        case websiteUrl = "website_url"
        case source
    }
}
