import AppKit
import Testing
@testable import Mumble

struct AppLocationTests {
    @Test func spotsTheDiskImageAndMacOSsReadOnlyCopy() {
        #expect(AppLocation.isOnDiskImage("/Volumes/Mumble/Mumble.app"))
        #expect(AppLocation.isOnDiskImage("/private/var/folders/xy/T/AppTranslocation/1234-ABCD/d/Mumble.app"))
        #expect(!AppLocation.isOnDiskImage("/Applications/Mumble.app"))
        #expect(!AppLocation.isOnDiskImage("/Users/sam/Applications/Mumble.app"))
    }
}

/// The setup window's "Try it" box is in Mumble itself, so it's filled in directly, not through Accessibility.
@MainActor
struct OwnFieldTests {
    let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 100), styleMask: [.titled], backing: .buffered, defer: true)
    let textView = NSTextView(frame: NSRect(x: 0, y: 0, width: 300, height: 100))

    init() {
        window.contentView = textView
        textView.string = "Hello"
        textView.setSelectedRange(NSRange(location: 5, length: 0))
    }

    @Test func insertsAtTheCursorWithASpace() async {
        let system = AccessibilitySystem()
        let field = OwnField(textView)
        #expect(system.isAlive(field))
        #expect(system.textBeforeCursor(in: field, limit: 3) == "llo")
        #expect(await system.insertDirectly("there.", into: field))
        #expect(textView.string == "Hello there.")
    }

    @Test func replacesTheSelection() async {
        textView.setSelectedRange(NSRange(location: 0, length: 5))
        #expect(await AccessibilitySystem().insertDirectly("Hi", into: OwnField(textView)))
        #expect(textView.string == "Hi")
    }
}
