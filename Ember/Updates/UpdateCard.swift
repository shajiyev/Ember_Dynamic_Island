import SwiftUI

/// The open panel's body while an update waits: what it is, and the three choices. See all
/// the changes is not one of them: it opens the website and the notice keeps waiting.
struct UpdateCard: View {
    let version: String
    var tint = UpdateLook.color
    let choose: (UpdateNotice.Answer) -> Void
    @Environment(\.closePanel) private var closePanel
    @Environment(\.openURL) private var openURL
    private let installedVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                Image(nsImage: NSApp.applicationIconImage)
                    .resizable()
                    .frame(width: 46, height: 46)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ember \(version) is available")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("You have \(installedVersion)")
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                ChangesButton(tint: tint) {
                    closePanel()
                    openURL(AboutInfo.updates)
                }
            }
            HStack(spacing: 8) {
                UpdateButton(title: "Skip This Version") { choose(.skip) }
                Spacer(minLength: 0)
                UpdateButton(title: "Remind Me Later") { choose(.later) }
                UpdateButton(title: "Update", fill: tint) {
                    closePanel()
                    choose(.update)
                }
            }
        }
        .frame(maxWidth: 440)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// A capsule button of the card: grey, or filled with `fill` for the main choice.
private struct UpdateButton: View {
    let title: String
    var fill: Color?
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white.opacity(fill != nil || isHovering ? 1 : 0.85))
                .padding(.horizontal, 14)
                .frame(height: 26)
                .background(Capsule().fill(fill ?? .white.opacity(isHovering ? 0.2 : 0.1)))
                .brightness(fill != nil && isHovering ? 0.06 : 0)
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
    }
}

/// The card's way to the website's Updates page: outlined, as in Sparkle's window, so it does
/// not look like a fourth choice.
private struct ChangesButton: View {
    let tint: Color
    let action: () -> Void
    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            Text("See all the changes")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(PillStyle.edgeColor(for: tint))
                .fixedSize()
                .padding(.horizontal, 10)
                .frame(height: 24)
                .background(Capsule().fill(tint.opacity(isHovering ? 0.25 : 0)))
                .overlay(Capsule().strokeBorder(tint.opacity(0.6)))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { isHovering = $0 }
        .accessibilityHint("Opens getember.online")
    }
}
