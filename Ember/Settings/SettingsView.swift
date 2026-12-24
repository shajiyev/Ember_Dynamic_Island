import Observation
import SwiftUI

/// The page the Settings window shows and the search, kept outside the view so the window
/// can open on a given page and start afresh each time.
@Observable
final class SettingsNavigation {
    var page = SettingsPage.general
    var searchText = ""
}

/// The Settings window's content, in Ember's own look (docs/specs/settings.md): a sidebar
/// with search and the pages in groups, and the selected page under its header as a
/// grouped form.
struct SettingsView: View {
    @Bindable var navigation: SettingsNavigation
    let settings: AppSettings
    let calendar: CalendarModel
    let levels: LevelModel
    let clipboard: ClipboardModel
    let keepAwake: KeepAwakeModel
    let updater: Updater
    let hotKey: GlobalHotKey
    /// The notch's width, for drawings of the panel.
    let notchWidth: CGFloat
    /// Plays a brief activity in the notch, as an example.
    let showExample: (LiveActivity) -> Void
    /// Plays onboarding again.
    let showWelcome: () -> Void

    var body: some View {
        let pages = SettingsSearch.pages(for: navigation.searchText)
        NavigationSplitView {
            List(selection: Binding<SettingsPage?>(get: { navigation.page },
                                                   set: { if let page = $0 { navigation.page = page } })) {
                ForEach(SettingsGroup.allCases, id: \.self) { group in
                    let groupPages = pages.filter { $0.group == group }
                    if !groupPages.isEmpty {
                        Section {
                            ForEach(groupPages, id: \.self) { page in
                                SidebarRow(page: page).tag(page)
                            }
                        } header: {
                            if let title = group.title { Text(title) }
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            .environment(\.defaultMinListRowHeight, 36)
            .overlay {
                if pages.isEmpty { ContentUnavailableView.search(text: navigation.searchText) }
            }
            .navigationSplitViewColumnWidth(210)
            .toolbar(removing: .sidebarToggle)
        } detail: {
            VStack(spacing: 0) {
                SettingsPageHeader(page: navigation.page)
                ScrollViewReader { proxy in
                    detail(for: navigation.page)
                        .formStyle(.grouped)
                        .toggleStyle(.switch)
                        .environment(\.settingsMatches, SettingsSearch.matches(navigation.searchText))
                        // A search brings its first match on the page into view; on another
                        // page, once that page is laid out.
                        .onChange(of: SettingsSearch.firstMatch(on: navigation.page, for: navigation.searchText)) { _, item in
                            guard let item else { return }
                            DispatchQueue.main.async {
                                withAnimation { proxy.scrollTo(item, anchor: .center) }
                            }
                        }
                }
            }
            .navigationTitle(navigation.page.title)
            .modifier(ToolbarWithoutTitle())   // the header shows it; the window keeps it for Mission Control
            .modifier(SettingsPageBackground(glowColor: settings.glowColor, glowOn: settings.glowOn))
        }
        .searchable(text: $navigation.searchText, placement: .sidebar, prompt: "Search")
        .tint(GlowColors.controlTint(for: settings.glowColor))   // switches, sliders, buttons
        .frame(width: 700, height: 500)
        .modifier(SettingsBackground())
        .onChange(of: navigation.searchText) {
            let pages = SettingsSearch.pages(for: navigation.searchText)
            if !pages.contains(navigation.page), let first = pages.first {
                navigation.page = first
            }
        }
    }

    @ViewBuilder
    private func detail(for page: SettingsPage) -> some View {
        switch page {
        case .general: GeneralPage(settings: settings, hotKey: hotKey, notchWidth: notchWidth)
        case .displays: DisplaysPage(settings: settings, showExample: showExample)
        case .glow: GlowPage(settings: settings)
        case .music: MusicPage(settings: settings, showExample: showExample)
        case .timer: TimerPage(settings: settings, showExample: showExample)
        case .calendar: CalendarPage(settings: settings, calendar: calendar, showExample: showExample)
        case .shelf: ShelfPage(settings: settings)
        case .clipboard: ClipboardPage(settings: settings, clipboard: clipboard)
        case .battery: BatteryPage(settings: settings, showExample: showExample)
        case .levels: LevelsPage(levels: levels)
        case .keepAwake: KeepAwakePage(settings: settings, keepAwake: keepAwake)
        case .permissions: PermissionsPage(settings: settings)
        case .feedback: FeedbackPage()
        case .about: AboutPage(updater: updater, showWelcome: showWelcome)
        }
    }
}

/// A sidebar row: the page's icon square and its name.
private struct SidebarRow: View {
    let page: SettingsPage

    var body: some View {
        HStack(spacing: 10) {
            FeatureTile(symbol: page.symbolName, color: page.color)
            Text(page.title)
        }
        .padding(.vertical, 4)
    }
}

/// No title in the toolbar, on macOS 15 and later; on macOS 14 the window hides it
/// (`SettingsWindow`).
private struct ToolbarWithoutTitle: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 15.0, *) {
            content.toolbar(removing: .title)
        } else {
            content
        }
    }
}

/// Glass behind the whole window on macOS 26 and later. Before 26 the window keeps its
/// standard look: any background behind the sidebar layout (even a clear one) made
/// WindowServer stall for seconds on every scroll on macOS 15 (found in a macOS 15 virtual
/// machine, 2026-12-03; docs/decisions.md).
private struct SettingsBackground: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.background {
                Color.clear   // only the glass shows, not a filled shape
                    .glassEffect(.clear.tint(.white.opacity(0.1)), in: .rect(cornerRadius: 18))
                    .ignoresSafeArea()
            }
        } else {
            content
        }
    }
}
