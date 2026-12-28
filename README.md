<div align="center">

<img src="docs/images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Window controls for macOS Mission Control.

**English** · [简体中文](docs/README/README.zh-CN.md) · [繁體中文](docs/README/README.zh-TW.md) · [日本語](docs/README/README.ja.md) · [Français](docs/README/README.fr.md) · [Deutsch](docs/README/README.de.md) · [Español](docs/README/README.es.md) · [Português](docs/README/README.pt-BR.md) · [Русский](docs/README/README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/overlay-dark.png">
    <img alt="Window controls on a Mission Control thumbnail" src="docs/images/overlay-light.png" width="468">
  </picture>
</p>

Hover a window in Mission Control and CloseUp shows buttons to close,
minimize, or maximize it, hide its app, or quit its app. Mission Control stays
open after each action, so you can move straight on to the next window.

CloseUp is free and open source. It lives in the menu bar and is available in
9 languages.

## Install

```bash
brew install --cask oomol-lab/tap/closeup
```

Or download the DMG from [Releases](https://github.com/oomol-lab/CloseUp/releases):
`arm64` for Apple Silicon, `x86_64` for Intel. Requires macOS 14 or later.

Then open Settings → General from the menu-bar icon and click **Open
Accessibility Settings…** to grant access. CloseUp uses it to find and press
window buttons. It doesn't record your screen.

## Usage

Open Mission Control and move the pointer over a window. You can also
middle-click a thumbnail to close it, or use the keyboard:

| Shortcut | Action |
|---|---|
| ⌘W | Close window |
| ⌘M | Minimize window |
| ⌘F | Maximize window |
| ⌘H | Hide app |
| ⌘Q | Quit app |
| ⌥⌘W | Close all windows |
| ⌥⌘M | Minimize all windows |
| ⌥⌘H | Hide all other apps |

⌘W to ⌘Q act on the window under the pointer. ⌥⌘W and ⌥⌘M act on every window
of that window's app, including ones on other desktops. ⌥⌘H hides every other
app. Shortcuts only work while Mission Control is open, and you can change them
in Settings.

## Settings

Choose which buttons appear, change shortcuts, turn off middle-click or pick a
different middle-click action for specific apps, switch the language, or join
the beta update channel.

To set the middle-click action for the app named in the menu bar, click the
CloseUp icon there. Add apps that live only in the menu bar from Settings.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/settings-general-en-dark.png">
    <img alt="General settings" src="docs/images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/settings-shortcuts-en-dark.png">
    <img alt="Keyboard shortcuts" src="docs/images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Alternatives

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Price | Free | £5 | Free | Paid |
| Open source | Yes | No | Yes | No |
| Actions | Close, minimize, maximize, hide, quit | Close | Close, minimize, maximize | Close, minimize, quit |
| Batch actions | Yes | Close all | ? | ? |
| Custom shortcuts | Yes | ? | No | No |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = not documented. Checked July 2026 against each project's site.

## Build from source

```bash
brew install xcodegen
make build      # Debug build, named "CloseUp Dev"
make dev-cert   # optional: keeps the Accessibility grant across rebuilds
make test
make run
```

The Xcode project is generated from `project.yml`. See
[docs/DESIGN.md](docs/DESIGN.md) for architecture and
[docs/RUNBOOK.md](docs/RUNBOOK.md) for releases.

## License

[GPL-3.0](LICENSE). CloseUp's use of the private Mission Control APIs is
informed by [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl),
[DockDoor](https://github.com/ejbills/DockDoor), and
[alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Thanks to their authors.
