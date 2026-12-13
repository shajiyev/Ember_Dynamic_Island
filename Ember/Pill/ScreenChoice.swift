import CoreGraphics

/// Where the island shows (Settings → Displays → Show on). Saved by its raw value.
nonisolated enum ShowOn: String, CaseIterable {
    /// One island, on the screen the pointer is on.
    case pointerScreen
    /// An island on every screen.
    case allScreens
}

/// The rules for which screens get an island. No AppKit: the screens come in as values.
nonisolated enum ScreenChoice {
    /// The screen under `point` (AppKit coordinates), its top edge included: the pointer
    /// rests there when it is pushed against the top of the screen.
    static func screen(containing point: CGPoint, among screens: [ScreenInfo]) -> CGDirectDisplayID? {
        screens.first { screen in
            let frame = screen.frame
            return (frame.minX...frame.maxX).contains(point.x) && (frame.minY...frame.maxY).contains(point.y)
        }?.id
    }

    /// The screens that get an island, in the order given (macOS lists the main screen first).
    static func screens(for mode: ShowOn, among screens: [ScreenInfo],
                        pointerScreen: CGDirectDisplayID?) -> [ScreenInfo] {
        switch mode {
        case .allScreens:
            return screens
        case .pointerScreen:
            if let chosen = screens.first(where: { $0.id == pointerScreen }) { return [chosen] }
            return Array(screens.prefix(1))
        }
    }

    /// Which island each wanted screen takes over: its own if it has one, otherwise one left
    /// over from a screen no longer wanted, in order, so a single island moving between
    /// screens keeps its activities and state. A wanted screen missing from the result gets
    /// a new island; an island not taken over goes.
    static func reuse(from current: [CGDirectDisplayID],
                      to wanted: [CGDirectDisplayID]) -> [CGDirectDisplayID: CGDirectDisplayID] {
        var result: [CGDirectDisplayID: CGDirectDisplayID] = [:]
        for id in wanted where current.contains(id) { result[id] = id }
        var spare = current.filter { !wanted.contains($0) }
        for id in wanted where result[id] == nil && !spare.isEmpty {
            result[id] = spare.removeFirst()
        }
        return result
    }
}
