import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Where Anvil edits a screenshot, opened from its thumbnail: the picture grown out of the thumbnail to show large over the whole of the given screen, dimmed behind it, with no window around it. It floats over every app and takes the keyboard without making Anvil the active app, the way the search bar does. Escape, the close button or a click outside the picture shrinks it back into where the thumbnail was and then closes it, though while it is being marked up Escape only stops marking up, asking first when anything would be lost, or drops the text being typed, or answers that question by going back to editing, and a click outside does nothing, and Command Z undoes the last mark unless text is being typed, where it undoes the typing instead. Saving writes the picture over its file, beeping instead when it cannot be saved, then closes the same way and brings the thumbnail back showing the picture as edited, and opening another screenshot replaces the one being edited straight away. Its SwiftUI view never sets the panel's size, which is set here instead, since doing both lays the panel out in a loop that AppKit stops by crashing.
final class ScreenshotEditor {
    static let shared = ScreenshotEditor()

    private var panel: EditorPanel?
    private var growth: EditorGrowth?

    func open(_ file: URL, on screen: NSScreen?, from thumbnailFrame: NSRect) {
        guard let editing = ScreenshotEditing(file: file), let screen = screen ?? NSScreen.main else { return NSSound.beep() }
        close()
        let growth = EditorGrowth(thumbnailFrame: Self.fromTopLeft(of: screen, thumbnailFrame))
        let panel = EditorPanel(covering: screen)
        let content = NSHostingView(rootView: EditorView(editing: editing, growth: growth, close: { [weak self] in self?.shrinkAndClose() }, save: { [weak self] in self?.saveAndClose(editing) }))
        content.sizingOptions = []
        panel.contentView = content
        panel.onEscape = { [weak self] in self?.answerEscape(in: editing) }
        panel.onUndo = {
            guard editing.isMarkingUp, !editing.isAskingToDiscard, editing.textBeingTyped == nil else { return false }
            editing.undo()
            return true
        }
        self.panel = panel
        self.growth = growth
        panel.makeKeyAndOrderFront(nil)
    }

    private func answerEscape(in editing: ScreenshotEditing) {
        if editing.isAskingToDiscard { return editing.keepEditing() }
        if editing.textBeingTyped != nil { return editing.dropTypedText() }
        if editing.isMarkingUp { return editing.askToStopMarkingUp() }
        shrinkAndClose()
    }

    private func saveAndClose(_ editing: ScreenshotEditing) {
        guard editing.save() else { return NSSound.beep() }
        shrinkAndClose { ScreenshotThumbnail.shared.show(editing.file) }
    }

    /// Shrinks the picture back into where the thumbnail was, then closes the editor and carries on with whatever comes after.
    private func shrinkAndClose(then afterClosing: @escaping () -> Void = {}) {
        guard let growth else { return }
        growth.shrink { [weak self, weak growth] in
            guard let self, let growth, self.growth === growth else { return }
            close()
            afterClosing()
        }
    }

    private func close() {
        panel?.orderOut(nil)
        panel = nil
        growth = nil
    }

    private static func fromTopLeft(of screen: NSScreen, _ frame: NSRect) -> CGRect {
        CGRect(x: frame.minX - screen.frame.minX, y: screen.frame.maxY - frame.maxY, width: frame.width, height: frame.height)
    }
}

private final class EditorPanel: NSPanel {
    var onEscape: () -> Void = {}
    var onUndo: () -> Bool = { false }

    convenience init(covering screen: NSScreen) {
        self.init(contentRect: screen.frame, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        level = .popUpMenu
        backgroundColor = .clear
        isOpaque = false
        hasShadow = false
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        setFrame(screen.frame, display: false)
    }

    override var canBecomeKey: Bool { true }

    override func sendEvent(_ event: NSEvent) {
        guard event.type == .keyDown else { return super.sendEvent(event) }
        if Int(event.keyCode) == kVK_Escape { return onEscape() }
        let isUndo = Int(event.keyCode) == kVK_ANSI_Z && event.modifierFlags.intersection([.command, .shift, .option, .control]) == .command
        if isUndo, onUndo() { return }
        super.sendEvent(event)
    }
}
