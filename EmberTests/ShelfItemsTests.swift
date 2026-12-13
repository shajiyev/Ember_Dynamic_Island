import CoreGraphics
import Foundation
import Testing
@testable import Ember

struct ShelfItemsTests {
    private func item(_ path: String) -> ShelfItem {
        ShelfItem(id: UUID(), bookmark: Data(), path: path)
    }

    private func paths(_ list: ShelfList) -> [String] { list.items.map(\.path) }

    @Test func newItemsComeFirstInTheOrderTheyWereDropped() {
        var list = ShelfList()
        list.add([item("/a"), item("/b")])
        list.add([item("/c"), item("/d")])
        #expect(paths(list) == ["/c", "/d", "/a", "/b"])
    }

    @Test func aFileAlreadyOnTheShelfMovesToTheFront() {
        var list = ShelfList()
        list.add([item("/a"), item("/b"), item("/c")])
        list.add([item("/b")])
        #expect(paths(list) == ["/b", "/a", "/c"])
    }

    @Test func theSameFileDroppedTwiceAtOnceIsAddedOnce() {
        var list = ShelfList()
        list.add([item("/a"), item("/a")])
        #expect(paths(list) == ["/a"])
    }

    @Test func removingTakesOffOnlyThoseItems() {
        let a = item("/a"), b = item("/b"), c = item("/c")
        var list = ShelfList(items: [a, b, c])
        list.remove([a.id, c.id])
        #expect(list.items == [b])
    }

    @Test func clearingEmptiesTheShelf() {
        var list = ShelfList(items: [item("/a"), item("/b")])
        list.clear()
        #expect(list.items.isEmpty)
    }

    @Test func updatingReplacesTheItemInPlace() {
        let a = item("/a"), b = item("/b")
        var list = ShelfList(items: [a, b])
        var moved = a
        moved.path = "/elsewhere/a"
        list.update(moved)
        #expect(paths(list) == ["/elsewhere/a", "/b"])
    }

    @Test func draggingAnUnselectedItemTakesItAlone() {
        let a = item("/a"), b = item("/b"), c = item("/c")
        let list = ShelfList(items: [a, b, c])
        #expect(list.itemsForDrag(of: b.id, selection: [a.id, c.id]) == [b])
    }

    @Test func draggingASelectedItemTakesTheSelectionLastSelectedFirst() {
        let a = item("/a"), b = item("/b"), c = item("/c")
        let list = ShelfList(items: [a, b, c])
        // Apps put dropped files in the other order, so they land first-selected first.
        #expect(list.itemsForDrag(of: c.id, selection: [a.id, c.id]) == [c, a])
        #expect(list.itemsForDrag(of: a.id, selection: [c.id, a.id]) == [a, c])
    }

    @Test func theSelectionKeepsTheOrderItemsJoinedIn() {
        let a = UUID(), b = UUID(), c = UUID()
        let shelf = [a, b, c]
        // c, then a: c stays first.
        #expect(ShelfList.selectionOrder(before: [c], now: [c, a], shelf: shelf) == [c, a])
        // An item taken out leaves the others in their order.
        #expect(ShelfList.selectionOrder(before: [c, a, b], now: [c, b], shelf: shelf) == [c, b])
        // Several joining at once (a box) follow the shelf's order, after the others.
        #expect(ShelfList.selectionOrder(before: [c], now: [a, b, c], shelf: shelf) == [c, a, b])
    }

    @Test func aClickAddsAnUnselectedItemToTheSelection() {
        let a = UUID(), b = UUID()
        #expect(ShelfList.selection(afterClicking: a, current: []) == [a])
        #expect(ShelfList.selection(afterClicking: b, current: [a]) == [a, b])
    }

    @Test func aClickOnASelectedItemTakesOnlyItOut() {
        let a = UUID(), b = UUID()
        #expect(ShelfList.selection(afterClicking: a, current: [a, b]) == [b])
        #expect(ShelfList.selection(afterClicking: a, current: [a]) == [])
    }

    @Test func theBoxRunsBetweenTheTwoPointsEitherWayRound() {
        let area = CGRect(x: 0, y: 0, width: 300, height: 100)
        let box = CGRect(x: 20, y: 10, width: 80, height: 50)
        #expect(ShelfBox.rect(from: CGPoint(x: 20, y: 10), to: CGPoint(x: 100, y: 60), inside: area) == box)
        #expect(ShelfBox.rect(from: CGPoint(x: 100, y: 60), to: CGPoint(x: 20, y: 10), inside: area) == box)
    }

