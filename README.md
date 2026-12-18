# hlangdev/homebrew-hlang

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

Homebrew tap for the [H programming language](https://h-lang.dev) (`h-lang`) and companion tools on Linux and macOS.

## Usage

Tap the repository and install H:

```bash
brew tap hlangdev/hlang
brew install h-lang
```

Or install directly in one command:

```bash
brew install hlangdev/hlang/h-lang
```

To install from the latest `main` branch instead of a tagged release:

```bash
brew install --HEAD hlangdev/hlang/h-lang
```

## Formulas

| Formula | Platform | Description | Install |
| --- | --- | --- | --- |
| `h-lang` | Linux, macOS | H compiler, runtime, and toolchain | `brew install hlangdev/hlang/h-lang` |
| `hbench` | Linux, macOS | Cross-language synthetic benchmark suite (`hlbench` and `hlbench-gui`) | `brew install hlangdev/hlang/hbench` |
| `shade` | Linux | Native terminal emulator written in H | `brew install hlangdev/hlang/shade` |
| `cinderboot` | Linux | Bootable USB creator written in H | `brew install --HEAD hlangdev/hlang/cinderboot` |
| `doom-h` | Linux, macOS | Clean-room WAD/BSP first-person engine written in H | `brew install --HEAD hlangdev/hlang/doom-h` |

## Desktop Integration

- **Linux:** `hbench`, `shade`, `cinderboot`, and `doom-h` install `.desktop` launchers and icons into `${XDG_DATA_HOME:-$HOME/.local/share}/applications` and `icons/hicolor` during `post_install` in addition to Homebrew's `share/` directory. If the user data directory is not writable, Homebrew prints a warning and leaves the files under `$(brew --prefix)/share`.
- **macOS:** `hbench` and `doom-h` build `.app` bundles (`hlbench-gui.app` and `doom-h.app`) inside their Homebrew prefix and link them into `~/Applications` during `post_install`.

## Notes

- `h-lang`, `hbench`, and `doom-h` support Linux (`x86_64`) and macOS (`arm64` and `x86_64`). `shade` and `cinderboot` target Linux.
- Building `h-lang` from source runs the C bootstrap seed (`scripts/bootstrap.sh`) using Homebrew's `llvm` and `gcc` formulas.
