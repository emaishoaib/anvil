import AppKit
import SwiftUI

/// The small picture of a screenshot just saved or just edited, shown in the bottom-right corner of the screen the pointer is on on a white card with a soft shadow, the way macOS shows its own. It floats over every app and Space without taking the keyboard, and fades away on its own after a few seconds. Clicking it opens the screenshot in Anvil's editor and takes it away. Dragging it with the mouse in a drag that starts towards the right, or swiping it to the right with two fingers on a trackpad, moves it along, and letting go far enough slides it off the screen straight away, while letting go sooner puts it back and starts the wait again. A mouse drag that starts any other way picks up the screenshot's file to drop into another app, the way dragging it out of Finder does, and the card hides while it is carried and stays gone once the file is dropped, while letting go where it cannot land brings the card back and starts the wait again. A newer screenshot takes its place and starts the wait again. Its SwiftUI view sits inside a plain view rather than being the panel's content itself, and never sets the panel's size, which is set here in whole points instead, since a SwiftUI view that sizes its panel while the panel is sized here lays the panel out in a loop that AppKit stops by crashing.
final class ScreenshotThumbnail {
    static let shared = ScreenshotThumbnail()

    private static let longestSide: CGFloat = 200
    private static let margin: CGFloat = 20
    private static let showingTime = Duration.seconds(5)
    private static let fadeSeconds = 0.25
    private static let swipeAwayDistance: CGFloat = 40
    private static let slideSeconds = 0.2

    private let panel = ThumbnailPanel()
    private let fileDragSource = FileDragSource()
    private var card: ThumbnailHostingView?
    private var hiding: Task<Void, Never>?
    private var restingOrigin: NSPoint?
    private var swipedDistance: CGFloat = 0
    private var mouseDrag: MouseDrag?
    private var trackpadDistance: CGFloat = 0

    /// What a drag with the mouse turned out to be, decided by the way it first moved: a swipe from where the pointer was when it started towards the right, or carrying the file out to another app when it started any other way.
    private enum MouseDrag {
        case swiping(fromX: CGFloat)
        case draggingOut
    }

    func show(_ file: URL) {
        guard let picture = NSImage(contentsOf: file), picture.size.width > 0, picture.size.height > 0, let screen = Self.screenUnderPointer else { return }
        let scale = Self.longestSide / max(picture.size.width, picture.size.height)
        let size = NSSize(width: (picture.size.width * scale).rounded() + 2 * ThumbnailView.frameWidth, height: (picture.size.height * scale).rounded() + 2 * ThumbnailView.frameWidth)
        let visible = screen.visibleFrame
        let card = ThumbnailHostingView(rootView: ThumbnailView(picture: picture, edit: { [weak self] in self?.edit(file) }, followDrag: { [weak self] in self?.followMouseDrag(movedBy: $0, carrying: file) }, finishDrag: { [weak self] in self?.finishMouseDrag() }))
        card.sizingOptions = []
        card.onScroll = { [weak self] in self?.followTrackpadSwipe($0) }
        fileDragSource.onEnded = { [weak self] in self?.finishDragOut(isDropped: $0) }
        self.card = card
        panel.contentView = Self.plainView(holding: card, size: size)
        panel.setFrame(NSRect(x: visible.maxX - size.width - Self.margin, y: visible.minY + Self.margin, width: size.width, height: size.height), display: true)
        panel.alphaValue = 1
        panel.orderFrontRegardless()
        restingOrigin = nil
        mouseDrag = nil
        startWaiting()
    }

    private func startWaiting() {
        hiding?.cancel()
        hiding = Task {
            try? await Task.sleep(for: Self.showingTime)
            guard !Task.isCancelled else { return }
            await fadeAway()
        }
    }

    private func followMouseDrag(movedBy translation: CGSize, carrying file: URL) {
        let mouseX = NSEvent.mouseLocation.x
        switch mouseDrag {
        case .swiping(let startX):
            follow(swipedBy: mouseX - startX)
        case .draggingOut:
            break
        case nil where translation.width >= abs(translation.height):
            mouseDrag = .swiping(fromX: mouseX)
            follow(swipedBy: 0)
        case nil:
            mouseDrag = .draggingOut
            dragOut(file)
        }
    }

    private func finishMouseDrag() {
        mouseDrag = nil
        finishSwipe()
    }

    /// Carries the file away under the pointer, the picture following it from where it sits on the card.
    private func dragOut(_ file: URL) {
        guard let card, let event = NSApp.currentEvent else { return }
        let item = NSDraggingItem(pasteboardWriter: file as NSURL)
        item.setDraggingFrame(card.bounds.insetBy(dx: ThumbnailView.frameWidth, dy: ThumbnailView.frameWidth), contents: card.rootView.picture)
        hiding?.cancel()
        panel.alphaValue = 0
        card.beginDraggingSession(with: [item], event: event, source: fileDragSource)
    }

