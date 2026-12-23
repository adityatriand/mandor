<div align="center">

<img src="docs/icon.png" alt="Mandor" width="128" />

# Mandor

**A native macOS Pomodoro timer with a little foreman who keeps you on task.**<br />
*Mandor* is Indonesian for the foreman on a construction site. He hammers while you focus, drinks coffee on your breaks, and complains when you open something you shouldn't.

![Version](https://img.shields.io/badge/version-0.1.0-f59e0b)
![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-1b1b2f?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-5.9-f05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI%20%2B%20AppKit-0a84ff)
![Dependencies](https://img.shields.io/badge/dependencies-none-2ea44f)
![Offline](https://img.shields.io/badge/works-100%25%20offline-2ea44f)
![License](https://img.shields.io/badge/license-MIT-blue)
![Last commit](https://img.shields.io/github/last-commit/adityatriand/mandor)
![Code size](https://img.shields.io/github/languages/code-size/adityatriand/mandor)
![Top language](https://img.shields.io/github/languages/top/adityatriand/mandor)

[Features](#features) · [Install](#install) · [Usage](#usage) · [Stats](#stats) · [Settings](#settings) · [Development](#development) · [Architecture](#architecture) · [Contributing](#contributing) · [License](#license)

</div>

---

## Why Mandor

- **A pet that does something.** The foreman isn't decoration. His mood follows the timer, and during focus he notices when a distracting app is in front.
- **Private.** No accounts, no servers, no analytics. History and settings stay on your Mac.
- **Small and native.** About 1,200 lines of Swift, no third-party packages, a ~750 KB DMG. It builds with the Xcode Command Line Tools alone.

## Features

### Timer
| | |
| :-- | :-- |
| ⏱️ **Pomodoro cycle** | Focus → short break → … → long break after N focus sessions, starting each phase automatically |
| 🎯 **Progress ring** | Coloured by phase (orange focus, green short break, blue long break), with dots for the sessions done in this cycle |
| 📝 **Task name** | "What are you working on?" is saved with every session. Press Return to start |
| ⏭️ **Skip / +5 min** | Skip a phase without recording it, or extend the current one by 5 minutes |
| 🕐 **Accurate time** | The countdown works from a fixed end time, so it never drifts and catches up after sleep |
| 🔔 **Notifications** | A banner and sound when a phase ends, even while the app is in front |

### The foreman (desktop pet)
| | |
| :-- | :-- |
| 🦺 **Always on top** | A small floating window on every Space and over full-screen apps. Drag him anywhere |
| 😴 **Moods** | Asleep when idle · hammering during focus · coffee on breaks and pauses · bouncing with sparkles when a phase ends · frowning when you're distracted |
| 💬 **Speech lines** | Mixed Indonesian and English, e.g. *"Istirahat dulu, Bos!"*, *"Helm dipakai, gas lagi!"*, *"Nanti aja buka TV-nya."* |
| 🖥️ **Follows you** | With two screens, he moves to the screen of the window you're using, keeping the corner offset you gave him |
| 🖱️ **Controls** | Double-click to start or pause · right-click for Start/Pause, Skip, +5 min, Reset, Hide |

### Distraction check
| | |
| :-- | :-- |
| 🚫 **Distracting apps** | Mark apps such as Discord, Steam, Apple TV or Spotify. While one is in front during focus, he complains |
| ✅ **Focus apps** | Or flip it: register your work apps (Telegram, VS Code, Terminal…), and **anything else** in front counts as a distraction |
| ➕ **Any app** | The list shows open apps, and **Add App…** picks any app from `/Applications`, even closed ones |

> [!NOTE]
> Mandor sees which **app** is in front, not which website. YouTube in Chrome counts as "Chrome".

### Menu bar
- A live countdown with a phase icon (🔨 focus, ☕ break, ⏸ paused), or a plain timer icon when idle
- Menu: current phase and task, Start/Pause, Skip, +5 min, Reset, Open Mandor, Settings…, Show/Hide the pet, Quit

## Install

1. Download [`dist/Mandor.dmg`](dist/Mandor.dmg) from this repo (Apple Silicon), or [build it yourself](#build-the-dmg).
2. Open the DMG and drag **Mandor** onto **Applications**.
3. First launch: **right-click Mandor → Open**. The app is only ad-hoc signed (not notarized), so macOS asks once.
4. Allow notifications when asked.

Requires **macOS 14 Sonoma** or later. The DMG is built for the Mac that builds it (Apple Silicon here).

## Usage

| To… | Do this |
| :-- | :-- |
| Start or pause | **Start** in the window, Return in the task field, double-click the pet, or the menu bar menu |
| Name what you're doing | Type in *What are you working on?* before starting |
| Skip a phase / add time | **Skip** or **+5 min** under the timer, in the pet's right-click menu, or in the menu bar menu |
| Open settings | ⚙️ at the window's top-right, **Settings…** in the menu bar menu, or **⌘,** |
| Move the pet | Drag him; he remembers the spot |
| Hide the pet | Right-click → **Hide Mandor**, or the menu bar menu |
| Get the window back | Click Mandor in the Dock, or **Open Mandor** in the menu bar menu |

## Stats

The **Dashboard** tab shows:

- **Focus minutes per day** for the last 7 days (bar chart)
- **Total focus sessions** and **total focus time**, all time
- **Top tasks** of the last 7 days, by minutes

Only finished phases are recorded. Skipped phases and resets are not. Each session stores its start time, length, phase and task name.

## Settings

| Section | Option | Default |
| :-- | :-- | :-- |
| Durations | Focus · Short break · Long break | 25 · 5 · 15 min |
| | Sessions before long break | 4 |
| Pet | Show Mandor on the desktop | On |
| | Follow me to the screen I'm using | On |
| Distracting apps | Complain about: *apps marked distracting* / *any app that is not a focus app* | Apps marked distracting |
| | Distracting list | Discord, Steam, Apple TV, Spotify |
| | Focus list | Telegram, Finder, Terminal, VS Code |
| History | Saved sessions · Export to Clipboard · Import from Clipboard · Clear… | — |

Duration changes apply from the next phase.

### Your data

| What | Where |
| :-- | :-- |
| Session history (JSON) | `~/Library/Application Support/Mandor/history.json` |
| Settings and window positions | `defaults read com.mandor.app` |

Export or import history as JSON through the clipboard in Settings → History. Import and Clear ask before replacing anything.

## Development

### Requirements

- macOS 14+
- Swift 5.9+: the **Xcode Command Line Tools** are enough (`xcode-select --install`). Xcode is optional.

### Run

```sh
swift run
```

Run this way, outside an `.app` bundle, notifications fall back to a beep because macOS only allows them for bundled apps. Use the DMG build to test notifications.

### Build the DMG

```sh
./scripts/build-dmg.sh                 # → dist/Mandor.dmg
VERSION=0.2.0 ./scripts/build-dmg.sh   # set the bundle version
```

The script:
1. builds a release binary
2. renders the app icon from the same drawing as the pet (`Mandor --render-icon`)
3. writes `Info.plist`
4. ad-hoc signs the app
5. packs `Mandor.app` and an `Applications` link into a compressed DMG

It never installs into `/Applications`.

### Notes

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

## Contributing

Issues and pull requests are welcome.

1. **Open an issue first** for anything bigger than a small fix, so we can agree on the approach.
2. **Fork and branch** from `main`, e.g. `feature/launch-at-login` or `fix/pet-position`.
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
5. **Open a pull request** against `main`. Say what changed and why, how you tested it, and add a screenshot for UI changes.

Please don't commit `.build/`. Leave `dist/Mandor.dmg` alone too; it's rebuilt and committed when a version is cut.

## License

[MIT](LICENSE) © 2026 Aditya Tri Ananda. Contributions are accepted under the same license.
