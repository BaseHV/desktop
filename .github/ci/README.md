# BaseHV Desktop builds

The [Linux desktop build and releases](https://github.com/BaseHV/desktop/actions/workflows/linux.yml)
workflow checks pull requests, pushes to main, release tags and manual runs.
Changes that only touch Markdown files skip the desktop builds on every
platform. To build a branch without a pull request, open the workflow in
Actions and choose **Run workflow**. This workflow builds for Linux
x86-64 on Debian 13 with Qt 6.8, initializes
the pinned kBuild submodule, builds the hardened host GUI, runs four IPRT
tests and verifies the self-extracting installer. VM boot, kernel module loading, signing, Guest
Additions, bundled manuals and the Validation Kit are outside this job.

Use a disposable Debian 13 container with Git, CA certificates and an
initialized checkout to reproduce the build. The script installs packages
as root. Run `bash .github/ci/linux.sh` from the repository root.
For local checks use `python3 -I configure.py selftest` and
`python3 -I .github/ci/check.py`.

## Experimental Windows and macOS builds

Open [Windows](https://github.com/BaseHV/desktop/actions/workflows/windows.yml) or
[macOS](https://github.com/BaseHV/desktop/actions/workflows/macos.yml)
and select the run for your commit. Pushes to main and pull
requests start independent Windows x64 and Apple silicon jobs. Each compiles
the GitHub release checker tests and runs them with CTest
before building the desktop with kBuild. If GitHub cancels a queued macOS job before assigning a runner,
retry the macOS workflow independently of Windows.

Windows uses Qt 6.8.3. macOS uses Qt 6.12.1 and targets macOS 14.5 or later.
The macOS job downloads the official LLVM 15.0.7 build, verifies its
checksum and links it statically into the DXMT graphics library.

The independent Windows OpenSSL check uses CMake to run the bundled
source's Configure script and NMake. It builds static libraries, links a
small client, and verifies that its headers and loaded library agree on
the version. The desktop and build tools still use their kBuild libraries
with their platform-specific configuration. The check does not publish libraries.

The unsigned Windows job reports compiler warnings without treating them
as errors. kBuild continues independent targets after a failure to collect
more diagnostics. Any failed target still blocks the archive. Download
`diagnostics-windows-amd64` and inspect `out/windows-build.log` for the
full build output.

A successful host job uploads a seven-day artifact named `windows-amd64` or
`macos-arm64`. Extract the outer Actions download first. Verify the inner ZIP
against `SHA256SUMS` with `Get-FileHash` on Windows or `shasum -a 256 -c SHA256SUMS`
on macOS. If a build fails, look for the first error in the failed step
and a five-day diagnostics artifact when logs are available.

These are unsigned development outputs for inspection. Windows uses the upstream
`--disable-hardening` developer option because hardened builds require signing.
Do not install these binaries or distribute them as a release. The Windows
archive contains build binaries and the macOS archive preserves the app bundle.
The jobs do not produce an MSI or DMG, install drivers, bundle Guest Additions,
test VM startup or publish releases. A passing release checker alone does
not establish a working host build.

## Publishing

Merge the reviewed workflow and branding changes into main before releasing.
Use a manual run on main to rehearse packaging with the source archive.
Check the installer in a disposable test VM before tagging. Do not install
it alongside VirtualBox. Restrict creation and modification of
`basehv-v*` tags to maintainers in repository rulesets.

Push a new tag on a commit in main's history. Use `basehv-v1.2.3-rc.1`
for a prerelease or `basehv-v1.2.3` for a stable release. These are examples,
not reserved versions. The workflow embeds the tag in the Qt update checker. The upstream build
version is separate. To reproduce a tagged build manually, pass the same
`BASEHV_RELEASE_TAG=basehv-v1.2.3` value to both kmk invocations.

Only a matching tag push in BaseHV/desktop can publish. The write-enabled
job downloads the same run's artifacts without checking out source, verifies
checksums and tag identity, then creates a release. It never replaces an
existing release. The installer is unsigned. The source tarball includes
kBuild. GitHub's automatic source downloads omit submodule contents.
Use `sha256sum --check SHA256SUMS` with both assets before installing.

Keep repository workflow permissions read-only by default. Do not provide
signing keys or production credentials to pull request builds.

The numeric revision field uses the workflow run number because fork commits lack upstream SVN trailers. Local builds default to revision zero.
