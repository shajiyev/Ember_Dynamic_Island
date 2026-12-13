import AppKit
import SwiftUI

/// A small round button in the AirDrop area's top-left corner, drawn like the shelf's Clear
/// all. Its icon shows who can AirDrop to this Mac; a click opens a menu of the modes, the
/// current one checked, and choosing one sets it at once. Everyone says why it lasts 10 minutes.
struct AirDropModeButton: View {
    @State private var mode = AirDropMode.current
    @State private var isHovered = false

    var body: some View {
        Button(action: showMenu) {
            Image(systemName: symbol)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(.white.opacity(isHovered ? 1 : 0.7))
                .frame(width: 20, height: 20)
                .background(Circle().fill(.white.opacity(isHovered ? 0.2 : 0.1)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .onAppear { mode = AirDropMode.current }
        .help("AirDrop receiving: \(mode?.storedValue ?? "unknown")")
        .accessibilityLabel("AirDrop receiving: \(mode?.storedValue ?? "unknown")")
    }

    /// Two people for Contacts Only, a globe for Everyone, a crossed-out person for Off.
    private var symbol: String {
        switch mode {
        case .contactsOnly: "person.2.fill"
        case .everyone: "globe"
        case .off: "person.slash.fill"
        case nil: "ellipsis"
        }
    }

    /// The menu opens under the pointer, as a right-click menu would.
    private func showMenu() {
        mode = AirDropMode.current
        let menu = NSMenu()
        for choice in AirDropMode.allCases {
            let item = ShelfMenuItem(choice.menuTitle) {
                AirDropMode.choose(choice)
                mode = choice
            }
            item.state = choice == mode ? .on : .off
            if choice == .everyone, #available(macOS 14.4, *) {
                item.subtitle = "Then back to Contacts Only, so strangers can't keep sending you files"
            }
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
    }
}
