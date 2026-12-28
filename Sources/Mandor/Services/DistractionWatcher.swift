import AppKit
import Combine

struct Distraction {
    let appName: String
    let since: Date
}

// Watches which app is in front; app-level only, so a browser tab (YouTube) cannot be told apart from work.
final class DistractionWatcher: ObservableObject {
    @Published private(set) var current: Distraction?
    // Set when strict focus hides an app, so the pet can still say why once the app is gone.
    @Published private(set) var lastBlocked: Distraction?

    private let settings: SettingsStore
    private let timer: PomodoroTimer
    private var observer: NSObjectProtocol?
    private var recheck: AnyCancellable?

    init(settings: SettingsStore, timer: PomodoroTimer) {
        self.settings = settings
        self.timer = timer
        observer = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak self] note in
            self?.update(note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication)
        }
        // Also re-check when focus starts or the app lists change, not only on the next app switch.
        // receive(on:) runs after the change lands; these publishers fire before it.
        recheck = Publishers.Merge3(timer.$isRunning.map { _ in () }, timer.$phase.map { _ in () }, settings.objectWillChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.update(NSWorkspace.shared.frontmostApplication) }
    }

    deinit {
        observer.map(NSWorkspace.shared.notificationCenter.removeObserver)
    }

    private func update(_ app: NSRunningApplication?) {
        guard let app, let id = app.bundleIdentifier, isDistracting(id) else {
            current = nil
            return
        }
        let name = app.localizedName ?? id
        if settings.strictFocus && timer.isRunning && timer.phase == .work {
            lastBlocked = Distraction(appName: name, since: Date())
            current = nil
            app.hide()
            return
        }
        // Keep `since` while the same app stays in front, so the pet's line doesn't change on every re-check.
        if current?.appName != name {
            current = Distraction(appName: name, since: Date())
        }
    }

    private func isDistracting(_ id: String) -> Bool {
        guard settings.onlyFocusApps else { return settings.distractingApps.contains(id) }
        return id != Bundle.main.bundleIdentifier && !settings.focusApps.contains(id)
    }
}
