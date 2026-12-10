import SwiftUI

/// The editor window's content: a bar along the top with Done, which saves the picture over its file and closes the window, and the picture as edited filling the rest without being stretched.
struct EditorView: View {
    let editing: ScreenshotEditing
    let done: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            EditorBar(done: done)
            Divider()
            EditedPicture(editing: editing)
                .aspectRatio(editing.picture.size, contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

private struct EditorBar: View {
    let done: () -> Void

    var body: some View {
        HStack {
            Spacer()
            Button("Done", action: done)
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
        }
        .padding(8)
    }
}
