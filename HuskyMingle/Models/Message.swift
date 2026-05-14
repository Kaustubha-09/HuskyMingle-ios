import Foundation

struct Message: Codable, Identifiable {
    let id: String
    let content: String
    let senderId: String?
    let receiverId: String?
    let createdAt: String?
    let isRead: Bool?
    let sender: Author?

    var isFromCurrentUser: Bool {
        guard let senderId = senderId,
              let myId = TokenStore.shared.userId else { return false }
        return senderId == myId
    }
}

struct Conversation: Codable, Identifiable {
    let id: String
    let participant: Author?
    let lastMessage: Message?
    let unreadCount: Int?
    let updatedAt: String?

    var otherUserName: String {
        participant?.displayName ?? "Unknown"
    }

    var lastMessagePreview: String {
        lastMessage?.content ?? "No messages yet"
    }
}

struct ConversationsResponse: ListResponse {
    let conversations: [Conversation]?
    let data: [Conversation]?
    let items: [Conversation]?

    var resolved: [Conversation] {
        conversations ?? data ?? items ?? []
    }
}

struct MessagesResponse: ListResponse {
    let messages: [Message]?
    let data: [Message]?
    let items: [Message]?

    var resolved: [Message] {
        messages ?? data ?? items ?? []
    }
}
