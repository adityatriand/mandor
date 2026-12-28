import SwiftUI
import AppKit
import Combine

enum PetMood {
    case sleeping, working, resting, cheering, annoyed
}

enum PetLines {
    static let focusDone = ["Istirahat dulu, Bos!", "Kerja bagus! Ngopi dulu.", "Nice work! Stretch a bit.", "Mantap! Take five.", "Tukang juga butuh rehat."]
    static let breakDone = ["Ayo lanjut, Bos!", "Back to the site!", "Helm dipakai, gas lagi!", "Break's over, let's build.", "Semangat! One more."]
    static let distracted = ["Eh, fokus dulu, Bos!", "Nanti aja buka %@-nya.", "%@? After this session!", "Not now, back to work!", "Bos, kerjaan belum beres!"]
    static let blocked = ["%@ disimpan dulu, Bos!", "No %@ during focus!", "Nope. Back to work!", "%@ nanti aja ya."]

    // Same line for the whole moment, a different one next time.
    static func pick(_ lines: [String], at date: Date, _ name: String = "") -> String {
        String(format: lines[Int(date.timeIntervalSince1970) % lines.count], name)
    }
}

// What the pet says on request (stats), shown for a few seconds over the usual caption.
final class PetSpeech: ObservableObject {
    @Published private(set) var line: String?
    @Published private(set) var until = Date.distantPast

    func say(_ text: String, for seconds: TimeInterval = 6) {
        line = text
        until = Date().addingTimeInterval(seconds)
    }

    func current(at date: Date) -> String? {
        date < until ? line : nil
    }
}

enum PetPrompt {
    // NSAlert, since the borderless pet panel cannot hold a focused text field.
    static func taskName(_ current: String) -> String? {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "What are you working on?"
        alert.informativeText = "Mandor saves it with every focus session."
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 260, height: 24))
        field.stringValue = current
        field.placeholderString = "Task name"
        alert.accessoryView = field
        alert.addButton(withTitle: "Save")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        guard alert.runModal() == .alertFirstButtonReturn else { return nil }
        return field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// The foreman, drawn from shapes so the pet and the app icon share one drawing. `t` is seconds, driving the motion.
struct PetFigure: View {
    let mood: PetMood
    let t: Double

