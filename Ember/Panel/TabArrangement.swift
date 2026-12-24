/// A side of the notch in the panel's top row.
nonisolated enum TabSide {
    case left, right
}

/// Where each tab sits in the panel's top row: on which side of the notch, and in which
/// order (Settings → General → Tabs). Every tab has a place, also while its feature is off,
/// so it comes back where it was.
nonisolated struct TabArrangement: Equatable {
    private(set) var left: [PanelTab]
    private(set) var right: [PanelTab]

    /// The Clipboard and Keep awake on the right, beside the battery; the others on the left.
    static let standard = TabArrangement(left: [], right: [])
    private static let usuallyRight: Set<PanelTab> = [.clipboard, .keepAwake]

    /// Reads saved tab names: unknown names and repeats are dropped, and a tab missing from
    /// both sides (a new feature) goes to its usual side, next to the notch. Nothing saved
    /// gives the standard arrangement.
    init(left: [String], right: [String]) {
        var seen = Set<PanelTab>()
        func tabs(_ names: [String]) -> [PanelTab] {
            names.compactMap(PanelTab.init(rawValue:)).filter { seen.insert($0).inserted }
        }
        self.left = tabs(left)
        self.right = tabs(right)
        let missing = PanelTab.allCases.filter { !seen.contains($0) }
        self.left += missing.filter { !Self.usuallyRight.contains($0) }
        self.right = missing.filter(Self.usuallyRight.contains) + self.right
    }

    /// Left side, then right side: the order used wherever tabs are listed.
    var all: [PanelTab] { left + right }

    func side(of tab: PanelTab) -> TabSide {
        right.contains(tab) ? .right : .left
    }

    /// The arrangement with `tab` moved to `side`, just before `before`, or to the side's
    /// end when `before` is nil.
    func moving(_ tab: PanelTab, to side: TabSide, before: PanelTab?) -> TabArrangement {
        guard tab != before else { return self }
        var moved = self
        moved.left.removeAll { $0 == tab }
        moved.right.removeAll { $0 == tab }
        func insert(into tabs: inout [PanelTab]) {
            let index = before.flatMap { tabs.firstIndex(of: $0) } ?? tabs.endIndex
            tabs.insert(tab, at: index)
        }
        switch side {
        case .left: insert(into: &moved.left)
        case .right: insert(into: &moved.right)
        }
        return moved
    }
}

/// The tabs' order in the sidebar's rail (Settings → General → Tabs, Sidebar): one column,
/// kept apart from the top row's order. Every tab has a place, also while its feature is
/// off, so it comes back where it was.
nonisolated struct RailArrangement: Equatable {
    private(set) var tabs: [PanelTab]

    /// Every tab in the usual order.
    static let standard = RailArrangement(saved: [])

    /// Reads saved tab names: unknown names and repeats are dropped, and a tab missing from
    /// them (a new feature) goes to the end.
    init(saved names: [String]) {
        var seen = Set<PanelTab>()
        tabs = names.compactMap(PanelTab.init(rawValue:)).filter { seen.insert($0).inserted }
        tabs += PanelTab.allCases.filter { !seen.contains($0) }
    }

    /// The order with `tab` moved just before `before`, or to the end when `before` is nil.
    func moving(_ tab: PanelTab, before: PanelTab?) -> RailArrangement {
        guard tab != before else { return self }
        var moved = self
        moved.tabs.removeAll { $0 == tab }
        let index = before.flatMap { moved.tabs.firstIndex(of: $0) } ?? moved.tabs.endIndex
        moved.tabs.insert(tab, at: index)
        return moved
    }
}
