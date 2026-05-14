import Foundation

struct MatchUser: Codable, Identifiable {
    let id: String
    let username: String?
    let name: String?
    let avatar: String?
    let matchScore: Double?
    let university: String?
    let major: String?
    let interests: [String]?
    let skills: [String]?
    let isFollowing: Bool?
    let bio: String?

    var displayName: String {
        name ?? username ?? "Husky"
    }

    /// Match score normalized to 0…100.
    /// The backend has shipped both shapes over time — early seeds emit a 0..1 fraction,
    /// newer entries emit a 0..100 percentage. We detect by magnitude and clamp.
    var matchPercentage: Int {
        let raw = matchScore ?? 0
        let pct = raw <= 1.0 ? raw * 100 : raw
        return max(0, min(100, Int(pct.rounded())))
    }

    var initials: String {
        let n = displayName
        let parts = n.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(n.prefix(2)).uppercased()
    }
}

struct MatchesResponse: ListResponse {
    let recommendations: [MatchUser]?
    let matches: [MatchUser]?
    let data: [MatchUser]?
    let users: [MatchUser]?

    var resolved: [MatchUser] {
        recommendations ?? matches ?? data ?? users ?? []
    }
}

struct Community: Codable, Identifiable {
    let id: String
    let name: String
    let description: String?
    let memberCount: Int?
    let imageUrl: String?
    let tags: [String]?
    let isJoined: Bool?
}

struct CommunitiesResponse: ListResponse {
    let communities: [Community]?
    let data: [Community]?
    let items: [Community]?

    var resolved: [Community] {
        communities ?? data ?? items ?? []
    }
}

struct MarketplaceItem: Codable, Identifiable {
    let id: String
    let title: String
    let description: String?
    let price: Double?
    let imageUrl: String?
    let condition: String?
    let seller: Author?
    let category: String?
}

struct MarketplaceResponse: ListResponse {
    let items: [MarketplaceItem]?
    let data: [MarketplaceItem]?
    let listings: [MarketplaceItem]?

    var resolved: [MarketplaceItem] {
        items ?? data ?? listings ?? []
    }
}

struct Poll: Codable, Identifiable {
    let id: String
    let question: String
    let options: [PollOption]?
    let totalVotes: Int?
    let createdAt: String?
    let author: Author?
    let hasVoted: Bool?
}

struct PollOption: Codable, Identifiable {
    let id: String
    let text: String
    let voteCount: Int?
}

struct PollsResponse: ListResponse {
    let polls: [Poll]?
    let data: [Poll]?
    let items: [Poll]?

    var resolved: [Poll] {
        polls ?? data ?? items ?? []
    }
}

struct QAPost: Codable, Identifiable {
    let id: String
    let question: String
    let body: String?
    let answerCount: Int?
    let voteCount: Int?
    let tags: [String]?
    let author: Author?
    let createdAt: String?
    let isAnswered: Bool?
}

struct QAResponse: ListResponse {
    let questions: [QAPost]?
    let data: [QAPost]?
    let items: [QAPost]?

    var resolved: [QAPost] {
        questions ?? data ?? items ?? []
    }
}

struct Course: Codable, Identifiable {
    let id: String
    let title: String
    let code: String?
    let instructor: String?
    let credits: Int?
    let description: String?
    let rating: Double?
    let enrolledCount: Int?
    let tags: [String]?
}

struct CoursesResponse: ListResponse {
    let courses: [Course]?
    let data: [Course]?
    let items: [Course]?

    var resolved: [Course] {
        courses ?? data ?? items ?? []
    }
}

struct AudioRoom: Codable, Identifiable {
    let id: String
    let title: String
    let host: Author?
    let listenerCount: Int?
    let topic: String?
    let isLive: Bool?
    let tags: [String]?
}

struct AudioResponse: ListResponse {
    let rooms: [AudioRoom]?
    let data: [AudioRoom]?
    let items: [AudioRoom]?

    var resolved: [AudioRoom] {
        rooms ?? data ?? items ?? []
    }
}

struct Reel: Codable, Identifiable {
    let id: String
    let videoUrl: String?
    let thumbnailUrl: String?
    let caption: String?
    let author: Author?
    let likeCount: Int?
    let commentCount: Int?
    let viewCount: Int?
}

struct ReelsResponse: ListResponse {
    let reels: [Reel]?
    let data: [Reel]?
    let items: [Reel]?

    var resolved: [Reel] {
        reels ?? data ?? items ?? []
    }
}

struct LiveStream: Codable, Identifiable {
    let id: String
    let title: String
    let host: Author?
    let viewerCount: Int?
    let thumbnailUrl: String?
    let topic: String?
    let isActive: Bool?
}

struct LiveStreamsResponse: ListResponse {
    let streams: [LiveStream]?
    let data: [LiveStream]?
    let items: [LiveStream]?

    var resolved: [LiveStream] {
        streams ?? data ?? items ?? []
    }
}

struct BookmarkItem: Codable, Identifiable {
    let id: String
    let type: String?
    let post: Post?
    let event: Event?
    let job: Job?
    let createdAt: String?
}

struct BookmarksResponse: ListResponse {
    let bookmarks: [BookmarkItem]?
    let data: [BookmarkItem]?
    let items: [BookmarkItem]?

    var resolved: [BookmarkItem] {
        bookmarks ?? data ?? items ?? []
    }
}

struct GamingItem: Codable, Identifiable {
    let id: String
    let title: String
    let description: String?
    let game: String?
    let hostName: String?
    let playerCount: Int?
    let maxPlayers: Int?
    let scheduledAt: String?
    let tags: [String]?
}

struct GamingResponse: ListResponse {
    let games: [GamingItem]?
    let sessions: [GamingItem]?
    let data: [GamingItem]?
    let items: [GamingItem]?

    var resolved: [GamingItem] {
        games ?? sessions ?? data ?? items ?? []
    }
}

struct SearchResult: Codable, Identifiable {
    let id: String
    let type: String?
    let title: String?
    let subtitle: String?
    let imageUrl: String?
}

struct SearchResponse: ListResponse {
    let results: [SearchResult]?
    let data: [SearchResult]?
    let users: [SearchResult]?
    let posts: [SearchResult]?

    var resolved: [SearchResult] {
        results ?? data ?? []
    }
}
