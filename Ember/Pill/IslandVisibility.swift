/// Settings → Displays: Hide automatically and Show live activities while hidden.
nonisolated struct AutoHide: Equatable {
    var isOn = false
    var showsActivities = true
}

/// Whether a capsule is tucked away above the top of the screen. A notch is never tucked:
/// at rest it already is the notch.
nonisolated enum IslandVisibility {
    static func isTucked(_ autoHide: AutoHide, shape: IslandShape, state: PillState, hasLevel: Bool,
                         isPointerNear: Bool) -> Bool {
        guard autoHide.isOn, shape == .capsule else { return false }
        if isPointerNear || state == .open { return false }
        // Ember turns macOS's own volume indicator off, so a level is the key's only feedback.
        if hasLevel { return false }
        if state == .active && autoHide.showsActivities { return false }
        return true
    }
}
