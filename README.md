<img src="src/VBox/Artwork/BaseHV/icon.svg" alt="" width="80" height="80">

# BaseHV Desktop

[Project roadmap](ROADMAP.md) · [Build and test instructions](.github/ci/README.md) · [Releases](https://github.com/BaseHV/desktop/releases) · [Changelog](CHANGELOG.md) · [Contributors](CONTRIBUTORS.md)

BaseHV Desktop is an open-source desktop virtualization project from
Novavirt, forked from
[Oracle VirtualBox](https://github.com/VirtualBox/virtualbox).
Visit [basehv.com](https://basehv.com) for more about BaseHV.

This fork is in early development. Some commands, file names and interface
labels still use VirtualBox names. Oracle does not maintain this fork.

## Building from source

See the [CI guide](.github/ci/README.md) for Linux builds and experimental
Windows x64 and Apple silicon jobs.

Start with the upstream [build instructions](https://www.virtualbox.org/wiki/Build_instructions)
for your host platform. The [VirtualBox user guide](https://docs.oracle.com/en/virtualization/virtualbox/index.html)
describes the upstream software and may differ from this fork.

## Contributing

Send changes for BaseHV Desktop to [BaseHV/desktop](https://github.com/BaseHV/desktop).
Read the [contribution guide](./CONTRIBUTING.md) to check for existing work and submit a PR.
For suspected vulnerabilities, follow the [BaseHV Desktop security policy](./SECURITY.md)
and [report privately](https://github.com/BaseHV/desktop/security/advisories/new).

## Releases

Choose **Check for Updates** to query the latest stable release of
[BaseHV Desktop on GitHub](https://github.com/BaseHV/desktop/releases).
This sends a request to api.github.com only when you ask. Release builds
compare their BaseHV tag with the stable version. Development snapshots
show the latest stable version without claiming that an upgrade is needed.
Select **View Releases** to open GitHub in your browser. The checker does
not download or install updates. The upstream installer identifiers,
driver names and VM file associations are still shared with VirtualBox.
Avoid installing both products on the same host.

## License and copyright

BaseHV Desktop retains the upstream [GPLv3 license and clarifications](./COPYING).
Individual components may have their own terms. Keep existing copyright
notices, license text and SPDX identifiers intact.

Use this notice for original Novavirt work, replacing the year placeholder
with the first year of publication or the range through the latest revision.

    Copyright (C) [year-]year Novavirt Inc. and/or its affiliates.

For example, a modified upstream file may contain both notices.

    Copyright (C) 2006-2026 Oracle and/or its affiliates.
    Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
