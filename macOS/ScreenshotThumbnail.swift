import AppKit
import SwiftUI

/// The small picture of a screenshot just saved, shown in the bottom-right corner of the screen the pointer is on, the way macOS shows its own. It floats over every app and Space without taking the keyboard, and fades away on its own after a few seconds. Clicking it opens the screenshot in Anvil's editor and takes it away. A newer screenshot takes its place and starts the wait again. Its SwiftUI view never sets the panel's size, which is set here instead, since doing both lays the panel out in a loop that AppKit stops by crashing.
final class ScreenshotThumbnail {
    static let shared = ScreenshotThumbnail()

    private static let longestSide: CGFloat = 200
    private static let margin: CGFloat = 20
    private static let showingTime = Duration.seconds(5)
    private static let fadeSeconds = 0.25

    private let panel = ThumbnailPanel()
    private var hiding: Task<Void, Never>?

    func show(_ file: URL) {
        guard let picture = NSImage(contentsOf: file), picture.size.width > 0, picture.size.height > 0, let screen = Self.screenUnderPointer else { return }
        let scale = Self.longestSide / max(picture.size.width, picture.size.height)
        let size = NSSize(width: picture.size.width * scale, height: picture.size.height * scale)
        let visible = screen.visibleFrame
        let content = ThumbnailHostingView(rootView: ThumbnailView(picture: picture) { [weak self] in self?.edit(file) })
        content.sizingOptions = []
        panel.contentView = content
        panel.setFrame(NSRect(x: visible.maxX - size.width - Self.margin, y: visible.minY + Self.margin, width: size.width, height: size.height), display: true)
        panel.alphaValue = 1
        panel.orderFrontRegardless()
        hiding?.cancel()
        hiding = Task {
            try? await Task.sleep(for: Self.showingTime)
            guard !Task.isCancelled else { return }
            await fadeAway()
        }
    }

    private func edit(_ file: URL) {
        hiding?.cancel()
        let screen = panel.screen
        let frame = panel.frame
        panel.orderOut(nil)
        ScreenshotEditor.shared.open(file, on: screen, from: frame)
    }

    private func fadeAway() async {
        await NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.fadeSeconds
            panel.animator().alphaValue = 0
        }
        guard !Task.isCancelled else { return }
        panel.orderOut(nil)
    }

    private static var screenUnderPointer: NSScreen? {
        NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
    }
}

private final class ThumbnailPanel: NSPanel {
    convenience init() {
        self.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        level = .floating
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        isReleasedWhenClosed = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
    }
}

/// Takes the click that opens the editor even while Anvil is not the active app, instead of spending it on bringing Anvil forward.
private final class ThumbnailHostingView: NSHostingView<ThumbnailView> {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
}

private struct ThumbnailView: View {
    private static let cornerRadius: CGFloat = 8

    let picture: NSImage
    let edit: () -> Void

    var body: some View {
        Image(nsImage: picture)
            .resizable()
            .scaledToFit()
            .clipShape(.rect(cornerRadius: Self.cornerRadius))
            .overlay(RoundedRectangle(cornerRadius: Self.cornerRadius).strokeBorder(.white.opacity(0.6), lineWidth: 1))
            .contentShape(.rect)
            .onTapGesture(perform: edit)
            .help("Edit Screenshot")
    }
}
