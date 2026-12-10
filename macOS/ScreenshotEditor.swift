import AppKit
import SwiftUI

/// The window Anvil edits a screenshot in, opened from its thumbnail. It opens in the middle of the given screen, showing the picture as large as fits on most of that screen but never larger than its own size, and comes forward with the keyboard. It can be moved and resized, and opening another screenshot replaces the one being edited.
final class ScreenshotEditor {
    static let shared = ScreenshotEditor()

    private static let screenShare = 0.8
    private static let minimumSide: CGFloat = 320

    private var window: NSWindow?

    func open(_ file: URL, on screen: NSScreen?) {
        guard let picture = NSImage(contentsOf: file), picture.size.width > 0, picture.size.height > 0, let screen = screen ?? NSScreen.main else { return NSSound.beep() }
        window?.close()
        let window = NSWindow(contentRect: Self.frame(for: picture.size, on: screen), styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.title = file.deletingPathExtension().lastPathComponent
        window.contentMinSize = NSSize(width: Self.minimumSide, height: Self.minimumSide)
        window.contentView = NSHostingView(rootView: EditorView(picture: picture))
        self.window = window
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
    }

    private static func frame(for pictureSize: NSSize, on screen: NSScreen) -> NSRect {
        let visible = screen.visibleFrame
        let scale = min(1, visible.width * screenShare / pictureSize.width, visible.height * screenShare / pictureSize.height)
        let size = NSSize(width: max(pictureSize.width * scale, minimumSide), height: max(pictureSize.height * scale, minimumSide))
        return NSRect(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2, width: size.width, height: size.height)
    }
}

private struct EditorView: View {
    let picture: NSImage

    var body: some View {
        Image(nsImage: picture)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
