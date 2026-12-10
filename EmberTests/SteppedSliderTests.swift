import Testing
@testable import Ember

struct SteppedSliderTests {
    @Test func aDraggedValueSnapsToTheNearestStepInsideTheRange() {
        #expect(abs(SteppedSlider.snapped(0.73, in: 0.1...1, step: 0.05) - 0.75) < 1e-9)
        #expect(abs(SteppedSlider.snapped(6.4, in: 4...30, step: 1) - 6) < 1e-9)
        #expect(abs(SteppedSlider.snapped(-0.87, in: -1...1, step: 0.25) - (-0.75)) < 1e-9)
        #expect(SteppedSlider.snapped(0.02, in: 0.1...1, step: 0.05) == 0.1)
        #expect(SteppedSlider.snapped(1.04, in: 0.1...1, step: 0.05) == 1)
    }
}
