import Foundation
import Combine

final class SettingsStore: ObservableObject {
    // MARK: - Keys
    enum Key {
        static let workDuration = "Mandor.workDuration"
        static let shortBreakDuration = "Mandor.shortBreakDuration"
        static let longBreakDuration = "Mandor.longBreakDuration"
        static let cyclesBeforeLongBreak = "Mandor.cyclesBeforeLongBreak"
        static let showPet = "Mandor.showPet"
        static let petFollows = "Mandor.petFollows"
        static let distractingApps = "Mandor.distractingApps"
        static let onlyFocusApps = "Mandor.onlyFocusApps"
        static let focusApps = "Mandor.focusApps"
        static let strictFocus = "Mandor.strictFocus"
    }
    
    // MARK: - Published properties (in seconds/minutes)
    @Published var workDuration: Int {
        didSet { UserDefaults.standard.set(workDuration, forKey: Key.workDuration) }
    }
    @Published var shortBreakDuration: Int {
        didSet { UserDefaults.standard.set(shortBreakDuration, forKey: Key.shortBreakDuration) }
    }
    @Published var longBreakDuration: Int {
        didSet { UserDefaults.standard.set(longBreakDuration, forKey: Key.longBreakDuration) }
    }
    @Published var cyclesBeforeLongBreak: Int {
        didSet { UserDefaults.standard.set(cyclesBeforeLongBreak, forKey: Key.cyclesBeforeLongBreak) }
    }
    @Published var showPet: Bool {
        didSet { UserDefaults.standard.set(showPet, forKey: Key.showPet) }
    }
    @Published var petFollows: Bool {
        didSet { UserDefaults.standard.set(petFollows, forKey: Key.petFollows) }
    }
    // Bundle IDs. Telegram is deliberately not a default: it is used for work.
    @Published var distractingApps: [String] {
        didSet { UserDefaults.standard.set(distractingApps, forKey: Key.distractingApps) }
    }
    // When on, every app outside focusApps counts as a distraction instead.
    @Published var onlyFocusApps: Bool {
        didSet { UserDefaults.standard.set(onlyFocusApps, forKey: Key.onlyFocusApps) }
    }
    @Published var focusApps: [String] {
        didSet { UserDefaults.standard.set(focusApps, forKey: Key.focusApps) }
    }
    // During focus, a distracting app that comes to the front is hidden, not just complained about.
    @Published var strictFocus: Bool {
        didSet { UserDefaults.standard.set(strictFocus, forKey: Key.strictFocus) }
    }
    
    init() {
        // Load stored values or fall back to defaults (seconds)
        let defaults = UserDefaults.standard
        var work = defaults.integer(forKey: Key.workDuration)
        if work == 0 { work = 25 * 60 }
        var short = defaults.integer(forKey: Key.shortBreakDuration)
        if short == 0 { short = 5 * 60 }
        var long = defaults.integer(forKey: Key.longBreakDuration)
        if long == 0 { long = 15 * 60 }
        var cycles = defaults.integer(forKey: Key.cyclesBeforeLongBreak)
        if cycles == 0 { cycles = 4 }
        self.workDuration = work
        self.shortBreakDuration = short
        self.longBreakDuration = long
        self.cyclesBeforeLongBreak = cycles
        self.showPet = defaults.object(forKey: Key.showPet) as? Bool ?? true
        self.petFollows = defaults.object(forKey: Key.petFollows) as? Bool ?? true
        self.distractingApps = defaults.stringArray(forKey: Key.distractingApps)
            ?? ["com.hnc.Discord", "com.valvesoftware.steam", "com.apple.TV", "com.spotify.client"]
        self.onlyFocusApps = defaults.bool(forKey: Key.onlyFocusApps)
        self.focusApps = defaults.stringArray(forKey: Key.focusApps)
            ?? ["ru.keepcoder.Telegram", "org.telegram.desktop", "com.apple.finder", "com.apple.Terminal", "com.microsoft.VSCode"]
        self.strictFocus = defaults.bool(forKey: Key.strictFocus)
    }
}
