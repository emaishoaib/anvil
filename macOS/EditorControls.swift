import SwiftUI

/// The editor's controls, two to a row on one dark rounded card just past the picture's top-right corner, so they stay half as tall as a single column and read as one set over anything behind them. While the screenshot is only being looked at, a cross closes the editor beside a pencil that starts marking it up. While it is being marked up, the cross stops marking up instead, asking first when anything would be lost, beside a tick that saves, the tools follow in pairs with the chosen one shown light, and the colour and undo come last.
struct EditorControls: View {
    static let spacing: CGFloat = 3
    static let padding: CGFloat = 5
    private static let cornerRadius: CGFloat = 18
    private static let darkness = 0.88

    let editing: ScreenshotEditing
    let close: () -> Void
    let save: () -> Void

    var body: some View {
        Grid(horizontalSpacing: Self.spacing, verticalSpacing: Self.spacing) {
            if editing.isMarkingUp {
                GridRow {
                    RoundButton(symbol: "xmark", name: "Stop Marking Up", action: editing.askToStopMarkingUp)
                    RoundButton(symbol: "checkmark", name: "Save", isProminent: true, action: save)
                }
                ControlsDivider()
                ForEach(Array(stride(from: 0, to: EditorTool.allCases.count, by: 2)), id: \.self) { index in
                    GridRow {
                        ForEach(EditorTool.allCases[index..<min(index + 2, EditorTool.allCases.count)], id: \.self) { tool in
                            RoundButton(symbol: tool.symbol, name: tool.name, isChosen: editing.tool == tool) { editing.tool = tool }
                        }
                    }
                }
                ControlsDivider()
                GridRow {
                    ColourChoice(editing: editing)
                    RoundButton(symbol: "arrow.uturn.backward", name: "Undo", action: editing.undo)
                }
            } else {
                GridRow {
                    RoundButton(symbol: "xmark", name: "Close", action: close)
                    RoundButton(symbol: "pencil", name: "Mark Up", action: editing.startMarkingUp)
                }
            }
        }
        .padding(Self.padding)
        .background(.black.opacity(Self.darkness), in: .rect(cornerRadius: Self.cornerRadius))
    }
}

private struct ControlsDivider: View {
    var body: some View {
        Rectangle()
            .fill(.white.opacity(0.22))
            .frame(height: 1)
            .padding(.horizontal, 4)
            .padding(.vertical, 2)
            .gridCellColumns(2)
            .gridCellUnsizedAxes(.horizontal)
    }
}

/// One of the editor's round buttons, set on the controls' dark card: a white symbol on its own, a dark symbol on a white circle for the tool chosen, or a white symbol on the accent colour for the one that finishes, with its name shown when the pointer rests on it.
struct RoundButton: View {
    static let diameter: CGFloat = 32

    let symbol: String
    let name: String
    var isChosen = false
    var isProminent = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isChosen ? .black : .white)
                .frame(width: Self.diameter, height: Self.diameter)
                .background(background, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help(name)
        .accessibilityLabel(name)
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    private var background: AnyShapeStyle {
        if isChosen { return AnyShapeStyle(.white) }
        if isProminent { return AnyShapeStyle(Color.accentColor) }
        return AnyShapeStyle(.clear)
    }
}
