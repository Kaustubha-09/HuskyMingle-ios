import SwiftUI

struct FeedView: View {
    @State private var posts: [Post] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showNewPost = false

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && posts.isEmpty {
                    ProgressView("Loading feed...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage, posts.isEmpty {
                    ContentUnavailableView {
                        Label("Failed to load", systemImage: "exclamationmark.triangle")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await loadFeed() } }
                            .buttonStyle(.borderedProminent)
                            .tint(huskyRed)
                    }
                } else if posts.isEmpty {
                    ContentUnavailableView(
                        "No Posts Yet",
                        systemImage: "doc.richtext",
                        description: Text("Follow people or create the first post!")
                    )
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(posts) { post in
                                PostCardView(post: post)
                                    .padding(.horizontal)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                    .refreshable {
                        await loadFeed()
                    }
                }
            }
            .navigationTitle("HuskyMingle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        ZStack {
                            Circle().fill(huskyRed).frame(width: 28, height: 28)
                            Text("HM").font(.caption.bold()).foregroundColor(gold)
                        }
                        Text("Feed")
                            .font(.headline)
                            .foregroundColor(huskyRed)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showNewPost = true
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .foregroundColor(huskyRed)
                        }
                        NavigationLink {
                            NotificationsView()
                        } label: {
                            Image(systemName: "bell")
                                .foregroundColor(huskyRed)
                        }
                    }
                }
            }
        }
        .task { await loadFeed() }
        .sheet(isPresented: $showNewPost) {
            NewPostView { await loadFeed() }
        }
    }

    private func loadFeed() async {
        isLoading = true
        errorMessage = nil
        do {
            // Try paginated response first
            let response: PostsResponse = try await APIService.shared.get("/posts/feed?limit=20")
            posts = response.resolved
        } catch {
            // Try direct array
            do {
                let directPosts: [Post] = try await APIService.shared.get("/posts/feed?limit=20")
                posts = directPosts
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}

// MARK: - New Post Sheet

struct NewPostView: View {
    @Environment(\.dismiss) var dismiss
    @State private var content = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    let onSuccess: () async -> Void

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                TextEditor(text: $content)
                    .font(.body)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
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
                    Button("Cancel") { dismiss() }.foregroundColor(huskyRed)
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
                                .background(huskyRed).cornerRadius(20)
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
