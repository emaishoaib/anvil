/// A line of Claude Code's stream JSON output as it is written, keeping only the fields Anvil reads.
struct RawEvent: Decodable {
    let type: String
    let subtype: String?
    let sessionID: String?
    let model: String?
    let cwd: String?
    let event: RawStreamEvent?
    let isError: Bool?
    let result: String?

    enum CodingKeys: String, CodingKey {
        case type, subtype, model, cwd, event, result
        case sessionID = "session_id"
        case isError = "is_error"
    }
}

/// A piece of the answer as it streams in, such as a few more words of text.
struct RawStreamEvent: Decodable {
    let type: String
    let delta: RawDelta?
}

/// The change a streamed piece of the answer makes, which carries text when it adds words to the answer.
struct RawDelta: Decodable {
    let type: String
    let text: String?
}
