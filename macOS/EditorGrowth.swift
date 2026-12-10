import Observation
import SwiftUI

/// Whether the editor's picture has grown out of the thumbnail it was opened from, and where that thumbnail sat, measured from the top-left corner of the screen the editor covers. Growing and shrinking move the picture between the thumbnail and the middle of the screen, at once when motion is reduced. Shrinking happens once however many times it is asked for, then whatever was waiting on it carries on.
@Observable final class EditorGrowth {
    private static let motion = Animation.timingCurve(0.2, 0, 0, 1, duration: 0.28)

    let thumbnailFrame: CGRect
    private(set) var isGrown = false
    @ObservationIgnored private var isShrinking = false

    init(thumbnailFrame: CGRect) {
        self.thumbnailFrame = thumbnailFrame
    }

    func grow() {
        withAnimation(Self.animation) { isGrown = true }
    }

    func shrink(then finish: @escaping () -> Void) {
        guard !isShrinking else { return }
        isShrinking = true
        withAnimation(Self.animation) { isGrown = false } completion: { finish() }
    }

    private static var animation: Animation? {
        PanelAnimation.isReduced ? nil : motion
    }
}
