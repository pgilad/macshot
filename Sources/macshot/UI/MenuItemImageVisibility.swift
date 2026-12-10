import Cocoa

extension NSMenuItem {
    /// macOS 27 hides most menu item images. Call this for an image that is content, not
    /// decoration: a capture thumbnail or an app icon. SF Symbol icons keep the system
    /// default.
    func keepImageVisible() {
        preferredImageVisibility = .visible
    }
}
