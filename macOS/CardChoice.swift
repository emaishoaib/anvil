import SwiftUI

/// A button on the question card at the end of a chat about leaving it. Left and right move the highlight between a card's buttons, and Return presses the highlighted one.
enum CardChoice {
    case keepChatting
    case leave

    static let leaving: [CardChoice] = [.keepChatting, .leave]

    var title: String {
        switch self {
        case .keepChatting: "Keep Chatting"
        case .leave: "Leave"
        }
    }

    var role: ButtonRole? {
        switch self {
        case .leave: .destructive
        case .keepChatting: nil
        }
    }
}
