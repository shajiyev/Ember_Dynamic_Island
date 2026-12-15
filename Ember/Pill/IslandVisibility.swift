/// Settings → Displays: Hide automatically and Show live activities while hidden.
nonisolated struct AutoHide: Equatable {
    var isOn = false
    var showsActivities = true
}

/// Whether a drawn island (a capsule or a drawn notch, `NotchGeometry.isDrawn`) is tucked away
/// above the top of the screen. A real notch is never tucked: at rest it already is the notch.
nonisolated enum IslandVisibility {
    static func isTucked(_ autoHide: AutoHide, isDrawn: Bool, state: PillState, hasLevel: Bool,
                         isPointerNear: Bool) -> Bool {
        guard autoHide.isOn, isDrawn else { return false }
        if isPointerNear || state == .open { return false }
        // Ember turns macOS's own volume indicator off, so a level is the key's only feedback.
        if hasLevel { return false }
        if state == .active && autoHide.showsActivities { return false }
        return true
    }
}
