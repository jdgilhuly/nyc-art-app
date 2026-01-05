import SwiftUI
import MapKit

struct EventDetailView: View {
    let event: ArtEvent
    @State private var isFavorite = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Hero Image
                AsyncImage(url: event.imageUrl) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                }
                .frame(height: 250)
                .clipped()

                VStack(alignment: .leading, spacing: 16) {
                    // Title and Status
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            StatusBadge(status: event.status)
                            Spacer()
                            Button {
                                isFavorite.toggle()
                            } label: {
                                Image(systemName: isFavorite ? "heart.fill" : "heart")
                                    .font(.title2)
                                    .foregroundStyle(isFavorite ? .red : .secondary)
                            }
                        }

                        Text(event.title)
                            .font(.title)
                            .fontWeight(.bold)
                    }

                    // Venue Info
                    VStack(alignment: .leading, spacing: 4) {
                        Label(event.venueName, systemImage: "building.2")
                            .font(.headline)

                        if let address = event.venueAddress {
                            Text(address)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        if let neighborhood = event.neighborhood {
                            Text(neighborhood)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    // Dates
                    VStack(alignment: .leading, spacing: 4) {
                        Label("Dates", systemImage: "calendar")
                            .font(.headline)

                        Text(event.dateRangeText)
                            .font(.subheadline)
                    }

                    // Description
                    if let description = event.description, !description.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("About")
                                .font(.headline)

                            Text(description)
                                .font(.body)
                        }
                    }

                    // Map Preview
                    if let coordinate = event.coordinate {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Location")
                                .font(.headline)

                            Map(coordinateRegion: .constant(MKCoordinateRegion(
                                center: coordinate,
                                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                            )), annotationItems: [event]) { _ in
                                MapMarker(coordinate: coordinate, tint: .blue)
                            }
                            .frame(height: 150)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                            Button {
                                openInMaps()
                            } label: {
                                Label("Get Directions", systemImage: "arrow.triangle.turn.up.right.diamond")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    }

                    // Actions
                    VStack(spacing: 12) {
                        if let ticketUrl = event.ticketUrl {
                            Link(destination: ticketUrl) {
                                Label("Get Tickets", systemImage: "ticket")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                        }

                        Link(destination: event.sourceUrl) {
                            Label("View on Website", systemImage: "safari")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: event.sourceUrl) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
    }

    private func openInMaps() {
        guard let coordinate = event.coordinate else { return }
        let placemark = MKPlacemark(coordinate: coordinate)
        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = event.venueName
        mapItem.openInMaps(launchOptions: [
            MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeWalking
        ])
    }
}

#Preview {
    NavigationStack {
        EventDetailView(event: ArtEvent(
            id: UUID(),
            title: "Sample Exhibition",
            slug: "sample-exhibition",
            description: "This is a sample exhibition description that provides more details about the artwork on display.",
            startDate: Date(),
            endDate: Date().addingTimeInterval(86400 * 30),
            eventType: .exhibition,
            status: .onView,
            imageUrl: nil,
            ticketUrl: nil,
            sourceUrl: URL(string: "https://example.com")!,
            source: "whitney",
            venueName: "Whitney Museum of American Art",
            venueAddress: "99 Gansevoort Street, New York, NY 10014",
            neighborhood: "Meatpacking District",
            latitude: 40.7396,
            longitude: -74.0089
        ))
    }
}
