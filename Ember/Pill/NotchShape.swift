import SwiftUI

/// The outline of the pill: flat against the top of the screen, top corners that flare
/// outward, and rounded bottom corners. The flares lie inside the shape's frame, so the
/// body is `2 * topCornerRadius` narrower than the frame.
nonisolated struct NotchShape: Shape, Equatable {
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat
    /// False for the capsule on a screen without a notch: the top corners round inward like
    /// the bottom ones, so the shape floats instead of hanging from the top of the screen.
    var flares = true

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(topCornerRadius, bottomCornerRadius) }
        set {
            topCornerRadius = newValue.first
            bottomCornerRadius = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        guard flares else {
            // Radii larger than half the shape would overlap; held to it, the ends are round.
            // Circular, not continuous: at half the height only circular corners make the
            // true half-circle ends of the iPhone's island.
            let limit = min(rect.width, rect.height) / 2
            let top = min(topCornerRadius, limit), bottom = min(bottomCornerRadius, limit)
            return Path(roundedRect: rect, cornerRadii: RectangleCornerRadii(
                topLeading: top, bottomLeading: bottom, bottomTrailing: bottom, topTrailing: top), style: .circular)
        }
        let top = topCornerRadius
        let bottom = bottomCornerRadius
        var path = Path()

        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        // Top-left flare, curving in to the left side of the body.
        path.addQuadCurve(to: CGPoint(x: rect.minX + top, y: rect.minY + top),
                          control: CGPoint(x: rect.minX + top, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + top, y: rect.maxY - bottom))
        // Bottom-left corner.
        path.addQuadCurve(to: CGPoint(x: rect.minX + top + bottom, y: rect.maxY),
                          control: CGPoint(x: rect.minX + top, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - top - bottom, y: rect.maxY))
        // Bottom-right corner.
        path.addQuadCurve(to: CGPoint(x: rect.maxX - top, y: rect.maxY - bottom),
                          control: CGPoint(x: rect.maxX - top, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - top, y: rect.minY + top))
        // Top-right flare.
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY),
                          control: CGPoint(x: rect.maxX - top, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
