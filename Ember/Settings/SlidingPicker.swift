import SwiftUI

/// A two- or three-part button drawn like macOS's segmented control, whose blue selection
/// slides to the part clicked (macOS's own jumps). Used for Open the panel with, a feature's
/// Live activity glow and onboarding's glow. VoiceOver reads it as a plain picker.
struct SlidingPicker<Value: Hashable>: View {
    let title: String
    @Binding var selection: Value
    let options: [(value: Value, title: String)]
    @Namespace private var thumb
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                segment(index)
            }
        }
        .padding(1.5)
        .background(Capsule().fill(Color.primary.opacity(0.1)))
        .opacity(isEnabled ? 1 : 0.5)
        .fixedSize()
        .accessibilityRepresentation {
            Picker(title, selection: $selection) {
                ForEach(options.indices, id: \.self) { Text(options[$0].title).tag(options[$0].value) }
            }
        }
    }

    private func segment(_ index: Int) -> some View {
        let option = options[index]
        let chosen = option.value == selection
        // A thin line between two parts, unless one of them is the chosen one.
        let line = index > 0 && !chosen && options[index - 1].value != selection
        return Button {
            withAnimation(.spring(duration: 0.3, bounce: 0.15)) { selection = option.value }
        } label: {
            Text(option.title)
                .font(.system(size: 13))
                .foregroundStyle(chosen ? Color.white : Color.primary)
                .padding(.horizontal, 13)
                .frame(height: 22)
                .background {
                    if chosen {
                        Capsule().fill(Color.accentColor).matchedGeometryEffect(id: "thumb", in: thumb)
                    }
                }
                .overlay(alignment: .leading) {
                    if line {
                        Rectangle().fill(Color.primary.opacity(0.15)).frame(width: 1, height: 12)
                    }
                }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
