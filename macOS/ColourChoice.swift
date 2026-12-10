import SwiftUI

/// The colour button in the editor's column, a dot of the chosen colour on a dark circle like the other buttons. Clicking it opens a row of every colour to its right, away from the picture, with the chosen one ringed, and picking one chooses it and closes the row.
struct ColourChoice: View {
    private static let diameter: CGFloat = 32
    private static let darkness = 0.75
    private static let rowGap: CGFloat = 8

    @Bindable var editing: ScreenshotEditing
    @State private var isOpen = false

    var body: some View {
        Button { isOpen.toggle() } label: {
            ColourDot(colour: editing.colour)
                .frame(width: Self.diameter, height: Self.diameter)
                .background(.black.opacity(Self.darkness), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .help("Colour")
        .accessibilityLabel("Colour")
        .overlay(alignment: .leading) {
            if isOpen {
                ColourRow(chosen: editing.colour) { colour in
                    editing.colour = colour
                    isOpen = false
                }
                .fixedSize()
                .offset(x: Self.diameter + Self.rowGap)
            }
        }
    }
}

private struct ColourRow: View {
    let chosen: MarkColour
    let choose: (MarkColour) -> Void

    var body: some View {
        HStack(spacing: 4) {
            ForEach(MarkColour.allCases, id: \.self) { colour in
                Button { choose(colour) } label: {
                    ColourDot(colour: colour)
                        .padding(5)
                        .overlay(Circle().strokeBorder(.white, lineWidth: colour == chosen ? 2 : 0))
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .help(colour.name)
                .accessibilityLabel(colour.name)
            }
        }
        .padding(4)
        .background(.black.opacity(0.75), in: .capsule)
    }
}

private struct ColourDot: View {
    let colour: MarkColour

    var body: some View {
        Circle()
            .fill(colour.colour)
            .overlay(Circle().strokeBorder(.white.opacity(0.5), lineWidth: 1))
            .frame(width: 14, height: 14)
    }
}
