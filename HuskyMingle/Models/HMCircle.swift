import Foundation

/// A private named group of users — "my CS 4530 classmates", "my co-op cohort", etc.
/// Inspired by WhatsApp groups + X (Twitter) Lists.
///
/// Currently fully client-side. Backend follow-up: a `Circle` Prisma model with
/// `name`, `emoji`, `creatorId`, `memberIds[]`; extend `Conversation` participants
/// from 1:1 to many for group chat.
struct HMCircle: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    var emoji: String
    var memberHandles: [String]   // usernames (so deletion of users elsewhere doesn't orphan)
    let createdAt: Date

    init(id: String = UUID().uuidString,
         name: String,
         emoji: String = "👥",
         memberHandles: [String] = [],
         createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.emoji = emoji
        self.memberHandles = memberHandles
        self.createdAt = createdAt
    }
}
