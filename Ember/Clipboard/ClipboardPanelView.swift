import SwiftUI

/// The Clipboard tab: the search, the count and Clear all above the texts copied lately, newest first. A
/// click on a row copies its text again.
struct ClipboardPanelView: View {
    let model: ClipboardModel
    @Environment(\.panelTyping) private var typing
    @Environment(\.closePanel) private var closePanel
    @State private var query = ""
    /// One for the whole list, as on the shelf, so × shows on one row at most.
    @State private var hoveredItem: UUID?
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        Group {
            if model.needsPermission {
                VStack(spacing: 10) {
                    Text(ClipboardPermission.note)
                        .font(.system(size: 12, weight: .medium))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.7))
                    PanelTextButton(title: "Open System Settings", help: "Opens Privacy & Security → Paste from Other Apps") {
                        ClipboardPermission.openSystemSettings()
                        closePanel()
                    }
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if model.list.items.isEmpty {
                VStack(spacing: 6) {
                    Image(systemName: "clipboard")
                        .font(.system(size: 22))
                    Text("Things you copy from now on appear here.")
                        .font(.system(size: 12, weight: .medium))
                }
                .foregroundStyle(.white.opacity(0.7))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 8) {
                    HStack(spacing: 10) {
                        searchBar
                        PanelCount(count: model.list.items.count)
                        PanelTextButton(title: "Clear all", help: "Empty this list; what ⌘V pastes stays") {
                            model.clear()
                        }
                    }
                    rows
                }
                .padding(.top, 10)
            }
        }
        .onAppear { model.settle() }
        .onDisappear { typing.set(false) }
        .onChange(of: typing.isOn) { _, isOn in isSearchFocused = isOn }
        // The search went with the list; the next copy brings it back empty.
        .onChange(of: model.list.items.isEmpty || model.needsPermission) { _, isGone in
            guard isGone else { return }
            query = ""
            typing.set(false)
        }
    }

    /// Before a click it only looks like a field: the panel has no keyboard to give it yet.
    private var searchBar: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
            TextField("Search", text: $query)
                .textFieldStyle(.plain)
                .font(.system(size: 12))
                .focused($isSearchFocused)
                .allowsHitTesting(typing.isOn)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.5))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Empty the search")
            }
        }
        .padding(.horizontal, 9)
        .frame(height: 24)
        .background(Capsule().fill(.white.opacity(typing.isOn ? 0.16 : 0.1)))
        .contentShape(Capsule())
        .onTapGesture { typing.set(true) }
    }

    @ViewBuilder private var rows: some View {
        let shown = model.list.items(matching: query)
        if shown.isEmpty {
            Text("No matches")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ScrollView {
                LazyVStack(spacing: 5) {
                    ForEach(shown) { item in
                        ClipboardRow(line: ClipboardRowText.line(for: item.text, query: query),
                                     isCopied: model.copiedItem == item.id,
                                     isHovered: hoveredItem == item.id,
                                     copy: {
                                         model.copy(item.id)
                                         typing.set(false)   // ⌘V goes to the app from before
                                     },
                                     remove: { model.remove(item.id) })
                            .onHover { inside in
                                if inside {
                                    hoveredItem = item.id
                                } else if hoveredItem == item.id {
                                    hoveredItem = nil
                                }
                            }
                    }
                }
                .padding(.bottom, 12)
            }
            .scrollIndicators(.never)
        }
    }
}

/// One text on a faint strip: brighter under the pointer, with ×; ✓ just after a click.
private struct ClipboardRow: View {
    let line: String
    let isCopied: Bool
    let isHovered: Bool
    let copy: () -> Void
    let remove: () -> Void

    var body: some View {
        Button(action: copy) {
            HStack(spacing: 9) {
                Image(systemName: "text.alignleft")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.45))
                Text(line)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.leading, 10)
            .padding(.trailing, 30)   // × and ✓
            .frame(height: 28)
            .background(RoundedRectangle(cornerRadius: 8).fill(.white.opacity(isHovered ? 0.14 : 0.07)))
            .contentShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityHint("Copies it again")
        .accessibilityAction(named: "Remove", remove)
        .overlay(alignment: .trailing) {
            if isCopied {
                Image(systemName: "checkmark")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 28, height: 28)
                    .accessibilityLabel("Copied")
            } else if isHovered {
                Button(action: remove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Remove from this list")
            }
        }
    }
}
