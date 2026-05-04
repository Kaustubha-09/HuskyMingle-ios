import SwiftUI

struct EventsView: View {
    @State private var events: [Event] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var rsvpedIds: Set<String> = []

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        Group {
            if isLoading && events.isEmpty {
                ProgressView("Loading events...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = errorMessage, events.isEmpty {
                ContentUnavailableView {
                    Label("Failed to Load", systemImage: "calendar.badge.exclamationmark")
                } description: {
                    Text(error)
                } actions: {
                    Button("Retry") { Task { await loadEvents() } }
                        .buttonStyle(.borderedProminent).tint(huskyRed)
                }
            } else {
                List(events) { event in
                    EventRowView(event: event, isRsvped: rsvpedIds.contains(event.id)) {
                        await toggleRSVP(event)
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }
                .listStyle(.plain)
                .refreshable { await loadEvents() }
            }
        }
        .navigationTitle("Events")
        .navigationBarTitleDisplayMode(.large)
        .task { await loadEvents() }
    }

    private func loadEvents() async {
        isLoading = true
        errorMessage = nil
        do {
            let response: EventsResponse = try await APIService.shared.get("/events?limit=100")
            events = response.resolved
            rsvpedIds = Set(events.compactMap { $0.isRsvped == true ? $0.id : nil })
        } catch {
            do {
                let direct: [Event] = try await APIService.shared.get("/events?limit=100")
                events = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }

    private func toggleRSVP(_ event: Event) async {
        let path = rsvpedIds.contains(event.id) ? "/events/\(event.id)/unrsvp" : "/events/\(event.id)/rsvp"
        struct Empty: Decodable {}
        struct EmptyBody: Encodable {}
        do {
            let _: Empty = try await APIService.shared.post(path, body: EmptyBody())
            if rsvpedIds.contains(event.id) {
                rsvpedIds.remove(event.id)
            } else {
                rsvpedIds.insert(event.id)
            }
        } catch {}
    }
}

struct EventRowView: View {
    let event: Event
    let isRsvped: Bool
    let onRSVP: () async -> Void

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(event.title)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                    HStack(spacing: 12) {
                        if let date = event.startDate {
                            Label(event.formattedDate, systemImage: "calendar")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        if let loc = event.location {
                            Label(loc, systemImage: "mappin.circle")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                    }
                }
                Spacer()
                Button {
                    Task { await onRSVP() }
                } label: {
                    Text(isRsvped ? "Going" : "RSVP")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(isRsvped ? .white : huskyRed)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(isRsvped ? huskyRed : Color.clear)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(huskyRed, lineWidth: 1.5))
                        .cornerRadius(20)
                }
            }

            if let desc = event.description {
                Text(desc)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            if let count = event.attendeeCount {
                Label("\(count) attending", systemImage: "person.2.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(14)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 1)
    }
}
