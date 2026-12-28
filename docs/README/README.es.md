<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Botones de ventana para Mission Control en macOS.

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Español** · [Português](README.pt-BR.md) · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Botones de ventana sobre una miniatura de Mission Control" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Pasa el puntero sobre una ventana en Mission Control y CloseUp muestra botones para cerrarla, minimizarla, maximizarla, ocultar su app o salir de su app. Mission Control sigue abierto después de cada acción, así que puedes pasar directamente a la siguiente ventana.

CloseUp es gratuito y de código abierto. Vive en la barra de menús y está disponible en 9 idiomas.

## Instalación

```bash
brew install --cask oomol-lab/tap/closeup
```

O descarga el DMG desde [Releases](https://github.com/oomol-lab/CloseUp/releases): `arm64` para Apple Silicon, `x86_64` para Intel. Requiere macOS 14 o posterior.

Después, abre Ajustes → General desde el icono de la barra de menús y haz clic en **Abrir los ajustes de accesibilidad…** para conceder el permiso. CloseUp lo usa para encontrar y pulsar los botones de las ventanas. No graba tu pantalla.

## Uso

Abre Mission Control y pasa el puntero sobre una ventana. También puedes cerrar una miniatura con clic central o usar el teclado:

| Atajo | Acción |
|---|---|
| ⌘W | Cerrar ventana |
| ⌘M | Minimizar ventana |
| ⌘F | Maximizar ventana |
| ⌘H | Ocultar app |
| ⌘Q | Salir de la app |
| ⌥⌘W | Cerrar todas las ventanas |
| ⌥⌘M | Minimizar todas las ventanas |
| ⌥⌘H | Ocultar las demás apps |

⌘W a ⌘Q actúan sobre la ventana bajo el puntero. ⌥⌘W y ⌥⌘M actúan sobre todas las ventanas de su app, incluidas las de otros escritorios. ⌥⌘H oculta todas las demás apps. Los atajos solo funcionan con Mission Control abierto y puedes cambiarlos en Ajustes.

## Ajustes

Elige qué botones aparecen, cambia los atajos, desactiva el clic central o elige otra acción para apps concretas, cambia el idioma o únete al canal de actualizaciones beta.

Para elegir la acción de clic central de la app cuyo nombre aparece en la barra de menús, haz clic allí en el icono de CloseUp. Las apps que solo están en la barra de menús se añaden en Ajustes.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="Ajustes generales" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="Atajos de teclado" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Alternativas

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Precio | Gratis | £5 | Gratis | De pago |
| Código abierto | Sí | No | Sí | No |
| Acciones | Cerrar, minimizar, maximizar, ocultar, salir | Cerrar | Cerrar, minimizar, maximizar | Cerrar, minimizar, salir |
| Acciones en lote | Sí | Cerrar todas | ? | ? |
| Atajos personalizables | Sí | ? | No | No |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = no documentado. Comprobado en julio de 2026 en la web de cada proyecto.

## Compilar desde el código fuente

```bash
brew install xcodegen
make build      # compilación Debug, llamada «CloseUp Dev»
make dev-cert   # opcional: mantiene el permiso de Accesibilidad entre compilaciones
make test
make run
```

El proyecto de Xcode se genera a partir de `project.yml`. Consulta [DESIGN.md](../DESIGN.md) para la arquitectura y [RUNBOOK.md](../RUNBOOK.md) para las publicaciones.

## Licencia

[GPL-3.0](../../LICENSE). El uso que hace CloseUp de las API privadas de Mission Control se basa en [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl), [DockDoor](https://github.com/ejbills/DockDoor) y [alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Gracias a sus autores.