    private func finishDragOut(isDropped: Bool) {
        mouseDrag = nil
        guard !isDropped else { return panel.orderOut(nil) }
        panel.alphaValue = 1
        startWaiting()
    }

    /// Follows two fingers on a trackpad, counted towards the right whichever way scrolling is set to go.
    private func followTrackpadSwipe(_ event: NSEvent) {
        guard event.momentumPhase.isEmpty else { return }
        switch event.phase {
        case .began:
            trackpadDistance = 0
        case .changed:
            trackpadDistance += event.isDirectionInvertedFromDevice ? event.scrollingDeltaX : -event.scrollingDeltaX
            follow(swipedBy: trackpadDistance)
        case .ended, .cancelled:
            finishSwipe()
        default:
            break
        }
    }

    private func follow(swipedBy distance: CGFloat) {
        if restingOrigin == nil {
            restingOrigin = panel.frame.origin
            hiding?.cancel()
            panel.alphaValue = 1
        }
        guard let restingOrigin else { return }
        swipedDistance = max(0, distance)
        panel.setFrameOrigin(NSPoint(x: restingOrigin.x + swipedDistance, y: restingOrigin.y))
    }

    private func finishSwipe() {
        guard let origin = restingOrigin else { return }
        restingOrigin = nil
        let isSwipedAway = swipedDistance > Self.swipeAwayDistance
        let destination = isSwipedAway ? NSPoint(x: (panel.screen?.frame.maxX ?? origin.x) + Self.margin, y: origin.y) : origin
        hiding?.cancel()
        hiding = Task {
            await NSAnimationContext.runAnimationGroup { context in
                context.duration = Self.slideSeconds
                panel.animator().setFrameOrigin(destination)
            }
            guard !Task.isCancelled else { return }
            if isSwipedAway { panel.orderOut(nil) } else { startWaiting() }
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

    /// A plain view of the given size with the card filling it, to be the panel's content in place of the card itself, since a SwiftUI view that is a window's content resizes that window whenever it lays out.
    private static func plainView(holding card: NSView, size: NSSize) -> NSView {
        let plainView = NSView(frame: NSRect(origin: .zero, size: size))
        card.frame = plainView.bounds
        card.autoresizingMask = [.width, .height]
        plainView.addSubview(card)
        return plainView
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

/// Takes the click that opens the editor even while Anvil is not the active app, instead of spending it on bringing Anvil forward, and hands on two-finger swipes on a trackpad.
private final class ThumbnailHostingView: NSHostingView<ThumbnailView> {
    var onScroll: (NSEvent) -> Void = { _ in }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func scrollWheel(with event: NSEvent) {
        onScroll(event)
    }
}

/// Lets the screenshot's file be dropped only in other apps, offering it the way Finder does, and says when the drag is over and whether the file was dropped. It is its own object because the hosting view already answers for SwiftUI's own drags.
private final class FileDragSource: NSObject, NSDraggingSource {
    var onEnded: (_ isDropped: Bool) -> Void = { _ in }

    func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        context == .outsideApplication ? [.copy, .move, .generic] : []
    }

    func draggingSession(_ session: NSDraggingSession, endedAt screenPoint: NSPoint, operation: NSDragOperation) {
        onEnded(!operation.isEmpty)
    }
}

/// The screenshot inset in a white frame with rounded corners, edged with a faint dark line so the card still shows against a white background.
private struct ThumbnailView: View {
    static let frameWidth: CGFloat = 4
    private static let cardCornerRadius: CGFloat = 10
    private static let pictureCornerRadius: CGFloat = 6

    let picture: NSImage
    let edit: () -> Void
    let followDrag: (CGSize) -> Void
    let finishDrag: () -> Void

    var body: some View {
        Image(nsImage: picture)
            .resizable()
            .scaledToFit()
            .clipShape(.rect(cornerRadius: Self.pictureCornerRadius))
            .padding(Self.frameWidth)
            .background(.white, in: .rect(cornerRadius: Self.cardCornerRadius))
            .overlay(RoundedRectangle(cornerRadius: Self.cardCornerRadius).strokeBorder(.black.opacity(0.15), lineWidth: 0.5))
            .contentShape(.rect)
            .onTapGesture(perform: edit)
            .gesture(DragGesture(minimumDistance: 4).onChanged { followDrag($0.translation) }.onEnded { _ in finishDrag() })
            .help("Edit Screenshot")
    }
}
