import SwiftUI

/// The chat's name at the top of AI mode, or the word Chat before a chat starts.
struct ChatName: View {
    let chat: ChatModel

    var body: some View {
        Text(chat.session?.title ?? "Chat")
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .truncationMode(.tail)
    }
}
