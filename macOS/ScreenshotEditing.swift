import AppKit
import Observation

/// One screenshot being edited: the file it came from, the picture as it was saved there, whether it is being marked up or only looked at, the tool and colour chosen, and the marks drawn, along with the one still being drawn. A finished mark that shows nothing, such as an arrow that was only clicked, is dropped. Text being typed is kept as a mark when typing ends, by Return, a click elsewhere on the picture, another tool or saving, and dropped by Escape or when it was left empty. A crop dragged out keeps only that part of the picture when it is saved, and a click with the crop tool takes the crop off again. Undo takes back the last mark, beeping when there is none. Stopping marking up throws the marks and the crop away, asking first when there is anything to lose. Saving draws the picture as edited at its own size and resolution and writes it over the same file, so the file keeps its name.
@Observable final class ScreenshotEditing {
    let file: URL
    let picture: NSImage
    private(set) var isMarkingUp = false
    var tool = EditorTool.pen {
        didSet { keepTypedText() }
    }
    var colour = MarkColour.red
    private(set) var marks: [Mark] = []
    private(set) var markBeingDrawn: Mark?
    private(set) var textBeingTyped: TextBeingTyped?
    private(set) var cropArea: CGRect?
    private(set) var isAskingToDiscard = false

    /// Whether stopping marking up now would lose anything: a mark, a crop, or text being typed.
    var hasChanges: Bool {
        !marks.isEmpty || cropArea != nil || !(textBeingTyped?.text.isEmpty ?? true)
    }

    /// Text being typed onto the picture: its top-left corner and size in the picture's own points, the colour it was started in, and what has been typed so far.
    struct TextBeingTyped {
        let origin: CGPoint
        let size: CGFloat
        let colour: MarkColour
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

    /// Stops marking up straight away when there is nothing to lose, and otherwise asks first.
    func askToStopMarkingUp() {
        guard hasChanges else { return stopMarkingUp() }
        isAskingToDiscard = true
    }

    func keepEditing() {
        isAskingToDiscard = false
    }

    func stopMarkingUp() {
        isAskingToDiscard = false
        isMarkingUp = false
        marks = []
        markBeingDrawn = nil
        textBeingTyped = nil
        cropArea = nil
    }

    func startMark(at point: CGPoint, width: CGFloat) {
        markBeingDrawn = tool.mark(at: point, width: width, colour: colour)
    }

    func extendMark(to point: CGPoint) {
        markBeingDrawn = markBeingDrawn?.extended(to: point)
    }

    func finishMark() {
        if let markBeingDrawn, markBeingDrawn.isWorthKeeping { marks.append(markBeingDrawn) }
        markBeingDrawn = nil
    }

    /// Crops to the rectangle between two points, whichever way it was dragged, kept within the picture.
    func crop(from start: CGPoint, to end: CGPoint) {
        let dragged = CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
        let area = dragged.intersection(CGRect(origin: .zero, size: picture.size))
        cropArea = area.isNull ? nil : area
    }

    /// Keeps the crop just dragged out, or takes the crop off when it was only clicked.
    func finishCrop() {
        guard let cropArea, cropArea.width < 1 || cropArea.height < 1 else { return }
        self.cropArea = nil
    }

    /// Opens a place to type with its line centred on the point, keeping any text that was being typed elsewhere.
    func startTyping(at point: CGPoint, size: CGFloat) {
        keepTypedText()
        textBeingTyped = TextBeingTyped(origin: CGPoint(x: point.x, y: point.y - size / 2), size: size, colour: colour)
    }

    func type(_ text: String) {
        textBeingTyped?.text = text
    }

    func keepTypedText() {
        guard let typed = textBeingTyped else { return }
        textBeingTyped = nil
        let mark = Mark.text(typed.text, at: typed.origin, size: typed.size, colour: typed.colour)
        if mark.isWorthKeeping { marks.append(mark) }
    }

    func dropTypedText() {
        textBeingTyped = nil
    }

    func undo() {
        guard !marks.isEmpty else { return NSSound.beep() }
        marks.removeLast()
    }

    /// Writes the edited picture over its file, with any text still being typed kept first. Whether it was saved.
    func save() -> Bool {
        keepTypedText()
        guard let png = EditedPicture.png(of: self) else { return false }
        return (try? png.write(to: file, options: .atomic)) != nil
    }
}
