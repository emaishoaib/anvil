import SwiftUI

/// The notice at the end of a chat once leaving it has been asked for, saying the chat will be discarded and how to go through with it or carry on.
struct DiscardNotice: View {
    private static let cornerRadius: CGFloat = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("This chat will be discarded", systemImage: "trash")
                .font(.headline)
            Text("Press Escape or go back again to discard it, or type to keep chatting.")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .overlay(RoundedRectangle(cornerRadius: Self.cornerRadius).strokeBorder(.secondary.opacity(0.4)))
    }
}
