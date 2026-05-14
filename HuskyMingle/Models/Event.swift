import Foundation

struct Event: Codable, Identifiable {
    let id: String
    let title: String
    let description: String?
    let location: String?
    let startDate: String?
    let endDate: String?
    let imageUrl: String?
    let attendeeCount: Int?
    let isRsvped: Bool?
    let organizer: Author?
    let tags: [String]?

    var formattedDate: String {
        guard let startDate = startDate else { return "Date TBD" }
        // Try ISO8601 first
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = isoFormatter.date(from: startDate) {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            return formatter.string(from: date)
        }
        return startDate
    }
}

struct EventsResponse: ListResponse {
    let events: [Event]?
    let data: [Event]?
    let items: [Event]?

    var resolved: [Event] {
        events ?? data ?? items ?? []
    }
}
