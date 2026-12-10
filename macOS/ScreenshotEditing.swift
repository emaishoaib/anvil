import AppKit
import Observation

/// One screenshot being edited: the file it came from, the picture as it was saved there, and whether it is being marked up or only looked at. Saving draws the picture as edited at its own size and resolution and writes it over the same file, so the file keeps its name.
@Observable final class ScreenshotEditing {
    let file: URL
    let picture: NSImage
    private(set) var isMarkingUp = false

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
    }

    /// Writes the edited picture over its file. Whether it was saved.
    func save() -> Bool {
        guard let png = EditedPicture.png(of: self) else { return false }
        return (try? png.write(to: file, options: .atomic)) != nil
    }
}
