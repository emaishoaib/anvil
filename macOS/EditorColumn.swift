import SwiftUI

/// The column of round buttons just past the picture's top-right corner in the editor. While the screenshot is only being looked at, a cross closes the editor and a pencil starts marking it up. While it is being marked up, the cross stops marking up instead, and a tick at the foot saves it.
struct EditorColumn: View {
    let editing: ScreenshotEditing
    let close: () -> Void
    let save: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            if editing.isMarkingUp {
                RoundButton(symbol: "xmark", name: "Stop Marking Up", action: editing.stopMarkingUp)
                ColumnDivider()
                RoundButton(symbol: "checkmark", name: "Save", isProminent: true, action: save)
            } else {
                RoundButton(symbol: "xmark", name: "Close", action: close)
                RoundButton(symbol: "pencil", name: "Mark Up", action: editing.startMarkingUp)
            }
        }
    }
}

private struct ColumnDivider: View {
    var body: some View {
        Rectangle()
            .fill(.white.opacity(0.25))
            .frame(width: 20, height: 1)
            .padding(.vertical, 2)
    }
}

/// One of the editor's round buttons: a white symbol on a dark circle, or on the accent colour for the one that finishes, with its name shown when the pointer rests on it.
struct RoundButton: View {
    private static let diameter: CGFloat = 32
    private static let darkness = 0.75

    let symbol: String
    let name: String
    var isProminent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Self.diameter, height: Self.diameter)
                .background(isProminent ? AnyShapeStyle(Color.accentColor) : AnyShapeStyle(.black.opacity(Self.darkness)), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
    }
}
