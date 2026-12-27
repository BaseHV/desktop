# Contributing to BaseHV Desktop

Use [Issues](https://github.com/BaseHV/desktop/issues) for bugs and
[Discussions](https://github.com/BaseHV/desktop/discussions) for ideas.
Report suspected vulnerabilities [privately](./SECURITY.md). Keep sensitive
details out of public issues and pull requests.

## Before you start

1. Check the issue's assignees, comments and linked pull requests. Search
   open and closed PRs by issue number and keywords, including draft PRs.
   Check recent changes on `main` and confirm the problem still exists.
2. For a VirtualBox report, check both BaseHV/desktop and
   [VirtualBox/virtualbox](https://github.com/VirtualBox/virtualbox).
   Someone may already have a fix under review upstream.
3. If someone is assigned, has said they are working on it, or has an open
   PR covering it, offer to test their work or pick another issue. If the
   work looks inactive, coordinate a handoff before taking over.
4. On an available BaseHV issue, leave a short comment such as “I’m working
   on this and will add a regression test.” Link your PR when ready.
   If you stop, leave an update so someone else can take over.

## Submit a change

- Start a fresh branch from current `main` for each independent fix.
  Use your fork if you lack write access. A name like `fix/123-qt-path`
  makes the scope clear.
- Keep the diff focused. Reproduce the problem, run the relevant checks
  and add a regression test where practical. Update affected documentation.
- Check for new claims or overlapping PRs once more. Open a pull request
  against [BaseHV/desktop](https://github.com/BaseHV/desktop) `main`.
  You can create a branch and submit a PR without prior maintainer approval.
- Describe the problem, the change, what you tested and what remains
  unverified. Link the BaseHV issue when available. Use a full link or
  `VirtualBox/virtualbox#123` for an upstream report.
- Push review fixes to the same branch. Leave merging to maintainers.

These steps apply to people and coding agents. For a separate submission
to Oracle, follow the [upstream contribution guide](https://github.com/VirtualBox/virtualbox/blob/main/CONTRIBUTING.md).

## Code of conduct

Treat others with respect. See the
[Contributor Covenant](https://www.contributor-covenant.org/version/1/4/code-of-conduct/)
for examples.
