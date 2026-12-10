import Foundation

/// The tools in the editor's column for marking up a screenshot, each but Text starting a mark of its own kind where the pointer goes down. Text instead opens a place to type where the picture is clicked.
enum EditorTool: CaseIterable {
    case pen
    case arrow
    case box
    case circle
    case text

    var name: String {
        switch self {
        case .pen: "Pen"
        case .arrow: "Arrow"
        case .box: "Box"
        case .circle: "Circle"
        case .text: "Text"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "scribble"
        case .arrow: "arrow.up.right"
        case .box: "rectangle"
        case .circle: "circle"
        case .text: "textformat"
        }
    }

    func mark(at point: CGPoint, width: CGFloat) -> Mark? {
        switch self {
        case .pen: .line(points: [point], width: width)
        case .arrow: .arrow(from: point, to: point, width: width)
        case .box: .box(from: point, to: point, width: width)
        case .circle: .circle(from: point, to: point, width: width)
        case .text: nil
        }
    }
}
