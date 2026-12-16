<p align="center">
  <img src=".github/readme/icon.png" width="112" alt="Fractile">
</p>

<h1 align="center">Fractile</h1>

<p align="center">Tiling windows for macOS that remember where everything goes.</p>

<p align="center">
  <a href="https://github.com/pmorris24/fractile/releases/latest/download/Fractile.dmg"><img src="https://img.shields.io/github/v/release/pmorris24/fractile?style=flat-square&label=Download&color=ff6a3d" alt="Download"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-1d1d1f?style=flat-square&logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Apple%20silicon-arm64-ff6a3d?style=flat-square" alt="Apple silicon">
  <img src="https://img.shields.io/badge/Engine-Rust-ff6a3d?style=flat-square&logo=rust" alt="Rust">
  <img src="https://img.shields.io/badge/Notarized-Apple-ff6a3d?style=flat-square" alt="Notarized by Apple">
</p>

<p align="center">
  <a href="https://pmorris24.github.io/fractile/">Website</a> ·
  <a href="https://github.com/pmorris24/fractile/releases/latest/download/Fractile.dmg">Download</a> ·
  <a href="docs/configuration.md">Docs</a>
</p>

Fractile tiles your Mac's windows into workspaces across every screen. Switch with a key, move
windows by dragging, and find everything where you left it, even after a restart, a reboot, or
unplugging your monitors.

