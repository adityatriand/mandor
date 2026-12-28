import AppKit
import Foundation
import Combine

// Checks the public "Mandor updates" Google Drive folder: version.txt names the latest version
// and the Drive file id of each installer (`macos-aarch64=<id>`). Releases replace the files in place, so ids stay put.
final class Updater: ObservableObject {
    @Published private(set) var busy = false
    @Published private(set) var status: String?

    // Drive file id of version.txt in the "Mandor updates" folder.
    private static let versionFileID = "1HtuP-LXUDdXV050VhY0fitaThA_qn76k"

    // nil when run unbundled (`swift run`): there is no installed app to replace.
    static var currentVersion: String? {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
    }

    private static var assetKey: String {
        #if arch(x86_64)
        "macos-x64"
        #else
        "macos-aarch64"
        #endif
    }

    // `tell`: also show the result in an alert, for the menu bar where there is no status line.
    func check(tell: Bool = false) {
        guard !busy else { return }
        guard let current = Self.currentVersion else {
            status = "Updates work in the installed app, not from swift run."
            return
        }
        guard !Self.versionFileID.isEmpty else {
            status = "Updates are not set up in this build."
            return
        }
        busy = true
        status = "Checking…"
        Task { @MainActor in
            // Answered already by the update prompt, so no second alert.
            var quiet = false
            defer {
                busy = false
                if tell, !quiet, let status { Self.inform(status) }
            }
            do {
                let (latest, files) = try await Self.published()
                guard Self.isNewer(latest, than: current) else {
                    status = "Mandor \(current) is the latest version."
                    return
                }
                guard let fileID = files[Self.assetKey] else {
                    status = "Mandor \(latest) is out, but not for this Mac yet."
                    return
                }
                quiet = true
                guard Self.confirm("Mandor \(latest) is available", "You have \(current). Download it and restart Mandor now?") else {
                    status = "Mandor \(latest) is available."
                    return
                }
                status = "Downloading \(latest)…"
                let dmg = try await Self.download(fileID)
                try Self.beginInstall(dmg: dmg)
                NSApp.terminate(nil)
            } catch {
                status = error.localizedDescription
            }
        }
    }

    // MARK: - Drive

    private enum Failure: LocalizedError {
        case status(Int), unreadable, install
        var errorDescription: String? {
            switch self {
            case .status(404): return "No update has been published yet."
            case .status(let code): return "Couldn't check for updates (\(code))."
            case .unreadable: return "Couldn't read the update from Drive."
            case .install: return "The update downloaded, but it could not be installed."
            }
        }
    }

