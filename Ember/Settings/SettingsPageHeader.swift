import SwiftUI

/// The top of a Settings page: its tile, its title and one line saying what the page is
/// for (docs/specs/settings.md, "The look"). It stays in place while the page scrolls. Its
/// line wraps on its own: `fixedSize` on it made the whole window taller than its frame, so
/// neither the sidebar's top nor the page's end could be scrolled to.
struct SettingsPageHeader: View {
    let page: SettingsPage

    var body: some View {
        HStack(spacing: 12) {
            FeatureTile(symbol: page.symbolName, color: page.color, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(page.title)
                    .font(.title2.weight(.semibold))
                Text(page.line)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .padding(.bottom, 2)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// What lies behind a page. On macOS 26 and later, the user's glow colour glowing from just
/// above the top of the page area (the approved mockup's glow: a wide, shallow ellipse that
/// fades out within its upper part, on the window's solid background). Before 26 any
/// background behind Settings' layout froze scrolling (Gotchas, decisions 2026-12-03), so
/// there is no glow (the toolbar's grey strip is made see-through in `SettingsWindow`).
struct SettingsPageBackground: ViewModifier {
    let glowColor: Color
    @Environment(\.colorScheme) private var colorScheme

    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            // The form's own background hidden, so the glow fades down behind it instead of
            // stopping under the header.
            content.scrollContentBackground(.hidden).background {
                GeometryReader { page in
                    EllipticalGradient(stops: [.init(color: glowColor.opacity(colorScheme == .dark ? 0.36 : 0.26), location: 0),
                                               .init(color: glowColor.opacity(0.06), location: 0.55),
                                               .init(color: .clear, location: 0.75)],
                                       center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
                        .frame(width: 980, height: 380)
                        .position(x: page.size.width / 2, y: -30)
                }
                .background(Color(nsColor: .windowBackgroundColor))
                .clipped()
                .ignoresSafeArea()
                .allowsHitTesting(false)
            }
        } else {
            content
        }
    }
}
