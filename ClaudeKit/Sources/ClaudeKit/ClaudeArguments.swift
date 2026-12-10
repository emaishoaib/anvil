import Foundation

/// The arguments that start Claude Code as a chat another app drives. Prompts go in and events come out as stream JSON, one per line, and the answer streams in word by word. A new chat is saved under the given session id, so it can be found again, and a resumed chat carries on from that session's earlier turns under the same id. Whenever Claude Code needs an approval, it asks the app, which answers with an approval line.
public enum ClaudeArguments {
    public static func chat(sessionID: UUID) -> [String] {
        ["--session-id", sessionID.uuidString.lowercased()] + shared
    }

    public static func resume(sessionID: UUID) -> [String] {
        ["--resume", sessionID.uuidString.lowercased()] + shared
    }

    private static var shared: [String] {
        [
            "--print",
            "--input-format", "stream-json",
            "--output-format", "stream-json",
            "--verbose",
            "--include-partial-messages",
            "--permission-prompts", "host",
        ]
    }
}
