# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only
"""Exercise installer snippets without installing software or touching host services."""
from pathlib import Path
import runpy
import subprocess
import tempfile
import unittest

root = Path(__file__).resolve().parents[2]
vbox = root / "src/VBox"


class DesktopScripts(unittest.TestCase):
    def test_environment(self):
        cfg = runpy.run_path(str(root / "configure.py"))
        targets = cfg["BuildTarget"]
        path = "/usr/bin:/Applications/Dev Tools.app/It's $HOME/bin:/bin"
        env = cfg["EnvManager"]({"PATH": path})
        for target in (targets.DARWIN, targets.LINUX, targets.WINDOWS):
            writer = cfg["EnvFileWriter"]("unused", target, env)
            writer.write_all()
            writer.write("EXTRA", ["one", "two"])
            if target == targets.WINDOWS:
                self.assertEqual(writer.asLines, ["set PATH=" + path, "set EXTRA=one two"])
            else:
                script = "\n".join(writer.asLines) + '\nprintf "%s" "$PATH|$EXTRA"'
                result = subprocess.check_output(["sh", "-ec", script], text=True)
                self.assertEqual(result, path + "|one two")

    def test_mime_cache(self):
        source = (vbox / "Installer/linux/uninstall.sh").read_text()
        command, = (line for line in source.splitlines() if "update-mime-database /usr/share/mime" in line)
        with tempfile.TemporaryDirectory() as tmp:
            md = Path(tmp) / "mime"
            (md / "packages").mkdir(parents=True)
            command = command.replace("/usr/share/mime", '"$1"')
            subprocess.run(["sh", "-ec", "umask 077\n" + command + '\ntouch "$1/private"', "test", md],
                           check=True)
            self.assertEqual((md / "mime.cache").stat().st_mode & 0o777, 0o644)
            self.assertEqual((md / "private").stat().st_mode & 0o777, 0o600)

    def test_x11_session_clients(self):
        source = (vbox / "Additions/x11/Installer/98vboxadd-xclient").read_text()
        # Stand in for the guest device and record calls without starting any clients.
        script = source.replace("/dev/vboxguest", "/dev/null").replace("/usr/bin/VBoxClient", "record")
        script = 'record() { echo "$1"; }\n' + script
        other = ["--seamless", "--draganddrop", "--checkhostversion", "--vmsvga-session"]
        with tempfile.TemporaryDirectory() as home:
            for variables, expected in (
                ({}, ["--clipboard"] + other),
                ({"XRDP_SESSION": ""}, ["--clipboard"] + other),
                ({"XRDP_SESSION": "1"}, other),
                ({"XRDP_SESSION": "3142"}, other),
                ({"SSH_CONNECTION": "remote"}, []),
                ({"SSH_CONNECTION": "remote", "XRDP_SESSION": "1"}, []),
            ):
                with self.subTest(variables=variables):
                    output = subprocess.check_output(["sh", "-c", script], text=True,
                                                     env={"HOME": home, **variables})
                    self.assertEqual(output.splitlines(), expected)

    def test_guest_signing_hint(self):
        source = (vbox / "Additions/linux/installer/vboxadd.sh").read_text()
        start = source[source.index("\nstart()\n"):].split("\n}", 1)[0] + "\n}\n"
        script = start + """
setup_complete() { echo 1; }
log() { echo "$*"; }
kernel_requires_module_signature() { test "$1" = "$(uname -r)" && echo "$required"; }
INSTALL_NO_MODULE_BUILDS=1
required=$1
HAVE_DEB_KEY=$2
DEB_KEY_ENROLLED=$3
start
"""
        for required, key, enrolled, expected in (
            ("1", "", "", "must sign"), ("1", "yes", "", "re-start"),
            ("1", "yes", "yes", ""), ("0", "", "", ""),
        ):
            out = subprocess.check_output(["sh", "-c", script, "test", required, key, enrolled], text=True)
            if expected:
                self.assertIn(expected, out)
            else:
                self.assertEqual(out.strip(), "Starting.")


if __name__ == "__main__":
    unittest.main()
