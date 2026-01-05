import SwiftUI

struct FeedView: View {
    @StateObject private var viewModel = FeedViewModel()
    @State private var showingFilters = false

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading && viewModel.events.isEmpty {
                    ProgressView("Loading events...")
                } else if let error = viewModel.error {
                    ErrorView(error: error) {
                        Task { await viewModel.loadEvents() }
                    }
                } else if viewModel.events.isEmpty {
                    EmptyStateView()
                } else {
                    eventsList
                }
            }
            .navigationTitle("NYC Art")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingFilters = true
                    } label: {
                        Image(systemName: viewModel.hasActiveFilters ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $showingFilters) {
                FilterSheet(viewModel: viewModel)
            }
            .refreshable {
                await viewModel.loadEvents()
            }
            .task {
                await viewModel.loadEvents()
            }
        }
    }

    private var eventsList: some View {
        List(viewModel.events) { event in
            NavigationLink(destination: EventDetailView(event: event)) {
                EventRowView(event: event)
            }
        }
        .listStyle(.plain)
    }
}

struct EventRowView: View {
    let event: ArtEvent

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: event.imageUrl) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
            }
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                    .lineLimit(2)

                Text(event.venueName)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack {
                    StatusBadge(status: event.status)

                    if let neighborhood = event.neighborhood {
                        Text(neighborhood)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Text(event.dateRangeText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct StatusBadge: View {
    let status: EventStatus

    var body: some View {
        Text(status.displayName)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(backgroundColor)
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }

    private var backgroundColor: Color {
        switch status {
        case .onView: return .green
        case .upcoming: return .blue
        case .closingSoon: return .orange
        case .past: return .gray
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView(
            "No Events Found",
            systemImage: "paintpalette",
            description: Text("Check back later for new exhibitions and events.")
        )
    }
}

struct ErrorView: View {
    let error: Error
    let retry: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Error Loading Events", systemImage: "exclamationmark.triangle")
        } description: {
            Text(error.localizedDescription)
        } actions: {
            Button("Retry", action: retry)
                .buttonStyle(.borderedProminent)
        }
    }
}

struct FilterSheet: View {
    @ObservedObject var viewModel: FeedViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Status") {
                    Picker("Status", selection: $viewModel.selectedStatus) {
                        Text("All").tag(nil as EventStatus?)
                        ForEach(EventStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(status as EventStatus?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Event Type") {
                    Picker("Type", selection: $viewModel.selectedEventType) {
                        Text("All").tag(nil as EventType?)
                        ForEach(EventType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type as EventType?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Neighborhood") {
                    Picker("Neighborhood", selection: $viewModel.selectedNeighborhood) {
                        Text("All").tag(nil as String?)
                        ForEach(viewModel.neighborhoods, id: \.self) { neighborhood in
                            Text(neighborhood).tag(neighborhood as String?)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section {
                    Button("Clear Filters") {
                        Task {
                            await viewModel.clearFilters()
                        }
                    }
                    .foregroundStyle(.red)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        Task {
                            await viewModel.loadEvents()
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    FeedView()
}
