import Foundation

/// The `claude://` link Claude desktop answers to resume a Claude Code session it did not start, which takes it into Claude desktop's Code sessions, under the same session id, and opens it there.
public enum DesktopLinks {
    public static func resume(_ sessionID: UUID) -> URL {
        link(host: "resume", path: "", session: sessionID.uuidString.lowercased())
    }

    private static func link(host: String, path: String, session: String) -> URL {
        var components = URLComponents()
        components.scheme = "claude"
        components.host = host
        components.path = path
        components.queryItems = [URLQueryItem(name: "session", value: session)]
        return components.url!
    }
}
