# buntatoes/homebrew-tap

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

Homebrew tap for distributing **H** (`h-lang`) and companion tools on Linux and macOS.

> [!NOTE]
> **Developer's Note:** AI was used throughout development of this project.

## Usage

```bash
brew tap buntatoes/tap
brew install h-lang
```

Or install directly in one command:

```bash
brew install buntatoes/tap/h-lang
```

To install the latest `main` branch:

```bash
brew install --HEAD buntatoes/tap/h-lang
```

## Formulas

| Formula | Platform | Description | Install |
| --- | --- | --- | --- |
| `h-lang` | Linux, macOS | H programming language compiler, runtime, and toolchain | `brew install buntatoes/tap/h-lang` |
| `shade` | Linux | Fast native terminal emulator written in H | `brew install buntatoes/tap/shade` |
| `cinderboot` | Linux | Cross-platform bootable USB creator written in H | `brew install --HEAD buntatoes/tap/cinderboot` |
| `doom-h` | Linux, macOS | Clean-room 2.5D WAD/BSP first-person engine written in H | `brew install --HEAD buntatoes/tap/doom-h` |
| `hbench` | Linux, macOS | Cross-language synthetic benchmark suite and Levenshtein explorer (`hlbench` & `hlbench-gui`) | `brew install --HEAD buntatoes/tap/hbench` |

## Desktop & Application Registration

- **Linux:** `shade`, `cinderboot`, `doom-h`, and `hbench` automatically register their `.desktop` launchers and icons into `${XDG_DATA_HOME:-$HOME/.local/share}/applications` and `icons/hicolor` during `post_install` (in addition to Homebrew's prefix `share/`). If `HOME` is not writable during installation, a warning is printed and the files remain available under `$(brew --prefix)/share`.
- **macOS:** `doom-h` and `hbench` build `.app` bundles (`doom-h.app` and `hlbench-gui.app`) inside their Homebrew prefix and symlink them into `~/Applications` during `post_install` (with `brew info` instructions if symlink creation is blocked).

## Notes

- Linux `x86_64` and macOS (`arm64` / `x86_64`) are supported for `h-lang`, `doom-h`, and `hbench`; `shade` and `cinderboot` target Linux.
- Building `h-lang` from source uses H's C cold-start seed (`scripts/bootstrap.sh`) with Homebrew's `llvm` and `gcc` formulas.
