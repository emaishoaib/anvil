import AppKit
import Observation

/// One screenshot being edited: the file it came from, the picture as it was saved there, whether it is being marked up or only looked at, the tool chosen, and the marks drawn, along with the one still being drawn. A finished mark that shows nothing, such as an arrow that was only clicked, is dropped. Text being typed is kept as a mark when typing ends, by Return, a click elsewhere on the picture, another tool or saving, and dropped by Escape or when it was left empty. Stopping marking up throws the marks away. Saving draws the picture as edited at its own size and resolution and writes it over the same file, so the file keeps its name.
@Observable final class ScreenshotEditing {
    let file: URL
    let picture: NSImage
    private(set) var isMarkingUp = false
    var tool = EditorTool.pen {
        didSet { keepTypedText() }
    }
    private(set) var marks: [Mark] = []
    private(set) var markBeingDrawn: Mark?
    private(set) var textBeingTyped: TextBeingTyped?

    /// Text being typed onto the picture: its top-left corner and size in the picture's own points, and what has been typed so far.
    struct TextBeingTyped {
        let origin: CGPoint
        let size: CGFloat
        var text = ""
    }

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
        textBeingTyped = nil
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

    /// Opens a place to type with its line centred on the point, keeping any text that was being typed elsewhere.
    func startTyping(at point: CGPoint, size: CGFloat) {
        keepTypedText()
        textBeingTyped = TextBeingTyped(origin: CGPoint(x: point.x, y: point.y - size / 2), size: size)
    }

    func type(_ text: String) {
        textBeingTyped?.text = text
    }

    func keepTypedText() {
        guard let typed = textBeingTyped else { return }
        textBeingTyped = nil
        let mark = Mark.text(typed.text, at: typed.origin, size: typed.size)
        if mark.isWorthKeeping { marks.append(mark) }
    }

    func dropTypedText() {
        textBeingTyped = nil
    }

    /// Writes the edited picture over its file, with any text still being typed kept first. Whether it was saved.
    func save() -> Bool {
        keepTypedText()
        guard let png = EditedPicture.png(of: self) else { return false }
        return (try? png.write(to: file, options: .atomic)) != nil
    }
}
