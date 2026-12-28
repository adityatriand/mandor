<div align="center">

<img src="docs/icon.png" alt="Mandor" width="128" />

# Mandor

**A native macOS Pomodoro timer with a little foreman who keeps you on task.**<br />
*Mandor* is Indonesian for the foreman on a construction site. He hammers while you focus, drinks coffee on your breaks, and complains when you open something you shouldn't.

![Version](https://img.shields.io/badge/version-0.2.0-f59e0b)
![Platform](https://img.shields.io/badge/platform-macOS%2014%2B-1b1b2f?logo=apple&logoColor=white)
![Offline](https://img.shields.io/badge/works-offline-2ea44f)
![License](https://img.shields.io/badge/license-MIT-blue)

[Screenshots](#screenshots) · [Download](#download) · [Features](#features) · [Usage](#usage) · [Stats](#stats) · [Settings](#settings) · [Contributing](#contributing) · [License](#license)

</div>

---

## Why Mandor

- **A pet that does something.** His mood follows the timer, and during focus he notices when a distracting app is in front.
- **Private.** No accounts, no servers, no analytics. History and settings stay on your Mac. It only goes online when you press **Check for Updates**.
- **Small and native.** A ~750 KB app with no third-party packages.

## Screenshots

<!-- TODO: add screenshots to docs/screenshots/ -->

| Timer | The foreman | Dashboard |
| :-: | :-: | :-: |
| ![Timer](docs/screenshots/timer.png) | ![The foreman on the desktop](docs/screenshots/foreman.png) | ![Dashboard stats](docs/screenshots/dashboard.png) |
| Progress ring, task name, Skip and +5 min | Floating pet whose mood follows the timer | Focus minutes, totals and top tasks |

## Download

<!-- TODO: link the public "Mandor updates" Drive folder -->

Get `Mandor-macos-aarch64.dmg` (Apple Silicon) from the Mandor updates folder. Once installed, **Check for Updates** keeps it current.

1. Open the DMG and drag **Mandor** onto **Applications**.
2. First launch: **right-click Mandor → Open**. The app is only ad-hoc signed (not notarized), so macOS asks once.
3. Allow notifications when asked.

Requires **macOS 14 Sonoma** or later. To build it yourself, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Features

### Timer

- **Pomodoro cycle.** Focus, short break, and a long break after N focus sessions, starting each phase automatically.
- **Progress ring.** Coloured by phase (orange focus, green short break, blue long break), with dots for the sessions done in this cycle.
- **Task name.** "What are you working on?" is saved with every session. Press Return to start.
- **Skip / +5 min.** Skip a phase without recording it, or extend the current one by 5 minutes.
- **Accurate time.** The countdown works from a fixed end time, so it never drifts and catches up after sleep.
- **Notifications.** A banner and sound when a phase ends, even while the app is in front.

### The foreman (desktop pet)

- **Always on top.** A small floating window on every Space and over full-screen apps. Drag him anywhere.
- **Moods.** Asleep when idle, hammering during focus, coffee on breaks and pauses, bouncing with sparkles when a phase ends, frowning when you're distracted.
- **Speech lines.** Mixed Indonesian and English, e.g. *"Istirahat dulu, Bos!"*, *"Helm dipakai, gas lagi!"*, *"Nanti aja buka TV-nya."*
- **Follows you.** With two screens, he moves to the screen of the window you're using, keeping the corner offset you gave him.
- **Run everything from him.** Double-click to start or pause. Right-click to stop, skip, add 5 minutes, set the task, turn on Strict Focus, open the timer or dashboard, or hide him.
- **Ask how you're doing.** Right-click → **How Am I Doing?** and he tells you today's sessions and focus time, the last 7 days, and your top task.
- **The pet is the front door.** While he's out, Mandor starts with only the pet; the timer window opens when you ask for it.

### Distraction check

- **Distracting apps.** Mark apps such as Discord, Steam, Apple TV or Spotify. While one is in front during focus, he complains.
- **Focus apps.** Or flip it: register your work apps (Telegram, VS Code, Terminal…), and anything else in front counts as a distraction.
- **Any app.** The list shows open apps, and **Add App…** picks any app from `/Applications`, even closed ones.

- **Strict Focus.** Turn it on from the pet's menu or Settings, and during focus a distracting app is hidden the moment it comes to the front, with a word from the foreman.

> [!NOTE]
> Mandor sees which **app** is in front, not which website. YouTube in Chrome counts as "Chrome".

### Menu bar

- A live countdown with a phase icon (hammer for focus, coffee for a break, pause when paused), or a plain timer icon when idle.
- Menu: current phase and task, Start/Pause, Skip, +5 min, Reset, Open Mandor, Settings…, Show/Hide the pet, Quit.

## Usage

| To… | Do this |
| :-- | :-- |
| Start or pause | **Start** in the window, Return in the task field, double-click the pet, or the menu bar menu |
| Name what you're doing | Right-click the pet → **Set Task…**, or type in *What are you working on?* in the window |
| Stop | Right-click the pet → **Stop**, or **Reset** in the window |
| Block distractions | Right-click the pet → **Strict Focus** |
| See your stats | Right-click the pet → **How Am I Doing?** or **Open Dashboard** |
| Skip a phase / add time | **Skip** or **+5 min** under the timer, in the pet's right-click menu, or in the menu bar menu |
| Open settings | The gear at the window's top-right, **Settings…** in the menu bar menu, or **⌘,** |
| Move the pet | Drag him; he remembers the spot |
| Hide the pet | Right-click → **Hide Mandor**, or the menu bar menu |
| Open the timer window | Right-click the pet → **Open Timer**, click Mandor in the Dock, or **Open Mandor** in the menu bar menu |

## Stats

The **Dashboard** tab shows:

- **Focus minutes per day** for the last 7 days (bar chart)
- **Total focus sessions** and **total focus time**, all time
- **Top tasks** of the last 7 days, by minutes

Only finished phases are recorded. Skipped phases and resets are not.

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

Each session stores its start time, length, phase and task name. Export or import history as JSON through the clipboard in Settings → History. Import and Clear ask before replacing anything.

### Updates

**Check for Updates** (menu bar menu, or Settings → Updates) is the only time Mandor goes online. It reads a small version file from a public Google Drive folder and, if a newer version is there and you agree, downloads it, replaces the app and reopens it. Nothing about you or your sessions is sent.

## Contributing

Issues and pull requests are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE) © 2026 Aditya Tri Ananda. Contributions are accepted under the same license.
