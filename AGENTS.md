# Mandor — agent guide

For AI coding agents (and humans) contributing to Mandor. Read [README.md](README.md) and [CONTRIBUTING.md](CONTRIBUTING.md) first; this file is the short, strict version.

## What this project is

A native macOS Pomodoro timer with a desktop pet (the foreman) that reacts to the timer and to distracting apps. Swift 5.9, SwiftUI + AppKit, macOS 14+, built with the Xcode Command Line Tools (Xcode is optional). Offline except for Check for Updates, which the user starts: no accounts, no servers, no analytics, and no third-party packages (`Package.swift` has one executable target and no dependencies).

## Structure

```
Sources/Mandor/
  MandorApp.swift        App entry: wires all models once in init(), main Window, Settings, MenuBarExtra, --render-icon
  Models/                PomodoroTimer (phase state machine), SettingsStore (UserDefaults-backed preferences)
  Services/              HistoryManager (history.json in Application Support), NotificationService, DistractionWatcher, Updater (Drive version.txt)
  Views/                 ContentView, DashboardView (Swift Charts), SettingsView, PetView (foreman, PetWindowController, app icon)
scripts/build-dmg.sh     Release build → Mandor.app → dist/Mandor.dmg (version from VERSION)
scripts/release.sh       Maintainer release: bump VERSION, build, publish to the Drive updates folder
docs/                    README images (icon; screenshots go in docs/screenshots/)
```

## Commands

```sh
swift build                 # must compile without errors before any PR
swift run                   # run unbundled (notifications fall back to a beep)
./scripts/build-dmg.sh      # bundled app in dist/; use it to test notifications and the pet
```

There is no test target. Check changes by building and using the running app.

## Conventions and patterns

- **No `@State` or `@Observable`.** The Command Line Tools ship without the SwiftUI macro plugin, so they don't compile. Use:
  - `final class …: ObservableObject` with `@Published` (`private(set)` when only the model writes it);
  - `@AppStorage` for small view preferences (e.g. `"Mandor.tab"`);
  - AppKit controllers for view state that would otherwise need `@State` (pet drag state lives in `PetWindowController`);
  - `NSAlert` instead of `.confirmationDialog`.
- **Wiring:** models are created once in `MandorApp.init()` and passed to views with `.environmentObject(...)`, so the menu bar and pet work before the main window opens. Don't create models inside views.
- **Dependencies by init:** services get what they need through their initializer (`PomodoroTimer(settings:history:notifications:)`), not singletons.
- **Settings:** add a key to `SettingsStore.Key` (prefix `Mandor.`) and persist in the property's `didSet`.
- **History format:** `SessionRecord` is stored as JSON. New fields must be optional so older history still decodes.
- **Drawn in code:** the foreman and the app icon are SwiftUI shapes and SF Symbols. Don't add image assets for them.
- **Timer accuracy:** the countdown works from a fixed end date. Keep it that way; don't count ticks.
- **Comments** only explain *why*, in one line. Use `// MARK: -` to group sections in longer files.

## Do and don't

- Do keep changes small and native; use Apple frameworks only.
- Do test what you touched in the running app (two screens if it involves the pet).
- Don't add Swift packages or other dependencies.
- Don't commit `.build/` or `dist/`.
- Don't change `VERSION`, `scripts/release.sh` or the update file id; that's the maintainer's release step.
- Don't add networking, telemetry or accounts. Data stays on the Mac. The only network call is Check for Updates, and only when the user asks.

## Branches and commits

- Branch from `main`: `feat/<short-name>`, `fix/<short-name>`, `docs/…`, `refactor/…`, `chore/…`.
- Commit messages: `type: summary` in the imperative, lower case, no trailing period, about 72 characters max (e.g. `fix: keep the pet on screen after a display change`). Types: `feat`, `fix`, `docs`, `refactor`, `perf`, `chore`.
- One logical change per commit.

## Pull requests

Open against `main`. Keep it small and focused on one thing. Say what changed and why, how you tested it, and add a screenshot for UI changes. Open an issue first for anything bigger than a small fix.

## Releases

Maintainer only. Bumping the version and publishing to the Drive updates folder are not part of a contribution. See [CONTRIBUTING.md](CONTRIBUTING.md).
