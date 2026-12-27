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
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
ar_path="$(xcrun --find ar)"
strip_path="$(xcrun --find strip)"
test -d "$SDKROOT/usr/include"
test -x "$toolchain/usr/bin/clang++"
# DXMT needs LLVM 15. Link the official static build so the app does not depend on Homebrew.
llvm="$PWD/out/llvm-15.0.7"
mkdir -p "$llvm"
curl -fL --retry 3 --silent --show-error -o "$llvm.tar.xz" \
    https://github.com/llvm/llvm-project/releases/download/llvmorg-15.0.7/clang+llvm-15.0.7-arm64-apple-darwin22.0.tar.xz
echo "867c6afd41158c132ef05a8f1ddaecf476a26b91c85def8e124414f9a9ba188d  $llvm.tar.xz" | shasum -a 256 -c -
tar -xf "$llvm.tar.xz" -C "$llvm" --strip-components 1 '*/include/llvm/*' '*/include/llvm-c/*' '*/lib/libLLVM*.a'
rm "$llvm.tar.xz"
python3 configure.py --ose --with-xcode-path="$toolchain" --with-kbuild-path="$PWD/kBuild/kBuild" \
    --with-macossdk-path="$SDKROOT" \
    --with-qt-path="$QT_ROOT_DIR" --disable-additions --disable-docs \
    --disable-validationkit --disable-sdl --disable-python --disable-pylint --disable-dtrace
source ./env.sh
set -u
# MACOSX145 is kBuild's deployment target. Compile against the installed SDK.
kmk -k -j3 PATH_SDK_MACOSX145="$SDKROOT" VBOX_PATH_MACOSX_SDK="$SDKROOT" VBOX_LLVM_PATH="$llvm" \
    PATH_TOOL_VBoxXClangMacho="$toolchain/usr/bin" \
    TOOL_VBoxXClangMacho_AR="$ar_path" TOOL_VBoxXClangMacho_STRIP="$strip_path" \
    KBUILD_TYPE=release VBOX_SVN_REV="$GITHUB_RUN_NUMBER" VBOX_WITH_INSTALLER= \
    VBOX_WITHOUT_ADDITIONS=1 VBOX_WITH_ADDITIONS_PACKING= VBOX_WITHOUT_ADDITIONS_ISO=1 VBOX_WITH_ORACLE_QT= \
    VBOX_WITH_QTGUI=1 VBOX_PATH_QT="$QT_ROOT_DIR" VBOX_PATH_QT_FRAMEWORKS="$QT_ROOT_DIR/lib" \
    PATH_SDK_QT6="$QT_ROOT_DIR" PATH_TOOL_QT6="$QT_ROOT_DIR" all 2>&1 | tee out/macos-build.log
app=out/darwin.arm64/release/dist/VirtualBox.app
test -x "$app/Contents/MacOS/VirtualBox"
test -x "$app/Contents/MacOS/VBoxManage"
# Catch direct links to common build machine paths. This does not resolve @rpath
# or prove that the app loads on a clean Mac.
find "$app" -type f \( -perm -111 -o -name '*.dylib' \) -exec otool -L {} + > out/macos-libraries.log
if grep -E '^[[:space:]]+(/opt/homebrew|/usr/local|/Users)/' out/macos-libraries.log; then
    echo "The app links to libraries that only exist on the build machine." >&2
    exit 1
fi
plutil -lint "$app/Contents/Info.plist"
mkdir -p dist
ditto -c -k --keepParent "$app" dist/BaseHV-Desktop-macos-arm64.zip
cd dist
shasum -a 256 *.zip > SHA256SUMS
shasum -a 256 -c SHA256SUMS
