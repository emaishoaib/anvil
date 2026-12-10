import Foundation

/// The arguments that start Claude Code as a chat another app drives. Prompts go in and events come out as stream JSON, one per line, and the answer streams in word by word. Claude Code starts with none of its own tools and no MCP servers, so it can only answer. A chat is saved under the given session id, so it can be found again.
public enum ClaudeArguments {
    public static func chat(sessionID: UUID) -> [String] {
        ["--session-id", sessionID.uuidString.lowercased()] + shared
    }

    private static var shared: [String] {
        [
            "--print",
            "--input-format", "stream-json",
            "--output-format", "stream-json",
            "--verbose",
            "--include-partial-messages",
            "--tools", "",
            "--strict-mcp-config",
        ]
    }
}
