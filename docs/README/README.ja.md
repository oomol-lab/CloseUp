<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

macOS の Mission Control にウインドウ操作ボタンを。

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · **日本語** · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Mission Control のサムネイルに表示されたウインドウ操作ボタン" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Mission Control でウインドウにポインタを重ねると、CloseUp がボタンを表示します。ウインドウを閉じる・しまう・最大化するほか、そのアプリを隠したり終了したりできます。操作しても Mission Control は開いたままなので、そのまま次のウインドウに移れます。

CloseUp は無料のオープンソースで、メニューバーに常駐し、9 言語に対応しています。

## インストール

```bash
brew install --cask oomol-lab/tap/closeup
```

[Releases](https://github.com/oomol-lab/CloseUp/releases) から DMG をダウンロードすることもできます。Apple シリコンは `arm64`、Intel は `x86_64` を選んでください。macOS 14 以降が必要です。

インストール後、メニューバーアイコンから「設定」→「一般」を開き、**「アクセシビリティ」設定を開く…** をクリックして許可してください。ウインドウのボタンを見つけて押すために使います。画面の録画はしません。

## 使い方

Mission Control を開き、ウインドウにポインタを重ねるだけです。サムネイルを中クリックして閉じることも、キーボードで操作することもできます。

| ショートカット | 操作 |
|---|---|
| ⌘W | ウインドウを閉じる |
| ⌘M | ウインドウをしまう |
| ⌘F | ウインドウを最大化 |
| ⌘H | アプリを隠す |
| ⌘Q | アプリを終了 |
| ⌥⌘W | すべてのウインドウを閉じる |
| ⌥⌘M | すべてのウインドウをしまう |
| ⌥⌘H | ほかのアプリを隠す |

⌘W〜⌘Q はポインタの下にあるウインドウに対して働きます。⌥⌘W と ⌥⌘M は、そのウインドウのアプリのすべてのウインドウ（ほかのデスクトップ上のものを含む）が対象です。⌥⌘H はほかのアプリをすべて隠します。ショートカットは Mission Control が開いているときだけ有効で、設定で変更できます。

## 設定

表示するボタンの選択、ショートカットの変更、中クリックで閉じる機能のオン/オフ、アプリごとの中クリックの動作の設定、言語の切り替え、ベータ版アップデートへの参加ができます。

メニューバーに名前が表示されているアプリの中クリックの動作は、CloseUp のメニューバーアイコンから設定できます。メニューバーだけに常駐するアプリは、設定画面で追加してください。

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="一般設定" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="ショートカット設定" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## 類似ツール

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| 価格 | 無料 | £5 | 無料 | 有料 |
| オープンソース | ○ | × | ○ | × |
| 操作 | 閉じる、しまう、最大化、隠す、終了 | 閉じる | 閉じる、しまう、最大化 | 閉じる、しまう、終了 |
| 一括操作 | ○ | すべて閉じる | ? | ? |
| ショートカットの変更 | ○ | ? | × | × |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = 公式に記載なし。2026 年 7 月に各プロジェクトのサイトで確認。

## ソースからビルド

```bash
brew install xcodegen
make build      # Debug ビルド（名前は「CloseUp Dev」）
make dev-cert   # 任意：再ビルド後もアクセシビリティの許可を保持
make test
make run
```

Xcode プロジェクトは `project.yml` から生成されます。設計は [DESIGN.md](../DESIGN.md)、リリース手順は [RUNBOOK.md](../RUNBOOK.md) を参照してください。

## ライセンス

[GPL-3.0](../../LICENSE)。Mission Control の非公開 API の使い方は [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl)、[DockDoor](https://github.com/ejbills/DockDoor)、[alt-tab-macos](https://github.com/lwouis/alt-tab-macos) を参考にしました。各プロジェクトの作者に感謝します。
