import CoreGraphics
import Testing
@testable import Ember

/// Where Settings opens: where the user left it, on the display they are using.
struct WindowPlacementTests {
    private let macBook = CGRect(x: 0, y: 0, width: 1512, height: 950)
    private let monitor = CGRect(x: 1512, y: 524, width: 1920, height: 1050)
    private let size = CGSize(width: 700, height: 532)

    @Test func theWindowStaysWhereItWasLeftOnTheDisplayInUse() {
        let left = CGRect(origin: CGPoint(x: 1800, y: 700), size: size)
        #expect(WindowPlacement.origin(of: left, on: monitor) == left.origin)
    }

    @Test func leftOnAnotherDisplayItOpensInTheMiddleOfTheOneInUse() {
        let left = CGRect(origin: CGPoint(x: 400, y: 200), size: size)
        let origin = WindowPlacement.origin(of: left, on: monitor)
        #expect(origin == CGPoint(x: monitor.midX - 350, y: monitor.midY - 266))
    }

    @Test func mostlyOnTheDisplayInUseCountsAsLeftThere() {
        let left = CGRect(origin: CGPoint(x: 1400, y: 600), size: size)   // 112 of 700 pt on the MacBook
        #expect(WindowPlacement.origin(of: left, on: monitor) == left.origin)
        #expect(WindowPlacement.origin(of: left, on: macBook) == CGPoint(x: macBook.midX - 350, y: macBook.midY - 266))
    }

    @Test func leftOnADisplayThatIsGoneItOpensInTheMiddle() {
        let left = CGRect(origin: CGPoint(x: 5000, y: 5000), size: size)
        #expect(WindowPlacement.origin(of: left, on: macBook) == CGPoint(x: macBook.midX - 350, y: macBook.midY - 266))
    }
}
