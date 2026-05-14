import SwiftUI

struct ChatView: View {
    @StateObject private var vm: ChatViewModel

    init(conversation: Conversation) {
        _vm = StateObject(wrappedValue: ChatViewModel(conversation: conversation))
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: AppTheme.Spacing.xs) {
                        ForEach(vm.messages) { message in
                            MessageBubble(message: message)
                                .id(message.id)
                        }
                    }
                    .padding()
                }
                .onChange(of: vm.messages.count) { _, _ in
                    if let last = vm.messages.last {
                        withAnimation {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            HStack(spacing: AppTheme.Spacing.sm) {
                TextField("Message...", text: $vm.draft, axis: .vertical)
                    .lineLimit(1...5)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color(.systemGray6))
                    .cornerRadius(24)

                Button {
                    Task { await vm.sendDraft() }
                } label: {
                    Image(systemName: "paperplane.fill")
                        .foregroundColor(.white)
                        .padding(10)
                        .background(vm.draft.isEmpty ? Color.gray : AppTheme.Colors.primary)
                        .clipShape(Circle())
                }
                .disabled(vm.draft.isEmpty || vm.isSending)
                .accessibilityLabel("Send message")
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(AppTheme.Colors.surface)
        }
        .navigationTitle(vm.conversation.otherUserName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await vm.loadMessages() }
    }
}

struct MessageBubble: View {
    let message: Message

    var body: some View {
        HStack {
            if message.isFromCurrentUser { Spacer(minLength: 60) }

            Text(message.content)
                .font(.subheadline)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(message.isFromCurrentUser ? AppTheme.Colors.primary : Color(.systemGray5))
                .foregroundColor(message.isFromCurrentUser ? .white : .primary)
                .cornerRadius(18)

            if !message.isFromCurrentUser { Spacer(minLength: 60) }
        }
        .accessibilityLabel(message.isFromCurrentUser ? "You: \(message.content)" : message.content)
    }
}
