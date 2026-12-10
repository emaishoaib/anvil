import AppKit
import ClaudeKit
import Observation

/// One chat in AI mode, from before its first prompt is sent until it is left: the prompt being typed, the session once there is one, and whether it is about to be discarded. Discarding lets Claude Code go, and then tells whoever holds the chat.
@Observable final class ChatModel {
    let signIn: ClaudeSignIn
    let update: ClaudeUpdate
    private(set) var session: ClaudeChatSession?
    private(set) var isAboutToDiscard = false
    var prompt = "" {
        didSet { isAboutToDiscard = false }
    }
    @ObservationIgnored var onLeave: () -> Void = {}

    init(signIn: ClaudeSignIn, update: ClaudeUpdate) {
        self.signIn = signIn
        self.update = update
    }

    var isStarted: Bool { session != nil }

    var isPromptEmpty: Bool {
        prompt.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var placeholder: String {
        SearchMode.askClaude.placeholder
    }

    var state: ChatState {
        if let session {
            if isAboutToDiscard { return .aboutToDiscard }
            if session.isAnswering { return .answering }
            switch update.state {
            case .needed, .failed: return .outdated
            case .updating: return .updating
            case .notNeeded: break
            }
            return .started
        }
        return switch signIn.state {
        case .signedOut: .signedOut
        case .signingIn: .signingIn
        case .signedIn, .unknown: .notStarted
        }
    }

    func sendPrompt() {
        let text = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, canSend else { return NSSound.beep() }
        send(text)
        prompt = ""
    }

    private var canSend: Bool {
        session?.isAnswering != true && update.state != .updating
    }

    private func send(_ text: String, image: Data? = nil) {
        let session = session ?? ClaudeChatSession(update: update)
        self.session = session
        update.forget()
        session.send(text, image: image)
    }

    /// Signs Claude Code in, and once it is signed in, sends the prompt waiting in the field, if there is one.
    func signInToClaude() {
        signIn.signIn { [weak self] in
            guard let self, !isPromptEmpty else { return }
            sendPrompt()
        }
    }

    /// Updates Claude Code, and once it is updated, sends again the prompt that found it too old, with its image if it had one.
    func updateClaude() {
        update.update { [weak self] in
            guard let self, let turn = session?.turns.last, canSend else { return }
            send(turn.prompt, image: turn.image)
        }
    }

    func stop() {
        session?.stop()
    }

    /// Discards the chat straight away when nothing was sent yet or it is already about to be discarded, and otherwise says first that it will be.
    func leave() {
        guard isStarted, !isAboutToDiscard else { return discard() }
        isAboutToDiscard = true
    }

    private func discard() {
        session?.end()
        isAboutToDiscard = false
        onLeave()
    }

    /// Lets Claude Code go, as when the search bar starts afresh.
    func end() {
        session?.end()
    }
}
