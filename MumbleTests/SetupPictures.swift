import AppKit
import AVFoundation
import SwiftUI
import Testing
@testable import Mumble

/// Pictures of the welcome window as a new Mac sees it, for checking it without a fresh Mac.
/// Run with `./scripts/setup-pictures.sh`; skipped otherwise.
@MainActor
struct SetupPictures {
    nonisolated static let folder = ProcessInfo.processInfo.environment["MUMBLE_PICTURES"]

    @Test(.enabled(if: folder != nil)) func drawTheWelcomeWindow() async throws {
        let folder = URL(filePath: try #require(Self.folder))
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let states: [(String, SetupView)] = [
            ("1-first-open", view(
                microphone: .notDetermined, accessibility: false, whisper: .downloading(0.35),
                onDiskImage: true, cleanup: "Turn on Apple Intelligence to clean up your text."
            )),
            ("2-allowing", view(microphone: .authorized, accessibility: false, whisper: .loading)),
            ("3-ready", view(microphone: .authorized, accessibility: true, whisper: .ready, tried: "Kia ora, this is my first go with Mumble.")),
        ]
        for (name, view) in states {
            for dark in [false, true] {
                let png = try await picture(of: view, dark: dark)
                try png.write(to: folder.appending(path: "\(name)\(dark ? "-dark" : "").png"))
            }
        }
    }

    private func view(
        microphone: AVAuthorizationStatus, accessibility: Bool, whisper: SpeechEngines.WhisperStatus,
        onDiskImage: Bool = false, cleanup: String? = nil, tried: String = ""
    ) -> SetupView {
        SetupView(
            permissions: Permissions(microphone: microphone, accessibility: accessibility),
            speech: SpeechEngines(showing: whisper),
            triggerHint: "Hold ⌃⌥M to talk",
            onDiskImage: onDiskImage,
            cleanupProblem: cleanup,
            openSettings: {},
            close: {},
            tried: tried
        )
    }

    /// Hosted the way `AppWindow` does it, so the window is the size it really is.
    private func picture(of view: SetupView, dark: Bool) async throws -> Data {
        let window = NSWindow(contentViewController: NSHostingController(rootView: view))
        window.title = "Set Up Mumble"
        window.styleMask = [.titled, .closable]
        window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        window.orderFront(nil)
        defer { window.close() }
        try await Task.sleep(for: .milliseconds(600))

        // The whole window, title bar included, as macOS draws it.
        let frame = try #require(window.contentView?.superview)
        frame.layoutSubtreeIfNeeded()
        let rep = try #require(frame.bitmapImageRepForCachingDisplay(in: frame.bounds))
        frame.cacheDisplay(in: frame.bounds, to: rep)
        return try #require(rep.representation(using: .png, properties: [:]))
    }
}
