# Contributing to Mandor

Thanks for helping. This page covers how to report problems, how to build and run Mandor, and how to send a change.

Using an AI coding agent? Point it at [AGENTS.md](AGENTS.md).

## Reporting bugs and ideas

Open a [GitHub issue](https://github.com/adityatriand/mandor/issues). For a bug, include your macOS version, what you did, what you expected and what happened. A screenshot helps for anything visual.

## Requirements

- macOS 14+
- Swift 5.9+: the **Xcode Command Line Tools** are enough (`xcode-select --install`). Xcode is optional.

## Run

```sh
swift run
```

Run this way, outside an `.app` bundle, notifications fall back to a beep because macOS only allows them for bundled apps. Use the DMG build to test notifications.

## Build the DMG

```sh
./scripts/build-dmg.sh                 # → dist/Mandor.dmg, version from the VERSION file
VERSION=0.2.0 ./scripts/build-dmg.sh   # override the bundle version
```

The script:
1. builds a release binary
2. renders the app icon from the same drawing as the pet (`Mandor --render-icon`)
3. writes `Info.plist`
4. ad-hoc signs the app
5. packs `Mandor.app` and an `Applications` link into a compressed DMG

It never installs into `/Applications`.

Anyone can build the DMG locally to try a change. `dist/` is never committed.

## Release

> [!NOTE]
> Maintainer only. Publishing needs write access to this repository and the Google Drive folder that serves updates. Contributors don't need this section.

Installed copies update themselves: **Check for Updates** reads `version.txt` from the public "Mandor updates" Drive folder, downloads `Mandor-macos-aarch64.dmg`, swaps the app after Mandor quits, and reopens it (`Sources/Mandor/Services/Updater.swift`). `version.txt` is the version on the first line, then `macos-aarch64=<Drive file id of the DMG>`.

```sh
./scripts/release.sh                 # bump the patch, commit, push, build, upload with rclone, write version.txt
./scripts/release.sh minor           # bump the minor (or major) instead
./scripts/release.sh --manual        # same through the build, then copy the DMG and a version.txt sample into ~/Downloads
./scripts/release.sh --finish        # after a manual upload: write version.txt with rclone, then delete dist/
```

The version lives in `VERSION`; the bump also updates the README badge and commits `Bump to x.y.z.`. The rclone remote is named `mandor`, rooted at the Drive folder. Replace files on Drive in place (Manage versions → Upload new version): a second copy gets a new id and breaks updates. `--manual` doesn't touch `version.txt`, so installed apps aren't offered the new version before the DMG is there.

## Notes

- **No `@State`.** The Command Line Tools ship without the SwiftUI macro plugin, so `@State`/`@Observable` don't compile here. View state lives in `ObservableObject`s, `@AppStorage`, or AppKit controllers (the pet's drag state is in `PetWindowController`), and confirmations use `NSAlert`.
- **Everything is drawn in code.** The foreman and the app icon are SwiftUI shapes and SF Symbols, with no image assets.

## Architecture

```
Sources/Mandor/
├─ MandorApp.swift              App entry: main window, Settings, menu bar; Dock reopen; --render-icon
├─ Models/
│  ├─ PomodoroTimer.swift       Phase state machine, end-date countdown, skip / +5 min, records sessions
│  └─ SettingsStore.swift       Preferences backed by UserDefaults
├─ Services/
│  ├─ HistoryManager.swift      Session history as JSON in Application Support; export / import
│  ├─ NotificationService.swift Notification banners (beep fallback outside a bundle)
│  └─ DistractionWatcher.swift  Watches the front app against the distracting / focus lists
└─ Views/
   ├─ ContentView.swift         Timer page (ring, task, controls) and Timer / Dashboard switch
   ├─ DashboardView.swift       7-day chart, totals, top tasks (Swift Charts)
   ├─ SettingsView.swift        Grouped settings form, app picker
   └─ PetView.swift             The foreman drawing, moods, speech lines, floating panel, follow-me, app icon
scripts/build-dmg.sh            Release build → .app → DMG
```

```mermaid
flowchart LR
    Settings[SettingsStore] --> Timer[PomodoroTimer]
    Timer --> History[HistoryManager]
    Timer --> Notify[NotificationService]
    Settings --> Watcher[DistractionWatcher]
    Timer --> Pet[PetView / PetWindowController]
    Watcher --> Pet
    Timer --> UI[ContentView · MenuBarExtra]
    History --> Dash[DashboardView]
```

## Making a change

1. **Open an issue first** for anything bigger than a small fix, so we can agree on the approach.
2. **Fork and branch** from `main`, e.g. `feat/launch-at-login` or `fix/pet-position`.
3. **Make the change:**
   - Keep it small and native. No third-party packages unless there is no other way.
   - Match the existing style: SwiftUI views, `ObservableObject` models, comments only for the *why*.
   - Don't use `@State` or `@Observable`. They don't compile with the Command Line Tools ([Notes](#notes)).
4. **Check it:**
   ```sh
   swift build                 # must compile without errors
   ./scripts/build-dmg.sh      # run the bundled app to test notifications and the pet
   ```
   Test what you touched in the running app, on two screens if it involves the pet.

Please don't commit `.build/` or `dist/`, and don't change `VERSION`; versions are bumped by the release script.

## Pull requests

Open the pull request against `main`. Keep it small and focused on one thing. Say what changed and why, how you tested it, and add a screenshot for UI changes.

## License

By contributing, you agree that your contributions are licensed under the [MIT License](LICENSE), the same as the project.
