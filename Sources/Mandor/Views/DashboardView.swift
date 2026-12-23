import SwiftUI
import Charts

struct DailyFocusStat: Identifiable {
    let id = UUID()
    let day: String
    let minutes: Int
}

struct DashboardView: View {
    @EnvironmentObject var history: HistoryManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Focus Statistics (Last 7 Days)")
                .font(.headline)
            
            Chart(dailyStats) { stat in
                BarMark(
                    x: .value("Day", stat.day),
                    y: .value("Minutes", stat.minutes)
                )
                .foregroundStyle(Color.accentColor.gradient)
            }
            .frame(height: 160)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("Total Focus Sessions")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(totalWorkSessions)")
                        .font(.title)
                        .bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Total Focus Time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(totalFocusMinutes) min")
                        .font(.title)
                        .bold()
                }
            }
            .padding(.top, 10)

            Text("Top Tasks (Last 7 Days)")
                .font(.headline)
            if topTasks.isEmpty {
                Text("Name a task on the Timer page to see it here.")
                    .font(.callout)
                    .foregroundColor(.secondary)
            }
            ForEach(topTasks, id: \.name) { task in
                HStack {
                    Text(task.name).lineLimit(1)
                    Spacer()
                    Text("\(task.minutes) min").monospacedDigit().foregroundColor(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
    }
    
    private var workSessions: [SessionRecord] {
        history.sessions.filter { $0.phase == PomodoroPhase.work.rawValue }
    }
    
    private var totalWorkSessions: Int {
        workSessions.count
    }
    
    private var totalFocusMinutes: Int {
        workSessions.reduce(0) { $0 + $1.durationSeconds } / 60
    }
    
    private var topTasks: [(name: String, minutes: Int)] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -6, to: Calendar.current.startOfDay(for: Date())) ?? Date()
        let recent = workSessions.filter { $0.startDate >= weekAgo }
        let seconds = Dictionary(grouping: recent, by: { $0.task ?? "No task" }).mapValues { $0.reduce(0) { $0 + $1.durationSeconds } }
        return seconds.sorted { $0.value > $1.value }.prefix(4).map { ($0.key, $0.value / 60) }
    }

    private var dailyStats: [DailyFocusStat] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var stats: [DailyFocusStat] = []
        
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        
        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayName = formatter.string(from: date)
            
            let secondsOnDay = workSessions.filter {
                calendar.isDate($0.startDate, inSameDayAs: date)
            }.reduce(0) { $0 + $1.durationSeconds }
            
            stats.append(DailyFocusStat(day: dayName, minutes: secondsOnDay / 60))
        }
        return stats
    }
}
