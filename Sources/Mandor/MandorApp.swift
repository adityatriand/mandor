import SwiftUI
import AppKit

@main
struct MandorApp: App {
    @StateObject private var timer: PomodoroTimer
    @StateObject private var settings: SettingsStore
    @StateObject private var history: HistoryManager
    @StateObject private var distraction: DistractionWatcher
    @StateObject private var updater = Updater()
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    private let pet: PetWindowController

    init() {
        if let flag = CommandLine.arguments.firstIndex(of: "--render-icon"), flag + 1 < CommandLine.arguments.count {
            exit(MandorIcon.writePNG(to: CommandLine.arguments[flag + 1]) ? 0 : 1)
        }
        // Wired here rather than in a window's onAppear, so the menu bar and pet work before the main window opens.
        let settings = SettingsStore()
        let history = HistoryManager()
        let notifications = NotificationService()
        notifications.requestAuthorization()
        let timer = PomodoroTimer(settings: settings, history: history, notifications: notifications)
        _timer = StateObject(wrappedValue: timer)
        _settings = StateObject(wrappedValue: settings)
        _history = StateObject(wrappedValue: history)
        let distraction = DistractionWatcher(settings: settings, timer: timer)
        _distraction = StateObject(wrappedValue: distraction)
        pet = PetWindowController(timer: timer, settings: settings, history: history, distraction: distraction)
    }

    var body: some Scene {
        Window("Mandor", id: MainWindow.id) {
            ContentView()
                .environmentObject(timer)
                .environmentObject(settings)
                .environmentObject(history)
        }
        .windowResizability(.contentSize)
        Settings {
            SettingsView()
                .environmentObject(settings)
                .environmentObject(history)
                .environmentObject(updater)
        }
        MenuBarExtra {
            Text(timer.taskName.isEmpty ? timer.phase.title : "\(timer.phase.title) · \(timer.taskName)")
            Button(timer.isRunning ? "Pause" : "Start") { timer.toggle() }
            Button("Skip") { timer.skip() }.disabled(timer.phase == .idle)
            Button("+5 min") { timer.addFiveMinutes() }.disabled(timer.phase == .idle)
            Button("Reset") { timer.reset() }
            Divider()
            OpenMainButton()
            SettingsLink { Text("Settings…") }
            Button("Check for Updates…") { updater.check(tell: true) }.disabled(updater.busy)
            Button(settings.showPet ? "Hide Mandor" : "Show Mandor") { settings.showPet.toggle() }
            Button("Quit") { NSApplication.shared.terminate(nil) }
        } label: {
            if timer.phase == .idle {
                Image(systemName: "timer")
            } else {
                Label(timeString(timer.remainingSeconds), systemImage: menuBarIcon)
                    .labelStyle(.titleAndIcon)
                    .monospacedDigit()
            }
        }
    }

    private var menuBarIcon: String {
        if !timer.isRunning { return "pause.fill" }
        return timer.phase == .work ? "hammer.fill" : "cup.and.saucer.fill"
    }
}

// The pet panel counts as a visible window, so AppKit never reopens the main window on a Dock click by itself.
final class AppDelegate: NSObject, NSApplicationDelegate {
    // With the pet out, the pet is the way in, so the main window starts hidden.
    func applicationDidFinishLaunching(_ notification: Notification) {
        NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: nil, queue: .main) { note in
            if let window = note.object as? NSWindow, MainWindow.isMain(window) { MainWindow.becomeAccessory() }
        }
        guard UserDefaults.standard.object(forKey: SettingsStore.Key.showPet) as? Bool ?? true else { return }
        // Async: SwiftUI puts the window up right after launch finishes.
        DispatchQueue.main.async { MainWindow.hide() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        MainWindow.show()
        return false
    }
}

enum MainWindow {
    static let id = "main"
    static let tabKey = "Mandor.tab"
    // Captured from SwiftUI's openWindow; AppKit code has no other way to open a scene.
    static var open: (() -> Void)?

    // ContentView's @AppStorage picks up the tab change.
    static func show(tab: String? = nil) {
        if let tab { UserDefaults.standard.set(tab, forKey: tabKey) }
        NSApp.setActivationPolicy(.regular)
        if let open { open() } else { window?.makeKeyAndOrderFront(nil) }
        NSApp.activate(ignoringOtherApps: true)
    }

    // Ordered out rather than closed, so the window and the captured `open` stay alive.
    static func hide() {
        window?.orderOut(nil)
        becomeAccessory()
    }

    // No Dock icon while the window is closed: only an accessory app can show the pet's menu and alerts
    // over another app's full-screen Space. The Dock icon comes back with the window.
    static func becomeAccessory() {
        NSApp.setActivationPolicy(.accessory)
    }

    static func isMain(_ window: NSWindow) -> Bool {
        window.identifier?.rawValue.hasPrefix(id) == true
    }

    private static var window: NSWindow? {
        NSApp.windows.first(where: isMain)
    }
}

struct OpenMainButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Button("Open Mandor") { MainWindow.show() }
        .onAppear { MainWindow.open = { openWindow(id: MainWindow.id) } }
    }
}
