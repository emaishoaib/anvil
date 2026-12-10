import AppKit
import ClaudeKit

/// Saves chats into Claude desktop through the link it answers.
enum ClaudeDesktop {
    private static let bundleID = "com.anthropic.claudefordesktop"
    private static let comingForwardCheckInterval = Duration.milliseconds(100)
    private static let comingForwardWaitChecks = 50

    /// Saves a chat into Claude desktop's Code sessions. A chat with nothing sent yet has no session for Claude desktop to take, and one Claude desktop already has is left alone, since taking it again fails. Claude desktop comes forward as it takes the chat, even though its link is opened in the background, so the search bar is held open meanwhile and takes the keyboard back after, and Claude desktop is hidden again when it was not showing before.
    static func save(_ sessionID: UUID) {
        guard ClaudeSessionFiles.transcript(of: sessionID) != nil, DesktopSessionFiles.session(running: sessionID) == nil else { return }
        let wasShowing = runningApp.map { !$0.isHidden } ?? false
        open(DesktopLinks.resume(sessionID), bringingForward: false)
        Task { await SearchBar.shared.holdOpen { await sendBack(hiding: !wasShowing) } }
    }

    private static func sendBack(hiding: Bool) async {
        for _ in 0..<comingForwardWaitChecks {
            if let app = runningApp, app.isActive {
                if hiding { app.hide() }
                return
            }
            try? await Task.sleep(for: comingForwardCheckInterval)
        }
    }

    private static var runningApp: NSRunningApplication? {
        NSRunningApplication.runningApplications(withBundleIdentifier: bundleID).first
    }

    private static func open(_ link: URL, bringingForward: Bool) {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = bringingForward
        NSWorkspace.shared.open(link, configuration: configuration)
    }
}
