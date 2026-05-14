import Foundation

/// A comment on a post. Matches the NestJS backend shape from
/// `GET /posts/:id/comments`, including the top-3 nested replies + total reply count.
struct Comment: Codable, Identifiable {
    let id: String
    let content: String
    let createdAt: String?
    let postId: String?
    let parentId: String?
    let author: Author?
    let replies: [Comment]?
    let count: CountField?

    /// Backend returns `{ _count: { replies: number } }`. We map the underscore
    /// to `count` here because Swift's snake_case conversion doesn't handle the leading `_`.
    struct CountField: Codable {
        let replies: Int?
    }

    enum CodingKeys: String, CodingKey {
        case id, content, createdAt, postId, parentId, author, replies
        case count = "_count"
    }

    var replyCount: Int { count?.replies ?? replies?.count ?? 0 }
}

struct CommentsResponse: ListResponse {
    let comments: [Comment]?
    let data: [Comment]?
    let items: [Comment]?

    var resolved: [Comment] {
        comments ?? data ?? items ?? []
    }
}
