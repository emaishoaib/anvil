import AppKit
import Carbon.HIToolbox
import SwiftUI

/// Where Anvil edits a screenshot, opened from its thumbnail: the picture shown large over the whole of the given screen, dimmed behind it, with no window around it. It floats over every app and takes the keyboard without making Anvil the active app, the way the search bar does. Escape, the close button or a click outside the picture closes it, and opening another screenshot replaces the one being edited.
final class ScreenshotEditor {
    static let shared = ScreenshotEditor()

    private var panel: EditorPanel?

    func open(_ file: URL, on screen: NSScreen?) {
        guard let editing = ScreenshotEditing(file: file), let screen = screen ?? NSScreen.main else { return NSSound.beep() }
        close()
        let panel = EditorPanel(covering: screen)
        panel.contentView = NSHostingView(rootView: EditorView(editing: editing) { [weak self] in self?.close() })
        panel.onEscape = { [weak self] in self?.close() }
        self.panel = panel
        panel.makeKeyAndOrderFront(nil)
    }

    func close() {
        panel?.orderOut(nil)
        panel = nil
    }
}

private final class EditorPanel: NSPanel {
    var onEscape: () -> Void = {}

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
        guard event.type == .keyDown, Int(event.keyCode) == kVK_Escape else { return super.sendEvent(event) }
        onEscape()
    }
}
