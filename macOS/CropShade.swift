import SwiftUI

/// Shades the picture outside the crop while it is being marked up, with a thin white line around the part that is kept, so it is clear what saving will keep. It lets every click through to what is under it.
struct CropShade: View {
    private static let shading = 0.5

    let area: CGRect
    let pictureSize: CGSize

    var body: some View {
        Canvas { context, size in
            let scale = size.width / pictureSize.width
            let kept = CGRect(x: area.minX * scale, y: area.minY * scale, width: area.width * scale, height: area.height * scale)
            var outside = Path(CGRect(origin: .zero, size: size))
            outside.addRect(kept)
            context.fill(outside, with: .color(.black.opacity(Self.shading)), style: FillStyle(eoFill: true))
            context.stroke(Path(kept), with: .color(.white), lineWidth: 1)
        }
        .allowsHitTesting(false)
    }
}
