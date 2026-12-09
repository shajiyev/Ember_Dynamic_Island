import SwiftUI

/// A white SF Symbol on a rounded square filled with a gradient of its colour, with a thin
/// light edge and a soft shadow in the same colour: 26 pt in rows, 60 pt at the top of an
/// onboarding page (docs/specs/onboarding.md, section 4). Settings' sidebar icons move to it
/// in the Settings redesign.
struct FeatureTile: View {
    let symbol: String
    let color: Color
    var size: CGFloat = 26

    var body: some View {
        let corner: CGFloat = size > 26 ? 15 : 8
        RoundedRectangle(cornerRadius: corner, style: .continuous)
            .fill(LinearGradient(colors: [color, color.opacity(0.7)],
                                 startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(width: size, height: size)
            .overlay {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(.white.opacity(0.2), lineWidth: 0.7)
                    .blendMode(.plusLighter)
            }
            .shadow(color: color.opacity(0.35), radius: size / 13, y: size / 26)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: size / 2, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)
    }
}
