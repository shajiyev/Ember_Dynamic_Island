import SwiftUI

/// Dusk, Ember's own colours, one per feature (docs/specs/onboarding.md, "The palette:
/// Dusk"): the "hello" gradient's rose, pink, violet and blue with softened warm and green
/// tones. The onboarding's tiles use it; Settings' sidebar moves to it in the Settings
/// redesign.
nonisolated enum Palette {
    /// The feature's colour as "#RRGGBB".
    static func hex(_ feature: SettingsPage) -> String {
        switch feature {
        case .glow: return "#D9776B"   // Ember rose, as PillStyle.glowColor
        case .music: return "#D9587A"
        case .timer: return "#F08A3C"
        case .calendar: return "#8B6CE8"
        case .shelf: return "#B98559"
        case .clipboard: return "#8FA24A"
        case .levels: return "#4F7FE6"
        case .battery: return "#4FAE7A"
        case .keepAwake: return "#2FA3A0"
        case .general: return "#8C8A93"
        case .displays: return "#6E8CA6"
        case .permissions: return "#A564D3"
        case .feedback, .about: return "#6B6972"
        }
    }

    /// The feature's colour. Every code above is valid (PaletteTests), so it never falls back.
    static func dusk(_ feature: SettingsPage) -> Color {
        GlowColors.color(hex: hex(feature)) ?? .gray
    }
}
