# BaseHV Desktop roadmap

BaseHV Desktop is Novavirt's open-source fork of Oracle VirtualBox. Our first
goal is a desktop release that people can install, use to run a VM, and
upgrade without losing their VM settings or disks.

**Updated December 26, 2026** · [Development branch](https://github.com/BaseHV/desktop/tree/branding/basehv-desktop) · [Build instructions](.github/ci/README.md) · [Releases](https://github.com/BaseHV/desktop/releases)

This roadmap describes the order we intend to tackle the work. We will
publish support claims and release dates as we validate each platform.

## What works today

| Area | Verified in development | Still to verify |
| --- | --- | --- |
| Linux x86-64 | GitHub Actions builds the Qt desktop and packages a checksummed installer on Debian 13. | Installation, kernel module loading, VM boot, upgrade and removal on test hosts. |
| Windows and macOS | CI checks installer XML and app property lists. Separate workflows target [Windows x64](https://github.com/BaseHV/desktop/actions/workflows/windows.yml) and [Apple silicon](https://github.com/BaseHV/desktop/actions/workflows/macos.yml). | Complete host builds, installation and driver or system integration on each supported architecture. |
| Updates | **Check for Updates** compares BaseHV tags against the latest stable GitHub release on request. | Test against a published BaseHV release. Downloads and installation remain manual. |
| Releases | The workflow checks release tags and separates publishing from pull request builds. | Rehearse a release candidate and verify its downloadable assets. |

[Linux run #5](https://github.com/BaseHV/desktop/actions/runs/52020584603)
passed the configurator tests, 14 release comparison cases and four native
runtime suites. The CI installer is unsigned and excludes Guest Additions.
It is a development artifact. Use an isolated test host and keep backups.
BaseHV Desktop still shares installer identifiers, driver names and file
associations with VirtualBox. Avoid installing both on the same host.

## Next milestones

### 1. Validate the desktop on each host

- [ ] **Linux** — Test a clean install, load the host modules, boot a VM,
      take and restore a snapshot, then upgrade and uninstall. Verify that
      the VM configuration and virtual disks survive.
- [ ] **Windows** — Build the application, drivers and installer in native CI.
      Test networking, USB and driver removal on dedicated test systems.
      Establish a production signing and driver certification process.
- [ ] **macOS** — Build the app and disk image in native CI. Test on Apple
      silicon and evaluate Intel support separately. Validate signing,
      notarization and launch on a clean machine.
- [ ] **Branding and compatibility** — Finish the English UI and translations,
      installer text, help links and publisher metadata. Document which
      VirtualBox identifiers must remain for compatibility. Test opening
      copies of existing VMs before changing file associations.

**Exit criterion** — Publish a host and architecture matrix with build,
installation and VM test results. Each platform can qualify independently.

### 2. Deliver BaseHV Guest Tools

Guest Tools will provide the in-guest features inherited from VirtualBox
Guest Additions. The desktop update checker and Guest Tools downloader are
separate components.

- [ ] Define the first supported guest operating systems and a compatibility
      table for desktop and Guest Tools versions.
- [ ] Build a versioned ISO in CI and publish it with verified release assets.
      Document how to mount a local ISO for offline guests.
- [ ] Replace the upstream download path. Select the compatible ISO from
      BaseHV GitHub Releases, verify its authenticity and integrity before
      mounting it, and allow cancellation and retry. Test missing, corrupt
      and mismatched images without silently falling back to Oracle.
- [ ] Test display resizing, mouse integration, clipboard controls and shared
      folders on Windows and Linux guests. Verify upgrades and removal,
      including Windows guest driver signing.

**Exit criterion** — A user can install matching tools from the desktop or
a local ISO, reboot the guest and verify the supported integration features.

### 3. Publish a release candidate

- [ ] Exercise the full release process with a candidate tag such as
      `basehv-v1.0.0-rc.1`. This is an example of the tag format.
- [ ] Verify signatures, checksums and the source archive, including kBuild.
      Install the published artifacts on clean hosts and test an upgrade
      from the previous build.
- [ ] Publish release notes covering supported platforms, known limitations,
      backup and recovery steps, and how to report problems privately.
- [ ] Test the transition from a candidate to a stable release. Confirm
      that stable users are never prompted to install a prerelease.

**Exit criterion** — Every platform listed for the release has a tested
installation and upgrade path, with the signing requirements for that
platform satisfied.

## Longer-term proposals

These ideas need prototypes and community feedback before we commit to them.

| Proposal | First experiment | Decision criteria |
| --- | --- | --- |
| Evaluate CMake and GNU Make | Build a small target that currently depends on kBuild alongside the existing build. Compare generated Qt resources, dependencies and test results. | Cross-platform parity, clean and incremental build times, and maintenance cost. Keep kBuild as the reference until replacements cover drivers, firmware and packaging. |
| Introduce Rust selectively | Prototype a bounded component such as release metadata parsing. Run the existing compatibility cases against both implementations. | Measurable reliability benefits, manageable toolchain costs and a documented C ABI where needed. |
| Connect to BaseHV hosts | Prototype a read-only view of remote hosts and VMs before considering VM transfers. | Clear authentication and permission boundaries, compatible VM formats and a desktop that remains fully usable offline. |

An isolated experiment already passed all 14 release comparison cases
with both CMake-generated and handwritten GNU Makefiles. That test was
already independent of kBuild. The next experiment needs to exercise a real
kBuild dependency.

## How to contribute

[Pull requests](https://github.com/BaseHV/desktop/pulls) are welcome. A useful
first contribution is a repeatable installation test, a translation fix or
a regression test for the update checker. Include the commit,
host OS and architecture, guest OS when relevant, and what you tested.

Once enabled, use **Issues** for reproducible bugs and **Discussions** for
design proposals, platform requests and feedback on priorities. Keep secrets,
private VM data and security vulnerabilities out of public posts. The
inherited [security guide](SECURITY.md) describes upstream reporting.
