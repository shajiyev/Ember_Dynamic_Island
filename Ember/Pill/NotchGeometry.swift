import CoreGraphics

/// Sizes that do not depend on the screen, in points.
nonisolated enum PillMetrics {
    /// Extra width on each side of the notch in the active state.
    static let wingWidth: CGFloat = 48
    /// Transparent space around the open panel so the glow is not cut off.
    static let glowMargin: CGFloat = 40
    /// How far the rest and active shapes reach below the notch height macOS reports. The
    /// physical notch is about 0.5 point taller than reported, so at zero the black ends
    /// inside the notch and the top of the glowing line is tucked behind it, covering as
    /// little of the screen as possible. Chosen by eye on a 14" MacBook Pro.
    static let bottomExtension: CGFloat = 0
    /// Height of the strip that shows a volume or brightness level below the pill (#11):
    /// about the notch's height, so it reads as a second pill under the first.
    static let levelStripHeight: CGFloat = 32
    /// The strip that shows the new song (title, and the artist under it): a line taller.
    static let songStripHeight: CGFloat = levelStripHeight + 12
    /// The capsule's height as a share of the menu bar's, which differs between screens (24 pt
    /// on most, 30 on some monitors); the rest is split above and below, so it floats.
    static let capsuleHeightShare: CGFloat = 2.0 / 3
    /// With a live activity the capsule grows a little taller too, to this share of the menu
    /// bar's height (2 pt more than at rest in a 24 or 30 pt menu bar), so the song's cover
    /// has room above and below it.
    static let capsuleActivityHeightShare: CGFloat = 0.73
    /// The capsule's width while a live activity shows; the activity's content goes inside.
    static let capsuleActivityWidth: CGFloat = 200
    /// Narrower for a steady activity (music playing, a timer running, an update waiting) while
    /// no strip shows below: with no notch between the wings, it needs less room. Alerts and
    /// strips keep `capsuleActivityWidth`.
    static let capsuleSteadyActivityWidth: CGFloat = 96
    /// The capsule's width at rest (Settings → Displays → Island width), well short of the
    /// activity width, so an activity always visibly grows out of it.
    static let capsuleWidthRange: ClosedRange<CGFloat> = 30...80
    static let capsuleDefaultWidth: CGFloat = 60
    /// A drawn notch's width at rest (Settings → Displays → Island width, with Shape set to
    /// Notch): 185 pt by default, as a 14" MacBook Pro's notch.
    static let drawnNotchWidthRange: ClosedRange<CGFloat> = 125...225
    static let drawnNotchDefaultWidth: CGFloat = 185
    /// The narrowest a strip below a resting drawn notch is: its symbol (20 pt), percentage
    /// (38 pt), two 8 pt gaps and 14 pt margins leave the volume bar 83 pt. A narrower drawn
    /// notch widens to this while a strip shows.
    static let drawnNotchStripWidth: CGFloat = 185
    /// The open panel's top row on a capsule (`notchHeight` for its content): as tall as a 14"
    /// MacBook's notch, so the battery and the gear sit clear of the panel's rounded corners.
    static let capsuleTopRowHeight: CGFloat = 32
    /// How far the notch's open panel flares out at each top corner: its black body is this
    /// much narrower than its frame on each side (`PillStyle`'s open top corner radius).
    static let panelFlare: CGFloat = 19
    /// Each side's content inside a capsule with a live activity (cover, equalizer, text).
    static let capsuleWingWidth: CGFloat = 40
    /// How far that content lies in from the capsule's ends.
    static let capsuleWingInset: CGFloat = 6
    /// How far the cover or symbol lies from the left end of a capsule `height` tall: always
    /// at the same place in its round end, so closer in a shorter one, where there is less
    /// room above and below too. 5 pt in a 30 pt menu bar, 3 in a 24 pt one; the cover's
    /// corners stay 2 pt or more clear of the outline.
    static func capsuleIconGap(inHeight height: CGFloat) -> CGFloat { height / 2 - 6 }
    /// How far the equalizer lies from the capsule's right end: about as far as a timer's
    /// countdown, whose text stays centred in its wing.
    static let capsuleEndGap: CGFloat = 10
    /// The song's cover on the closed island: at most 20 pt, as beside the notch, with 3 pt
    /// above and below in a shorter capsule.
    static func coverSize(inHeight height: CGFloat) -> CGFloat { min(20, height - 6) }
    static let coverCornerRadius: CGFloat = 5
    /// The band at the very top of the screen that brings a hidden capsule out: this tall,
    /// and half the screen wide, centred (`NotchGeometry.revealArea`).
    static let revealHeight: CGFloat = 3
}

/// The island's outline: the real notch, or a capsule drawn in the menu bar of a screen
/// without one.
nonisolated enum IslandShape: Equatable {
    case notch
    case capsule
}

/// What the island looks like on a screen without a notch (Settings → Displays → Shape).
nonisolated enum DrawnShape: String, CaseIterable {
    case capsule
    case notch
}

