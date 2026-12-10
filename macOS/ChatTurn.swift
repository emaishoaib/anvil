import Foundation

/// One prompt in a chat and its answer, which grows as it streams in. A failed turn holds the reason it failed as its answer, and a stopped turn keeps whatever answer came before it was stopped.
nonisolated struct ChatTurn: Identifiable {
    let id: Int
    let prompt: String
    var answer = ""
    var isFinished = false
    var failed = false
    var wasStopped = false
}
