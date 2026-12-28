import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject var settings: SettingsStore
    @EnvironmentObject var history: HistoryManager
    @EnvironmentObject var updater: Updater

    var body: some View {
        Form {
            Section("Durations") {
                minutesStepper("Focus", seconds: $settings.workDuration, range: 1...120)
                minutesStepper("Short break", seconds: $settings.shortBreakDuration, range: 1...30)
                minutesStepper("Long break", seconds: $settings.longBreakDuration, range: 5...60)
                LabeledContent("Sessions before long break") {
                    Stepper("\(settings.cyclesBeforeLongBreak)", value: $settings.cyclesBeforeLongBreak, in: 2...8)
                }
            }
            Section("Pet") {
                Toggle("Show Mandor on the desktop", isOn: $settings.showPet)
                Toggle("Follow me to the screen I'm using", isOn: $settings.petFollows)
                    .disabled(!settings.showPet)
            }
            Section {
                Picker("Complain about", selection: $settings.onlyFocusApps) {
                    Text("Apps marked distracting").tag(false)
                    Text("Any app that is not a focus app").tag(true)
                }
                ForEach(appChoices, id: \.id) { app in
                    Toggle(isOn: Binding(
                        get: { appList.wrappedValue.contains(app.id) },
                        set: { on in
                            appList.wrappedValue.removeAll { $0 == app.id }
                            if on { appList.wrappedValue.append(app.id) }
                        }
                    )) {
                        Label {
                            Text(app.name)
                        } icon: {
                            Image(nsImage: app.icon).resizable().frame(width: 16, height: 16)
                        }
                    }
                }
                Button("Add App…") { addApps() }
                Toggle("Strict focus: hide distracting apps during focus", isOn: $settings.strictFocus)
            } header: {
                Text(settings.onlyFocusApps ? "Focus apps" : "Distracting apps")
            } footer: {
                Text(settings.onlyFocusApps
                     ? "During focus, Mandor complains when any app not switched on here is in front. Lists open apps plus the ones you added."
                     : "During focus, Mandor complains while one of these is in front. Lists open apps plus the ones you added.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Section {
                LabeledContent("Saved sessions", value: "\(history.sessions.count)")
                HStack {
                    Button("Export to Clipboard") {
                        guard let json = history.exportJSON() else { return }
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(json, forType: .string)
                    }
                    Button("Import from Clipboard") {
                        let json = NSPasteboard.general.string(forType: .string) ?? ""
                        guard confirm("Replace your history with the clipboard?", "Your current \(history.sessions.count) sessions will be replaced.") else { return }
                        if !history.importJSON(json) {
                            confirm("Import failed", "The clipboard does not hold exported Mandor history.", cancel: false)
                        }
                    }
                    Spacer()
                    Button("Clear…", role: .destructive) {
                        if confirm("Clear all history?", "This deletes \(history.sessions.count) sessions and cannot be undone.") {
                            history.clear()
                        }
                    }
                }
            } header: {
                Text("History")
            }
            Section("Updates") {
                LabeledContent("Version", value: Updater.currentVersion ?? "Development build")
                HStack {
                    Button(updater.busy ? "Checking…" : "Check for Updates") { updater.check() }
                        .disabled(updater.busy)
                    if let status = updater.status {
                        Text(status).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440, height: 680)
    }

    private func addApps() {
        let panel = NSOpenPanel()
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        panel.allowedContentTypes = [.application]
        panel.allowsMultipleSelection = true
        panel.prompt = "Add"
        guard panel.runModal() == .OK else { return }
        for id in panel.urls.compactMap({ Bundle(url: $0)?.bundleIdentifier }) where !appList.wrappedValue.contains(id) {
            appList.wrappedValue.append(id)
        }
    }

    private var appList: Binding<[String]> {
        settings.onlyFocusApps ? $settings.focusApps : $settings.distractingApps
    }

    // Open apps plus saved picks that are not running, so a choice never disappears from the list.
    private var appChoices: [(id: String, name: String, icon: NSImage)] {
        var choices: [String: (name: String, icon: NSImage)] = [:]
        for app in NSWorkspace.shared.runningApplications where app.activationPolicy == .regular {
            guard let id = app.bundleIdentifier, id != Bundle.main.bundleIdentifier else { continue }
            choices[id] = (app.localizedName ?? id, app.icon ?? NSImage())
        }
        for id in appList.wrappedValue where choices[id] == nil {
            guard let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) else { continue }
            choices[id] = (FileManager.default.displayName(atPath: url.path).replacingOccurrences(of: ".app", with: ""), NSWorkspace.shared.icon(forFile: url.path))
        }
        return choices.map { (id: $0.key, name: $0.value.name, icon: $0.value.icon) }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    private func minutesStepper(_ title: String, seconds: Binding<Int>, range: ClosedRange<Int>) -> some View {
        LabeledContent(title) {
            Stepper("\(seconds.wrappedValue / 60) min", value: Binding(get: { seconds.wrappedValue / 60 }, set: { seconds.wrappedValue = $0 * 60 }), in: range)
        }
    }

    // NSAlert instead of .confirmationDialog: that needs @State, which the Command Line Tools cannot compile.
    @discardableResult
    private func confirm(_ title: String, _ text: String, cancel: Bool = true) -> Bool {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.addButton(withTitle: "OK")
        if cancel {
            alert.addButton(withTitle: "Cancel")
        }
        return alert.runModal() == .alertFirstButtonReturn
    }
}
