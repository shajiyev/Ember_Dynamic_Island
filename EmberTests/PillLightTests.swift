import AppKit
import SwiftUI
import Testing
@testable import Ember

/// The light around the island, drawn as the app draws it (the black shape over its light) on
/// a 1× screen, where half a point is half a pixel: the edge line must look the same on every
/// side, as on a 1920 × 1080 monitor.
@MainActor
struct PillLightTests {
    @Test func theCapsulesEdgeLineIsTheSameOnTheLeftAndTheRightAtOneX() throws {
        let image = try render(capsuleWithLineWidth: 1)
        #expect(image.largestDifference(mirroring: .leftRight) < 0.02)
    }

    @Test func theCapsulesEdgeLineIsTheSameAtTheTopAndTheBottomAtOneX() throws {
        let image = try render(capsuleWithLineWidth: 1)
        #expect(image.largestDifference(mirroring: .topBottom) < 0.02)
    }

    @Test func aDrawnNotchsEdgeLineIsTheSameOnTheLeftAndTheRightAtOneX() throws {
        // Active and open, the notch's line is 1 pt, as on a monitor with a drawn notch.
        let style = PillStyle.style(for: .active)
        let shape = NotchShape(topCornerRadius: style.topCornerRadius,
                               bottomCornerRadius: style.bottomCornerRadius)
        let image = try render(shape, width: 250, height: 32, lineWidth: style.edgeLineWidth)
        #expect(image.largestDifference(mirroring: .leftRight) < 0.02)
    }

    private func render(capsuleWithLineWidth lineWidth: CGFloat) throws -> NSBitmapImageRep {
        // A 70 pt capsule in a 30 pt menu bar: 20 tall, ends of radius 10.
        let shape = NotchShape(topCornerRadius: 10, bottomCornerRadius: 10, flares: false)
        return try render(shape, width: 70, height: 20, lineWidth: lineWidth)
    }

    private func render(_ shape: NotchShape, width: CGFloat, height: CGFloat,
                        lineWidth: CGFloat) throws -> NSBitmapImageRep {
        let view = shape
            .fill(.black)
            .frame(width: width, height: height)
            .background {
                PillLight(shape: shape, color: .white, opacity: 1, radius: 0, fade: 0,
                          lineWidth: lineWidth, height: height)
            }
            .padding(10)
            .background(Color(white: 0.5))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        return NSBitmapImageRep(cgImage: image)
    }
}

private enum Mirror { case leftRight, topBottom }

private extension NSBitmapImageRep {
    /// The largest difference in any colour channel between a pixel and its mirror image.
    func largestDifference(mirroring mirror: Mirror) -> CGFloat {
        var largest: CGFloat = 0
        for y in 0..<pixelsHigh {
            for x in 0..<pixelsWide {
                let (mx, my) = mirror == .leftRight ? (pixelsWide - 1 - x, y) : (x, pixelsHigh - 1 - y)
                guard let a = colorAt(x: x, y: y), let b = colorAt(x: mx, y: my) else { continue }
                largest = max(largest, abs(a.redComponent - b.redComponent),
                              abs(a.greenComponent - b.greenComponent), abs(a.blueComponent - b.blueComponent))
            }
        }
        return largest
    }
}
