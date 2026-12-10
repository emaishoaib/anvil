import Foundation

/// One prompt in a chat, with the PNG image sent alongside it from here if there was one, and its answer, which grows as it streams in. A failed turn holds the reason it failed as its answer, and a stopped turn keeps whatever answer came before it was stopped.
nonisolated struct ChatTurn: Identifiable {
    let id: Int
    let prompt: String
    var image: Data? = nil
    var answer = ""
    var isFinished = false
    var failed = false
    var wasStopped = false
}
