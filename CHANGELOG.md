# Changelog

All notable changes to `homebrew-tap` are documented in this file.

## [Unreleased]

### Added
- Initial `Formula/h-lang.rb` formula for H (`v0.3.2`) building from the C bootstrap seed via `scripts/bootstrap.sh` and installing to Homebrew's prefix via `scripts/install.sh`.
- GitHub Actions workflow (`.github/workflows/ci.yml`) to verify `brew install --build-from-source` and `brew test` on Linux.