/// Where the island is on one screen, and the rectangle the pill fills in each state.
/// Rectangles use AppKit screen coordinates: origin at the bottom left, y pointing up.
nonisolated struct NotchGeometry: Equatable {
    /// The island at rest: the notch, or the capsule on a screen without one.
    let notchRect: CGRect
    let shape: IslandShape
    /// Drawn by Ember on a screen without a notch (a capsule or a drawn notch), not a real
    /// notch: it can hide automatically and glows as Displays → Glow says.
    let isDrawn: Bool
    /// The open panel's size: the size handed over by the app, made wider when its content
    /// needs more room beside the island (`openSideRoom`).
    let openSize: CGSize

    /// Between the top of the screen and the island: none for the notch.
    let topGap: CGFloat
    /// The capsule's height with a live activity; unused for the notch.
    private let capsuleActivityHeight: CGFloat
    /// The band that brings a hidden capsule out (`revealArea`); empty for the notch.
    private let revealBand: CGRect

    /// - Parameters:
    ///   - screenFrame: the screen's frame (`NSScreen.frame`).
    ///   - topLeftArea: the usable strip left of the notch (`NSScreen.auxiliaryTopLeftArea`).
    ///   - topRightArea: the usable strip right of the notch (`NSScreen.auxiliaryTopRightArea`).
    ///   - openSize: the open panel's size.
    ///   - openSideRoom: the room the open panel's content needs on each side of the notch,
    ///     from the panel's edge; the panel is at least the notch plus twice this wide.
    /// Returns nil for a screen without a notch.
    init?(screenFrame: CGRect, topLeftArea: CGRect?, topRightArea: CGRect?, openSize: CGSize,
          openSideRoom: CGFloat = 0) {
        guard let topLeftArea, let topRightArea else { return nil }
        let width = screenFrame.width - topLeftArea.width - topRightArea.width
        let height = topLeftArea.height
        guard width > 0, height > 0 else { return nil }
        // Centred on the screen: the side areas are whole points (663 and 664 on a 14"
        // MacBook Pro), so their edges put the notch half a point left of the physical one.
        notchRect = CGRect(
            x: screenFrame.midX - width / 2,
            y: screenFrame.maxY - height,
            width: width,
            height: height
        )
        shape = .notch
        isDrawn = false
        topGap = 0
        capsuleActivityHeight = 0
        revealBand = .zero
        self.openSize = CGSize(width: max(openSize.width, width + 2 * openSideRoom), height: openSize.height)
    }

    /// A capsule centred at the top of a screen without a notch, inside its menu bar:
    /// `PillMetrics.capsuleHeightShare` of its height, the same space above and below.
    /// `width` is held to `PillMetrics.capsuleWidthRange`.
    init(capsuleOn screenFrame: CGRect, menuBarHeight: CGFloat, width: CGFloat, openSize: CGSize,
         openSideRoom: CGFloat = 0) {
        let range = PillMetrics.capsuleWidthRange
        let width = min(max(width, range.lowerBound), range.upperBound)
        let height = (menuBarHeight * PillMetrics.capsuleHeightShare).rounded()
        topGap = (menuBarHeight - height) / 2
        capsuleActivityHeight = (menuBarHeight * PillMetrics.capsuleActivityHeightShare).rounded()
        notchRect = CGRect(x: screenFrame.midX - width / 2, y: screenFrame.maxY - topGap - height,
                           width: width, height: height)
        shape = .capsule
        isDrawn = true
        revealBand = Self.revealBand(on: screenFrame)
        self.openSize = CGSize(width: max(openSize.width, width + 2 * openSideRoom), height: openSize.height)
    }

    /// The island for a screen: its notch, or a capsule `capsuleWidth` wide when it has none.
    /// A notch drawn on a screen without one: as tall as its menu bar, hanging from the top,
    /// centred, `width` wide (held to `PillMetrics.drawnNotchWidthRange`), with the notch's states.
    init(drawnNotchOn screenFrame: CGRect, menuBarHeight: CGFloat, width: CGFloat, openSize: CGSize,
         openSideRoom: CGFloat = 0) {
        let range = PillMetrics.drawnNotchWidthRange
        let width = min(max(width, range.lowerBound), range.upperBound)
        notchRect = CGRect(x: screenFrame.midX - width / 2, y: screenFrame.maxY - menuBarHeight,
                           width: width, height: menuBarHeight)
        shape = .notch
        isDrawn = true
        topGap = 0
        capsuleActivityHeight = 0
        revealBand = Self.revealBand(on: screenFrame)
        self.openSize = CGSize(width: max(openSize.width, width + 2 * openSideRoom), height: openSize.height)
    }

    /// The band that brings a hidden island out: the top 3 pt, half the screen wide, centred,
    /// and 1 pt above the screen too: a pointer flicked up rests on the top edge (y == maxY),
    /// which a rectangle ending there does not contain.
    private static func revealBand(on screenFrame: CGRect) -> CGRect {
        CGRect(x: screenFrame.midX - screenFrame.width / 4, y: screenFrame.maxY - PillMetrics.revealHeight,
               width: screenFrame.width / 2, height: PillMetrics.revealHeight + 1)
    }

    /// The island for a screen: its real notch, or else the shape chosen for screens without one.
    static func island(on screen: ScreenInfo, openSize: CGSize, openSideRoom: CGFloat,
                       capsuleWidth: CGFloat, drawnShape: DrawnShape = .capsule,
                       drawnNotchWidth: CGFloat = PillMetrics.drawnNotchDefaultWidth) -> NotchGeometry {
        if let notch = NotchGeometry(screenFrame: screen.frame, topLeftArea: screen.topLeftArea,
                                     topRightArea: screen.topRightArea, openSize: openSize, openSideRoom: openSideRoom) {
            return notch
        }
        switch drawnShape {
        case .capsule:
            return NotchGeometry(capsuleOn: screen.frame, menuBarHeight: screen.menuBarHeight, width: capsuleWidth,
                                 openSize: openSize, openSideRoom: openSideRoom)
        case .notch:
            return NotchGeometry(drawnNotchOn: screen.frame, menuBarHeight: screen.menuBarHeight, width: drawnNotchWidth,
                                 openSize: openSize, openSideRoom: openSideRoom)
        }
    }

    /// Where the pointer brings a hidden capsule out, and keeps it out: from the middle of the
    /// screen's left half to the middle of its right half, at the very top; once out, down to
    /// the capsule's top, so the pointer moving onto it crosses no gap. Empty for the notch.
    func revealArea(isOut: Bool) -> CGRect {
        guard isOut, revealBand != .zero else { return revealBand }
        let bottom = min(revealBand.minY, notchRect.maxY - 1)
        return CGRect(x: revealBand.minX, y: bottom, width: revealBand.width, height: revealBand.maxY - bottom)
    }

    /// How far the open panel's content reaches past the shape on each side, under its clip:
    /// on a capsule, the panel is as wide as the notch panel's black body and its content is
    /// laid out on the notch panel's full width, so everything sits as far from the edges as
    /// on the notch. None for the notch, whose frame already holds its flares.
    var panelOverhang: CGFloat { shape == .capsule ? PillMetrics.panelFlare : 0 }

    /// How far below the top of the screen the shape for `state` starts: the window reaches
    /// the top of the screen, and a taller activity capsule starts higher than a resting one,
    /// so it grows up and down alike and stays inside the menu bar.
    func topInset(for state: PillState) -> CGFloat {
        notchRect.maxY + topGap - rect(for: state).maxY
    }

    /// The frame of the pill's shape in the given state, with a strip of `stripHeight` below
    /// it (a level's or a song's). The strip keeps the state's width, except below a resting
    /// drawn island too narrow for the strip's symbol, bar and text: a capsule takes the
    /// activity's width, a drawn notch at least `PillMetrics.drawnNotchStripWidth`. A
    /// `steady` activity (no alert) with no strip makes an active capsule narrower.
    func rect(for state: PillState, stripHeight: CGFloat = 0, steady: Bool = false) -> CGRect {
        let base = shapeRect(for: state)
        var width = base.width
        if isDrawn && state == .rest && stripHeight > 0 {
            width = shape == .capsule ? PillMetrics.capsuleActivityWidth : max(width, PillMetrics.drawnNotchStripWidth)
        }
        if shape == .capsule && state == .active && steady && stripHeight == 0 {
            width = PillMetrics.capsuleSteadyActivityWidth
        }
        return CGRect(x: base.midX - width / 2, y: base.minY - stripHeight, width: width, height: base.height + stripHeight)
    }

    private func shapeRect(for state: PillState) -> CGRect {
        switch state {
        case .rest:
            if shape == .capsule { return notchRect }
            let extra = PillMetrics.bottomExtension
            return CGRect(x: notchRect.minX, y: notchRect.minY - extra,
                          width: notchRect.width, height: notchRect.height + extra)
        case .active:
            if shape == .capsule {
                let width = PillMetrics.capsuleActivityWidth, height = capsuleActivityHeight
                return CGRect(x: notchRect.midX - width / 2, y: notchRect.midY - height / 2, width: width, height: height)
            }
            let extra = PillMetrics.bottomExtension
            return CGRect(x: notchRect.minX - PillMetrics.wingWidth, y: notchRect.minY - extra,
                          width: notchRect.width + 2 * PillMetrics.wingWidth, height: notchRect.height + extra)
        case .open:
            let width = openSize.width - 2 * panelOverhang, height = openSize.height
            return CGRect(x: notchRect.midX - width / 2, y: notchRect.maxY - height, width: width, height: height)
        }
    }

    /// The frame of the window that holds the pill: the open panel with the taller strip,
    /// plus room for the glow on the left, right and bottom. It reaches the top of the screen,
    /// over the capsule's gap.
    var windowFrame: CGRect {
        let open = rect(for: .open, stripHeight: max(PillMetrics.levelStripHeight, PillMetrics.songStripHeight))
        let margin = PillMetrics.glowMargin
        return CGRect(x: open.minX - margin, y: open.minY - margin,
                      width: open.width + 2 * margin, height: open.height + margin + topGap)
    }
}
