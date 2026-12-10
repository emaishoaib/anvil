import SwiftUI

/// The colours lines, arrows, boxes, circles and text can be drawn in, chosen on the editor's controls. Highlights stay yellow and blurs have no colour of their own.
enum MarkColour: CaseIterable {
    case red
    case yellow
    case green
    case blue
    case black
    case white

    var colour: Color {
        switch self {
        case .red: Color(red: 1, green: 0.23, blue: 0.19)
        case .yellow: Color(red: 1, green: 0.8, blue: 0)
        case .green: Color(red: 0.2, green: 0.78, blue: 0.35)
        case .blue: Color(red: 0, green: 0.48, blue: 1)
        case .black: .black
        case .white: .white
        }
    }

    var name: String {
        switch self {
        case .red: "Red"
        case .yellow: "Yellow"
        case .green: "Green"
        case .blue: "Blue"
        case .black: "Black"
        case .white: "White"
        }
    }
}
