import Foundation

/// One prompt in a chat, with the PNG image sent alongside it from here if there was one, the tools Claude used while answering it, and its answer, which grows as it streams in. A failed turn holds the reason it failed as its answer, and a stopped turn keeps whatever answer came before it was stopped.
nonisolated struct ChatTurn: Identifiable {
    let id: Int
    let prompt: String
    var image: Data? = nil
    var tools: [ChatTool] = []
    var answer = ""
    var isFinished = false
    var failed = false
    var wasStopped = false
}

/// A tool Claude used during a turn, described in a few plain words, and whether it is still running.
nonisolated struct ChatTool: Identifiable {
    enum State {
        case running
        case finished
        case failed
    }

    let id: String
    let summary: String
    var state = State.running
}
