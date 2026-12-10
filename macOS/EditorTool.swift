import Foundation

/// The tools in the editor's column for marking up a screenshot, each starting a mark of its own kind where the pointer goes down.
enum EditorTool: CaseIterable {
    case pen

    var name: String {
        switch self {
        case .pen: "Pen"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "scribble"
        }
    }

    func mark(at point: CGPoint, width: CGFloat) -> Mark {
        switch self {
        case .pen: .line(points: [point], width: width)
        }
    }
}
