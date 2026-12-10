import Foundation

/// The tools on the editor's controls for marking up a screenshot, each but Text starting a mark of its own kind where the pointer goes down. Text instead opens a place to type where the picture is clicked, and Crop drags out the part of the picture to keep. Each draws its lines as thick as they should look on screen, which is much thicker for the highlighter. Blur uses its thickness as how far it blurs.
enum EditorTool: CaseIterable {
    case pen
    case arrow
    case box
    case circle
    case text
    case highlight
    case blur
    case crop

    var name: String {
        switch self {
        case .pen: "Pen"
        case .arrow: "Arrow"
        case .box: "Box"
        case .circle: "Circle"
        case .text: "Text"
        case .highlight: "Highlight"
        case .blur: "Blur"
        case .crop: "Crop"
        }
    }

    var symbol: String {
        switch self {
        case .pen: "scribble"
        case .arrow: "arrow.up.right"
        case .box: "rectangle"
        case .circle: "circle"
        case .text: "textformat"
        case .highlight: "highlighter"
        case .blur: "drop.halffull"
        case .crop: "crop"
        }
    }

    var lineWidthOnScreen: CGFloat {
        switch self {
        case .highlight: 18
        case .blur: 12
        case .pen, .arrow, .box, .circle, .text, .crop: 4
        }
    }

    func mark(at point: CGPoint, width: CGFloat, colour: MarkColour) -> Mark? {
        switch self {
        case .pen: .line(points: [point], width: width, colour: colour)
        case .arrow: .arrow(from: point, to: point, width: width, colour: colour)
        case .box: .box(from: point, to: point, width: width, colour: colour)
        case .circle: .circle(from: point, to: point, width: width, colour: colour)
        case .text, .crop: nil
        case .highlight: .highlight(points: [point], width: width)
        case .blur: .blur(from: point, to: point, radius: width)
        }
    }
}
