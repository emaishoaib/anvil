import SwiftUI

/// Something drawn on a screenshot in the editor, measured in the picture's own points, so it lands in the same place however large the picture is shown and when it is saved. A line runs through the points it was drawn along, and a line of a single point is a round dot.
enum Mark {
    case line(points: [CGPoint], width: CGFloat)

    private static let colour = Color.red

    /// The mark carried on to a further point, as the pointer is dragged.
    func extended(to point: CGPoint) -> Mark {
        switch self {
        case .line(let points, let width): points.last == point ? self : .line(points: points + [point], width: width)
        }
    }

    func draw(in context: GraphicsContext) {
        switch self {
        case .line(let points, let width): Self.drawLine(through: points, width: width, in: context)
        }
    }

    private static func drawLine(through points: [CGPoint], width: CGFloat, in context: GraphicsContext) {
        guard let first = points.first else { return }
        guard points.count > 1 else {
            let dot = CGRect(x: first.x - width / 2, y: first.y - width / 2, width: width, height: width)
            return context.fill(Path(ellipseIn: dot), with: .color(colour))
        }
        var path = Path()
        path.addLines(points)
        context.stroke(path, with: .color(colour), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
}
