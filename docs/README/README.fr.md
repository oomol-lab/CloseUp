<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Des boutons de fenêtre dans Mission Control sur macOS.

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · **Français** · [Deutsch](README.de.md) · [Español](README.es.md) · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Boutons de fenêtre sur une vignette de Mission Control" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Survolez une fenêtre dans Mission Control et CloseUp affiche des boutons pour la fermer, la réduire, l’agrandir, masquer son app ou quitter son app. Mission Control reste ouvert après chaque action : vous pouvez passer directement à la fenêtre suivante.

CloseUp est gratuit et open source. Il s’installe dans la barre des menus et existe en 9 langues.

## Installation

```bash
brew install --cask oomol-lab/tap/closeup
```

Ou téléchargez le DMG depuis les [Releases](https://github.com/oomol-lab/CloseUp/releases) : `arm64` pour Apple Silicon, `x86_64` pour Intel. macOS 14 ou ultérieur requis.

Ensuite, ouvrez Réglages → Général depuis l’icône de la barre des menus et cliquez sur **Ouvrir les réglages d’accessibilité…** pour accorder l’accès. CloseUp s’en sert pour trouver et activer les boutons des fenêtres. Il n’enregistre pas votre écran.

## Utilisation

Ouvrez Mission Control et placez le pointeur sur une fenêtre. Vous pouvez aussi fermer une vignette d’un clic central, ou utiliser le clavier :

| Raccourci | Action |
|---|---|
| ⌘W | Fermer la fenêtre |
| ⌘M | Réduire la fenêtre |
| ⌘F | Agrandir la fenêtre |
| ⌘H | Masquer l’app |
| ⌘Q | Quitter l’app |
| ⌥⌘W | Fermer toutes les fenêtres |
| ⌥⌘M | Réduire toutes les fenêtres |
| ⌥⌘H | Masquer les autres apps |

⌘W à ⌘Q agissent sur la fenêtre sous le pointeur. ⌥⌘W et ⌥⌘M agissent sur toutes les fenêtres de son app, y compris celles des autres bureaux. ⌥⌘H masque toutes les autres apps. Les raccourcis ne fonctionnent que lorsque Mission Control est ouvert et se modifient dans les réglages.

## Réglages

Choisissez les boutons affichés, modifiez les raccourcis, désactivez le clic central ou choisissez une autre action pour certaines apps, changez de langue ou passez au canal de mise à jour bêta.

Pour choisir l’action du clic central de l’app dont le nom figure dans la barre des menus, cliquez-y sur l’icône de CloseUp. Les apps présentes uniquement dans la barre des menus s’ajoutent dans les réglages.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="Réglages généraux" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="Raccourcis clavier" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Alternatives

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Prix | Gratuit | £5 | Gratuit | Payant |
| Open source | Oui | Non | Oui | Non |
| Actions | Fermer, réduire, agrandir, masquer, quitter | Fermer | Fermer, réduire, agrandir | Fermer, réduire, quitter |
| Actions groupées | Oui | Tout fermer | ? | ? |
| Raccourcis modifiables | Oui | ? | Non | Non |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = non documenté. Vérifié en juillet 2026 sur le site de chaque projet.

## Compiler depuis les sources

```bash
brew install xcodegen
make build      # build Debug, nommé « CloseUp Dev »
make dev-cert   # facultatif : conserve l’autorisation d’accessibilité entre deux builds
make test
make run
```

Le projet Xcode est généré à partir de `project.yml`. Voir [DESIGN.md](../DESIGN.md) pour l’architecture et [RUNBOOK.md](../RUNBOOK.md) pour les releases.

## Licence

[GPL-3.0](../../LICENSE). L’usage que fait CloseUp des API privées de Mission Control s’inspire de [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl), [DockDoor](https://github.com/ejbills/DockDoor) et [alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Merci à leurs auteurs.
