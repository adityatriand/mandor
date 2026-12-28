import Foundation

struct SessionRecord: Codable, Identifiable {
    let id: UUID
    let startDate: Date
    let durationSeconds: Int
    let phase: String
    // Optional so history saved before task names existed still decodes.
    let task: String?
    
    init(id: UUID = UUID(), startDate: Date = Date(), durationSeconds: Int, phase: String, task: String? = nil) {
        self.id = id
        self.startDate = startDate
        self.durationSeconds = durationSeconds
        self.phase = phase
        self.task = task
    }
}

final class HistoryManager: ObservableObject {
    @Published private(set) var sessions: [SessionRecord] = []
    
    private let fileURL: URL
    
    init() {
        let fileManager = FileManager.default
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        let mandorFolder = appSupport.appendingPathComponent("Mandor", isDirectory: true)
        
        try? fileManager.createDirectory(at: mandorFolder, withIntermediateDirectories: true)
        self.fileURL = mandorFolder.appendingPathComponent("history.json")
        
        load()
    }
    
    func recordSession(startDate: Date, durationSeconds: Int, phase: PomodoroPhase, task: String?) {
        sessions.append(SessionRecord(startDate: startDate, durationSeconds: durationSeconds, phase: phase.rawValue, task: task))
        save()
    }

    func clear() {
        sessions.removeAll()
        save()
    }
    
    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data) else {
            return
        }
        self.sessions = decoded
    }
    
    private func save() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        try? data.write(to: fileURL)
    }
    
    // One-glance summary for the pet's speech bubble: today, the last 7 days, and the top task.
    func summary(now: Date = Date()) -> String {
        let calendar = Calendar.current
        let work = sessions.filter { $0.phase == PomodoroPhase.work.rawValue }
        let weekStart = calendar.date(byAdding: .day, value: -6, to: calendar.startOfDay(for: now)) ?? now
        let week = work.filter { $0.startDate >= weekStart }
        guard !week.isEmpty else { return "No focus this week yet. Ayo mulai, Bos!" }
        let today = week.filter { calendar.isDate($0.startDate, inSameDayAs: now) }
        let byTask = Dictionary(grouping: week.filter { $0.task != nil }, by: { $0.task ?? "" })
            .mapValues { $0.reduce(0) { $0 + $1.durationSeconds } }
        var text = "Today: \(today.count) \(today.count == 1 ? "session" : "sessions"), \(Self.duration(today))\n7 days: \(Self.duration(week))"
        if let top = byTask.max(by: { $0.value < $1.value })?.key {
            text += " · top: \(top)"
        }
        return text
    }

    private static func duration(_ records: [SessionRecord]) -> String {
        let minutes = records.reduce(0) { $0 + $1.durationSeconds } / 60
        return minutes < 60 ? "\(minutes) min" : "\(minutes / 60)h \(minutes % 60)m"
    }

    func exportJSON() -> String? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        guard let data = try? encoder.encode(sessions) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    func importJSON(_ jsonString: String) -> Bool {
        guard let data = jsonString.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data) else {
            return false
        }
        self.sessions = decoded
        save()
        return true
    }
}