    // First line is the version; later lines are `macos-aarch64=<file id>`.
    private static func published() async throws -> (String, [String: String]) {
        guard let text = String(data: try await bytes(driveURL(versionFileID)), encoding: .utf8) else { throw Failure.unreadable }
        let lines = text.split(whereSeparator: \.isNewline).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        var files: [String: String] = [:]
        for line in lines.dropFirst() {
            let parts = line.split(separator: "=", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            if parts.count == 2, !parts[0].isEmpty, !parts[1].isEmpty { files[parts[0]] = parts[1] }
        }
        return (lines.first ?? "", files)
    }

    static func isNewer(_ latest: String, than current: String) -> Bool {
        func parts(_ raw: String) -> [Int]? {
            let numbers = raw.trimmingCharacters(in: .whitespaces).drop { $0 == "v" }.split(separator: ".").compactMap { Int($0) }
            return numbers.count == 3 ? numbers : nil
        }
        guard let theirs = parts(latest), let mine = parts(current) else { return false }
        return mine.lexicographicallyPrecedes(theirs)
    }

    private static func download(_ fileID: String) async throws -> URL {
        let dest = FileManager.default.temporaryDirectory.appendingPathComponent("Mandor-update.dmg")
        try? FileManager.default.removeItem(at: dest)
        try await bytes(driveURL(fileID)).write(to: dest)
        return dest
    }

    private static func driveURL(_ id: String) -> URL {
        URL(string: "https://drive.usercontent.google.com/download?id=\(id)&export=download&confirm=t")!
    }

    // Large files get an HTML "can't scan for viruses" page first; follow its download link.
    private static func bytes(_ url: URL) async throws -> Data {
        var current = url
        for _ in 0..<3 {
            var request = URLRequest(url: current, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 120)
            request.setValue("Mandor", forHTTPHeaderField: "User-Agent")
            let (data, response) = try await URLSession.shared.data(for: request)
            let code = (response as? HTTPURLResponse)?.statusCode ?? 0
            guard (200..<300).contains(code) else { throw Failure.status(code) }
            guard let next = confirmURL(in: data) else { return data }
            current = next
        }
        throw Failure.unreadable
    }

    private static func confirmURL(in data: Data) -> URL? {
        guard let head = String(data: data.prefix(64), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
              head.hasPrefix("<!doctype html") || head.hasPrefix("<html"),
              let text = String(data: data, encoding: .utf8),
              let start = text.range(of: "https://drive.usercontent.google.com/download") else { return nil }
        let rest = text[start.lowerBound...]
        var link = rest[..<(rest.firstIndex(of: "\"") ?? rest.endIndex)].replacingOccurrences(of: "&amp;", with: "&")
        if !link.contains("confirm=") { link += "&confirm=t" }
        return URL(string: link)
    }

    // MARK: - Install

    // Where to put the new app: over this one, unless it runs from the DMG or a translocated copy.
    private static var target: String {
        let path = Bundle.main.bundleURL.path
        return path.hasPrefix("/Volumes/") || path.contains("/AppTranslocation/") ? "/Applications/Mandor.app" : path
    }

    // A detached script waits for Mandor to quit, swaps the app from the DMG, and reopens it.
    private static func beginInstall(dmg: URL) throws {
        let script = FileManager.default.temporaryDirectory.appendingPathComponent("mandor-update.sh")
        try installScript.write(to: script, atomically: true, encoding: .utf8)
        let kick = Process()
        kick.executableURL = URL(fileURLWithPath: "/bin/bash")
        kick.arguments = ["-c", "nohup /bin/bash \"$0\" \"$1\" \"$2\" \"$3\" >/tmp/mandor-update.log 2>&1 &",
                          script.path, String(ProcessInfo.processInfo.processIdentifier), dmg.path, target]
        try kick.run()
        kick.waitUntilExit()
        guard kick.terminationStatus == 0 else { throw Failure.install }
    }

    private static let installScript = """
    #!/bin/bash
    set -u
    PARENT="$1"; DMG="$2"; TARGET="$3"
    while kill -0 "$PARENT" 2>/dev/null; do sleep 0.3; done
    MOUNT=$(mktemp -d /tmp/mandor-dmg.XXXXXX)
    hdiutil attach -nobrowse -readonly -mountpoint "$MOUNT" "$DMG" >/dev/null || exit 1
    PLACE="rm -rf '$TARGET' && cp -R '$MOUNT/Mandor.app' '$TARGET' && xattr -cr '$TARGET'"
    if ! /bin/bash -c "$PLACE"; then
      osascript -e "do shell script \\"$PLACE\\" with administrator privileges" || { hdiutil detach "$MOUNT" -force >/dev/null; exit 1; }
    fi
    hdiutil detach "$MOUNT" -force >/dev/null
    rm -f "$DMG"
    open "$TARGET"
    """

    private static func inform(_ text: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Mandor updates"
        alert.informativeText = text
        alert.runModal()
    }

    private static func confirm(_ title: String, _ text: String) -> Bool {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = text
        alert.addButton(withTitle: "Update")
        alert.addButton(withTitle: "Later")
        return alert.runModal() == .alertFirstButtonReturn
    }
}
