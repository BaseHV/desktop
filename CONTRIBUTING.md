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
3. If someone is assigned, has a live claim, or has an open PR covering it,
   offer to test their work or pick another issue. See
   [how long claims last](#how-long-claims-last) before taking over.
4. Before starting work on an available BaseHV issue, claim it with a short
   comment such as “I’m working on this and will add a regression test.”
   Link your PR when ready. If you stop, leave an update so someone else
   can take over.

### How long claims last

- A claim is live for 7 days after the claim comment or the claimant's
  latest visible progress: an update comment with news about the work, a
  linked draft PR, or a commit pushed to a linked branch or PR.
- An open PR keeps the claim live. If it looks inactive, ask the author on
  the PR and wait 7 days for a reply before taking over.
- After 7 days without progress or an open PR, the claim has expired.
  Anyone may take over by posting a new claim that says so. If the issue
  is still assigned, ask the assignee or a maintainer first.
- Credit earlier work you build on and keep the authorship of its commits.

## Submit a change

- Start a fresh branch from current `main` for each independent fix.
  Use your fork if you lack write access. A name like `fix/123-qt-path`
  makes the scope clear.
- Keep the diff focused. Reproduce the problem, run the relevant checks
  and add a regression test where practical. Update affected documentation.
- Add notable changes, including internal, build and documentation work, to
  [CHANGELOG.md](./CHANGELOG.md). You can add yourself to
  [CONTRIBUTORS.md](./CONTRIBUTORS.md) in the same PR.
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
