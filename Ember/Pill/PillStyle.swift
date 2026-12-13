import SwiftUI

/// How the pill looks in each state. This is the one place to tune the look.
nonisolated struct PillStyle: Equatable {
    /// Radius of the outward flare where the pill meets the top of the screen.
    var topCornerRadius: CGFloat
    var bottomCornerRadius: CGFloat
    var glowOpacity: Double
    /// The glow is centred on the shape in every state, so it is even on both sides, along
    /// the bottom and around the corners.
    var glowRadius: CGFloat
    /// The light on the sides (the glow and the edge line) fades in from the top of the
    /// shape and is at full strength this far down, as a share of the shape's height.
    var glowFade: Double
    var edgeLineWidth: CGFloat = 1
    /// How far the level strip's symbol and text lie inside the black body, at each side.
    var levelStripMargin: CGFloat = 14

    /// How far the edge line's outline lies outside the shape, at each side and at the
    /// bottom: half the line's width, so the line lies wholly outside the black and touches
    /// it. At rest no part of it is then hidden by the physical notch, and on a screen
    /// without a notch no gap shows between the black and the line.
    var edgeOutset: CGFloat { edgeLineWidth / 2 }

    /// The Ember glow: rose, #D9776B, the same as the logo's glow (docs/specs/logo.md).
    static let glowColor = Color(red: 0xD9 / 255, green: 0x77 / 255, blue: 0x6B / 255)
    /// The brighter line on the pill's bottom edge: the glow colour mixed with white. macOS 14
    /// cannot mix perceptually, so there it mixes in plain RGB: a shade apart, on a thin line.
    static func edgeColor(for glowColor: Color) -> Color {
        if #available(macOS 15.0, *) {
            return glowColor.mix(with: .white, by: 0.45)
        }
        return Color(nsColor: NSColor(glowColor).blended(withFraction: 0.45, of: .white) ?? NSColor(glowColor))
    }
    /// The springs' response at the first speed, in seconds.
    private static let response = 0.38
    /// About how long `animation` takes to settle, in seconds: a hidden capsule sliding out.
    static let slideDuration = response
    /// Settles without overshooting, so shrinking back to the notch or the wings never dips
    /// into the notch first. Also used for glow changes.
    static let animation = Animation.spring(response: response, dampingFraction: 1)

    /// Opening and closing the panel follow the user's speeds; growing into the panel keeps
    /// a slight overshoot, below the notch, which reads as life. Everything else (the wings
    /// coming and going) uses `animation`.
    static func animation(from old: PillState, to new: PillState, timing: PillTiming) -> Animation {
        if new == .open { return .spring(response: response / timing.openSpeed, dampingFraction: 0.8) }
        if old == .open { return .spring(response: response / timing.closeSpeed, dampingFraction: 1) }
        return animation
    }
    /// How the wings and the panel content appear: they sharpen out of a blur just after
    /// the shape starts to grow, and leave quickly when it shrinks.
    @MainActor static var contentTransition: AnyTransition {
        .asymmetric(insertion: AnyTransition(.blurReplace).animation(.smooth(duration: 0.3).delay(0.1)),
                    removal: AnyTransition(.blurReplace).animation(.smooth(duration: 0.15)))
    }
    /// The wings when the panel closes onto them: they start `spread` further out on each
    /// side, at the open panel's edges, and come in with the shrinking shape (the same
    /// spring), fading in as they come. They leave like `contentTransition`.
    @MainActor static func wingsFromPanel(spread: CGFloat, timing: PillTiming) -> AnyTransition {
        let closing = animation(from: .open, to: .active, timing: timing)
        let comingIn = AnyTransition.modifier(active: WingsSpread(spread: spread), identity: WingsSpread(spread: 0))
            .combined(with: .opacity)
            .animation(closing)
        return .asymmetric(insertion: comingIn,
                           removal: AnyTransition(.blurReplace).animation(.smooth(duration: 0.15)))
    }
    /// The panel's content appears and leaves like `contentTransition`, at the user's speeds.
    @MainActor static func panelTransition(timing: PillTiming) -> AnyTransition {
        let open = timing.openSpeed, close = timing.closeSpeed
        return .asymmetric(insertion: AnyTransition(.blurReplace).animation(.smooth(duration: 0.3 / open).delay(0.1 / open)),
                           removal: AnyTransition(.blurReplace).animation(.smooth(duration: 0.15 / close)))
    }

    /// The notch's look for a state. Its glow opacity, radius and fade are the defaults of Settings →
    /// Glow's Strength, Spread and Fade (chosen by eye 2026-11-17, again 2026-11-20); `GlowSettings` decides
    /// whether a glow shows and how.
    private static func notchStyle(for state: PillState) -> PillStyle {
        switch state {
        case .rest:
            // The resting glow surrounds the notch: centred, and its edge line runs up both
            // sides, fading out at the top of the screen. No flare, so the black is exactly
            // the notch and the line just outside it, where the screen has pixels.
            return PillStyle(topCornerRadius: 0, bottomCornerRadius: 14, glowOpacity: 0.75, glowRadius: 6,
                             glowFade: 0.55, edgeLineWidth: 2)
        case .active:
            return PillStyle(topCornerRadius: 6, bottomCornerRadius: 14, glowOpacity: 0.7, glowRadius: 6, glowFade: 0.55)
        case .open:
            // The level strip sits further in on the open panel: 48 points from its edge.
            return PillStyle(topCornerRadius: PillMetrics.panelFlare, bottomCornerRadius: 24, glowOpacity: 0.8, glowRadius: 10,
                             glowFade: 0.6, levelStripMargin: 29)
        }
    }
}

extension PillStyle {
    /// The look for a state, on the notch or on a capsule `capsuleHeight` tall. The capsule's
    /// glows have the notch's defaults; its ends are half circles, whatever the menu bar's
    /// height (24 pt on most screens, 30 on some), and the open panel's corners are like the
    /// iPhone's.
    nonisolated static func style(for state: PillState, shape: IslandShape = .notch,
                                  capsuleHeight: CGFloat = 0) -> PillStyle {
        guard shape == .capsule else { return notchStyle(for: state) }
        let round = capsuleHeight / 2
        switch state {
        case .rest:
            // The notch's resting line is 2 pt to show beside the physical notch; a floating
            // capsule needs no more than its usual 1 pt (chosen on screen 2026-12-13).
            return PillStyle(topCornerRadius: round, bottomCornerRadius: round, glowOpacity: 0.75, glowRadius: 6,
                             glowFade: 0.55, levelStripMargin: 4)
        case .active:
            return PillStyle(topCornerRadius: round, bottomCornerRadius: round, glowOpacity: 0.7, glowRadius: 6,
                             glowFade: 0.55, levelStripMargin: 4)
        case .open:
            // The level strip's content 29 pt from the black edge, as on the notch's panel.
            return PillStyle(topCornerRadius: 22, bottomCornerRadius: 22, glowOpacity: 0.8, glowRadius: 10,
                             glowFade: 0.6, levelStripMargin: 7)
        }
    }
}

/// Moves the two wings `spread` further apart, one each way (`PillStyle.wingsFromPanel`).
nonisolated private struct WingsSpread: ViewModifier, Animatable {
    var spread: CGFloat

    var animatableData: CGFloat {
        get { spread }
        set { spread = newValue }
    }

    func body(content: Content) -> some View {
        content.padding(.horizontal, -spread)
    }
}
