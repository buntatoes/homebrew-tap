# Changelog

All notable changes to `homebrew-hlang` are documented in this file.

## [Unreleased]

### Added
- Added `Formula/doom-h.rb` (`--HEAD`, Linux and macOS) staging `hllibs` `main`, registering desktop launchers on Linux, building `doom-h.app` on macOS, and verifying with `doom-h --demo --no-audio --headless-dump`.
- Added `Formula/hbench.rb` (`--HEAD`, Linux and macOS) staging `hllibs v0.4.2`, building `hlbench` and `hlbench-gui`, installing `benchmarks/` into `pkgshare`, registering `hlbench-gui.desktop` / `hlbench-gui.app`, and verifying CLI + headless rendering.
- Added `ruby -c Formula/*.rb` syntax verification and expanded `brew audit --formula` coverage in `.github/workflows/ci.yml`.
- Documented all tap formulas (`h-lang`, `shade`, `cinderboot`, `doom-h`, `hbench`) and automatic desktop/application launcher registration in `README.md`.
- Added `post_install` desktop and icon registration into `$XDG_DATA_HOME` / `~/.local/share` (with `opoo` fallback on non-writable `HOME`) for `Formula/shade.rb` and `Formula/cinderboot.rb`.
- Added `Formula/shade.rb` for installing the Shade terminal emulator on Linux (`PolyForm-Noncommercial-1.0.0`), staging `hllibs v0.4.2` offline and verifying with `shade --smoke-test`.
- Added macOS (`macos-15`) support to `Formula/h-lang.rb` and `.github/workflows/ci.yml` alongside Linux CI coverage for `h-lang` and `shade`.
- Initial `Formula/h-lang.rb` formula for H (`v0.3.2`) building from the C bootstrap seed via `scripts/bootstrap.sh` and installing to Homebrew's prefix via `scripts/install.sh`.
- GitHub Actions workflow (`.github/workflows/ci.yml`) to verify `brew install --build-from-source` and `brew test` on Linux.

### Changed
- Migrated tap references from `buntatoes/tap` (`buntatoes/homebrew-tap`) to `hlangdev/hlang` (`hlangdev/homebrew-hlang`) across all formulas, `.github/workflows/ci.yml`, and `README.md`, moving `h-lang`, `hbench`, and `hllibs` URLs to `github.com/hlangdev/...` while keeping `shade`, `cinderboot`, and `doom-h` pointed at `github.com/buntatoes/...`.
- Updated `Formula/h-lang.rb` from `v0.4.2` to `v0.5.0`.
- Updated `Formula/hbench.rb` to tagged release `v0.3.0` with `hllibs v0.5.0` and `io.github.hlangdev.hbench` macOS bundle metadata.
- Updated `Formula/shade.rb` (`hllibs v0.4.2`) and `Formula/doom-h.rb` (`hllibs` `main`) to pull `hllibs` from `hlangdev/hllibs` and depend on `hlangdev/hlang/h-lang`.
- Updated `Formula/shade.rb` to `v0.1.2`.
- Updated `Formula/shade.rb` to `v0.1.1`.
- Updated `Formula/h-lang.rb` from `v0.3.2` to `v0.4.2` and removed the Linux-only restriction so H installs on both macOS and Linux via Homebrew.
