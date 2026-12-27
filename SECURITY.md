# BaseHV Desktop security policy

[Report a vulnerability privately to the BaseHV Desktop maintainers](https://github.com/BaseHV/desktop/security/advisories/new).

If you suspect a security issue, use the private form even if you are unsure
of its impact. You can also open the repository’s **Security** tab and select
**Report a vulnerability**. Keep sensitive details out of public issues,
discussions, pull requests and CI logs.

## Scope and supported versions

This policy covers Novavirt’s BaseHV Desktop fork, including the hypervisor,
device emulation, host drivers and services, Guest Tools, installers, updates
and release infrastructure. Examples include a guest accessing host data
without permission, one VM reading another VM’s memory, or an installer
accepting a tampered download.

BaseHV Desktop is in development. There are no supported stable releases
yet. We welcome reports against development builds and source checkouts.
Include the exact commit or CI run if you can. Use unsigned development
builds only on isolated test systems.

If the problem affects BaseHV Desktop and may also affect Oracle VirtualBox
or a bundled dependency, mention that in your private report. You do not
need to reproduce it upstream first. For an issue specific to Oracle’s
distribution or proprietary Extension Pack, follow
[Oracle’s vulnerability reporting process](https://www.oracle.com/corporate/security-practices/assurance/vulnerability/reporting.html).

## What to include

- A short description of the impact, the access required and which user,
  guest or host could be affected.
- The BaseHV Desktop version, commit or build URL, host OS and CPU
  architecture. Include the guest OS and Guest Tools version if relevant.
- The smallest set of steps that demonstrates the problem, what you expected
  and what happened. Note any relevant VM settings, such as shared folders,
  clipboard sharing, USB passthrough or network mode.
- Redacted log excerpts or a minimal test case, if available.

Only test systems you own or have permission to assess. Do not send passwords,
tokens, private keys, personal data, full VM images or memory dumps. If more
evidence is needed, discuss how to share it in the private report first.

## Coordination and updates

Use the private report for follow-up questions and proposed fixes. Please
coordinate disclosure timing with the maintainers so affected projects can
prepare fixes. Let us know if you would like public credit and which name
to use.

Check [security advisories](https://github.com/BaseHV/desktop/security/advisories)
for published findings and [release notes](https://github.com/BaseHV/desktop/releases)
for available updates. BaseHV Desktop follows its own release schedule.

For ordinary bugs, use [Issues](https://github.com/BaseHV/desktop/issues/new/choose).
For security feature proposals that do not disclose a vulnerability, use
[Discussions](https://github.com/BaseHV/desktop/discussions).
