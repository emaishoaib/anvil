import SwiftUI

/// The editor's controls on one dark rounded card just past the picture's top-right corner, reading as one set over anything behind them. While the screenshot is only being looked at, the card is a single column, a cross that closes the editor above a pencil that starts marking it up. Starting moves the pencil up beside the cross, turning it into a tick that saves on the way, while the card widens to two columns and the rest of the controls fade in below: the tools in pairs with the chosen one shown light, then the colour and undo. While marking up, the cross stops marking up instead, asking first when anything would be lost, and stopping plays the same change backwards. It all happens at once when motion is reduced.
struct EditorControls: View {
    static let spacing: CGFloat = 3
    static let padding: CGFloat = 5
    private static let cornerRadius: CGFloat = 18
    private static let darkness = 0.88
    private static let motion = Animation.snappy(duration: 0.3)

    let editing: ScreenshotEditing
    let close: () -> Void
    let save: () -> Void
    @Namespace private var places

    var body: some View {
        Grid(horizontalSpacing: Self.spacing, verticalSpacing: Self.spacing) {
            if editing.isMarkingUp {
                GridRow {
                    cross
                    pencilOrTick
                }
                Group {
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
                }
                .transition(.opacity.combined(with: .scale(scale: 0.8, anchor: .top)))
            } else {
                GridRow { cross }
                GridRow { pencilOrTick }
            }
        }
        .padding(Self.padding)
        .background(.black.opacity(Self.darkness), in: .rect(cornerRadius: Self.cornerRadius))
        .animation(PanelAnimation.isReduced ? nil : Self.motion, value: editing.isMarkingUp)
    }

    private var cross: some View {
        RoundButton(symbol: "xmark", name: editing.isMarkingUp ? "Stop Marking Up" : "Close", action: editing.isMarkingUp ? editing.askToStopMarkingUp : close)
            .matchedGeometryEffect(id: "cross", in: places)
    }

    private var pencilOrTick: some View {
        RoundButton(symbol: editing.isMarkingUp ? "checkmark" : "pencil", name: editing.isMarkingUp ? "Save" : "Mark Up", isProminent: editing.isMarkingUp, action: editing.isMarkingUp ? save : editing.startMarkingUp)
            .matchedGeometryEffect(id: "pencilOrTick", in: places)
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
                .contentTransition(.symbolEffect(.replace))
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
