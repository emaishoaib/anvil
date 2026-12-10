import SwiftUI

/// The editor over the whole screen: the screen dimmed, with the picture as edited in the middle as large as fits leaving a margin all round, never larger than its own size, and a column of round buttons just past its top-right corner. A click on the dimmed screen closes the editor, and a click on the picture does not.
struct EditorView: View {
    private static let margin: CGFloat = 48
    private static let columnGap: CGFloat = 10
    private static let dimming = 0.55

    let editing: ScreenshotEditing
    let close: () -> Void

    var body: some View {
        GeometryReader { geometry in
            let size = fittedSize(on: geometry.size)
            ZStack {
                Color.black.opacity(Self.dimming)
                    .contentShape(.rect)
                    .onTapGesture(perform: close)
                EditedPicture(editing: editing)
                    .frame(width: size.width, height: size.height)
                    .contentShape(.rect)
                    .onTapGesture {}
                    .overlay(alignment: .topTrailing) {
                        EditorColumn(close: close)
                            .alignmentGuide(.trailing) { $0[.leading] - Self.columnGap }
                    }
            }
        }
        .ignoresSafeArea()
    }

    private func fittedSize(on screen: CGSize) -> CGSize {
        let picture = editing.picture.size
        let scale = min(1, (screen.width - 2 * Self.margin) / picture.width, (screen.height - 2 * Self.margin) / picture.height)
        return CGSize(width: picture.width * scale, height: picture.height * scale)
    }
}
