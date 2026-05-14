import SwiftUI

struct PostDetailView: View {
    @StateObject private var vm: PostDetailViewModel
    @FocusState private var composerFocused: Bool

    init(post: Post) {
        _vm = StateObject(wrappedValue: PostDetailViewModel(post: post))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    PostCardView(post: vm.post)
                        .padding(.horizontal)

                    HStack {
                        Text("Comments")
                            .font(AppTheme.Fonts.headline())
                        Spacer()
                        Text("\(vm.comments.count)")
                            .font(AppTheme.Fonts.caption())
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal)
                    .padding(.top, AppTheme.Spacing.xs)

                    commentsList
                }
                .padding(.bottom, AppTheme.Spacing.lg)
            }

            if let replyingTo = vm.replyingTo {
                replyHeader(for: replyingTo)
            }

            Divider()
            composer
        }
        .navigationTitle("Post")
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.loadComments() }
    }

    // MARK: - Comments

    @ViewBuilder
    private var commentsList: some View {
        if vm.isLoading && vm.comments.isEmpty {
            ProgressView()
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.xl)
        } else if let error = vm.errorMessage, vm.comments.isEmpty {
            VStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: "bubble.left.and.bubble.right")
                    .font(.title).foregroundColor(.secondary)
                Text("Couldn't load comments").font(AppTheme.Fonts.subheadline())
                Text(error).font(AppTheme.Fonts.caption())
                    .foregroundColor(.secondary).multilineTextAlignment(.center)
                Button("Retry") { Task { await vm.loadComments() } }
                    .buttonStyle(.borderedProminent).tint(AppTheme.Colors.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AppTheme.Spacing.xl).padding(.horizontal)
        } else if vm.comments.isEmpty {
            VStack(spacing: AppTheme.Spacing.xs) {
                Image(systemName: "bubble.left").font(.title).foregroundColor(.secondary)
                Text("Be the first to comment")
                    .font(AppTheme.Fonts.subheadline()).foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity).padding(.vertical, AppTheme.Spacing.xl)
        } else {
            LazyVStack(spacing: AppTheme.Spacing.sm) {
                ForEach(vm.comments) { comment in
                    CommentThreadView(comment: comment) { replyTarget in
                        vm.startReply(to: replyTarget)
                        composerFocused = true
                    }
                    .padding(.horizontal)
                }
            }
        }
    }

    // MARK: - Reply header (shown above composer)

    @ViewBuilder
    private func replyHeader(for comment: Comment) -> some View {
        HStack(spacing: AppTheme.Spacing.xs) {
            Image(systemName: "arrow.turn.down.right")
                .foregroundColor(AppTheme.Colors.primary)
            Text("Replying to \(comment.author?.displayName ?? "Husky")")
                .font(AppTheme.Fonts.caption(.semibold))
                .foregroundColor(AppTheme.Colors.primary)
            Spacer()
            Button {
                vm.cancelReply()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, AppTheme.Spacing.xs)
        .background(AppTheme.Colors.primarySoft)
    }

    // MARK: - Composer

    @ViewBuilder
    private var composer: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            TextField(vm.replyingTo == nil ? "Add a comment..." : "Write a reply...",
                      text: $vm.draft, axis: .vertical)
                .focused($composerFocused)
                .lineLimit(1...4)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color(.systemGray6))
                .cornerRadius(20)

            Button {
                composerFocused = false
                Task { await vm.submitComment() }
            } label: {
                Image(systemName: "paperplane.fill")
                    .foregroundColor(.white)
                    .padding(10)
                    .background(vm.draft.isEmpty ? Color.gray : AppTheme.Colors.primary)
                    .clipShape(Circle())
            }
            .disabled(vm.draft.isEmpty || vm.isSending)
            .accessibilityLabel("Send")
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .background(AppTheme.Colors.surface)
    }
}

// MARK: - Comment thread (top-level + indented replies)

struct CommentThreadView: View {
    let comment: Comment
    let onReply: (Comment) -> Void
    @State private var expanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.xs) {
            CommentRowView(comment: comment)

            HStack(spacing: AppTheme.Spacing.md) {
                Button {
                    onReply(comment)
                } label: {
                    Label("Reply", systemImage: "arrowshape.turn.up.left")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.plain)
                .foregroundColor(AppTheme.Colors.primary)

                if let replies = comment.replies, !replies.isEmpty {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { expanded.toggle() }
                    } label: {
                        Text(expanded
                             ? "Hide replies"
                             : "View \(comment.replyCount) repl\(comment.replyCount == 1 ? "y" : "ies")")
                            .font(.caption.weight(.medium))
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding(.leading, AppTheme.Spacing.md)

            if expanded, let replies = comment.replies {
                VStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(replies) { reply in
                        HStack(alignment: .top, spacing: 0) {
                            Rectangle()
                                .fill(AppTheme.Colors.primary.opacity(0.3))
                                .frame(width: 2)
                                .padding(.vertical, 4)
                            CommentRowView(comment: reply)
                                .padding(.leading, AppTheme.Spacing.xs)
                        }
                    }
                }
                .padding(.leading, AppTheme.Spacing.lg)
            }
        }
    }
}

// MARK: - Comment row (used for top-level + replies)

struct CommentRowView: View {
    let comment: Comment

    var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.sm) {
            AvatarView(initials: comment.author?.initials ?? "?", size: 36)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: AppTheme.Spacing.xs) {
                    Text(comment.author?.displayName ?? "Husky")
                        .font(.caption.weight(.semibold))
                    Text("·").font(.caption).foregroundColor(.secondary)
                    Text(relativeTime(comment.createdAt))
                        .font(.caption).foregroundColor(.secondary)
                }
                Text(comment.content).font(AppTheme.Fonts.subheadline())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(AppTheme.Spacing.sm)
        .background(AppTheme.Colors.surfaceSecondary)
        .cornerRadius(AppTheme.Radius.md)
    }

    private func relativeTime(_ iso: String?) -> String {
        guard let iso else { return "" }
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = isoFormatter.date(from: iso)
        if date == nil {
            isoFormatter.formatOptions = [.withInternetDateTime]
            date = isoFormatter.date(from: iso)
        }
        guard let d = date else { return "" }
        let diff = Date().timeIntervalSince(d)
        if diff < 60 { return "now" }
        if diff < 3600 { return "\(Int(diff/60))m" }
        if diff < 86400 { return "\(Int(diff/3600))h" }
        return "\(Int(diff/86400))d"
    }
}
