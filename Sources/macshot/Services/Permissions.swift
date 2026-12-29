import Cocoa

/// The privacy permissions that macshot asks for: their names in System Settings ›
/// Privacy & Security, and links to their panes.
enum Permissions {
    /// The pane for the permission reported by `AXIsProcessTrusted`.
    static let accessibilityName = "System & App Protection Override"

    /// The title of the pane. Its row in the Privacy & Security list says "Screen Recording".
    static let screenRecordingName = "Screen & System Audio Recording"

    /// macOS can let macshot control all apps or only some. Without `app`, this checks for
    /// access to at least one app. `prompt` shows the system dialog when access is missing.
    @discardableResult
    static func canControl(_ app: NSRunningApplication?, prompt: Bool = false) -> Bool {
        // The values of kAXTrustedCheckOptionPrompt and kAXTrustedCheckOptionTargetBundleIdentifier.
        // The first global is mutable shared state to Swift 6. The second is new in macOS 27.3,
        // and the tests could then not load on the CI runner, which has an older macOS.
        var options: [String: Any] = ["AXTrustedCheckOptionPrompt": prompt]
        if let bundleID = app?.bundleIdentifier {
            options["AXTrustedCheckOptionTargetBundleIdentifier"] = bundleID
        }
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    static func openAccessibilitySettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
    }

    static func openScreenRecordingSettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")
    }

    /// macOS can deny macshot the pasteboard contents of other apps (Privacy & Security ›
    /// Paste from Other Apps). A read then finds nothing, so "no image on the clipboard"
    /// would be the wrong message.
    static var pasteboardAccessDenied: Bool {
        NSPasteboard.general.accessBehavior == .alwaysDeny
    }

    static let pasteboardDeniedMessage = "In System Settings › Privacy & Security › Paste from Other Apps, macshot is set to Deny. Allow it, then try again."

    /// Privacy & Security › Paste from Other Apps.
    static func openPasteboardSettings() {
        open("x-apple.systempreferences:com.apple.preference.security?Privacy_Pasteboard")
    }

    private static func open(_ string: String) {
        if let url = URL(string: string) {
            NSWorkspace.shared.open(url)
        }
    }
}
