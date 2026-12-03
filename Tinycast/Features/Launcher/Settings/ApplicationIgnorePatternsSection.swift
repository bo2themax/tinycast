import SwiftUI
import UniformTypeIdentifiers

/// Hides apps by name or path, where hiding by bundle ID would hide every copy of an app.
struct ApplicationIgnorePatternsSection: View {
    @Environment(AppSettings.self) private var settings
    @State private var draft = ""

    var body: some View {
        Section {
            ForEach(settings.applicationIgnorePatterns, id: \.self) { pattern in
                SettingsPatternRow(pattern: pattern) {
                    settings.applicationIgnorePatterns.removeAll { $0 == pattern }
                }
            }

            // Titled, a grouped form squeezes the field into a sliver too narrow to click.
            HStack(spacing: Theme.Spacing.lg) {
                TextField("Pattern", text: $draft, prompt: Text("*-beta.app or ~/Applications/Games"))
                    .labelsHidden()
                    .onSubmit { add([draft]) }
                Button("Add") { add([draft]) }
                    .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
                Button("Add…", action: addPaths)
                    .help("Hide an application, or every application in a folder.")
            }
        } header: {
            SettingsSectionHeader(.applicationsIgnorePatterns)
        } footer: {
            Text(
                """
                Matching applications and folders are left out of search. A name like *-beta.app \
                matches anywhere; a path like /Applications/Xcode.app/Contents/Applications hides \
                only that copy.
                """
            )
            .font(.caption)
            .foregroundStyle(.secondary)
        }
    }

    private func add(_ texts: [String]) {
        draft = ""
        for text in texts {
            let pattern = text.trimmingCharacters(in: .whitespaces)
            guard !pattern.isEmpty, !settings.applicationIgnorePatterns.contains(pattern) else { continue }
            settings.applicationIgnorePatterns.append(pattern)
        }
    }

    private func addPaths() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.folder, .applicationBundle]
        // Otherwise an .app is navigated into rather than selected.
        panel.treatsFilePackagesAsDirectories = false
        panel.allowsMultipleSelection = true
        panel.prompt = String(localized: "Add")
        panel.message = String(localized: "Choose applications or folders to leave out of the launcher.")
        // Tinycast is an accessory app, so the panel opens behind the frontmost app without this.
        NSApp.activate()
        guard panel.runModal() == .OK else { return }
        add(panel.urls.map { SearchScopes.abbreviate($0.standardizedFileURL.path) })
    }
}
