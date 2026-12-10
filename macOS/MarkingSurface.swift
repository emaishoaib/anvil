import SwiftUI

/// Lies over the picture while it is being marked up and turns presses and drags on it into marks with the chosen tool, or with Text, a click into a place to type, or with Crop, a drag into the part of the picture to keep. Points are measured in the picture's own points whatever size the picture is shown at, and lines and text are as big in the picture as they look on screen, so a mark looks the same whatever the picture's size.
struct MarkingSurface: View {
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
                                let start = Self.inPicture(drag.startLocation, pointsPerShownPoint)
                                let point = Self.inPicture(drag.location, pointsPerShownPoint)
                                switch editing.tool {
                                case .text: break
                                case .crop: editing.crop(from: start, to: point)
                                default:
                                    if editing.markBeingDrawn == nil { editing.startMark(at: start, width: editing.tool.lineWidthOnScreen * pointsPerShownPoint) }
                                    editing.extendMark(to: point)
                                }
                            }
                            .onEnded { drag in
                                switch editing.tool {
                                case .text: editing.startTyping(at: Self.inPicture(drag.startLocation, pointsPerShownPoint), size: Self.textSizeOnScreen * pointsPerShownPoint)
                                case .crop: editing.finishCrop()
                                default: editing.finishMark()
                                }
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
            .foregroundStyle(editing.textBeingTyped?.colour.colour ?? editing.colour.colour)
            .fixedSize()
            .focused($isFocused)
            .onSubmit(editing.keepTypedText)
            .onAppear { isFocused = true }
    }
}
