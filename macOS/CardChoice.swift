import SwiftUI

/// A button on a question card at the end of a chat: leaving a chat, or answering an approval. Left and right move the highlight between a card's buttons, and Return presses the highlighted one.
enum CardChoice {
    case keepChatting
    case leave
    case deny
    case allow

    static let leaving: [CardChoice] = [.keepChatting, .leave]
    static let approving: [CardChoice] = [.deny, .allow]

    var title: String {
        switch self {
        case .keepChatting: "Keep Chatting"
        case .leave: "Leave"
        case .deny: "Deny"
        case .allow: "Allow"
        }
    }

    var role: ButtonRole? {
        switch self {
        case .leave: .destructive
        case .keepChatting, .deny, .allow: nil
        }
    }
}
