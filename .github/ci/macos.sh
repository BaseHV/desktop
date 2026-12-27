#!/usr/bin/env bash
# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only
set -eo pipefail
test "$(uname -m)" = arm64
export HOMEBREW_NO_AUTO_UPDATE=1
brew install nasm yasm pkgconf acpica glslang libxslt openssl@3
export PATH="$(brew --prefix libxslt)/bin:$PATH"
export PKG_CONFIG_PATH="$(brew --prefix openssl@3)/lib/pkgconfig:$QT_ROOT_DIR/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
# Xcode's compiler lives in its selected toolchain, not Developer/usr/bin.
clang_path="$(xcrun --find clang)"
toolchain="${clang_path%/usr/bin/clang}"
"$toolchain/usr/bin/clang" --version
xcodebuild -version
python3 configure.py --ose --with-xcode-path="$toolchain" --with-kbuild-path="$PWD/kBuild/kBuild" \
    --with-macossdk-path="$(xcrun --sdk macosx --show-sdk-path)" \
    --with-qt-path="$QT_ROOT_DIR" --disable-additions --disable-docs \
    --disable-validationkit --disable-sdl --disable-python --disable-pylint --disable-dtrace
source ./env.sh
set -u
kmk -j3 KBUILD_TYPE=release VBOX_SVN_REV="$GITHUB_RUN_NUMBER" VBOX_WITH_INSTALLER= \
    VBOX_WITHOUT_ADDITIONS=1 VBOX_WITH_ADDITIONS_PACKING= VBOX_WITHOUT_ADDITIONS_ISO=1 VBOX_WITH_ORACLE_QT= \
    VBOX_WITH_QTGUI=1 VBOX_PATH_QT="$QT_ROOT_DIR" VBOX_PATH_QT_FRAMEWORKS="$QT_ROOT_DIR/lib" \
    PATH_SDK_QT6="$QT_ROOT_DIR" PATH_TOOL_QT6="$QT_ROOT_DIR" all
app=out/darwin.arm64/release/dist/VirtualBox.app
test -x "$app/Contents/MacOS/VirtualBox"
test -x "$app/Contents/MacOS/VBoxManage"
plutil -lint "$app/Contents/Info.plist"
mkdir -p dist
ditto -c -k --keepParent "$app" dist/BaseHV-Desktop-macos-arm64.zip
cd dist
shasum -a 256 *.zip > SHA256SUMS
shasum -a 256 -c SHA256SUMS
