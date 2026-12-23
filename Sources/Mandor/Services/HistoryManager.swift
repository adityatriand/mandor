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
