#!/usr/bin/env bash
# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only

# Run inside the disposable Debian 13 CI container from the repository root.
set -eo pipefail
export DEBIAN_FRONTEND=noninteractive USER="$(id -un)"
apt-get install -y --no-install-recommends \
  build-essential g++-multilib binutils bison flex nasm yasm acpica-tools \
  pkg-config xsltproc python3-dev python3-packaging python3-setuptools \
  python3-lxml python3-six python3-venv linux-libc-dev linux-headers-amd64 \
  libasound2-dev libcap-dev libcurl4-openssl-dev libdevmapper-dev libgl-dev \
  libglu1-mesa-dev libjpeg-dev liblzf-dev liblzma-dev libogg-dev libpam0g-dev \
  libpng-dev libpulse-dev libslirp-dev libssh-dev libssl-dev libtpms-dev \
  libvncserver-dev libvorbis-dev libvpx-dev libvulkan-dev libxml2-dev libxml2-utils docbook-xml \
  libxslt1-dev libx11-dev libxcursor-dev libxext-dev libxinerama-dev \
  libxmu-dev libxrandr-dev libxt-dev uuid-dev zlib1g-dev glslang-tools \
  qmake6 qt6-base-dev qt6-base-private-dev qt6-tools-dev-tools qt6-tools-dev \
  qt6-l10n-tools qt6-scxml-dev qt6-svg-dev \
  makeself bzip2 gzip xz-utils file patch rsync default-jdk-headless

export PATH="/usr/lib/qt6/bin:/usr/lib/qt6/libexec:$PATH"
# Exercise the same release parser as the Qt front end before the full build.
g++ -std=c++17 -fPIC -Wall -Wextra -Werror .github/ci/test-releases.cpp \
    -Isrc/VBox/Frontends/VirtualBox/src/networking $(pkg-config --cflags --libs Qt6Core) \
    -o /tmp/test-releases
/tmp/test-releases
test -x kBuild/kBuild/bin/linux.amd64/kmk
python3 configure.py --ose --with-kbuild-path="$PWD/kBuild/kBuild" \
  --with-hardening --disable-docs --disable-additions --disable-validationkit \
  --disable-sdl --disable-python --disable-pylint --disable-dtrace
source ./env.sh
set -u
# Qt6Core.pc lists QtCore first, while kBuild appends the module name.
headers=$(qmake6 -query QT_INSTALL_HEADERS)
test -f "$headers/QtWidgets/QApplication"
test -f "$headers/QtCore/QtGlobal"
# Fork commits lack the SVN sync trailer parsed by Config.kmk.
opts=(PATH_SDK_QT6_INC="$headers" VBOX_SVN_REV="${GITHUB_RUN_NUMBER:-0}" KBUILD_TYPE=release VBOX_WITH_TESTCASES=1 VBOX_WITHOUT_LINUX_TEST_BUILDS=1
      VBOX_WITHOUT_ADDITIONS=1 VBOX_WITH_ADDITIONS_PACKING= VBOX_WITHOUT_ADDITIONS_ISO=1)
if [[ "${GITHUB_REF_TYPE:-}" == tag ]]; then
    [[ "$GITHUB_REF_NAME" =~ ^basehv-v[0-9]{1,9}\.[0-9]{1,9}\.[0-9]{1,9}(-rc\.[0-9]{1,9})?$ ]]
    opts+=(BASEHV_RELEASE_TAG="$GITHUB_REF_NAME")
fi
kmk -k -j4 "${opts[@]}" all
bin="$PWD/out/linux.amd64/release/bin"
test -x "$bin/VirtualBox"
test -x "$bin/VBoxManage"
if [[ "${GITHUB_REF_TYPE:-}" == tag ]]; then
    grep -aFq -- "$GITHUB_REF_NAME" "$bin/UICommon.so"
fi
for testname in tstRTBase64 tstRTStrFormat tstRTTimeSpec tstRTUuid; do
    echo "Running $testname"
    LD_LIBRARY_PATH="$bin" timeout 120 "$bin/testcase/$testname"
done
kmk -j2 "${opts[@]}" packing
mapfile -d '' packages < <(find out/linux.amd64/release -type f -name 'VirtualBox-*.run' -print0)
[[ ${#packages[@]} == 1 ]]
bash "${packages[0]}" --check
mkdir -p dist
install -m 755 "${packages[0]}" dist/BaseHV-Desktop-linux-amd64.run
if [[ "${GITHUB_REF_TYPE:-}" == tag || "${GITHUB_EVENT_NAME:-}" == workflow_dispatch ]]; then
    # Include the pinned kBuild submodule omitted by GitHub source snapshots.
    git ls-files --recurse-submodules -z |
        tar --null --no-recursion --transform='flags=r;s,^,BaseHV-Desktop/,' -T - -cf - |
        gzip -1 > dist/BaseHV-Desktop-source.tar.gz
    tar -tzf dist/BaseHV-Desktop-source.tar.gz > /tmp/source-files
    grep -Fxq BaseHV-Desktop/kBuild/kBuild/header.kmk /tmp/source-files
    grep -Fxq BaseHV-Desktop/COPYING /tmp/source-files
fi
cd dist
sha256sum BaseHV-Desktop-* > SHA256SUMS
sha256sum --strict -c SHA256SUMS