    private let skin = Color(red: 1.0, green: 0.84, blue: 0.68)
    private let hat = Color(red: 1.0, green: 0.78, blue: 0.1)
    private let ink = Color(red: 0.2, green: 0.15, blue: 0.12)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14).fill(Color.orange).frame(width: 64, height: 44).offset(y: 30)
            Rectangle().fill(Color.white.opacity(0.85)).frame(width: 64, height: 5).offset(y: 30)
            Circle().fill(skin).frame(width: 56, height: 56).offset(y: -8)
            if mood == .resting || mood == .cheering {
                HStack(spacing: 30) {
                    Circle().fill(Color.pink.opacity(0.45)).frame(width: 8, height: 8)
                    Circle().fill(Color.pink.opacity(0.45)).frame(width: 8, height: 8)
                }
                .offset(y: 5)
            }
            HStack(spacing: 14) { eye; eye }.offset(y: -4)
            if mood == .annoyed {
                HStack(spacing: 10) {
                    Capsule().fill(ink).frame(width: 10, height: 2.5).rotationEffect(.degrees(20))
                    Capsule().fill(ink).frame(width: 10, height: 2.5).rotationEffect(.degrees(-20))
                }
                .offset(y: -12)
            }
            mouth.offset(y: 9)
            Circle().trim(from: 0.5, to: 1).fill(hat).frame(width: 60, height: 60).offset(y: -18)
            Capsule().fill(hat).frame(width: 72, height: 8).offset(y: -18)
            Capsule().fill(Color.white.opacity(0.5)).frame(width: 5, height: 22).offset(y: -36)
            accessory
        }
        .frame(width: 100, height: 110)
        .scaleEffect(mood == .sleeping ? 1 + sin(t * 1.5) * 0.02 : 1, anchor: .bottom)
        .offset(x: mood == .annoyed ? sin(t * 25) * 1.5 : 0, y: bounce)
    }

    private var bounce: Double {
        switch mood {
        case .sleeping: return 0
        case .working: return sin(t * 6) * 1.5
        case .resting: return sin(t * 2)
        case .cheering: return -abs(sin(t * 7)) * 12
        case .annoyed: return 0
        }
    }

    private var blinking: Bool { t.truncatingRemainder(dividingBy: 4) < 0.15 }

    @ViewBuilder private var eye: some View {
        switch mood {
        case .sleeping:
            Capsule().fill(ink).frame(width: 9, height: 2.5)
        case .cheering:
            Circle().trim(from: 0.5, to: 1)
                .stroke(ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 9, height: 9)
                .offset(y: 2)
        case .annoyed:
            Ellipse().fill(ink).frame(width: 7, height: 4)
        case .working, .resting:
            Ellipse().fill(ink).frame(width: 7, height: blinking ? 1.5 : (mood == .working ? 6 : 9))
        }
    }

    @ViewBuilder private var mouth: some View {
        switch mood {
        case .sleeping:
            Circle().stroke(ink, lineWidth: 1.5).frame(width: 5, height: 5)
        case .working:
            Capsule().fill(ink).frame(width: 10, height: 3)
        case .resting:
            Circle().trim(from: 0, to: 0.5)
                .stroke(ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 14, height: 14)
                .offset(y: -4)
        case .cheering:
            Ellipse().fill(Color(red: 0.6, green: 0.1, blue: 0.1)).frame(width: 12, height: 10)
        case .annoyed:
            Circle().trim(from: 0.5, to: 1)
                .stroke(ink, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                .frame(width: 14, height: 14)
                .offset(y: 6)
        }
    }

    @ViewBuilder private var accessory: some View {
        switch mood {
        case .sleeping:
            ForEach(0..<2, id: \.self) { i in
                let p = (t * 0.5 + Double(i) * 0.5).truncatingRemainder(dividingBy: 1)
                Text("z")
                    .font(.system(size: 10 + p * 6, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.secondary)
                    .opacity(1 - p)
                    .offset(x: 30 + p * 10, y: -30 - p * 24)
            }
        case .working:
            Image(systemName: "hammer.fill")
                .font(.system(size: 18))
                .foregroundStyle(Color.brown)
                .rotationEffect(.degrees(sin(t * 10) * 25), anchor: .bottomLeading)
                .offset(x: 40, y: 20)
        case .resting:
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 16))
                .foregroundStyle(Color.brown)
                .offset(x: 40, y: 30)
        case .cheering:
            ForEach([-38.0, 38.0], id: \.self) { x in
                Image(systemName: "sparkles")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.yellow)
                    .scaleEffect(1 + sin(t * 8) * 0.2)
                    .offset(x: x, y: -34)
            }
        case .annoyed:
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 16))
                .foregroundStyle(Color.red)
                .offset(x: 38, y: -36 - abs(sin(t * 6)) * 4)
        }
    }
}

