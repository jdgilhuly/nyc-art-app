import SwiftUI
import MapKit

struct MapTabView: View {
    @StateObject private var viewModel = MapViewModel()

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(coordinateRegion: $viewModel.region, annotationItems: viewModel.events.filter { $0.coordinate != nil }) { event in
                    MapAnnotation(coordinate: event.coordinate!) {
                        EventMapPin(
                            event: event,
                            isSelected: viewModel.selectedEvent?.id == event.id
                        ) {
                            viewModel.selectEvent(event)
                        }
                    }
                }
                .ignoresSafeArea(edges: .top)

                if let selectedEvent = viewModel.selectedEvent {
                    EventPreviewCard(event: selectedEvent)
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .animation(.spring(), value: viewModel.selectedEvent)
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadEventsForRegion()
            }
            .onChange(of: viewModel.region.center.latitude) { _, _ in
                Task {
                    await viewModel.loadEventsForRegion()
                }
            }
        }
    }
}

struct EventMapPin: View {
    let event: ArtEvent
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                Image(systemName: "paintpalette.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(isSelected ? Color.blue : statusColor)
                    .clipShape(Circle())
                    .shadow(radius: 2)

                Image(systemName: "triangle.fill")
                    .font(.caption2)
                    .foregroundStyle(isSelected ? Color.blue : statusColor)
                    .rotationEffect(.degrees(180))
                    .offset(y: -3)
            }
        }
        .scaleEffect(isSelected ? 1.2 : 1.0)
        .animation(.spring(), value: isSelected)
    }

    private var statusColor: Color {
        switch event.status {
        case .onView: return .green
        case .upcoming: return .orange
        case .closingSoon: return .red
        case .past: return .gray
        }
    }
}

struct EventPreviewCard: View {
    let event: ArtEvent

    var body: some View {
        NavigationLink(destination: EventDetailView(event: event)) {
            HStack(spacing: 12) {
                AsyncImage(url: event.imageUrl) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                }
                .frame(width: 60, height: 60)
                .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title)
                        .font(.headline)
                        .lineLimit(1)
                        .foregroundStyle(.primary)

                    Text(event.venueName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Text(event.dateRangeText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(radius: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    MapTabView()
}
