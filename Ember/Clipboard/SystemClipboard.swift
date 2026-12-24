import AppKit

/// The Mac's clipboard. `SystemClipboard` in the app; a fake in tests.
protocol ClipboardAccess: AnyObject {
    /// Changes with every copy, in any app. Looking at it does not read what was copied.
    var changeCount: Int { get }
    /// The names of the forms the copy comes in (text, picture, file, an app's marks).
    var types: Set<String> { get }
    var text: String? { get }
    /// Whether macOS asks at every read, or refuses it, until Ember is allowed in System Settings.
    var needsPermission: Bool { get }
    func write(_ text: String)
}

/// The only code that touches the clipboard.
final class SystemClipboard: ClipboardAccess {
    private let pasteboard = NSPasteboard.general

    var changeCount: Int { pasteboard.changeCount }
    var types: Set<String> { Set((pasteboard.types ?? []).map(\.rawValue)) }
    var text: String? { pasteboard.string(forType: .string) }
    /// False until macOS has asked for the first time: only then is Ember in System Settings.
    var needsPermission: Bool {
        guard #available(macOS 15.4, *) else { return false }
        return pasteboard.accessBehavior == .ask || pasteboard.accessBehavior == .alwaysDeny
    }

    func write(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}

/// What Ember says while `needsPermission`, in the tab, in Settings and in the welcome. macOS
/// can ask since 15.4; on 26 it does so only with Apple's developer preview on.
enum ClipboardPermission {
    static let note = "macOS asks before Ember can read what you copy. Change Ember to Allow in System Settings, under Paste from Other Apps."

    static func openSystemSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Pasteboard")!)
    }
}
