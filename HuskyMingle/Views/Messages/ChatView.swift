import SwiftUI

struct ChatView: View {
    let conversation: Conversation

    @State private var messages: [Message] = []
    @State private var isLoading = false
    @State private var newMessage = ""
    @State private var isSending = false

    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)
    private let gold = Color(red: 255/255, green: 215/255, blue: 0)

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: messages.count) { _, _ in
                    if let last = messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Input bar
            HStack(spacing: 12) {
                TextField("Message...", text: $newMessage)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                    .cornerRadius(24)

                Button {
                    Task { await sendMessage() }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding(10)
                        .background(newMessage.isEmpty ? Color.gray : huskyRed)
                        .clipShape(Circle())
                }
                .disabled(newMessage.isEmpty || isSending)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color(.systemBackground))
        }
        .navigationTitle(conversation.otherUserName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadMessages() }
    }

    private func loadMessages() async {
        isLoading = true
        do {
            let response: MessagesResponse = try await APIService.shared.get("/messages/\(conversation.id)")
            messages = response.resolved
        } catch {
            do {
                let direct: [Message] = try await APIService.shared.get("/messages/\(conversation.id)")
                messages = direct
            } catch {}
        }
        isLoading = false
    }

    private func sendMessage() async {
        guard !newMessage.isEmpty else { return }
        let text = newMessage
        newMessage = ""
        isSending = true
        do {
            struct SendBody: Encodable { let content: String; let conversationId: String }
            let msg: Message = try await APIService.shared.post("/messages", body: SendBody(content: text, conversationId: conversation.id))
            messages.append(msg)
        } catch {}
        isSending = false
    }
}

struct MessageBubble: View {
    let message: Message
    private let huskyRed = Color(red: 139/255, green: 0, blue: 0)

    var body: some View {
        HStack {
            if message.isFromCurrentUser { Spacer(minLength: 60) }

            Text(message.content)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(message.isFromCurrentUser ? huskyRed : Color(.systemGray5))
                .foregroundColor(message.isFromCurrentUser ? .white : .primary)
                .cornerRadius(18)

            if !message.isFromCurrentUser { Spacer(minLength: 60) }
        }
    }
}
