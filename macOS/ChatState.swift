/// How far along the chat in AI mode is, which decides what Return and Escape do and what the footer offers. While Claude Code is signed out, Return signs it in and then sends the prompt in the field, and Escape stops a sign-in still waiting on the browser. While Claude answers, Escape stops it. After that, Escape or going back says the chat will be discarded, and doing either again discards it, while typing in the prompt carries on chatting. That notice shows even while Claude answers, if going back was asked for then. When Claude Code turns out too old to chat, Return updates it and then sends the prompt again, Escape leaves the chat as usual, and while it updates, Escape stops the update.
enum ChatState {
    case signedOut
    case signingIn
    case notStarted
    case started
    case answering
    case outdated
    case updating
    case aboutToDiscard
}
