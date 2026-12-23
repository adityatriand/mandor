import Foundation
import Combine

enum PomodoroPhase: String, Codable {
    case idle
    case work
    case shortBreak
    case longBreak

    var title: String {
        switch self {
        case .idle: return "Ready"
        case .work: return "Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }
}

func timeString(_ seconds: Int) -> String {
    String(format: "%02d:%02d", seconds / 60, seconds % 60)
}

final class PomodoroTimer: ObservableObject {
    @Published private(set) var phase: PomodoroPhase = .idle
    @Published private(set) var remainingSeconds: Int = 0
    @Published private(set) var isRunning: Bool = false
    @Published private(set) var lastCompletion: Date?
    @Published private(set) var completedWorkSessions = 0
    @Published private(set) var phaseLength = 0
    @Published var taskName = ""

    private let settings: SettingsStore
    private let history: HistoryManager
    private let notifications: NotificationService

    private var phaseStart: Date?
    // Remaining time is derived from a fixed end date, so ticks that run late or skip (sleep) never drift.
    private var endDate: Date?
    private var ticker: AnyCancellable?

    init(settings: SettingsStore, history: HistoryManager, notifications: NotificationService) {
        self.settings = settings
        self.history = history
        self.notifications = notifications
    }

    func start() {
        guard !isRunning else { return }
        if phase == .idle {
            transition(to: .work)
        }
        if phaseStart == nil {
            phaseStart = Date()
        }
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        isRunning = true
        ticker = Timer.publish(every: 0.25, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in self?.tick() }
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        ticker = nil
        endDate = nil
    }

    func toggle() {
        isRunning ? pause() : start()
    }

    // Moves on without recording the phase or counting it toward the long break.
    func skip() {
        guard phase != .idle else { return }
        let wasRunning = isRunning
        pause()
        transition(to: phase == .work ? .shortBreak : .work)
        if wasRunning {
            start()
        }
    }

    func addFiveMinutes() {
        guard phase != .idle else { return }
        phaseLength += 300
        remainingSeconds += 300
        endDate = endDate?.addingTimeInterval(300)
    }

    func reset() {
        pause()
        completedWorkSessions = 0
        transition(to: .idle)
    }

    private func tick() {
        guard let endDate else { return }
        let remaining = max(Int(endDate.timeIntervalSinceNow.rounded(.up)), 0)
        if remaining != remainingSeconds {
            remainingSeconds = remaining
        }
        if remaining == 0 {
            completePhase()
        }
    }

    private func completePhase() {
        pause()
        let task = taskName.trimmingCharacters(in: .whitespacesAndNewlines)
        history.recordSession(startDate: phaseStart ?? Date(), durationSeconds: phaseLength, phase: phase, task: task.isEmpty ? nil : task)
        notifications.sendNotification(title: "\(phase.title) finished", body: phase == .work ? "Time for a break." : "Back to work.")
        lastCompletion = Date()
        switch phase {
        case .work:
            completedWorkSessions += 1
            transition(to: completedWorkSessions % settings.cyclesBeforeLongBreak == 0 ? .longBreak : .shortBreak)
        case .shortBreak, .longBreak:
            transition(to: .work)
        case .idle:
            return
        }
        start()
    }

    // Durations are read from settings here, so a change applies from the next phase.
    private func transition(to newPhase: PomodoroPhase) {
        phase = newPhase
        phaseStart = nil
        switch newPhase {
        case .work: phaseLength = settings.workDuration
        case .shortBreak: phaseLength = settings.shortBreakDuration
        case .longBreak: phaseLength = settings.longBreakDuration
        case .idle: phaseLength = 0
        }
        remainingSeconds = phaseLength
    }
}
