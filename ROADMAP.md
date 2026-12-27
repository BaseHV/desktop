# BaseHV Desktop roadmap

BaseHV Desktop is Novavirt’s open-source fork of Oracle VirtualBox. Our first
release should let you install the desktop, boot a VM, and upgrade without
losing settings or virtual disks.

**Updated December 26, 2026** · [Development branch](https://github.com/BaseHV/desktop/tree/branding/basehv-desktop) · [Build instructions](.github/ci/README.md) · [Releases](https://github.com/BaseHV/desktop/releases)

**Our next priority is a working macOS build on Apple silicon.** Once it
passes, we plan to review the cross-platform changes before merging them.
The CMake work will follow separately. We’ll publish support commitments
and release dates as we validate each platform.

## What stays free

We plan to offer one open-source desktop application, free for personal
and commercial use. Core features include managing your own BaseHV
Hypervisor hosts. Local VMs should work offline without an account.

Novavirt plans to charge for optional VirtuCare professional support and
Novavirt Cloud integration. Voluntary sponsorships would support development,
testing hardware and signing costs. We plan to report funding and spending
annually. Sponsorship will never determine which features you can use.

## Build status

| Platform | What CI has verified | Next step |
| --- | --- | --- |
| [Linux x86-64](https://github.com/BaseHV/desktop/actions/workflows/linux.yml) | [Debian 13 build passed](https://github.com/BaseHV/desktop/actions/runs/52040687490) with a Qt desktop, runtime tests and a checksummed installer. | Test installation, host modules, VM startup, upgrade and removal. |
| [Windows x64](https://github.com/BaseHV/desktop/actions/workflows/windows.yml) | [Native build passed](https://github.com/BaseHV/desktop/actions/runs/52040687545/job/160908450516) and produced an unsigned development ZIP. | Build a signed installer and verify drivers, networking, USB and VM startup. |
| [macOS on Apple silicon](https://github.com/BaseHV/desktop/actions/workflows/macos.yml) | The Qt release-checker tests passed. The latest [standalone run](https://github.com/BaseHV/desktop/actions/runs/52049729656) was canceled before a runner picked it up. | Verify the Xcode and SDK fixes, compile the desktop, validate the app bundle and upload a checksummed archive. |

The macOS workflow can run independently when hosted capacity is available.
A passing build is only the first step toward supporting a platform.

**Development builds are unsigned and exclude Guest Additions.** The Windows
build uses the developer configuration with application hardening disabled.
Use isolated test systems and backup copies of VMs. BaseHV Desktop still
shares installer identifiers, driver names and file associations with
VirtualBox. Avoid installing both on the same host.

## Next milestones

### 1. Validate the desktop on each host

- [ ] Test a clean install, VM boot, snapshot creation and restore, upgrade
      and uninstall. Confirm that VM settings and disks survive each step.
- [ ] Complete Windows code signing and driver certification. Verify driver
      installation and removal with normal Windows protections enabled.
- [ ] Build a macOS disk image, sign and notarize it, and test launch on a
      clean Apple silicon Mac. Evaluate Intel support separately.
- [ ] Finish the branding review across the interface, translations, installers,
      help links and publisher metadata. Document which VirtualBox identifiers
      must remain for compatibility and test opening copies of existing VMs.
- [ ] Review bundled dependencies against security advisories and publish
      a software bill of materials with each release.

**Exit criterion** — Publish a host and architecture matrix with build,
installation and VM test results. Each platform can qualify independently.

### 2. Deliver BaseHV Guest Tools

Guest Tools will provide the in-guest features inherited from VirtualBox
Guest Additions. The desktop update checker and Guest Tools downloader are
separate components. **Check for Updates** already compares the installed
BaseHV tag with the latest stable GitHub release on request. Desktop downloads
and installation remain manual.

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

## Core feature plans

These are planned capabilities. We’ll track availability by platform as
implementations pass testing.

- **Disk and VM encryption** — Protect virtual disks, configuration and
  saved state. Test encrypted snapshots, backups and recovery.
- **Webcam passthrough** — Let users select a host camera, grant access to
  a guest and disconnect it again.
- **Network boot** — Verify PXE boot with open-source firmware and document
  supported virtual network adapters.
- **BaseHV Hypervisor management** — Start with a remote host and VM list.
  Add power controls and console access using existing remote display
  technologies. Evaluate VM transfers after validating format compatibility
  and access controls.

## Build modernization

The [Windows CMake experiment](https://github.com/BaseHV/desktop/actions/runs/52040687545/job/160908450264)
compiled bundled OpenSSL and passed a static linking test. The desktop still
uses kBuild. After macOS CI passes, we plan to take these steps in order.

1. Add CMake presets and centralize dependency checks. Keep Qt 6.8 as the
   Linux minimum, test a newer Linux distribution with Qt 6.12, and target
   Qt 6.12 for official Windows and macOS builds. macOS CI uses it now.
2. Compare CMake-built OpenSSL with the libraries used by the desktop and
   build tools. Verify configuration, linking and runtime behavior on each host.
3. Migrate the Qt frontend and supporting tools incrementally. Compare clean
   and incremental build times, generated resources and test results.
4. Keep kBuild as the reference until replacement builds cover the backend,
   drivers, firmware and packaging. Evaluate GNU Make where it simplifies
   individual targets.

Rust remains exploratory. A first experiment could compare a Rust release
metadata parser with the existing implementation using the same 14 test cases.

## How to contribute

- [Report a bug](https://github.com/BaseHV/desktop/issues/new/choose) with the
  commit, host OS and architecture, guest OS and steps to reproduce it.
- [Start a discussion](https://github.com/BaseHV/desktop/discussions) about
  platform support, design decisions or roadmap priorities.
- [Submit a pull request](https://github.com/BaseHV/desktop/pulls) with a
  regression test or repeatable verification steps. If a VirtualBox issue
  or patch informed your work, link it and credit the original contributors.
- [Report a security vulnerability privately](https://github.com/BaseHV/desktop/security/advisories/new).
  Keep vulnerabilities, credentials and private VM data out of public posts.
