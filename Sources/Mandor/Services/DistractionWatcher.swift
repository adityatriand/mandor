import AppKit
import Combine

struct Distraction {
    let appName: String
    let since: Date
}

// Watches which app is in front; app-level only, so a browser tab (YouTube) cannot be told apart from work.
final class DistractionWatcher: ObservableObject {
    @Published private(set) var current: Distraction?

    private let settings: SettingsStore
    private var observer: NSObjectProtocol?

    init(settings: SettingsStore) {
        self.settings = settings
        observer = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            self?.update(note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
        }
    }

    deinit {
        observer.map(NSWorkspace.shared.notificationCenter.removeObserver)
    }

    private func update(_ app: NSRunningApplication?) {
        guard let app, let id = app.bundleIdentifier, isDistracting(id) else {
            current = nil
            return
        }
        current = Distraction(appName: app.localizedName ?? id, since: Date())
    }

    private func isDistracting(_ id: String) -> Bool {
        guard settings.onlyFocusApps else { return settings.distractingApps.contains(id) }
        return id != Bundle.main.bundleIdentifier && !settings.focusApps.contains(id)
    }
}