struct PetView: View {
    @EnvironmentObject var timer: PomodoroTimer
    @EnvironmentObject var settings: SettingsStore
    @EnvironmentObject var distraction: DistractionWatcher
    @EnvironmentObject var history: HistoryManager
    @EnvironmentObject var speech: PetSpeech
    let drag: (_ ended: Bool) -> Void

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20)) { context in
            VStack(spacing: 2) {
                Text(caption(at: context.date))
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(RoundedRectangle(cornerRadius: 10).fill(.regularMaterial))
                    .frame(maxWidth: 184)
                PetFigure(mood: mood(at: context.date), t: context.date.timeIntervalSinceReferenceDate)
            }
        }
        .frame(width: 200, height: 170)
        .onTapGesture(count: 2) { timer.toggle() }
        .gesture(DragGesture().onChanged { _ in drag(false) }.onEnded { _ in drag(true) })
        .contextMenu {
            Button(timer.isRunning ? "Pause" : "Start") { timer.toggle() }
            Button("Stop") { timer.reset() }.disabled(timer.phase == .idle)
            Button("Skip") { timer.skip() }.disabled(timer.phase == .idle)
            Button("+5 min") { timer.addFiveMinutes() }.disabled(timer.phase == .idle)
            Divider()
            Button(timer.taskName.isEmpty ? "Set Task…" : "Task: \(timer.taskName)…") {
                if let name = PetPrompt.taskName(timer.taskName) { timer.taskName = name }
            }
            Toggle("Strict Focus", isOn: $settings.strictFocus)
            Divider()
            Button("How Am I Doing?") { speech.say(history.summary()) }
            Button("Open Timer") { MainWindow.show(tab: "timer") }
            Button("Open Dashboard") { MainWindow.show(tab: "dashboard") }
            Divider()
            Button("Hide Mandor") { settings.showPet = false }
        }
        .help("Double-click to start or pause, drag to move, right-click for more")
    }

    private func cheering(at date: Date) -> Bool {
        timer.lastCompletion.map { date.timeIntervalSince($0) < 4 } ?? false
    }

    // Only while focus is running: breaks and pauses are free time.
    private var distracted: Distraction? {
        timer.isRunning && timer.phase == .work ? distraction.current : nil
    }

    private func blocked(at date: Date) -> Distraction? {
        distraction.lastBlocked.flatMap { date.timeIntervalSince($0.since) < 4 ? $0 : nil }
    }

    private func mood(at date: Date) -> PetMood {
        if cheering(at: date) { return .cheering }
        if blocked(at: date) != nil || distracted != nil { return .annoyed }
        if timer.phase == .idle { return .sleeping }
        return timer.isRunning && timer.phase == .work ? .working : .resting
    }

    private func caption(at date: Date) -> String {
        if let line = speech.current(at: date) { return line }
        if let completed = timer.lastCompletion, cheering(at: date) {
            return PetLines.pick(timer.phase == .work ? PetLines.breakDone : PetLines.focusDone, at: completed)
        }
        if let blocked = blocked(at: date) {
            return PetLines.pick(PetLines.blocked, at: blocked.since, blocked.appName)
        }
        if let distracted {
            return PetLines.pick(PetLines.distracted, at: distracted.since, distracted.appName)
        }
        if timer.phase == .idle { return "Double-click to start\nRight-click for more" }
        return (timer.isRunning ? "" : "Paused ") + timeString(timer.remainingSeconds)
    }
}

final class PetWindowController {
    private var panel: NSPanel?
    private var subscription: AnyCancellable?
    private var follower: AnyCancellable?
    // Kept here, not in @State: the Command Line Tools ship without the SwiftUI macro plugin.
    private var dragStart: (mouse: CGPoint, origin: CGPoint)?

    private let speech = PetSpeech()

