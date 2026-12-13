import AppKit

/// One screen, as the island needs it: where it is, its notch (the two strips macOS reports
/// beside it), and its menu bar's height.
nonisolated struct ScreenInfo: Equatable {
    let id: CGDirectDisplayID
    let frame: CGRect
    let topLeftArea: CGRect?
    let topRightArea: CGRect?
    let menuBarHeight: CGFloat

    /// Both strips are there and leave room between them: the same test as `NotchGeometry`.
    var hasNotch: Bool {
        guard let topLeftArea, let topRightArea, topLeftArea.height > 0 else { return false }
        return frame.width - topLeftArea.width - topRightArea.width > 0
    }
}

extension ScreenInfo {
    init(_ screen: NSScreen) {
        // The menu bar is what the visible frame leaves at the top; a hidden menu bar, or a
        // screen without one, leaves nothing, so the system's height stands in.
        let menuBar = screen.frame.maxY - screen.visibleFrame.maxY
        self.init(id: screen.displayID, frame: screen.frame,
                  topLeftArea: screen.auxiliaryTopLeftArea, topRightArea: screen.auxiliaryTopRightArea,
                  menuBarHeight: menuBar > 0 ? menuBar : NSStatusBar.system.thickness)
    }
}

extension NSScreen {
    /// The display's number, the same for as long as it stays connected.
    var displayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }
}
