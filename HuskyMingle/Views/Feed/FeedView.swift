import SwiftUI

struct FeedView: View {
    @StateObject private var vm = FeedViewModel()
    @State private var showNewPost = false

    var body: some View {
        NavigationStack {
            Group {
                if vm.isLoading && vm.posts.isEmpty {
                    ProgressView("Loading feed...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = vm.errorMessage, vm.posts.isEmpty {
                    ContentUnavailableView {
                        Label("Failed to load", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await vm.loadFeed() } }
                            .buttonStyle(.borderedProminent)
                            .tint(AppTheme.Colors.primary)
                    }
                } else if vm.posts.isEmpty {
                    ContentUnavailableView(
                        "No Posts Yet",
                        systemImage: "doc.richtext",
                        description: Text("Follow people or create the first post!")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: AppTheme.Spacing.sm, pinnedViews: [.sectionHeaders]) {
                            // Stories rail always visible at the top.
                            StoriesRingView()
                            Divider()

                            ForEach(vm.posts) { post in
                                NavigationLink {
                                    PostDetailView(post: post)
                                } label: {
                                    PostCardView(post: post)
                                        .padding(.horizontal)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, AppTheme.Spacing.xs)
                    }
                    .refreshable {
                        await vm.loadFeed()
                    }
                }
            }
            .navigationTitle("HuskyMingle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 8) {
                        HuskyMingleLogoView(size: 28, showWordmark: false)
                        Text("Feed")
                            .font(AppTheme.Fonts.headline())
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        Button {
                            showNewPost = true
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                        NavigationLink {
                            NotificationsView()
                        } label: {
                            Image(systemName: "bell")
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                    }
                }
            }
        }
        .task { await vm.loadFeed() }
        .sheet(isPresented: $showNewPost) {
            NewPostView { await vm.loadFeed() }
        }
    }
}

// MARK: - New Post Sheet

struct NewPostView: View {
    @Environment(\.dismiss) var dismiss
    @State private var content = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let onSuccess: () async -> Void

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                TextEditor(text: $content)
                    .font(.body)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(AppTheme.Radius.md)
                    .frame(minHeight: 150)
                    .overlay(
                        Group {
                            if content.isEmpty {
                                Text("What's on your mind, Husky?")
                                    .foregroundColor(.secondary)
                                    .padding(16)
                                    .allowsHitTesting(false)
                            }
                        }, alignment: .topLeading
                    )

                if let error = errorMessage {
                    Text(error).font(.caption).foregroundColor(.red)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("New Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.Colors.primary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task { await submitPost() }
                    } label: {
                        if isLoading {
                            ProgressView()
                        } else {
                            Text("Post").bold().foregroundColor(.white)
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .background(AppTheme.Colors.primary)
                                .cornerRadius(AppTheme.Radius.pill)
                        }
                    }
                    .disabled(content.isEmpty || isLoading)
                }
            }
        }
    }

    private func submitPost() async {
        isLoading = true
        errorMessage = nil
        do {
            struct PostBody: Encodable { let content: String }
            let _: Post = try await APIService.shared.post("/posts", body: PostBody(content: content))
            await onSuccess()
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