    init(timer: PomodoroTimer, settings: SettingsStore, history: HistoryManager, distraction: DistractionWatcher) {
        // receive(on:) defers the first value until the app is running, so no window is made during App.init.
        subscription = settings.$showPet.receive(on: DispatchQueue.main).sink { [weak self] show in
            guard let self else { return }
            if show {
                self.makePanel(timer: timer, settings: settings, history: history, distraction: distraction).orderFrontRegardless()
            } else {
                self.panel?.orderOut(nil)
            }
        }
        follower = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            if settings.petFollows {
                self?.follow()
            }
        }
    }

    // Moves to the active screen, keeping the distance from the bottom-right corner the user dragged him to.
    private func follow() {
        guard let panel, panel.isVisible, dragStart == nil,
              let target = Self.activeScreen()?.visibleFrame,
              let current = Self.screen(containing: CGPoint(x: panel.frame.midX, y: panel.frame.midY))?.visibleFrame,
              target != current else { return }
        var frame = panel.frame
        frame.origin = CGPoint(x: target.maxX - (current.maxX - frame.minX), y: target.minY + (frame.minY - current.minY))
        panel.setFrame(Self.clamped(frame, to: target), display: true)
    }

    // The screen holding the front app's frontmost window, else the mouse's (app with no window on this Space).
    // Window bounds need no screen-recording permission.
    private static func activeScreen() -> NSScreen? {
        frontWindowScreen() ?? screen(containing: NSEvent.mouseLocation)
    }

    private static func frontWindowScreen() -> NSScreen? {
        guard let pid = NSWorkspace.shared.frontmostApplication?.processIdentifier,
              let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]],
              let window = windows.first(where: { $0[kCGWindowOwnerPID as String] as? pid_t == pid && $0[kCGWindowLayer as String] as? Int == 0 }),
              let bounds = (window[kCGWindowBounds as String] as? NSDictionary).flatMap({ CGRect(dictionaryRepresentation: $0) }) else { return nil }
        // CG puts the origin at the primary display's top-left, Cocoa at its bottom-left.
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        return screen(containing: CGPoint(x: bounds.midX, y: primaryHeight - bounds.midY))
    }

    private static func screen(containing point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) }
    }

    private static func clamped(_ frame: NSRect, to screen: NSRect) -> NSRect {
        var frame = frame
        frame.origin.x = min(max(frame.minX, screen.minX), screen.maxX - frame.width)
        frame.origin.y = min(max(frame.minY, screen.minY), screen.maxY - frame.height)
        return frame
    }

    private func makePanel(timer: PomodoroTimer, settings: SettingsStore, history: HistoryManager, distraction: DistractionWatcher) -> NSPanel {
        if let panel { return panel }
        let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 200, height: 170), styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.contentView = NSHostingView(rootView: PetView { [weak self] ended in self?.drag(ended: ended) }
            .environmentObject(timer)
            .environmentObject(settings)
            .environmentObject(distraction)
            .environmentObject(history)
            .environmentObject(speech))
        let restored = panel.setFrameUsingName("MandorPet")
        panel.setFrameAutosaveName("MandorPet")
        var frame = panel.frame
        frame.size = NSSize(width: 200, height: 170)
        if let screen = (Self.screen(containing: CGPoint(x: frame.midX, y: frame.midY)) ?? NSScreen.main)?.visibleFrame {
            if !restored {
                frame.origin = CGPoint(x: screen.maxX - frame.width - 20, y: screen.minY + 20)
            }
            // A saved frame from the older, smaller pet can hang off the edge; keep the whole bubble on screen.
            frame = Self.clamped(frame, to: screen)
        }
        panel.setFrame(frame, display: false)
        self.panel = panel
        return panel
    }

    // Moves the window by the mouse's screen position; SwiftUI's drag translation shifts as the window moves.
    private func drag(ended: Bool) {
        guard let panel, !ended else { dragStart = nil; return }
        let mouse = NSEvent.mouseLocation
        let start = dragStart ?? (mouse, panel.frame.origin)
        dragStart = start
        panel.setFrameOrigin(CGPoint(x: start.origin.x + mouse.x - start.mouse.x, y: start.origin.y + mouse.y - start.mouse.y))
    }
}

enum MandorIcon {
    // Used by scripts/build-dmg.sh to render the .icns source from the same drawing as the pet.
    @MainActor static func writePNG(to path: String) -> Bool {
        let view = ZStack {
            RoundedRectangle(cornerRadius: 185, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.4, green: 0.72, blue: 0.96), Color(red: 0.11, green: 0.33, blue: 0.66)], startPoint: .top, endPoint: .bottom))
                .frame(width: 824, height: 824)
            PetFigure(mood: .cheering, t: 0).scaleEffect(6.2).offset(y: 40)
        }
        .frame(width: 1024, height: 1024)
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        guard let image = renderer.cgImage else { return false }
        let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
        return (try? png?.write(to: URL(fileURLWithPath: path))) != nil
    }
}
