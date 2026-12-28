<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Fensterknöpfe für Mission Control auf macOS.

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Français](README.fr.md) · **Deutsch** · [Español](README.es.md) · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Fensterknöpfe auf einer Mission-Control-Miniatur" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Wenn Sie in Mission Control den Zeiger über ein Fenster bewegen, zeigt CloseUp Knöpfe, mit denen Sie das Fenster schließen, im Dock ablegen oder maximieren und die App ausblenden oder beenden. Mission Control bleibt nach jeder Aktion offen, sodass Sie direkt mit dem nächsten Fenster weitermachen können.

CloseUp ist kostenlos und Open Source, läuft in der Menüleiste und ist in 9 Sprachen verfügbar.

## Installation

```bash
brew install --cask oomol-lab/tap/closeup
```

Oder laden Sie das DMG unter [Releases](https://github.com/oomol-lab/CloseUp/releases) herunter: `arm64` für Apple Silicon, `x86_64` für Intel. Voraussetzung ist macOS 14 oder neuer.

Öffnen Sie danach über das Menüleistensymbol Einstellungen → Allgemein und klicken Sie auf **Bedienungshilfen-Einstellungen öffnen…**, um den Zugriff zu erlauben. CloseUp findet und drückt damit die Fensterknöpfe. Der Bildschirm wird nicht aufgezeichnet.

## Verwendung

Öffnen Sie Mission Control und bewegen Sie den Zeiger über ein Fenster. Sie können eine Miniatur auch per Mittelklick schließen oder die Tastatur verwenden:

| Kurzbefehl | Aktion |
|---|---|
| ⌘W | Fenster schließen |
| ⌘M | Fenster im Dock ablegen |
| ⌘F | Fenster maximieren |
| ⌘H | App ausblenden |
| ⌘Q | App beenden |
| ⌥⌘W | Alle Fenster schließen |
| ⌥⌘M | Alle Fenster im Dock ablegen |
| ⌥⌘H | Andere Apps ausblenden |

⌘W bis ⌘Q wirken auf das Fenster unter dem Zeiger. ⌥⌘W und ⌥⌘M wirken auf alle Fenster seiner App, auch auf anderen Schreibtischen. ⌥⌘H blendet alle anderen Apps aus. Die Kurzbefehle funktionieren nur bei geöffnetem Mission Control und lassen sich in den Einstellungen ändern.

## Einstellungen

Wählen Sie, welche Knöpfe erscheinen, ändern Sie Kurzbefehle, schalten Sie den Mittelklick aus oder legen Sie für bestimmte Apps eine andere Mittelklick-Aktion fest, wechseln Sie die Sprache oder nutzen Sie den Beta-Updatekanal.

Um die Mittelklick-Aktion der App festzulegen, deren Name in der Menüleiste steht, klicken Sie dort auf das CloseUp-Symbol. Apps, die nur in der Menüleiste laufen, fügen Sie in den Einstellungen hinzu.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="Allgemeine Einstellungen" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="Tastaturkurzbefehle" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Alternativen

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Preis | Kostenlos | £5 | Kostenlos | Kostenpflichtig |
| Open Source | Ja | Nein | Ja | Nein |
| Aktionen | Schließen, im Dock ablegen, maximieren, ausblenden, beenden | Schließen | Schließen, im Dock ablegen, maximieren | Schließen, im Dock ablegen, beenden |
| Sammelaktionen | Ja | Alle schließen | ? | ? |
| Eigene Kurzbefehle | Ja | ? | Nein | Nein |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = nicht dokumentiert. Stand Juli 2026, geprüft auf der Website des jeweiligen Projekts.

## Aus dem Quellcode bauen

```bash
brew install xcodegen
make build      # Debug-Build mit dem Namen „CloseUp Dev“
make dev-cert   # optional: Bedienungshilfen-Freigabe bleibt über Neubauten erhalten
make test
make run
```

Das Xcode-Projekt wird aus `project.yml` erzeugt. Zur Architektur siehe [DESIGN.md](../DESIGN.md), zu Releases [RUNBOOK.md](../RUNBOOK.md).

## Lizenz

[GPL-3.0](../../LICENSE). Wie CloseUp die privaten Mission-Control-APIs nutzt, orientiert sich an [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl), [DockDoor](https://github.com/ejbills/DockDoor) und [alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Danke an deren Autorinnen und Autoren.
