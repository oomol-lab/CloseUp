<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Кнопки управления окнами в Mission Control на macOS.

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Português](README.pt-BR.md) · **Русский**

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Кнопки управления окном на миниатюре в Mission Control" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Наведите указатель на окно в Mission Control, и CloseUp покажет кнопки: закрыть, свернуть или развернуть окно, скрыть или завершить его приложение. После действия Mission Control остаётся открытым, так что можно сразу перейти к следующему окну.

CloseUp бесплатный и с открытым исходным кодом. Работает из строки меню, доступен на 9 языках.

## Установка

```bash
brew install --cask oomol-lab/tap/closeup
```

Или скачайте DMG на странице [Releases](https://github.com/oomol-lab/CloseUp/releases): `arm64` для Apple Silicon, `x86_64` для Intel. Нужна macOS 14 или новее.

Затем откройте «Настройки» → «Основные» через значок в строке меню и нажмите **Открыть настройки универсального доступа…**, чтобы выдать разрешение. Оно нужно, чтобы находить и нажимать кнопки окон. Экран CloseUp не записывает.

## Использование

Откройте Mission Control и наведите указатель на окно. Окно также можно закрыть щелчком средней кнопки по миниатюре или с клавиатуры:

| Сочетание | Действие |
|---|---|
| ⌘W | Закрыть окно |
| ⌘M | Свернуть окно |
| ⌘F | Развернуть окно |
| ⌘H | Скрыть приложение |
| ⌘Q | Завершить приложение |
| ⌥⌘W | Закрыть все окна |
| ⌥⌘M | Свернуть все окна |
| ⌥⌘H | Скрыть остальные приложения |

⌘W–⌘Q действуют на окно под указателем. ⌥⌘W и ⌥⌘M действуют на все окна его приложения, включая окна на других рабочих столах. ⌥⌘H скрывает все остальные приложения. Сочетания работают, только пока открыт Mission Control; их можно изменить в настройках.

## Настройки

Выберите, какие кнопки показывать, измените сочетания клавиш, отключите закрытие средней кнопкой или выберите для отдельных приложений другое действие, смените язык или подключите бета-канал обновлений.

Чтобы задать действие средней кнопки для приложения, имя которого показано в строке меню, нажмите там значок CloseUp. Приложения, которые работают только в строке меню, добавляются в настройках.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="Основные настройки" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="Сочетания клавиш" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Альтернативы

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Цена | Бесплатно | £5 | Бесплатно | Платно |
| Открытый код | Да | Нет | Да | Нет |
| Действия | Закрыть, свернуть, развернуть, скрыть, завершить | Закрыть | Закрыть, свернуть, развернуть | Закрыть, свернуть, завершить |
| Групповые действия | Да | Закрыть все | ? | ? |
| Свои сочетания клавиш | Да | ? | Нет | Нет |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = не указано разработчиком. Проверено в июле 2026 года по сайтам проектов.

## Сборка из исходников

```bash
brew install xcodegen
make build      # Debug-сборка под именем «CloseUp Dev»
make dev-cert   # необязательно: сохраняет разрешение универсального доступа между сборками
make test
make run
```

Проект Xcode генерируется из `project.yml`. Архитектура описана в [DESIGN.md](../DESIGN.md), процесс выпуска — в [RUNBOOK.md](../RUNBOOK.md).

## Лицензия

[GPL-3.0](../../LICENSE). Работа CloseUp с закрытыми API Mission Control опирается на опыт [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl), [DockDoor](https://github.com/ejbills/DockDoor) и [alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Спасибо их авторам.
