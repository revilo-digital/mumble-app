import Foundation

/// Where Mumble is running from. Opened straight from the disk image (or, with the download's quarantine, from the
/// read-only copy macOS makes of it), it can't open at login and goes away when the disk image is ejected.
enum AppLocation {
    static var isOnDiskImage: Bool {
        isOnDiskImage(Bundle.main.bundlePath)
    }

    static func isOnDiskImage(_ path: String) -> Bool {
        path.hasPrefix("/Volumes/") || path.contains("/AppTranslocation/")
    }
}
