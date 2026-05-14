import SwiftUI

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api: APIService

    init(api: APIService = .shared) {
        self.api = api
    }

    func loadFeed() async {
        isLoading = true
        errorMessage = nil
        do {
            posts = try await api.getList(PostsResponse.self, path: "/posts/feed?limit=20")
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func submitPost(content: String) async throws {
        struct PostBody: Encodable { let content: String }
        let _: Post = try await api.post("/posts", body: PostBody(content: content))
        HapticService.trigger(.success)
        await loadFeed()
    }
}
