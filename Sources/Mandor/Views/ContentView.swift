import SwiftUI

struct ContentView: View {
    @EnvironmentObject var timer: PomodoroTimer
    @EnvironmentObject var settings: SettingsStore
    @AppStorage(MainWindow.tabKey) private var tab = "timer"
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Group {
            if tab == "timer" {
                timerPage
            } else {
                DashboardView()
            }
        }
        .frame(width: 420, height: 560)
        // In the content, not the toolbar: next to the title and picker a toolbar gear gets pushed into a hidden overflow.
        .overlay(alignment: .topTrailing) {
            SettingsLink {
                Image(systemName: "gearshape").font(.title3)
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .help("Settings")
            .padding(14)
        }
        .onAppear { MainWindow.open = { openWindow(id: MainWindow.id) } }
        .toolbar {
            ToolbarItem(placement: .principal) {
                Picker("Page", selection: $tab) {
                    Text("Timer").tag("timer")
                    Text("Dashboard").tag("dashboard")
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        }
    }

    private var timerPage: some View {
        VStack(spacing: 24) {
            TextField("What are you working on?", text: $timer.taskName)
                .textFieldStyle(.roundedBorder)
                .multilineTextAlignment(.center)
                .frame(width: 280)
                .onSubmit { timer.start() }

            ZStack {
                Circle().stroke(color.opacity(0.15), lineWidth: 14)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(color, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.25), value: progress)
                VStack(spacing: 8) {
                    Text(timer.phase.title.uppercased())
                        .font(.caption.weight(.semibold))
                        .tracking(1.5)
                        .foregroundStyle(color)
                    Text(timeString(timer.phase == .idle ? settings.workDuration : timer.remainingSeconds))
                        .font(.system(size: 56, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                    HStack(spacing: 6) {
                        ForEach(0..<settings.cyclesBeforeLongBreak, id: \.self) { i in
                            Circle()
                                .fill(i < doneInCycle ? color : color.opacity(0.2))
                                .frame(width: 7, height: 7)
                        }
                    }
                    .help("Focus sessions done before the long break")
                }
            }
            .frame(width: 250, height: 250)

            HStack(spacing: 12) {
                Button { timer.toggle() } label: {
                    Label(timer.isRunning ? "Pause" : "Start", systemImage: timer.isRunning ? "pause.fill" : "play.fill")
                        .frame(width: 96)
                }
                .buttonStyle(.borderedProminent)
                .tint(color)

                Button { timer.reset() } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                        .frame(width: 96)
                }
                .disabled(timer.phase == .idle)
            }
            .controlSize(.large)

            HStack(spacing: 16) {
                Button { timer.skip() } label: {
                    Label("Skip", systemImage: "forward.end.fill")
                }
                Button { timer.addFiveMinutes() } label: {
                    Label("5 min", systemImage: "plus")
                }
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.secondary)
            .disabled(timer.phase == .idle)
        }
        .padding(24)
    }

    private var progress: Double {
        guard timer.phaseLength > 0 else { return 0 }
        return 1 - Double(timer.remainingSeconds) / Double(timer.phaseLength)
    }

    // A long break comes right after the cycle's last focus session, so show the cycle as full then.
    private var doneInCycle: Int {
        let done = timer.completedWorkSessions % settings.cyclesBeforeLongBreak
        return timer.phase == .longBreak && done == 0 ? settings.cyclesBeforeLongBreak : done
    }

    private var color: Color {
        switch timer.phase {
        case .work: return .orange
        case .shortBreak: return .green
        case .longBreak: return .blue
        case .idle: return .accentColor
        }
    }
}
