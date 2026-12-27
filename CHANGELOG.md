# Changelog

This file records notable changes to BaseHV Desktop, including user-visible
behavior, builds, CI, packaging, dependencies, security, internal code,
documentation and project policy.

BaseHV Desktop was forked from the Oracle VirtualBox development tree at
[`ef93649c6ef`](https://github.com/BaseHV/desktop/commit/ef93649c6efd5db409bb089931c680ee87aab1ea)
(December 23, 2026, upstream build version 7.2.97). This file starts there.
For earlier changes, see the Git history and the
[VirtualBox changelog](https://www.virtualbox.org/wiki/Changelog).

## How to add an entry

- Add your entry under **Unreleased** in the same pull request as the change.
- Pick the closest heading: Added, Changed, Deprecated, Removed, Fixed,
  Security, Build and CI, Internal, or Documentation and project. Add the
  heading if it is missing.
- Write one short entry per change, in the past tense. Say what changed and
  who or what it affects. Link the pull request or issue.
- Skip typo fixes, formatting and follow-ups to an entry that is still
  unreleased. Update the existing entry instead.
- Keep vulnerability details out until the fix is published. See the
  [security policy](./SECURITY.md).

When a release is tagged, maintainers rename **Unreleased** to the version
and date, then start a new **Unreleased** section above it.

## Unreleased

### Added

- Added BaseHV Desktop artwork for the desktop manager, About dialog,
  wizards, BIOS splash and installers. ([#1](https://github.com/BaseHV/desktop/pull/1))

### Changed

- Renamed the product to BaseHV Desktop in the English interface and
  installers. Some commands, file names, drivers and installer identifiers
  still use VirtualBox names. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Changed **Check for Updates** to look up the latest stable BaseHV Desktop
  release on GitHub, only when asked. It does not download or install
  updates. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Raised the minimum macOS host version to 14.5. Qt 6.12 requires 14.4 and
  the DXMT graphics library requires 14.5.
  ([#8](https://github.com/BaseHV/desktop/pull/8))

### Fixed

- Fixed the Linux uninstaller leaving the shared MIME database unreadable to
  other users when run with a restrictive umask.
  ([#1](https://github.com/BaseHV/desktop/pull/1), [VirtualBox/virtualbox#1066](https://github.com/VirtualBox/virtualbox/issues/1066))
- Fixed the Linux Guest Additions service not logging its Secure Boot setup
  hint at startup.
  ([#1](https://github.com/BaseHV/desktop/pull/1), [VirtualBox/virtualbox#1072](https://github.com/VirtualBox/virtualbox/issues/1072))

### Build and CI

- Added a Linux x86-64 workflow that builds the desktop on Debian 13, runs
  runtime tests, checks the installer and publishes tagged releases.
  ([#1](https://github.com/BaseHV/desktop/pull/1))
- Added experimental, unsigned Windows x64 and macOS Apple silicon
  workflows. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Stopped building every pull request commit twice, and skipped desktop builds
  for changes that only touch Markdown files. Branches without a pull request
  now need a manual run. ([#9](https://github.com/BaseHV/desktop/pull/9))
- Added an independent Windows check that builds the bundled OpenSSL through
  CMake. The desktop still uses kBuild. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Fixed `configure.py` writing unquoted values to the generated shell
  environment on non-Windows hosts.
  ([#1](https://github.com/BaseHV/desktop/pull/1), [VirtualBox/virtualbox#750](https://github.com/VirtualBox/virtualbox/issues/750))
- Updated `configure.py` to use the selected Xcode SDK and Qt frameworks on
  macOS. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Updated `configure.py` to detect Visual Studio 2022 v143 toolsets
  numbered 14.4x. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Adapted Darwin sources to declarations in current Apple SDKs.
  ([#1](https://github.com/BaseHV/desktop/pull/1), [VirtualBox/virtualbox#747](https://github.com/VirtualBox/virtualbox/pull/747))
- Limited two MSVC warning exceptions to the bundled OpenSSL files that need
  them. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Moved macOS CI from Qt 6.8.3 to 6.12.1, which compiles with current Apple
  SDKs. ([#8](https://github.com/BaseHV/desktop/pull/8))
- Fixed the macOS DXMT build: it now gets the selected SDK and links a pinned,
  static LLVM 15.
  ([#8](https://github.com/BaseHV/desktop/pull/8), [VirtualBox/virtualbox#748](https://github.com/VirtualBox/virtualbox/pull/748))
- Fixed the `configure.py` warning about old macOS SDKs, which printed `1`
  instead of its message. ([#8](https://github.com/BaseHV/desktop/pull/8))
- Stopped treating deprecated Apple API warnings as errors on macOS. They are
  still reported. ([#8](https://github.com/BaseHV/desktop/pull/8))

### Internal

- Stored the Win32 path length in its own `DWORD` in `RTPathReal` instead of
  reusing the status code variable. ([#1](https://github.com/BaseHV/desktop/pull/1))
- Updated the desktop interface to compile with Qt 6.12, replacing deprecated
  macros and adding missing includes.
  ([#8](https://github.com/BaseHV/desktop/pull/8))

### Documentation and project

- Published the project roadmap and rewrote the README for this fork.
  ([#1](https://github.com/BaseHV/desktop/pull/1))
- Directed vulnerability reports to private GitHub security advisories.
  ([#1](https://github.com/BaseHV/desktop/pull/1))
- Documented the contribution workflow for people and coding agents.
  ([#4](https://github.com/BaseHV/desktop/pull/4))
- Required contributors to claim issues, with claims expiring after 7 days
  without visible progress. ([#5](https://github.com/BaseHV/desktop/pull/5))
- Added `CLAUDE.md`, which imports `AGENTS.md`.
  ([#6](https://github.com/BaseHV/desktop/pull/6))
- Started this changelog and the [contributors list](./CONTRIBUTORS.md).
