# buntatoes/homebrew-tap

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)

Homebrew tap for distributing **H** (`h-lang`) and companion tools on Linux.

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

## Notes

- Linux `x86_64` is the primary target for H (`hlc`).
- Building from source uses H's C cold-start seed (`scripts/bootstrap.sh`) with Homebrew's `llvm` and `gcc` formulas.
