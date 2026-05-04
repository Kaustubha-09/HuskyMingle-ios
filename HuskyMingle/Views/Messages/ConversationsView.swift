import SwiftUI

struct ConversationsView: View {
    @State private var conversations: [Conversation] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var searchText = ""

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var filtered: [Conversation] {
        guard !searchText.isEmpty else { return conversations }
        return conversations.filter {
            $0.otherUserName.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && conversations.isEmpty {
                    ProgressView("Loading messages...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let error = errorMessage, conversations.isEmpty {
                    ContentUnavailableView {
                        Label("Failed to Load", systemImage: "message.badge.filled.fill")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Retry") { Task { await loadConversations() } }
                            .buttonStyle(.borderedProminent).tint(huskyRed)
                    }
                } else if conversations.isEmpty {
                    ContentUnavailableView(
                        "No Messages",
                        systemImage: "message",
                        description: Text("Start a conversation with a Husky!")
                    )
                } else {
                    List(filtered) { conversation in
                        NavigationLink {
                            ChatView(conversation: conversation)
                        } label: {
                            ConversationRowView(conversation: conversation)
                        }
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    }
                    .listStyle(.plain)
                    .searchable(text: $searchText, prompt: "Search messages...")
                    .refreshable { await loadConversations() }
                }
            }
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await loadConversations() }
    }

    private func loadConversations() async {
        isLoading = true
        errorMessage = nil
        do {
            let response: ConversationsResponse = try await APIService.shared.get("/messages/conversations")
            conversations = response.resolved
        } catch {
            do {
                let direct: [Conversation] = try await APIService.shared.get("/messages/conversations")
                conversations = direct
            } catch {
                errorMessage = error.localizedDescription
            }
        }
        isLoading = false
    }
}

struct ConversationRowView: View {
    let conversation: Conversation
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(initials: conversation.participant?.initials ?? "?", size: 48)

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(conversation.otherUserName)
                        .font(.subheadline.weight(.semibold))
                    Spacer()
                    if let unread = conversation.unreadCount, unread > 0 {
                        Text("\(unread)")
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 6).padding(.vertical, 3)
                            .background(huskyRed)
                            .clipShape(Capsule())
                    }
                }
                Text(conversation.lastMessagePreview)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
        }
        .padding(10)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
    }
}
