import SwiftUI

/// The column of round buttons just past the picture's top-right corner in the editor. For now it only closes the editor.
struct EditorColumn: View {
    let close: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            RoundButton(symbol: "xmark", name: "Close", action: close)
        }
    }
}

/// One of the editor's round buttons: a white symbol on a dark circle, with its name shown when the pointer rests on it.
struct RoundButton: View {
    private static let diameter: CGFloat = 32
    private static let darkness = 0.75

    let symbol: String
    let name: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Self.diameter, height: Self.diameter)
                .background(.black.opacity(Self.darkness), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
    }
}
