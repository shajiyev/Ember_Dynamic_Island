import SwiftUI

/// The onboarding window's look (docs/specs/onboarding.md, section 4).
nonisolated enum OnboardingLook {
    /// The same on every page, so the window never resizes as the page turns; the overview,
    /// the tallest page, sets it.
    static let windowSize = CGSize(width: 540, height: 580)
}

/// Frosted glass behind the window on macOS 26 and later, with the user's glow colour
/// glowing down from the middle of the top edge, as if from the notch.
struct OnboardingBackground: ViewModifier {
    /// The user's glow colour (`settings.glowColor`), so the glow changes as they choose.
    let glowColor: Color
    /// The Glow switch (`settings.glowOn`): off, the glow fades away, as every glow does.
    let glowOn: Bool
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        content
            .background { glow }
            .modifier(Glass())
    }

    private var glow: some View {
        RadialGradient(colors: [glowColor.opacity(colorScheme == .dark ? 0.42 : 0.30),
                                glowColor.opacity(0.06),
                                .clear],
                       center: .top, startRadius: 0, endRadius: OnboardingLook.windowSize.height * 0.55)
            .opacity(glowOn ? 1 : 0)
            .animation(.easeInOut(duration: 0.4), value: glowOn)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

/// Glass on macOS 26 and later; before 26 nothing of our own, so the window keeps its
/// standard background, as Settings does (a background behind Settings froze scrolling on
/// macOS 15, decisions 2026-12-03; both windows keep one rule).
private struct Glass: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if #available(macOS 26.0, *) {
            content.background {
                Color.clear   // only the glass shows, not a filled shape
                    .glassEffect(.regular, in: .rect(cornerRadius: 18))
                    .ignoresSafeArea()
            }
        } else {
            content
        }
    }
}

/// The rounded card under a page's lines: its rows one under another, divided by hairlines.
struct OnboardingCard<Content: View>: View {
    @Environment(\.colorScheme) private var colorScheme
    @ViewBuilder let content: Content

    var body: some View {
        rows
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous)
            .fill(.white.opacity(colorScheme == .dark ? 0.06 : 0.75)))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous)
            .strokeBorder(.primary.opacity(0.08), lineWidth: 0.5))
    }

    /// The rows one under another, a hairline between each two.
    @ViewBuilder private var rows: some View {
        if #available(macOS 15.0, *) {
            VStack(spacing: 0) {
                Group(subviews: content) { rows in
                    ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                        if index > 0 { Divider().padding(.leading, 12) }
                        row
                    }
                }
            }
        } else {
            // macOS 14 has no `Group(subviews:)`; its older, underscored form does the same.
            _VariadicView.Tree(DividedRows()) { content }
        }
    }
}

/// `OnboardingCard`'s rows on macOS 14.
private struct DividedRows: _VariadicView_UnaryViewRoot {
    func body(children: _VariadicView.Children) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(children.enumerated()), id: \.element.id) { index, row in
                if index > 0 { Divider().padding(.leading, 12) }
                row
            }
        }
    }
}

/// A card row's padding, its content on the left.
struct CardCell<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
    }
}

/// A title (and a grey line under it) on the left, a control on the right.
struct CardRow<Control: View>: View {
    let title: String
    let detail: String?
    let control: Control

    init(_ title: String, detail: String? = nil, @ViewBuilder control: () -> Control) {
        self.title = title
        self.detail = detail
        self.control = control()
    }

    var body: some View {
        CardCell {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    if let detail {
                        Text(detail)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 12)
                control
            }
        }
    }
}

/// A small tile, a name in semibold and a grey line: the overview's features and How to
/// use's tips.
struct FeatureRow: View {
    let symbol: String
    let color: Color
    let title: String
    let line: String

    var body: some View {
        CardCell {
            HStack(spacing: 11) {
                FeatureTile(symbol: symbol, color: color)
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).fontWeight(.semibold)
                    Text(line).font(.callout).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}

/// A note about the permission macOS will ask for, beside a lock.
struct NoteRow: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        CardCell {
            HStack(spacing: 11) {
                FeatureTile(symbol: "lock.fill", color: Palette.dusk(.general))
                Text(text)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
