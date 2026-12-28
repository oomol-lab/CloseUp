<div align="center">

<img src="../images/appicon.png" alt="CloseUp" width="128">

# CloseUp

Botões de janela para o Mission Control no macOS.

[English](../../README.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [日本語](README.ja.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · **Português** · [Русский](README.ru.md)

[![Latest release](https://img.shields.io/github/v/release/oomol-lab/CloseUp?sort=semver&color=266BED)](https://github.com/oomol-lab/CloseUp/releases/latest)
[![CI](https://img.shields.io/github/actions/workflow/status/oomol-lab/CloseUp/ci.yml?branch=main&label=CI)](https://github.com/oomol-lab/CloseUp/actions/workflows/ci.yml)
[![License: GPL-3.0](https://img.shields.io/badge/license-GPL--3.0-266BED)](../../LICENSE)
[![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)](https://www.apple.com/macos/)

</div>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/overlay-dark.png">
    <img alt="Botões de janela sobre uma miniatura do Mission Control" src="../images/overlay-light.png" width="468">
  </picture>
</p>

Passe o ponteiro sobre uma janela no Mission Control e o CloseUp mostra botões para fechar, minimizar ou maximizar a janela, ocultar o app ou encerrar o app. O Mission Control continua aberto depois de cada ação, então você pode ir direto para a próxima janela.

O CloseUp é gratuito e de código aberto. Fica na barra de menus e está disponível em 9 idiomas.

## Instalação

```bash
brew install --cask oomol-lab/tap/closeup
```

Ou baixe o DMG em [Releases](https://github.com/oomol-lab/CloseUp/releases): `arm64` para Apple Silicon, `x86_64` para Intel. Requer macOS 14 ou posterior.

Depois, abra Ajustes → Geral pelo ícone da barra de menus e clique em **Abrir os ajustes de acessibilidade…** para conceder o acesso. O CloseUp usa esse acesso para encontrar e pressionar os botões das janelas. Ele não grava sua tela.

## Uso

Abra o Mission Control e passe o ponteiro sobre uma janela. Você também pode fechar uma miniatura com o clique do meio ou usar o teclado:

| Atalho | Ação |
|---|---|
| ⌘W | Fechar janela |
| ⌘M | Minimizar janela |
| ⌘F | Maximizar janela |
| ⌘H | Ocultar app |
| ⌘Q | Encerrar app |
| ⌥⌘W | Fechar todas as janelas |
| ⌥⌘M | Minimizar todas as janelas |
| ⌥⌘H | Ocultar as outras apps |

⌘W a ⌘Q agem na janela sob o ponteiro. ⌥⌘W e ⌥⌘M agem em todas as janelas do app dela, inclusive as de outras mesas. ⌥⌘H oculta todos os outros apps. Os atalhos só funcionam com o Mission Control aberto, e você pode alterá-los nos Ajustes.

## Ajustes

Escolha quais botões aparecem, altere atalhos, desative o clique do meio ou escolha outra ação para apps específicos, troque o idioma ou entre no canal de atualizações beta.

Para definir a ação do clique do meio do app cujo nome aparece na barra de menus, clique ali no ícone do CloseUp. Apps que ficam só na barra de menus são adicionados nos Ajustes.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-general-en-dark.png">
    <img alt="Ajustes gerais" src="../images/settings-general-en-light.png" width="49%">
  </picture>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="../images/settings-shortcuts-en-dark.png">
    <img alt="Atalhos de teclado" src="../images/settings-shortcuts-en-light.png" width="49%">
  </picture>
</p>

## Alternativas

| | CloseUp | [Mission Control Close](https://missioncontrolclose.com/) | [Open Mission Control](https://github.com/nohackjustnoobb/OpenMissionControl) | [Mission Control Plus](https://www.fadel.io/missioncontrolplus) |
|---|---|---|---|---|
| Preço | Gratuito | £5 | Gratuito | Pago |
| Código aberto | Sim | Não | Sim | Não |
| Ações | Fechar, minimizar, maximizar, ocultar, encerrar | Fechar | Fechar, minimizar, maximizar | Fechar, minimizar, encerrar |
| Ações em lote | Sim | Fechar todas | ? | ? |
| Atalhos personalizáveis | Sim | ? | Não | Não |
| macOS | 14+ | 26+ | ? | 10.13+ |

? = não documentado. Verificado em julho de 2026 no site de cada projeto.

## Compilar a partir do código-fonte

```bash
brew install xcodegen
make build      # build Debug, chamado “CloseUp Dev”
make dev-cert   # opcional: mantém a permissão de Acessibilidade entre builds
make test
make run
```

O projeto do Xcode é gerado a partir de `project.yml`. Veja [DESIGN.md](../DESIGN.md) para a arquitetura e [RUNBOOK.md](../RUNBOOK.md) para o processo de release.

## Licença

[GPL-3.0](../../LICENSE). O uso das APIs privadas do Mission Control pelo CloseUp se baseia em [OpenMissionControl](https://github.com/nohackjustnoobb/OpenMissionControl), [DockDoor](https://github.com/ejbills/DockDoor) e [alt-tab-macos](https://github.com/lwouis/alt-tab-macos). Obrigado aos autores.