    @Test func theBoxStopsAtTheShelfsEdges() {
        let area = CGRect(x: 0, y: 0, width: 300, height: 100)
        #expect(ShelfBox.rect(from: CGPoint(x: 250, y: 50), to: CGPoint(x: 400, y: -30), inside: area)
                == CGRect(x: 250, y: 0, width: 50, height: 50))
    }

    @Test func theBoxAddsTheItemsItTouchesToThoseSelectedBefore() {
        let a = UUID(), b = UUID(), c = UUID()
        let frames = [a: CGRect(x: 10, y: 10, width: 60, height: 70),
                      b: CGRect(x: 80, y: 10, width: 60, height: 70),
                      c: CGRect(x: 150, y: 10, width: 60, height: 70)]
        // Touches a's right edge and b, not c.
        let box = CGRect(x: 60, y: 30, width: 40, height: 20)
        #expect(ShelfBox.selection(touching: box, frames: frames, before: []) == [a, b])
        #expect(ShelfBox.selection(touching: box, frames: frames, before: [c]) == [a, b, c])
        // Shrunk off every item, only what was selected before is left.
        #expect(ShelfBox.selection(touching: CGRect(x: 72, y: 0, width: 4, height: 5), frames: frames, before: [c]) == [c])
    }

    @Test func theRowScrollsOnlyWhileThePointerIsNearAnEdge() {
        // A 300-wide shelf: the middle does not scroll.
        #expect(ShelfBox.scrollStep(pointerX: 150, visibleWidth: 300) == 0)
        #expect(ShelfBox.scrollStep(pointerX: 30, visibleWidth: 300) == 0)
        // Near the left edge it scrolls left, near the right edge right.
        #expect(ShelfBox.scrollStep(pointerX: 10, visibleWidth: 300) < 0)
        #expect(ShelfBox.scrollStep(pointerX: 290, visibleWidth: 300) > 0)
    }

    @Test func theRowScrollsFasterTheFurtherOutThePointerIs() {
        let near = ShelfBox.scrollStep(pointerX: 290, visibleWidth: 300)
        let edge = ShelfBox.scrollStep(pointerX: 300, visibleWidth: 300)
        let past = ShelfBox.scrollStep(pointerX: 340, visibleWidth: 300)
        #expect(near < edge && edge < past)
        #expect(past <= ShelfBox.fastestStep)
        #expect(ShelfBox.scrollStep(pointerX: -40, visibleWidth: 300) == -past)
    }

    @Test func theNameIsTheFilesName() {
        #expect(item("/tmp/Invoice Nov.pdf").name == "Invoice Nov.pdf")
    }

    @Test(arguments: [CGFloat(460), 620])
    func inTheTopRowTheLeftFifthAirDropsAndTheRestKeeps(width: CGFloat) {
        func target(_ position: CGFloat) -> ShelfDropTarget {
            ShelfDropTarget(position: position, panelWidth: width, contentLeading: PanelLayout.contentInset)
        }
        #expect(target(0.1) == .airDrop)
        #expect(target(0.23) == .airDrop)
        #expect(target(0.25) == .keep)
        #expect(target(0.9) == .keep)
    }

    /// With the sidebar the content starts 74 pt in: the AirDrop box ends at 74 + 76.8 (502 wide)
    /// or 74 + 108.8 (662 wide), and the shelf area starts 12 pt later.
    @Test(arguments: [(CGFloat(502), CGFloat(150), CGFloat(163)), (662, 182, 195)])
    func inTheSidebarTheSplitFollowsTheContentsLeftEdge(width: CGFloat, insideAirDrop: CGFloat, insideShelf: CGFloat) {
        let leading = RailLayout.contentLeading
        #expect(ShelfDropTarget(position: insideAirDrop / width, panelWidth: width, contentLeading: leading) == .airDrop)
        #expect(ShelfDropTarget(position: insideShelf / width, panelWidth: width, contentLeading: leading) == .keep)
    }

    @Test func filesFromOutsideCanBeKeptOrAirDropped() {
        #expect(ShelfDropTarget.keep.accepts(fromShelf: false))
        #expect(ShelfDropTarget.airDrop.accepts(fromShelf: false))
    }

    @Test func theShelfsOwnItemsCanOnlyBeAirDropped() {
        #expect(ShelfDropTarget.airDrop.accepts(fromShelf: true))
        #expect(!ShelfDropTarget.keep.accepts(fromShelf: true))
    }

    @Test func quickLookShowsTheSelectionInTheShelfsOrder() {
        let a = item("/a"), b = item("/b"), c = item("/c")
        let list = ShelfList(items: [a, b, c])
        #expect(list.itemsForQuickLook(selection: [c.id, a.id]) == [a, c])
        #expect(list.itemsForQuickLook(selection: []).isEmpty)
    }
}
