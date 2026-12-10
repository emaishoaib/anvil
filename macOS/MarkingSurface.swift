import SwiftUI

/// Lies over the picture while it is being marked up and turns presses and drags on it into marks with the chosen tool. Points are measured in the picture's own points whatever size the picture is shown at, and lines are drawn as thick in the picture as they look on screen, so a mark looks the same whatever the picture's size.
struct MarkingSurface: View {
    private static let lineWidthOnScreen: CGFloat = 4

    let editing: ScreenshotEditing

    var body: some View {
        GeometryReader { geometry in
            let pointsPerShownPoint = editing.picture.size.width / geometry.size.width
            Color.clear
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { drag in
                            if editing.markBeingDrawn == nil {
                                editing.startMark(at: Self.inPicture(drag.startLocation, pointsPerShownPoint), width: Self.lineWidthOnScreen * pointsPerShownPoint)
                            }
                            editing.extendMark(to: Self.inPicture(drag.location, pointsPerShownPoint))
                        }
                        .onEnded { _ in editing.finishMark() }
                )
        }
    }

    private static func inPicture(_ shown: CGPoint, _ pointsPerShownPoint: CGFloat) -> CGPoint {
        CGPoint(x: shown.x * pointsPerShownPoint, y: shown.y * pointsPerShownPoint)
    }
}
