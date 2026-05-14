import SwiftUI

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var isSending = false
    @Published var draft = ""

    let conversation: Conversation
    private let api: APIService

    init(conversation: Conversation, api: APIService = .shared) {
        self.conversation = conversation
        self.api = api
    }

    func loadMessages() async {
        isLoading = true
        do {
            messages = try await api.getList(MessagesResponse.self, path: "/messages/\(conversation.id)")
        } catch {
            // Soft fail — empty state will render.
        }
        isLoading = false
    }

    func sendDraft() async {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        draft = ""
        isSending = true
        do {
            struct SendBody: Encodable { let content: String; let conversationId: String }
            let msg: Message = try await api.post(
                "/messages",
                body: SendBody(content: text, conversationId: conversation.id)
            )
            messages.append(msg)
            HapticService.trigger(.soft)
        } catch {
            HapticService.trigger(.error)
            // Restore the draft so the user doesn't lose their text.
            draft = text
        }
        isSending = false
    }
}
