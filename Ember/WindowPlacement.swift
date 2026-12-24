import CoreGraphics

/// Where one of Ember's windows opens.
nonisolated enum WindowPlacement {
    /// Where the user left it when that is on `display`, the one they are using; in the middle
    /// of `display` otherwise. A window left on another display would open away from the
    /// user's click, there even over a full-screen app.
    static func origin(of window: CGRect, on display: CGRect) -> CGPoint {
        if display.contains(CGPoint(x: window.midX, y: window.midY)) { return window.origin }
        return CGPoint(x: display.midX - window.width / 2, y: display.midY - window.height / 2)
    }
}
