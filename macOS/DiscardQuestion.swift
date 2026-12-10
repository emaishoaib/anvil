import SwiftUI

/// The question asked over the picture before marking up stops with something that would be lost. The picture is shaded behind it, so nothing can be drawn while it waits, and the card is the solid colour of an ordinary Mac dialog, since a see-through material turns a flat grey in a panel that never makes Anvil the active app. Discard throws the changes away and stops marking up, and Keep Editing, which Return also presses, goes back to them.
struct DiscardQuestion: View {
    private static let width: CGFloat = 300
    private static let cornerRadius: CGFloat = 12
    private static let shading = 0.35

    let discard: () -> Void
    let keepEditing: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(Self.shading)
                .contentShape(.rect)
                .onTapGesture {}
            VStack(alignment: .leading, spacing: 10) {
                Text("Discard your changes?")
                    .font(.headline)
                Text("Stopping now throws away what you've drawn on this screenshot.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack {
                    Spacer()
                    Button("Discard", role: .destructive, action: discard)
                    Button("Keep Editing", action: keepEditing)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(16)
            .frame(width: Self.width)
            .background(Color(nsColor: .windowBackgroundColor), in: .rect(cornerRadius: Self.cornerRadius))
        }
    }
}
