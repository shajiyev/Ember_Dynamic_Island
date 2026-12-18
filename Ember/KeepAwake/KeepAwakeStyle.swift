/// How Keep awake shows in the panel (Settings → Keep awake → Show in the panel). Saved by
/// its raw value.
nonisolated enum KeepAwakeStyle: String, CaseIterable {
    /// One of the panel's tabs.
    case tab
    /// A cup in the panel's top row that opens Keep awake's menu, as before the tab.
    case popUp

    var title: String {
        switch self {
        case .tab: return "Tab"
        case .popUp: return "Pop-up"
        }
    }
}