![Fractile's setup: every connected screen in its real arrangement, with the workspaces on each and the apps open in them](.github/readme/arrange.png)

## Features

- **Automatic tiling.** New windows split the screen on their own, in Dwindle or Columns layouts.
  Drag to reorder or nest, resize with the mouse or keyboard, and balance with one key.
- **Workspaces on every screen.** Ten numbered workspaces plus named ones from A to Z, spread
  across your displays. Switch with `Option+1` through `Option+0`, or a three-finger swipe.
- **Remembers everything.** Layouts, workspaces and each app's window placements survive
  restarts, reboots and unplugging displays; an unplugged monitor's workspaces wait for it.
- **Drag-and-drop setup.** Settings shows your real screen arrangement. Drag workspaces between
  monitors, and drag apps, or single windows, between workspaces.
- **Workspace HUD.** A capsule shows every workspace and its apps as you switch, at the top,
  bottom, left or right edge, so it clears your Dock.
- **Live Dock icon.** The icon's windows trade places each time you switch workspaces.
- **Tabs to workspaces.** Send a browser, Finder or terminal tab to another workspace as its own
  window.
- **Floats and pins.** Small utilities and Playwright/Puppeteer test browsers float by default; pin a floating window on every workspace.
- **Automatic updates.** The downloaded app checks hourly, downloads in the background, and
  installs on Install & restart, after putting every window back.
- **Safe by design.** No System Integrity Protection changes. Pausing or quitting restores every
  window, and a crash recovers on the next launch.
- **A CLI.** `fractile ctl` drives everything over a user-only local socket.

## Install

> [!WARNING]
> Quit AeroSpace, yabai, Amethyst, Rectangle and every other window manager first. Two managers
> would keep moving the same windows.

1. [Download Fractile.dmg](https://github.com/pmorris24/fractile/releases/latest/download/Fractile.dmg)
   (macOS 14 or later, Apple silicon, notarized by Apple). Open it and drag Fractile to
   Applications.
2. Open Fractile and choose **Allow**, then turn Fractile on in **System Settings › Privacy &
   Security › Accessibility**. If Stage Manager, macOS edge tiling or another window manager is
   on, the setup lists it with **Turn off** or **Quit**.
3. **Your workspaces** shows where your open windows would go. Drag apps to move them, then press
   **Arrange & start**, or **Skip** to leave every window where it is.
4. **Try it** teaches four shortcuts on a miniature desktop: `⌥2` and `⌥1` switch workspaces,
   `⌥⇧Space` floats a window, and `⌥⇧F` turns Fullscreen Layout on and off.

Nothing moves until you press **Arrange & start**. **Undo & restore** pauses tiling and puts every
window back.

### Build from source

Requirements: macOS, Xcode command-line tools, Rust 1.100.0, and your own `Developer ID
Application` signing identity. Source builds don't update themselves.

```sh
./scripts/install-app.sh
```

It builds and signs `target/Fractile.app` (set `FRACTILE_CODESIGN_IDENTITY` to pick the identity),
installs it at `/Applications/Fractile.app`, links the CLI to `~/.local/bin/fractile`, and opens
the app. Put `~/.local/bin` on your `PATH`.

## Usage

Core controls:

| Keys | Action |
| --- | --- |
| `Option+1` ... `Option+9`, `Option+0` | Switch to workspace 1 ... 10 |
| `Option+Shift+1` ... `Option+Shift+0` | Move the focused window to workspace 1 ... 10 |
| `Option+A` ... `Option+Z` | Switch to a configured named workspace |
| `Option+Shift+A` ... `Option+Shift+Z` | Move the focused window to a configured named workspace |
| `Option+Tab` | Focus the workspace focused before this one, on any display |
| `Option+Shift+Tab` | Move the focused workspace to the next display |
| Option-backtick | Focus the next window in the workspace, tiled or floating |
| Option-Shift-backtick | Focus the previous window in the workspace |
| `Option+H/J/K/L` | Focus left/down/up/right |
| `Option+Shift+H/J/K/L` | Move the focused tile left/down/up/right |
| `Option+/` | Toggle the active layout's root split axis |
| `Option+-`, `Option+=` | Shrink/grow the focused tile by 50 pixels |
| `Option+Shift+F` | Toggle Fullscreen Layout without native fullscreen |
| `Option+Shift+Space` | Float the focused window above the tiles, or tile it again |
| Three-finger swipe left/right | Next/previous occupied workspace on the display under the pointer |

The swipe shares three fingers with macOS's "Swipe between full-screen applications"; set that to
four fingers or off in Trackpad settings so only one of them moves, or keep it: turn on **Swipe switch** in
Settings › Labs, then turn off **Swipe to switch workspace** in Settings › Shortcuts. If you use
Accessibility's three-finger drag, macOS moves its own swipes to four fingers; turn on **Four-finger
swipe** in Settings › Labs to move Fractile's swipe to four fingers too. Like macOS Spaces, the swipe follows
Natural scrolling: with it off, swiping right goes to the next workspace.

Every shortcut can be rebound in `config.toml`'s `[shortcuts]` table, for example to match a Linux
tiling setup; see [Configuration › Shortcuts](docs/configuration.md#shortcuts).

Character shortcuts follow the active macOS keyboard layout. Workspace digits remain the physical
ANSI number row, and Tab remains physical Tab. See [Controls](docs/controls.md) for drag, resize,
balance, CLI, and socket behavior.

By default (`settings.layout = "dwindle"`), each new window splits the focused (or most recently
added) tile along its longer side—side by side then alternating vertically on landscape displays,
and top-to-bottom first on portrait monitors. Set `settings.layout = "columns"` (or pick
`Columns` in **Settings › Layout**) to add new windows as equal siblings instead. When an app closes its last window,
neighboring tiles can expand as soon as the app confirms the close. When apps refuse to fit side by side,
Fractile can temporarily stack adjacent tiles and restore the requested split when space allows.

Commands and completed gestures wait in arrival order when the worker is busy; repeated resize or
focus commands are not collapsed into one. Workspace switches keep the outgoing windows visible if
incoming parked windows cannot finish restoring. Parking targets are checked against every attached
display, including middle displays in three-display arrangements.

```sh
fractile ctl status
fractile ctl switch 2
fractile ctl move 7
fractile ctl move-tab 2
fractile ctl layout
fractile ctl float
fractile ctl pin
fractile ctl balance
fractile ctl pause
fractile ctl resume
```

## Screenshots

**Screens.** Every display in its real arrangement, its workspaces, and the apps and windows in
each. Drag a workspace to another monitor, or an app or single window to another workspace.

![Settings › Screens: three displays with their workspaces and the apps in each, plus floating apps](.github/readme/screens.png)

**Workspace HUD.** When you switch, a bar shows that screen's workspaces and the apps in each,
with the one you're on highlighted.

<p align="center"><img src=".github/readme/hud.png" width="520" alt="The Workspace HUD: workspace 1 highlighted with Terminal, Safari and Notes, then workspaces 2, 3 and 5 with their apps"></p>

**Layout.** Dwindle or Columns, window gaps, and a single-window width for wide displays, over a
live preview.

![Settings › Layout: a live preview of the tiling, with layout, gap and wide-display settings](.github/readme/layout.png)

## Configure

Fractile reads `~/Library/Application Support/Fractile/config.toml` at startup and reloads rule,
display, and HUD (on/off, style, and screen edge) edits automatically when the file changes. See the exact current schema and
[config.example.toml](config.example.toml) in [Configuration](docs/configuration.md).

```sh
fractile config-check "$HOME/Library/Application Support/Fractile/config.toml"
fractile displays
```

## Recover Or Remove

Use `fractile ctl pause` or `fractile ctl quit` and wait for `fractile ctl status` or process exit to
confirm that restoration completed **before** removing the app or state. Do not delete
`parked-windows.json` as an early troubleshooting step: it records where off-screen parked windows
must return.

After a crash, recorded parked windows missing from otherwise valid workspace state are restored
before automatic reconciliation resumes. Recovery metadata stays intact until restoration and its
durable removal succeed.

Follow [Recovery](docs/recovery.md) for stuck or crashed processes and safe uninstall instructions.

## Documentation

- [Configuration](docs/configuration.md)
- [Controls](docs/controls.md)
- [Recovery and uninstall](docs/recovery.md)
- [Security and privacy](docs/security-and-privacy.md)
- [Compatibility](docs/compatibility.md)
- [Known limitations](docs/limitations.md)
- [Development](docs/development.md)
- [Contributing](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [Historical implementation plan](PLAN.md) and [historical research](docs/RESEARCH.md)

## Status

Early, at version 0.1. Fractile runs on Apple silicon Macs with macOS 14 or later. Read
[Compatibility](docs/compatibility.md) and [Known limitations](docs/limitations.md) before relying
on it.

## Contributing

We don't take pull requests. [Open an issue](https://github.com/pmorris24/fractile/issues)
describing the bug or idea.

## License

MIT
