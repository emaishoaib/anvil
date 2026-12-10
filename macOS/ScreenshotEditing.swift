import AppKit
import Observation

/// One screenshot being edited: the file it came from, the picture as it was saved there, whether it is being marked up or only looked at, the tool chosen, and the marks drawn, along with the one still being drawn. A finished mark that shows nothing, such as an arrow that was only clicked, is dropped. Stopping marking up throws the marks away. Saving draws the picture as edited at its own size and resolution and writes it over the same file, so the file keeps its name.
@Observable final class ScreenshotEditing {
    let file: URL
    let picture: NSImage
    private(set) var isMarkingUp = false
    var tool = EditorTool.pen
    private(set) var marks: [Mark] = []
    private(set) var markBeingDrawn: Mark?

    var shownMarks: [Mark] {
        marks + (markBeingDrawn.map { [$0] } ?? [])
    }

    init?(file: URL) {
        guard let picture = NSImage(contentsOf: file), picture.size.width > 0, picture.size.height > 0 else { return nil }
        self.file = file
        self.picture = picture
    }

    func startMarkingUp() {
        isMarkingUp = true
    }

    func stopMarkingUp() {
        isMarkingUp = false
        marks = []
        markBeingDrawn = nil
    }

    func startMark(at point: CGPoint, width: CGFloat) {
        markBeingDrawn = tool.mark(at: point, width: width)
    }

    func extendMark(to point: CGPoint) {
        markBeingDrawn = markBeingDrawn?.extended(to: point)
    }

    func finishMark() {
        if let markBeingDrawn, markBeingDrawn.isWorthKeeping { marks.append(markBeingDrawn) }
        markBeingDrawn = nil
    }

    /// Writes the edited picture over its file. Whether it was saved.
    func save() -> Bool {
        guard let png = EditedPicture.png(of: self) else { return false }
        return (try? png.write(to: file, options: .atomic)) != nil
    }
}
