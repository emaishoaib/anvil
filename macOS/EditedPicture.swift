import AppKit
import SwiftUI

/// The screenshot as edited, with its marks drawn over it, at whatever size it is given. The editor shows it on screen, and saving draws the same view at the picture's own size and resolution, so what is saved is what was shown.
struct EditedPicture: View {
    let editing: ScreenshotEditing

    var body: some View {
        let marks = editing.shownMarks
        let pictureSize = editing.picture.size
        let picture = Image(nsImage: editing.picture)
        Image(nsImage: editing.picture)
            .resizable()
            .overlay {
                Canvas { context, size in
                    context.scaleBy(x: size.width / pictureSize.width, y: size.height / pictureSize.height)
                    for mark in marks { mark.draw(in: context, over: picture, sized: pictureSize) }
                }
            }
    }

    /// The edited picture as PNG data, cut down to the crop when there is one, at the picture's own resolution and marked with its size in points, or nothing when it cannot be drawn.
    static func png(of editing: ScreenshotEditing) -> Data? {
        let size = editing.picture.size
        let kept = editing.cropArea ?? CGRect(origin: .zero, size: size)
        let renderer = ImageRenderer(content: EditedPicture(editing: editing).frame(width: size.width, height: size.height))
        renderer.scale = pixelsPerPoint(in: editing.picture)
        let keptPixels = CGRect(x: kept.minX * renderer.scale, y: kept.minY * renderer.scale, width: kept.width * renderer.scale, height: kept.height * renderer.scale).integral
        guard let image = renderer.cgImage?.cropping(to: keptPixels) else { return nil }
        let bitmap = NSBitmapImageRep(cgImage: image)
        bitmap.size = NSSize(width: CGFloat(image.width) / renderer.scale, height: CGFloat(image.height) / renderer.scale)
        return bitmap.representation(using: .png, properties: [:])
    }

    private static func pixelsPerPoint(in picture: NSImage) -> CGFloat {
        guard let representation = picture.representations.first, representation.pixelsWide > 0 else { return 1 }
        return CGFloat(representation.pixelsWide) / picture.size.width
    }
}
