import AppKit
import SwiftUI

/// The Shelf tab, always the same view: the AirDrop area on the left (a fifth of the width)
/// and the shelf on the right, with its files in a row (newest first) or, while empty, a line
/// saying what to do. Files dragged over the panel light up the area they will land in;
/// nothing else changes.
struct ShelfPanelView: View {
    let model: ShelfModel
    /// Lights the shelf's area while files are dragged over it (Settings → Shelf → Colour).
    let color: Color
    /// Removing and Clear all also move the files to the Trash (Settings → Shelf); the
    /// buttons say so.
    let trashesFiles: Bool
    @Environment(\.closePanel) private var closePanel
    @Environment(\.fileDragPosition) private var fileDragPosition
    @Environment(\.panelWidth) private var panelWidth
    /// How far in the content starts from the panel's left edge (the rail's room in Sidebar mode).
    let contentLeading: CGFloat
    /// The width of the shelf's area, so its row's empty space fills it.
    @State private var areaWidth: CGFloat = 0
    /// The size of the row itself (wider than the area once it scrolls); a box stays inside it.
    @State private var rowSize: CGSize = .zero
    /// Where each item is in the row, for the box.
    @State private var itemFrames: [UUID: CGRect] = [:]
    /// The box being drawn, from where it started to the pointer, in the row; and the
    /// selection from before it.
    @State private var boxStart: CGPoint?
    @State private var boxEnd: CGPoint = .zero
    @State private var selectionBeforeBox: Set<UUID> = []
    @State private var scroller = ShelfRowScroller()
    /// The item under the pointer, the only one showing ×. One for the whole shelf, so an exit
    /// macOS skips can leave × on one item at most, until the pointer enters another.
    @State private var hoveredItem: UUID?

