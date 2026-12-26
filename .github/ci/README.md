# BaseHV Desktop builds

The Desktop workflow checks pushes, pull requests and manual runs. Linux
x86-64 is the first native target. It uses Debian 13 for Qt 6.8, initializes
the pinned kBuild submodule, builds the hardened host GUI, runs four IPRT
tests and verifies the self-extracting installer. Windows and macOS inputs
receive static checks only. VM boot, kernel module loading, signing, Guest
Additions, bundled manuals and the Validation Kit are outside this job.

Use a disposable Debian 13 container with Git, CA certificates and an
initialized checkout to reproduce the build. The script installs packages
as root. Run `bash .github/ci/linux.sh` from the repository root.
For local checks use `python3 -I configure.py selftest` and
`python3 -I .github/ci/check.py`.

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
