import AppKit

/// The Mac's clipboard. `SystemClipboard` in the app; a fake in tests.
protocol ClipboardAccess: AnyObject {
    /// Changes with every copy, in any app. Looking at it does not read what was copied.
    var changeCount: Int { get }
    /// The names of the forms the copy comes in (text, picture, file, an app's marks).
    var types: Set<String> { get }
    var text: String? { get }
    func write(_ text: String)
}

/// The only code that touches the clipboard.
final class SystemClipboard: ClipboardAccess {
    private let pasteboard = NSPasteboard.general

    var changeCount: Int { pasteboard.changeCount }
    var types: Set<String> { Set((pasteboard.types ?? []).map(\.rawValue)) }
    var text: String? { pasteboard.string(forType: .string) }

    func write(_ text: String) {
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }
}
