import Foundation

/// The arguments that start Claude Code as a chat another app drives. Prompts go in and events come out as stream JSON, one per line, and the answer streams in word by word. Claude Code starts with none of its own tools and no MCP servers, so it can only answer. Nothing of the chat is saved, so it is gone once Claude Code exits.
public enum ClaudeArguments {
    public static let chat = [
        "--print",
        "--input-format", "stream-json",
        "--output-format", "stream-json",
        "--verbose",
        "--include-partial-messages",
        "--tools", "",
        "--strict-mcp-config",
        "--no-session-persistence",
    ]
}
