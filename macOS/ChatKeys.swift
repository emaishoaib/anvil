import AppKit
import Carbon.HIToolbox

/// The keys a chat answers wherever it is shown. Shift Return starts a new line in the prompt, and up and down move through its lines. Return signs Claude Code in when it is signed out and updates it when it is too old, and Escape cancels either. Escape stops an answer, says the chat will be discarded, and discards it when pressed again. Otherwise Return sends the prompt.
enum ChatKeys {
    enum Outcome {
        case handled
        case leftToField
        case notForChat
    }

    static func handle(_ keyCode: Int, modifiers: NSEvent.ModifierFlags, in chat: ChatModel, editor: NSTextView?) -> Outcome {
        if keyCode == kVK_Return, modifiers.contains(.shift), let editor {
            editor.insertNewlineIgnoringFieldEditor(nil)
            return .handled
        }
        if keyCode == kVK_UpArrow || keyCode == kVK_DownArrow { return .leftToField }
        if signIn(keyCode, in: chat) || update(keyCode, in: chat) || ending(keyCode, in: chat) { return .handled }
        if keyCode == kVK_Return || keyCode == kVK_ANSI_KeypadEnter, modifiers.intersection([.command, .option, .control]).isEmpty {
            chat.sendPrompt()
            return .handled
        }
        return .notForChat
    }

    private static func signIn(_ keyCode: Int, in chat: ChatModel) -> Bool {
        switch (chat.state, keyCode) {
        case (.signedOut, kVK_Return), (.signedOut, kVK_ANSI_KeypadEnter): chat.signInToClaude()
        case (.signingIn, kVK_Escape): chat.signIn.cancel()
        default: return false
        }
        return true
    }

    private static func update(_ keyCode: Int, in chat: ChatModel) -> Bool {
        switch (chat.state, keyCode) {
        case (.outdated, kVK_Return), (.outdated, kVK_ANSI_KeypadEnter): chat.updateClaude()
        case (.updating, kVK_Escape): chat.update.cancel()
        default: return false
        }
        return true
    }

    private static func ending(_ keyCode: Int, in chat: ChatModel) -> Bool {
        switch (chat.state, keyCode) {
        case (.answering, kVK_Escape): chat.stop()
        case (.started, kVK_Escape), (.outdated, kVK_Escape), (.aboutToDiscard, kVK_Escape): chat.leave()
        default: return false
        }
        return true
    }
}
