import Foundation
import Testing
@testable import ClaudeKit

struct ClaudeArgumentsTests {
    @Test func theChatIsNeverSaved() {
        #expect(ClaudeArguments.chat.contains("--no-session-persistence"))
        #expect(!ClaudeArguments.chat.contains("--session-id"))
    }

    @Test func theChatHasNoToolsSoClaudeCanOnlyAnswer() {
        let arguments = ClaudeArguments.chat
        #expect(value(after: "--tools", in: arguments) == "")
        #expect(arguments.contains("--strict-mcp-config"))
        #expect(!arguments.contains("--mcp-config"))
    }

    @Test func theChatTalksInStreamJSONWithoutItsInteractiveScreen() {
        let arguments = ClaudeArguments.chat
        #expect(arguments.contains("--print"))
        #expect(arguments.contains("--include-partial-messages"))
        #expect(value(after: "--input-format", in: arguments) == "stream-json")
        #expect(value(after: "--output-format", in: arguments) == "stream-json")
    }

    private func value(after flag: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }
}
