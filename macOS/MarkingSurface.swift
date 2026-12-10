import SwiftUI

/// Lies over the picture while it is being marked up and turns presses and drags on it into marks with the chosen tool, or with Text, a click into a place to type. Points are measured in the picture's own points whatever size the picture is shown at, and lines and text are as big in the picture as they look on screen, so a mark looks the same whatever the picture's size.
struct MarkingSurface: View {
    private static let lineWidthOnScreen: CGFloat = 4
    private static let textSizeOnScreen: CGFloat = 20

    let editing: ScreenshotEditing

    var body: some View {
        GeometryReader { geometry in
            let pointsPerShownPoint = editing.picture.size.width / geometry.size.width
            ZStack(alignment: .topLeading) {
                Color.clear
                    .contentShape(.rect)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { drag in
                                guard editing.tool != .text else { return }
                                if editing.markBeingDrawn == nil {
                                    editing.startMark(at: Self.inPicture(drag.startLocation, pointsPerShownPoint), width: Self.lineWidthOnScreen * pointsPerShownPoint)
                                }
                                editing.extendMark(to: Self.inPicture(drag.location, pointsPerShownPoint))
                            }
                            .onEnded { drag in
                                guard editing.tool == .text else { return editing.finishMark() }
                                editing.startTyping(at: Self.inPicture(drag.startLocation, pointsPerShownPoint), size: Self.textSizeOnScreen * pointsPerShownPoint)
                            }
                    )
                if let typed = editing.textBeingTyped {
                    TypingField(editing: editing, size: typed.size / pointsPerShownPoint)
                        .id("\(typed.origin.x),\(typed.origin.y)")
                        .offset(x: typed.origin.x / pointsPerShownPoint, y: typed.origin.y / pointsPerShownPoint)
                }
            }
        }
    }

    private static func inPicture(_ shown: CGPoint, _ pointsPerShownPoint: CGFloat) -> CGPoint {
        CGPoint(x: shown.x * pointsPerShownPoint, y: shown.y * pointsPerShownPoint)
    }
}

/// The place text is typed onto the picture, in the same font and colour it is drawn in, taking the keyboard as it opens and growing with what is typed. Return keeps the text.
private struct TypingField: View {
    let editing: ScreenshotEditing
    let size: CGFloat
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField("", text: Binding(get: { editing.textBeingTyped?.text ?? "" }, set: editing.type))
            .textFieldStyle(.plain)
            .font(Mark.textFont(size: size))
            .foregroundStyle(Mark.colour)
            .fixedSize()
            .focused($isFocused)
            .onSubmit(editing.keepTypedText)
            .onAppear { isFocused = true }
    }
}
