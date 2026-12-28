<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

為 macOS 指揮中心加上視窗控制按鈕。

[English](../../README.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [日本語](README.ja.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="指揮中心縮覽圖上的視窗控制按鈕" src="../images/overlay-light.png" width="468">
  </picture>
</p>

在指揮中心裡將指標移到某個視窗上，CloseUp 會顯示按鈕，用來關閉、縮到最小、最大化這個視窗，或隱藏、結束它所屬的 App。操作後指揮中心不會退出，可以接著處理下一個視窗。

CloseUp 免費開源，常駐選單列，支援 9 種語言。

## 安裝

```bash
brew install --cask oomol-lab/tap/closeup
```

也可以從 [Releases](https://github.com/oomol-lab/CloseUp/releases) 下載 DMG：Apple 晶片選 `arm64`，Intel 選 `x86_64`。需要 macOS 14 或以上版本。

安裝後，從選單列圖示打開「設定」→「一般」，按一下 **打開「輔助使用」設定…** 授予輔助使用權限。CloseUp 用它來辨識並按下視窗按鈕，不會錄製螢幕。

## 使用方式

打開指揮中心，將指標移到視窗上即可。也可以用滑鼠中鍵點按縮覽圖來關閉視窗，或使用快速鍵：

| 快速鍵 | 操作 |
|---|---|
| ⌘W | 關閉視窗 |
| ⌘M | 將視窗縮到最小 |
| ⌘F | 最大化視窗 |
| ⌘H | 隱藏 App |
| ⌘Q | 結束 App |
| ⌥⌘W | 關閉所有視窗 |
| ⌥⌘M | 將所有視窗縮到最小 |
| ⌥⌘H | 隱藏其他 App |

⌘W 到 ⌘Q 作用於指標下方的視窗。⌥⌘W 和 ⌥⌘M 作用於該視窗所屬 App 的所有視窗，包括其他桌面上的視窗。⌥⌘H 隱藏其他所有 App。快速鍵只在指揮中心開啟時有效，可以在設定中修改。

## 設定

可以選擇顯示哪些按鈕、修改快速鍵、開關中鍵關閉功能、為特定 App 設定不同的中鍵操作、切換語言，或加入 Beta 更新通道。

按一下選單列中的 CloseUp 圖示，可以為選單列左側顯示名稱的 App 設定中鍵操作。只在選單列執行的 App，請在設定中加入。

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="一般設定" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="快速鍵設定" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## 同類工具

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| 價格 | 免費 | £5 | 免費 | 付費 |
| 開源 | 是 | 否 | 是 | 否 |
| 操作 | 關閉、縮到最小、最大化、隱藏、結束 | 關閉 | 關閉、縮到最小、最大化 | 關閉、縮到最小、結束 |
| 批次操作 | 是 | 全部關閉 | ? | ? |
| 自訂快速鍵 | 是 | ? | 否 | 否 |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = 官方未說明。資訊於 2026 年 7 月對照各專案官網核實。

## 從原始碼建置

```bash
brew install xcodegen
make build      # Debug 建置，名為「CloseUp Dev」
make dev-cert   # 選用：重新建置後保留輔助使用授權
make test
make run
```

Xcode 專案由 `project.yml` 產生。架構請見 [DESIGN.md](../DESIGN.md)，發布流程請見 [RUNBOOK.md](../RUNBOOK.md)。

## 授權

[GPL-3.0](../../LICENSE)。CloseUp 對指揮中心私有 API 的用法參考了 [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl)、[DockDoor](https://github.com/ejbills/DockDoor) 與 [alt-tab-macos](https://github.com/lwouis/alt-tab-macos)，感謝這些專案的作者。
