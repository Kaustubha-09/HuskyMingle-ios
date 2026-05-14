import Foundation

struct Post: Codable, Identifiable {
    let id: String
    let content: String
    let likeCount: Int
    let commentCount: Int
    let createdAt: String
    let author: Author?
    let hashtags: [String]
    let imageUrl: String?
    let isLiked: Bool?

    init(id: String, content: String, likeCount: Int = 0, commentCount: Int = 0,
         createdAt: String = "", author: Author? = nil, hashtags: [String] = [],
         imageUrl: String? = nil, isLiked: Bool? = nil) {
        self.id = id
        self.content = content
        self.likeCount = likeCount
        self.commentCount = commentCount
        self.createdAt = createdAt
        self.author = author
        self.hashtags = hashtags
        self.imageUrl = imageUrl
        self.isLiked = isLiked
    }
}

struct PostsResponse: ListResponse {
    let posts: [Post]?
    let data: [Post]?
    let items: [Post]?

    var resolved: [Post] {
        posts ?? data ?? items ?? []
    }
}
