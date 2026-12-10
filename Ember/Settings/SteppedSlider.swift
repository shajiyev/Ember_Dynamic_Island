import SwiftUI

/// A slider that moves in steps, filled in the tint up to its knob on every macOS. macOS 26
/// draws the steps as tick marks and fills the slider; macOS 15 fills a slider only when it
/// has no tick marks (seen in the macOS 15 VM, 2026-12-10), so there it snaps to the steps
/// itself and shows none.
struct SteppedSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    /// The words at either end (Slow, Fast), if any.
    var minimumLabel: String? = nil
    var maximumLabel: String? = nil

    var body: some View {
        if #available(macOS 26.0, *) {
            slider(value: $value, step: step)
        } else {
            slider(value: Binding(get: { value }, set: { value = Self.snapped($0, in: range, step: step) }), step: nil)
        }
    }

    @ViewBuilder
    private func slider(value: Binding<Double>, step: Double?) -> some View {
        if let minimumLabel, let maximumLabel {
            if let step {
                Slider(value: value, in: range, step: step) { EmptyView() }
                    minimumValueLabel: { Text(minimumLabel).foregroundStyle(.secondary) }
                    maximumValueLabel: { Text(maximumLabel).foregroundStyle(.secondary) }
            } else {
                Slider(value: value, in: range) { EmptyView() }
                    minimumValueLabel: { Text(minimumLabel).foregroundStyle(.secondary) }
                    maximumValueLabel: { Text(maximumLabel).foregroundStyle(.secondary) }
            }
        } else if let step {
            Slider(value: value, in: range, step: step)
        } else {
            Slider(value: value, in: range)
        }
    }

    /// `raw` moved to the nearest step from the range's start, kept inside the range.
    static func snapped(_ raw: Double, in range: ClosedRange<Double>, step: Double) -> Double {
        let steps = ((raw - range.lowerBound) / step).rounded()
        return min(max(range.lowerBound + steps * step, range.lowerBound), range.upperBound)
    }
}
