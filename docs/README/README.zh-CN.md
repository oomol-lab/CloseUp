<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

给 macOS 调度中心加上窗口控制按钮。

[English](../../README.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="调度中心缩略图上的窗口控制按钮" src="../images/overlay-light.png" width="468">
  </picture>
</p>

在调度中心里把指针移到某个窗口上，CloseUp 会显示按钮，用来关闭、最小化、最大化这个窗口，或隐藏、退出它所属的应用。操作完调度中心不会退出，可以接着处理下一个窗口。

CloseUp 免费开源，常驻菜单栏，支持 9 种语言。

## 安装

```bash
brew install --cask oomol-lab/tap/closeup
```

也可以从 [Releases](https://github.com/oomol-lab/CloseUp/releases) 下载 DMG：Apple Silicon 选 `arm64`，Intel 选 `x86_64`。需要 macOS 14 或更高版本。

安装后，从菜单栏图标打开“设置”→“通用”，点按 **打开“辅助功能”设置…** 授予辅助功能权限。CloseUp 用它来识别并按下窗口按钮，不会录制屏幕。

## 使用

打开调度中心，把指针移到窗口上即可。也可以用鼠标中键点按缩略图来关闭窗口，或者使用快捷键：

| 快捷键 | 操作 |
|---|---|
| ⌘W | 关闭窗口 |
| ⌘M | 最小化窗口 |
| ⌘F | 最大化窗口 |
| ⌘H | 隐藏应用 |
| ⌘Q | 退出应用 |
| ⌥⌘W | 关闭所有窗口 |
| ⌥⌘M | 最小化所有窗口 |
| ⌥⌘H | 隐藏其他应用 |

⌘W 到 ⌘Q 作用于指针下方的窗口。⌥⌘W 和 ⌥⌘M 作用于该窗口所属应用的所有窗口，包括其他桌面上的窗口。⌥⌘H 隐藏其他所有应用。快捷键只在调度中心打开时生效，可以在设置中修改。

## 设置

可以选择显示哪些按钮、修改快捷键、开关中键关闭功能、为特定应用设置不同的中键操作、切换语言，或加入测试版更新通道。

点按菜单栏中的 CloseUp 图标，可以为菜单栏左侧显示名称的应用设置中键操作。只在菜单栏运行的应用，请在设置中添加。

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-zh-CN-dark.png">
    <img alt="通用设置" src="../images/settings-general-zh-CN-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-zh-CN-dark.png">
    <img alt="快捷键设置" src="../images/settings-shortcuts-zh-CN-light.png" width="49%">
  </picture>
</p>

## 同类工具

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| 价格 | 免费 | £5 | 免费 | 付费 |
| 开源 | 是 | 否 | 是 | 否 |
| 操作 | 关闭、最小化、最大化、隐藏、退出 | 关闭 | 关闭、最小化、最大化 | 关闭、最小化、退出 |
| 批量操作 | 是 | 全部关闭 | ? | ? |
| 自定义快捷键 | 是 | ? | 否 | 否 |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = 官方未说明。信息于 2026 年 7 月对照各项目官网核实。

## 从源码构建

```bash
brew install xcodegen
make build      # Debug 构建，名为 “CloseUp Dev”
make dev-cert   # 可选：重新构建后保留辅助功能授权
make test
make run
```

Xcode 工程由 `project.yml` 生成。架构见 [DESIGN.md](../DESIGN.md)，发布流程见 [RUNBOOK.md](../RUNBOOK.md)。

## 许可证

[GPL-3.0](../../LICENSE)。CloseUp 对调度中心私有 API 的用法参考了 [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl)、[DockDoor](https://github.com/ejbills/DockDoor) 和 [alt-tab-macos](https://github.com/lwouis/alt-tab-macos)，感谢这些项目的作者。
