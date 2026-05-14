import Foundation

struct HMNotification: Codable, Identifiable {
    let id: String
    let type: String?
    let message: String?
    let isRead: Bool?
    let createdAt: String?
    let actor: Author?
    let referenceId: String?

    var icon: String {
        switch type?.lowercased() {
        case "like": return "heart.fill"
        case "comment": return "bubble.right.fill"
        case "follow": return "person.badge.plus"
        case "message": return "message.fill"
        case "event": return "calendar"
        case "job": return "briefcase.fill"
        default: return "bell.fill"
        }
    }
}

struct NotificationsResponse: ListResponse {
    let notifications: [HMNotification]?
    let data: [HMNotification]?
    let items: [HMNotification]?

    var resolved: [HMNotification] {
        notifications ?? data ?? items ?? []
    }
}