    var body: some View {
        // The area under dragged files, if the drop would do anything there: the shelf's own
        // items can only go to AirDrop.
        let target = fileDragPosition.map { ShelfDropTarget(position: $0, panelWidth: panelWidth, contentLeading: contentLeading) }
            .flatMap { $0.accepts(fromShelf: model.isDraggingOut) ? $0 : nil }
        GeometryReader { proxy in
            HStack(spacing: ShelfLook.spacing) {
                ShelfDropFrame(color: ShelfLook.airDropBlue, isTargeted: target == .airDrop) {
                    VStack(spacing: 6) {
                        Image(systemName: "dot.radiowaves.left.and.right")
                            .font(.system(size: 22))
                            .foregroundStyle(ShelfLook.airDropBlue)
                        Text("AirDrop")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(target == .airDrop ? 1 : 0.7))
                    }
                }
                .overlay(alignment: .topLeading) {
                    AirDropModeButton()
                        .padding(6)
                }
                .frame(width: (proxy.size.width - ShelfLook.spacing) * ShelfLook.airDropShare)
                ShelfDropFrame(color: nil, litColor: color, isTargeted: target == .keep) {
                    shelf
                }
            }
        }
        .padding(.vertical, 12)
        .background { clearsSelectionOnClick }
        .onAppear {
            model.refresh()
            model.tabShown(true)
        }
        .onDisappear { model.tabShown(false) }
    }

    @ViewBuilder private var shelf: some View {
        if model.items.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "tray")
                    .font(.system(size: 22))
                Text("Drop files here to keep them handy")
                    .font(.system(size: 12, weight: .medium))
                    .multilineTextAlignment(.center)
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 8)
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(model.items) { item in
                        ShelfItemView(item: item, model: model, trashesFiles: trashesFiles, closePanel: { closePanel() }, hoveredItem: $hoveredItem)
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.row)) } action: {
                                itemFrames[item.id] = $0
                            }
                    }
                }
                .padding(.horizontal, 10)
                .frame(minWidth: areaWidth, maxHeight: .infinity, alignment: .leading)
                .coordinateSpace(.named(Self.row))
                .onGeometryChange(for: CGSize.self) { $0.size } action: { rowSize = $0 }
                .background {
                    ShelfRowScrollerLink(scroller: scroller)
                    drawsBox
                }
                // In the row, so it scrolls with the items and the shelf's edges cut it off.
                .overlay(alignment: .topLeading) {
                    if let box {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(.white.opacity(0.12))
                            .strokeBorder(.white.opacity(0.5), lineWidth: 1)
                            .frame(width: box.width, height: box.height)
                            .offset(x: box.minX, y: box.minY)
                            .allowsHitTesting(false)
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { areaWidth = $0 }
            .task(id: boxStart != nil) { await followBox() }
            // Files added or removed move the others under a pointer that may not move.
            .onChange(of: model.items.map(\.id)) { hoveredItem = nil }
            .overlay(alignment: .topTrailing) {
                ShelfClearButton(trashesFiles: trashesFiles) { model.clear(trashing: trashesFiles) }
                    .padding(6)
            }
        }
    }

    /// The coordinate space of the shelf's row, where the box and the items' frames are.
    private static let row = "shelfRow"

    /// The box being drawn, kept inside the row.
    private var box: CGRect? {
        boxStart.map { ShelfBox.rect(from: $0, to: boxEnd, inside: CGRect(origin: .zero, size: rowSize)) }
    }

    /// The row's empty space: a press and a move of a few points draws a box that adds the items
    /// it touches to the selection from before; a press without moving clears the selection.
    /// Behind the items, like `clearsSelectionOnClick`, so their own clicks come first.
    private var drawsBox: some View {
        Color.clear
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0, coordinateSpace: .named(Self.row))
                .onChanged { drag in
                    if boxStart == nil {
                        guard hypot(drag.translation.width, drag.translation.height) >= 3 else { return }
                        selectionBeforeBox = model.selection
                        boxStart = drag.startLocation
                        hoveredItem = nil
                    }
                    boxEnd = drag.location
                    selectUnderBox()
                }
                .onEnded { drag in
                    if hypot(drag.translation.width, drag.translation.height) < 3 { model.clearSelection() }
                    boxStart = nil
                })
    }

    private func selectUnderBox() {
        guard let box else { return }
        let frames = itemFrames.filter { id, _ in model.items.contains { $0.id == id } }
        model.select(ShelfBox.selection(touching: box, frames: frames, before: selectionBeforeBox))
    }

    /// While a box is drawn, 60 times a second: scrolls the row while the pointer is near its
    /// left or right edge (the box grows with it, so it reaches files scrolled into view), and
    /// ends the box once the button is up. Let go outside the panel, the release never reaches
    /// the gesture, and the box would stay.
    private func followBox() async {
        while boxStart != nil, !Task.isCancelled {
            try? await Task.sleep(for: .milliseconds(16))
            guard NSEvent.pressedMouseButtons & 1 == 1 else {
                boxStart = nil
                return
            }
            let visible = scroller.visible
            let step = ShelfBox.scrollStep(pointerX: boxEnd.x - visible.offset, visibleWidth: visible.width)
            guard step != 0 else { continue }
            let moved = scroller.scroll(by: step)
            guard moved != 0 else { continue }
            boxEnd.x += moved
            selectUnderBox()
        }
    }

    /// Empty space that clears the selection when clicked. It sits behind the items rather than
    /// around them: a tap gesture around the items would also fire on their clicks, before them,
    /// and empty the selection a click adds to.
    private var clearsSelectionOnClick: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { model.clearSelection() }
    }
}

/// One shelved file: its thumbnail and name (or "Missing"); while selected, a soft highlight,
/// a light outline and a check in its top-left corner. Under the pointer it shows × (remove)
/// in its top-right corner.
private struct ShelfItemView: View {
    let item: ShelfItem
    let model: ShelfModel
    let trashesFiles: Bool
    let closePanel: () -> Void
    /// The one item under the pointer, kept by the shelf: only it shows ×.
    @Binding var hoveredItem: UUID?

