import SwiftUI

/// The sidebar's rail (docs/specs/tab-sidebar.md): the tabs that are on, in a column down the
/// panel's left side, on the panel's black as the top row's are. It never scrolls: like the
/// top row, the tabs get smaller when they do not fit (`RailLayout.tabs`).
struct PanelRail: View {
    let tabs: [PanelTab]
    /// Nil while the panel shows something else than a tab.
    @Binding var selection: PanelTab?
    var activeTabs: Set<PanelTab> = []

    var body: some View {
        let fit = RailLayout.tabs(count: tabs.count, panelHeight: PanelLayout.height)
        VStack(spacing: fit.spacing) {
            ForEach(tabs, id: \.self) { tab in
                PanelTabButton(tab: tab, isSelected: selection == tab, isActive: activeTabs.contains(tab),
                               size: fit.size) { selection = tab }
            }
        }
        .padding(.vertical, RailLayout.padding)
        .frame(width: RailLayout.width)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// With the sidebar, the top row's left side: the name of the tab shown, as a quiet label
/// (10 pt capitals, white at 50%). A name too long for its room ends with "…".
struct TabNameLabel: View {
    let tab: PanelTab

    var body: some View {
        Text(tab.title.uppercased())
            .font(.system(size: 10, weight: .semibold))
            .tracking(0.8)
            .foregroundStyle(.white.opacity(0.5))
            .lineLimit(1)
            .truncationMode(.tail)
            .accessibilityAddTraits(.isHeader)
    }
}
