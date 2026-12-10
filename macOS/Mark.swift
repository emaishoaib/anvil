import SwiftUI

/// Something drawn on a screenshot in the editor, measured in the picture's own points, so it lands in the same place however large the picture is shown and when it is saved. A line runs through the points it was drawn along, and a line of a single point is a round dot. A highlight runs through its points the same way, in see-through yellow that darkens what is under it like a highlighter, never darker where it crosses itself. An arrow runs from where it was started to where it was dragged, with its head at that end, sized to the arrow's thickness. A box or a circle fills the rectangle between where it was started and where it was dragged, whichever way it was dragged. Text is written in a bold system font with its top-left corner at a point.
enum Mark {
    case line(points: [CGPoint], width: CGFloat)
    case highlight(points: [CGPoint], width: CGFloat)
    case arrow(from: CGPoint, to: CGPoint, width: CGFloat)
    case box(from: CGPoint, to: CGPoint, width: CGFloat)
    case circle(from: CGPoint, to: CGPoint, width: CGFloat)
    case text(String, at: CGPoint, size: CGFloat)

    static let colour = Color.red
    private static let highlightColour = Color.yellow.opacity(0.5)
    private static let arrowHeadLengthPerWidth: CGFloat = 4
    private static let arrowHeadAngle = Angle.degrees(28)

    /// The mark carried on to a further point, as the pointer is dragged.
    func extended(to point: CGPoint) -> Mark {
        switch self {
        case .line(let points, let width): points.last == point ? self : .line(points: points + [point], width: width)
        case .highlight(let points, let width): points.last == point ? self : .highlight(points: points + [point], width: width)
        case .arrow(let start, _, let width): .arrow(from: start, to: point, width: width)
        case .box(let start, _, let width): .box(from: start, to: point, width: width)
        case .circle(let start, _, let width): .circle(from: start, to: point, width: width)
        case .text: self
        }
    }

    /// Whether the mark shows anything once finished, which an arrow, a box or a circle only does once it has been dragged somewhere.
    var isWorthKeeping: Bool {
        switch self {
        case .line, .highlight: true
        case .arrow(let start, let end, _), .box(let start, let end, _), .circle(let start, let end, _): start != end
        case .text(let string, _, _): !string.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }

    func draw(in context: GraphicsContext) {
        switch self {
        case .line(let points, let width): Self.drawLine(through: points, width: width, in: context)
        case .highlight(let points, let width): Self.drawHighlight(through: points, width: width, in: context)
        case .arrow(let start, let end, let width): Self.drawArrow(from: start, to: end, width: width, in: context)
        case .box(let start, let end, let width): Self.drawOutline(Path(Self.rectangle(between: start, and: end)), width: width, in: context)
        case .circle(let start, let end, let width): Self.drawOutline(Path(ellipseIn: Self.rectangle(between: start, and: end)), width: width, in: context)
        case .text(let string, let origin, let size): context.draw(Text(string).font(Self.textFont(size: size)).foregroundStyle(Self.colour), at: origin, anchor: .topLeading)
        }
    }

    static func textFont(size: CGFloat) -> Font {
        .system(size: size, weight: .semibold)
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

    private static func drawHighlight(through points: [CGPoint], width: CGFloat, in context: GraphicsContext) {
        guard let first = points.first else { return }
        var path = Path()
        path.move(to: first)
        path.addLines(points)
        var marker = context
        marker.blendMode = .multiply
        marker.stroke(path, with: .color(highlightColour), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private static func drawOutline(_ path: Path, width: CGFloat, in context: GraphicsContext) {
        context.stroke(path, with: .color(colour), style: StrokeStyle(lineWidth: width, lineJoin: .round))
    }

    private static func rectangle(between start: CGPoint, and end: CGPoint) -> CGRect {
        CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
    }

    private static func drawArrow(from start: CGPoint, to end: CGPoint, width: CGFloat, in context: GraphicsContext) {
        let direction = atan2(end.y - start.y, end.x - start.x)
        let headLength = width * arrowHeadLengthPerWidth
        var path = Path()
        path.move(to: start)
        path.addLine(to: end)
        for side in [-1.0, 1.0] {
            let wing = direction + .pi + side * arrowHeadAngle.radians
            path.move(to: end)
            path.addLine(to: CGPoint(x: end.x + cos(wing) * headLength, y: end.y + sin(wing) * headLength))
        }
        context.stroke(path, with: .color(colour), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }
}
