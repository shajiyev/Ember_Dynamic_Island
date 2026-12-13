import CoreGraphics
import Testing
@testable import Ember

struct ScreenChoiceTests {
    // The MacBook (main, with a notch) and a monitor to its right.
    private let macBook = ScreenInfo(id: 1, frame: CGRect(x: 0, y: 0, width: 1512, height: 982),
                                     topLeftArea: CGRect(x: 0, y: 950, width: 663, height: 32),
                                     topRightArea: CGRect(x: 848, y: 950, width: 664, height: 32),
                                     menuBarHeight: 32)
    private let monitor = ScreenInfo(id: 2, frame: CGRect(x: 1512, y: 0, width: 2560, height: 1440),
                                     topLeftArea: nil, topRightArea: nil, menuBarHeight: 24)

    @Test func thePointersScreenIsTheOneItIsOnTopEdgeIncluded() {
        #expect(ScreenChoice.screen(containing: CGPoint(x: 100, y: 100), among: [macBook, monitor]) == 1)
        #expect(ScreenChoice.screen(containing: CGPoint(x: 2000, y: 1440), among: [macBook, monitor]) == 2)
        #expect(ScreenChoice.screen(containing: CGPoint(x: -50, y: 100), among: [macBook, monitor]) == nil)
    }

    @Test func withThePointerOneIslandIsOnThePointersScreen() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: 2) == [monitor])
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: 1) == [macBook])
    }

    @Test func withThePointerNowhereKnownTheMainScreenHasIt() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [macBook, monitor], pointerScreen: nil) == [macBook])
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [], pointerScreen: nil).isEmpty)
    }

    @Test func withAllScreensEveryScreenHasOne() {
        #expect(ScreenChoice.screens(for: .allScreens, among: [macBook, monitor], pointerScreen: 1) == [macBook, monitor])
    }

    @Test func withTheLidClosedTheMonitorHasIt() {
        #expect(ScreenChoice.screens(for: .pointerScreen, among: [monitor], pointerScreen: 2) == [monitor])
    }

    @Test func anIslandMovingToAnotherScreenIsKept() {
        #expect(ScreenChoice.reuse(from: [1], to: [2]) == [2: 1])
    }

    @Test func islandsOnScreensStillWantedStayAndNewScreensGetNewOnes() {
        #expect(ScreenChoice.reuse(from: [1], to: [1, 2]) == [1: 1])
        #expect(ScreenChoice.reuse(from: [1, 2], to: [2]) == [2: 2])
        #expect(ScreenChoice.reuse(from: [], to: [1]).isEmpty)
    }
}
