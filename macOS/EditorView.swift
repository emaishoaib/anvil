import SwiftUI

/// The editor over the whole screen: the screen dimmed, with the picture as edited in the middle as large as fits leaving a margin all round, never larger than its own size, and the controls on a card just past its top-right corner. The picture grows out of its thumbnail as the editor opens, with the dimming and the controls fading in, and shrinks back into it as the editor closes. A click on the dimmed screen closes the editor, unless the picture is being marked up, and a click on the picture never does.
struct EditorView: View {
    private static let margin: CGFloat = 48
    private static let controlsGap: CGFloat = 10
    private static let dimming = 0.55

    let editing: ScreenshotEditing
    let growth: EditorGrowth
    let close: () -> Void
    let save: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let place = growth.isGrown ? middlePlace(on: geometry.size) : growth.thumbnailFrame
            ZStack(alignment: .topLeading) {
                Color.black.opacity(growth.isGrown ? Self.dimming : 0)
                    .contentShape(.rect)
                    .onTapGesture { if !editing.isMarkingUp { close() } }
                EditedPicture(editing: editing)
                    .frame(width: place.width, height: place.height)
                    .contentShape(.rect)
                    .onTapGesture {}
                    .overlay {
                        if editing.isMarkingUp, let area = editing.cropArea { CropShade(area: area, pictureSize: editing.picture.size) }
                    }
                    .overlay {
                        if editing.isMarkingUp { MarkingSurface(editing: editing) }
                    }
                    .overlay(alignment: .topTrailing) {
                        EditorControls(editing: editing, close: close, save: save)
                            .alignmentGuide(.trailing) { $0[.leading] - Self.controlsGap }
                            .opacity(growth.isGrown ? 1 : 0)
                    }
                    .offset(x: place.minX, y: place.minY)
            }
        }
        .ignoresSafeArea()
        .onAppear(perform: growth.grow)
    }

    private func middlePlace(on screen: CGSize) -> CGRect {
        let picture = editing.picture.size
        let scale = min(1, (screen.width - 2 * Self.margin) / picture.width, (screen.height - 2 * Self.margin) / picture.height)
        let size = CGSize(width: picture.width * scale, height: picture.height * scale)
        return CGRect(x: (screen.width - size.width) / 2, y: (screen.height - size.height) / 2, width: size.width, height: size.height)
    }
}
