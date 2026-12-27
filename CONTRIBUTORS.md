# Contributors

Thank you to everyone who has helped build BaseHV Desktop and the software
it is based on.

## BaseHV Desktop

- [@xaoseric](https://github.com/xaoseric)

### Add yourself

Once you have a change to submit, add your own line to the end of the list
above in the same pull request. Any contribution counts, including code,
documentation, testing, translations and design.

- Use your GitHub username. You can add a display name after it, for example
  `- [@username](https://github.com/username) (Display Name)`.
- Add only yourself. Do not include email addresses.
- Listing is optional. To change or remove your line, open a pull request.

## Upstream work used in this fork

These people reported problems or proposed fixes to VirtualBox that informed
changes made here. Listing them does not imply that they work on or endorse
BaseHV Desktop.

- [@moreaki](https://github.com/moreaki): quoting in the `configure.py` shell
  environment ([VirtualBox/virtualbox#750](https://github.com/VirtualBox/virtualbox/issues/750), [VirtualBox/virtualbox#752](https://github.com/VirtualBox/virtualbox/pull/752)) and
  Darwin build fixes ([VirtualBox/virtualbox#747](https://github.com/VirtualBox/virtualbox/pull/747))
- [@nimabokhar](https://github.com/nimabokhar): report of the Linux
  uninstaller's MIME database permissions ([VirtualBox/virtualbox#1066](https://github.com/VirtualBox/virtualbox/issues/1066))
- [@MarquisDeGris](https://github.com/MarquisDeGris): report of the missing
  Guest Additions Secure Boot hint ([VirtualBox/virtualbox#1072](https://github.com/VirtualBox/virtualbox/issues/1072))
- [@reevesjeremy](https://github.com/reevesjeremy): report of the unattended installation domain name error
  ([VirtualBox/virtualbox#994](https://github.com/VirtualBox/virtualbox/issues/994))

If your change builds on someone else's report or patch, credit them here in
the same pull request.

## VirtualBox

BaseHV Desktop is based on [Oracle VirtualBox](https://github.com/VirtualBox/virtualbox),
developed over many years by innotek, Sun Microsystems, Oracle and community
contributors. Their authorship is preserved in the Git history. To list the
authors, run:

    git shortlog -sn --no-merges ef93649c6ef

Copyright notices in the source files still apply. Bundled third-party
components have their own authors and licenses. See
[THIRD_PARTY_LICENSES.txt](./THIRD_PARTY_LICENSES.txt) and [COPYING](./COPYING).
