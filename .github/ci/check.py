# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only

"""Validate the desktop branding inputs used by Qt and native installers."""
from pathlib import Path
import plistlib
import re
import struct
import xml.etree.ElementTree as ET


def require(condition, description):
    if not condition:
        raise ValueError(str(description))


root = Path(__file__).resolve().parents[2]
vbox = root / "src/VBox"
gui = vbox / "Frontends/VirtualBox"
art = vbox / "Artwork/BaseHV"
config = (root / "Config.kmk").read_text(encoding="utf-8")
require(re.search(r"^VBOX_PRODUCT\s*= BaseHV Desktop$", config, re.M), "product")
for name in re.findall(r"\$\(PATH_ROOT\)/(src/VBox/Artwork/BaseHV/\S+)", config):
    require((root / name).is_file(), name)
for scale in range(1, 5):
    suffix = "" if scale == 1 else f"_x{scale}"
    manifest = gui / f"VirtualBox2{suffix}.qrc"
    entries = ET.parse(manifest).findall(".//file")
    aliases = {node.get("alias"): node.text for node in entries}
    for stem, width, height in (("tools_banner_global_200px", 200, 200),
                                ("welcome_200px", 200, 200),
                                ("wizard_new_welcome", 145, 290)):
        image = (gui / aliases[stem + suffix + ".png"]).resolve()
        require(image.parent == art, image)
        data = image.read_bytes()
        require(data.startswith(b"\x89PNG\r\n\x1a\n"), image)
        require(struct.unpack_from(">II", data, 16) == (width*scale, height*scale), image)
    for entry in entries:
        if "Artwork/BaseHV/" in entry.text:
            require((gui / entry.text).is_file(), entry.text)
for path in sorted((gui / "src/platform/darwin").glob("*Info.plist")):
    with path.open("rb") as f:
        plistlib.load(f)
for name in ("VirtualBox.wxs", "NLS/en_US.wxl"):
    ET.parse(vbox / "Installer/win" / name)
for path in art.glob("*.svg"):
    ET.parse(path)
bmp = (art / "bios.bmp").read_bytes()
require(bmp[:2] == b"BM" and struct.unpack_from("<iiHHI", bmp, 18) ==
        (590, 75, 1, 24, 0), "BIOS image format")
print("Desktop resource checks passed")
