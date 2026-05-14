import SwiftUI

@MainActor
final class PostDetailViewModel: ObservableObject {
    @Published var comments: [Comment] = []
    @Published var isLoading = false
    @Published var isSending = false
    @Published var errorMessage: String?
    @Published var draft = ""
    /// Set when the user taps "Reply" on an existing comment. The composer
    /// submits with `parentId = replyingTo.id` so the backend nests it.
    @Published var replyingTo: Comment?

    let post: Post
    private let api: APIService

    init(post: Post, api: APIService = .shared) {
        self.post = post
        self.api = api
    }

    func loadComments() async {
        isLoading = true
        errorMessage = nil
        do {
            comments = try await api.getList(
                CommentsResponse.self,
                path: "/posts/\(post.id)/comments?limit=50"
            )
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func startReply(to comment: Comment) {
        replyingTo = comment
    }

    func cancelReply() {
        replyingTo = nil
    }

    func submitComment() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        let pending = text
        let parent = replyingTo
        draft = ""
        replyingTo = nil
        isSending = true
        defer { isSending = false }

        struct CommentBody: Encodable {
            let content: String
            let parentId: String?
        }
        do {
            let created: Comment = try await api.post(
                "/posts/\(post.id)/comments",
                body: CommentBody(content: pending, parentId: parent?.id)
            )
            HapticService.trigger(.success)
            if let parent = parent,
               let idx = comments.firstIndex(where: { $0.id == parent.id }) {
                // Splice the new reply into the parent's replies array.
                let existing = comments[idx]
                let updatedReplies = (existing.replies ?? []) + [created]
                let updatedCount = Comment.CountField(replies: (existing.count?.replies ?? 0) + 1)
                comments[idx] = Comment(
                    id: existing.id, content: existing.content,
                    createdAt: existing.createdAt, postId: existing.postId,
                    parentId: existing.parentId, author: existing.author,
                    replies: updatedReplies, count: updatedCount
                )
            } else {
                comments.insert(created, at: 0)
            }
        } catch {
            errorMessage = error.localizedDescription
            draft = pending
            replyingTo = parent
        }
    }
}
