import AppKit
import SwiftUI

/// Shown at launch until both permissions are allowed: everything a new Mac needs, then a box to try it in.
struct SetupView: View {
    let permissions: Permissions
    let speech: SpeechEngines
    /// "Hold ⌃⌥M to talk".
    let triggerHint: String
    var onDiskImage = AppLocation.isOnDiskImage
    var cleanupProblem = AppleCleaner.unavailableReason
    let openSettings: () -> Void
    let close: () -> Void
    @State var tried = ""

    private var ready: Bool { permissions.allGranted && !onDiskImage }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome to Mumble")
                    .font(.title2.weight(.semibold))
                Text("Hold a shortcut, talk and let go, and your words go where your cursor is.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)

            Form {
                if onDiskImage {
                    Section {
                        DiskImageRow()
                    } header: {
                        Text("1. Move to Applications")
                    }
                }
                Section {
                    PermissionsView(permissions: permissions)
                } header: {
                    Text(onDiskImage ? "2. Allow" : "1. Allow")
                } footer: {
                    if !permissions.accessibility {
                        Text("In Accessibility, turn on Mumble. If it's not in the list, click + and choose Mumble in Applications.")
                            .font(.callout).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Section {
                    CleanupStatus(reason: cleanupProblem)
                    if speech.choice == .whisper {
                        WhisperStatusRow(speech: speech)
                    }
                } header: {
                    Text(onDiskImage ? "3. On this Mac" : "2. On this Mac")
                } footer: {
                    Text("You can start straight away: these finish by themselves.")
                        .font(.callout).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Section {
                    TextField("", text: $tried, prompt: Text("Click here, then talk"), axis: .vertical)
                        .labelsHidden()
                        .lineLimit(2...4)
                        .disabled(permissions.microphone != .authorized)
                    if !tried.isEmpty {
                        Label("It works. Now try it anywhere you type.", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                } header: {
                    Text(onDiskImage ? "4. Try it" : "3. Try it")
                } footer: {
                    Text(tryHint)
                        .font(.callout).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .formStyle(.grouped)
            .scrollDisabled(true)
            // A Form is a scroll view, which on its own asks for no height, and this window takes its size from here.
            .fixedSize(horizontal: false, vertical: true)

            HStack {
                Button("Settings…", action: openSettings)
                Spacer()
                Button(ready ? "Done" : "Later", action: close)
                    .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 20)
        .frame(width: 520)
    }

    private var tryHint: String {
        if permissions.microphone != .authorized { return "Allow the microphone first." }
        return "\(triggerHint), and let go when you've finished. Double tap it to talk hands-free. You can change the shortcut in Settings."
    }
}

/// Opened straight from the disk image: it has to be in Applications to open at login and keep its permissions.
private struct DiskImageRow: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Mumble is running from the disk image")
                Text("Quit, drag Mumble into the Applications folder, then open it from there.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Button("Quit Mumble") { NSApp.terminate(nil) }
        }
    }
}
