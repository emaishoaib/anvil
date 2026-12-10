import Foundation

/// The tools in the editor's column for marking up a screenshot, each starting a mark of its own kind where the pointer goes down.
enum EditorTool: CaseIterable {
    case pen
    case arrow

    var name: String {
        switch self {
        case .pen: "Pen"
        case .arrow: "Arrow"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "scribble"
        case .arrow: "arrow.up.right"
        }
    }

    func mark(at point: CGPoint, width: CGFloat) -> Mark {
        switch self {
        case .pen: .line(points: [point], width: width)
        case .arrow: .arrow(from: point, to: point, width: width)
        }
    }
}
