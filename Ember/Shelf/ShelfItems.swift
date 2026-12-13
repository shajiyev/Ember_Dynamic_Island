import CoreGraphics
import Foundation

/// One file on the shelf: a bookmark to the original (a link, never a copy), and the path it
/// had when last found, which gives its name and keeps a file from being shelved twice.
nonisolated struct ShelfItem: Equatable, Identifiable, Sendable {
    let id: UUID
    var bookmark: Data
    var path: String

    var name: String { (path as NSString).lastPathComponent }
}

/// The shelf's rules, without any files: the order (newest first), adding, removing, and
/// which items an action works on.
nonisolated struct ShelfList: Equatable {
    private(set) var items: [ShelfItem]

    init(items: [ShelfItem] = []) {
        self.items = items
    }

    /// Puts the new items first, in the order they were dropped. A file already on the shelf
    /// (the same path) moves to the front instead of being added twice.
    mutating func add(_ new: [ShelfItem]) {
        var added = Set<String>()
        let fresh = new.filter { added.insert($0.path).inserted }
        items = fresh + items.filter { !added.contains($0.path) }
    }

    mutating func remove(_ ids: Set<UUID>) {
        items.removeAll { ids.contains($0.id) }
    }

    mutating func clear() {
        items = []
    }

    /// Replaces an item with its newer self, such as a moved file's new path and bookmark.
    mutating func update(_ item: ShelfItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        items[index] = item
    }


    /// Dragging an item takes the whole selection when the item is part of it, otherwise the
    /// item alone. The selection goes last-selected first (`selection` is in the order it was
    /// made): the apps it was dropped into put the files the other way round, so handed over
    /// first-selected first they landed last-selected first (the user's check, 2026-12-12).
    func itemsForDrag(of id: UUID, selection: [UUID]) -> [ShelfItem] {
        let dragged = selection.contains(id) ? selection.reversed() : [id]
        return dragged.compactMap { id in items.first { $0.id == id } }
    }

    /// Quick Look shows the selected items, in the shelf's order.
    func itemsForQuickLook(selection: Set<UUID>) -> [ShelfItem] {
        items.filter { selection.contains($0.id) }
    }

    /// The selection in the order its items joined it: those already in it keep their places,
    /// the ones that joined since come after them, several at once (a box) in the shelf's order.
    static func selectionOrder(before: [UUID], now: Set<UUID>, shelf: [UUID]) -> [UUID] {
        let kept = before.filter(now.contains)
        return kept + shelf.filter { now.contains($0) && !kept.contains($0) }
    }

    /// A click switches the item in or out of the selection; the others stay as they are.
    static func selection(afterClicking id: UUID, current: Set<UUID>) -> Set<UUID> {
        current.symmetricDifference([id])
    }
}

/// The box drawn on the shelf's empty space to select the items it touches.
nonisolated enum ShelfBox {
    /// The box between where the drag started and the pointer, cut at the shelf area's edges.
    static func rect(from start: CGPoint, to end: CGPoint, inside area: CGRect) -> CGRect {
        let box = CGRect(x: min(start.x, end.x), y: min(start.y, end.y),
                         width: abs(end.x - start.x), height: abs(end.y - start.y))
        let cut = box.intersection(area)
        return cut.isNull ? .zero : cut
    }

    /// How near the shelf's left or right edge the pointer starts the row scrolling.
    static let edgeZone: CGFloat = 24
    /// The most the row scrolls in one step (one sixtieth of a second).
    static let fastestStep: CGFloat = 14

    /// How far the row scrolls in one step while a box is drawn with the pointer at `pointerX`
    /// in the shelf's visible width: none in the middle, left (negative) near the left edge,
    /// right near the right edge, faster the deeper in the edge or the further past it.
    static func scrollStep(pointerX: CGFloat, visibleWidth: CGFloat) -> CGFloat {
        let intoLeft = edgeZone - pointerX
        let intoRight = pointerX - (visibleWidth - edgeZone)
        if intoLeft > 0 { return -min(fastestStep, intoLeft * 0.2) }
        if intoRight > 0 { return min(fastestStep, intoRight * 0.2) }
        return 0
    }

    /// The items selected before the box, and those whose frames it touches.
    static func selection(touching box: CGRect, frames: [UUID: CGRect], before: Set<UUID>) -> Set<UUID> {
        before.union(frames.filter { $0.value.intersects(box) }.keys)
    }
}

/// Which of the two drop targets files land on: the AirDrop area on the left (a fifth of the
/// panel's body) sends them with AirDrop, the shelf area on the right keeps them.
nonisolated enum ShelfDropTarget: Equatable {
    case airDrop
    case keep

    /// Where the two areas meet, as a share of the panel's width: the middle of the gap between
    /// them. The content spans from `contentLeading` to `PanelLayout.contentInset` short of the
    /// right edge; the AirDrop area is `ShelfLook.airDropShare` of it, less the gap.
    static func boundary(panelWidth: CGFloat, contentLeading: CGFloat) -> CGFloat {
        let content = panelWidth - contentLeading - PanelLayout.contentInset
        let airDropWidth = (content - ShelfLook.spacing) * ShelfLook.airDropShare
        return (contentLeading + airDropWidth + ShelfLook.spacing / 2) / panelWidth
    }

    /// `position`: where across the panel's width, 0…1. `panelWidth`: the open panel's width.
    /// `contentLeading`: how far in the content starts from the panel's left edge.
    init(position: CGFloat, panelWidth: CGFloat, contentLeading: CGFloat) {
        self = position < Self.boundary(panelWidth: panelWidth, contentLeading: contentLeading) ? .airDrop : .keep
    }

    /// Whether files dropped here do anything. Files from elsewhere can be kept or sent; the
    /// shelf's own items, dragged onto it, can only be sent with AirDrop (they are kept already).
    func accepts(fromShelf: Bool) -> Bool {
        self == .airDrop || !fromShelf
    }
}