    var body: some View {
        let isMissing = model.isMissing(item)
        let isSelected = model.selection.contains(item.id)
        VStack(spacing: 2) {
            Group {
                if let image = model.thumbnails[item.id] {
                    Image(nsImage: image).resizable().aspectRatio(contentMode: .fit)
                } else {
                    Image(systemName: "doc")
                        .font(.system(size: 26))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
            .frame(width: 44, height: 44)
            .padding(.bottom, 2)
            Text(item.name)
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.85))
                .lineLimit(1)
                .truncationMode(.middle)
            if isMissing {
                Text("Missing")
                    .font(.system(size: 9, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(width: 60)
        .opacity(isMissing ? 0.45 : 1)
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
        .background(RoundedRectangle(cornerRadius: 10).fill(.white.opacity(isSelected ? 0.12 : 0)))
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 10).strokeBorder(.white.opacity(0.7), lineWidth: 1.5)
            }
        }
        .overlay(alignment: .topLeading) {
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(.black, .white)
                    .padding(3)
            }
        }
        .overlay {
            ShelfItemInteraction(
                onClick: { model.click(item.id) },
                onDoubleClick: {
                    guard !isMissing else { return }
                    model.open(item.id)
                    closePanel()
                },
                onHover: { inside in
                    if inside {
                        hoveredItem = item.id
                    } else if hoveredItem == item.id {
                        hoveredItem = nil
                    }
                },
                dragFiles: { model.filesForDrag(of: item.id) },
                onDragStart: {
                    hoveredItem = nil
                    model.draggingOut(true)
                },
                onDragEnd: { backOnShelf in
                    model.draggingOut(false)
                    // Once the files are let go elsewhere, the panel has done its job.
                    if !backOnShelf { closePanel() }
                },
                menu: { menu(isMissing: isMissing) })
        }
        .overlay(alignment: .topTrailing) {
            if hoveredItem == item.id {
                ShelfCornerButton(symbol: "xmark", help: trashesFiles ? "Move to the Trash" : "Remove from the shelf") {
                    model.remove([item.id], trashing: trashesFiles)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.name)
        .accessibilityValue(isMissing ? "Missing" : "")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: "Open") {
            guard !isMissing else { return }
            model.open(item.id)
            closePanel()
        }
        .accessibilityAction(named: "Show in Finder") {
            guard !isMissing else { return }
            model.showInFinder([item.id])
            closePanel()
        }
        .accessibilityAction(named: trashesFiles ? "Move to Trash" : "Remove") {
            model.remove([item.id], trashing: trashesFiles)
        }
    }

    /// Open, Quick Look, Show in Finder and Remove (Move to Trash, when removing trashes the
    /// files), for the selection when this item is part of it.
    private func menu(isMissing: Bool) -> NSMenu {
        let ids = model.selection.contains(item.id) ? model.selection : [item.id]
        let menu = NSMenu()
        if !isMissing {
            menu.addItem(ShelfMenuItem("Open") {
                model.open(item.id)
                closePanel()
            })
            menu.addItem(ShelfMenuItem("Quick Look") { model.quickLook(ids) })
            menu.addItem(ShelfMenuItem("Show in Finder") {
                model.showInFinder(ids)
                closePanel()
            })
            menu.addItem(.separator())
        }
        let title = trashesFiles
            ? (ids.count > 1 ? "Move \(ids.count) Items to Trash" : "Move to Trash")
            : (ids.count > 1 ? "Remove \(ids.count) Items" : "Remove")
        menu.addItem(ShelfMenuItem(title) {
            model.remove(ids, trashing: trashesFiles)
        })
        return menu
    }
}

/// A small round button on an item's corner, shown under the pointer.
private struct ShelfCornerButton: View {
    let symbol: String
    let help: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 8, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 16, height: 16)
                .background(Circle().fill(Color(white: 0.35)))
        }
        .buttonStyle(.plain)
        .help(help)
    }
}

/// Clear all, small in the shelf area's top-right corner. Only empties the shelf, unless
/// removing trashes the files (Settings → Shelf): then it reads Trash all.
private struct ShelfClearButton: View {
    let trashesFiles: Bool
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(trashesFiles ? "Trash all" : "Clear all")
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(isHovering ? 1 : 0.7))
                .padding(.horizontal, 8)
                .frame(height: 20)
                .background(Capsule().fill(.white.opacity(isHovering ? 0.2 : 0.1)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .help(trashesFiles ? "Move every file on the shelf to the Trash" : "Take every file off the shelf")
    }
}
