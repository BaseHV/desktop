# Copyright (C) 2026 Novavirt Inc. and/or its affiliates.
# SPDX-License-Identifier: GPL-3.0-only
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$tools = 'C:\bhv'
$kit = "$tools\kits"
$ver = '10.0.26100.0'
New-Item -ItemType Directory -Force $tools | Out-Null
$wdk = 'microsoft.windows.wdk.x64'
$build = '10.0.26100.6584'
Invoke-WebRequest "https://api.nuget.org/v3-flatcontainer/$wdk/$build/$wdk.$build.nupkg" -OutFile "$tools\wdk.zip"
if ((Get-FileHash "$tools\wdk.zip").Hash -ne 'c393d03dfb640b5c92f546b32f6770ef68cd3aaf691956e7d66d8e2c28a1b55e') {
    throw 'Wrong WDK checksum'
}
tar -xf "$tools\wdk.zip" -C $tools c
Move-Item "$tools\c" $kit
foreach ($dir in 'Include', 'Lib', 'bin') {
    Copy-Item "$env:WindowsSdkDir\$dir\$ver\*" "$kit\$dir\$ver" -Recurse -Force
}
# Expose one MSVC installation under a short path for kBuild.
$vc = "$tools\$env:VCToolsVersion"
New-Item -ItemType Directory -Path "$vc\VC\Tools\MSVC" -Force | Out-Null
New-Item -ItemType Junction -Path "$vc\VC\Tools\MSVC\$env:VCToolsVersion" -Target $env:VCToolsInstallDir | Out-Null
Invoke-WebRequest 'https://www.tortall.net/projects/yasm/releases/yasm-1.3.0-win64.exe' -OutFile "$tools\yasm.exe"
if ((Get-FileHash "$tools\yasm.exe").Hash -ne 'd160b1d97266f3f28a71b4420a0ad2cd088a7977c2dd3b25af155652d8d8d91f') {
    throw 'Wrong Yasm checksum'
}
# The pinned win64 Yasm binary imports MSVCR100.dll.
if (!(Test-Path "$env:SystemRoot\System32\msvcr100.dll")) {
    choco install vcredist2010 -y --no-progress
}
& "$tools\yasm.exe" --version
choco install nasm -y --no-progress
$env:PATH = "$tools;C:\Program Files\NASM;C:\Program Files\Git\usr\bin;$env:PATH"
# Link the Qt version tag in the configure probe against the public Qt SDK.
$previousLink = $env:LINK
$env:LINK = "$previousLink /DEFAULTLIB:$env:QT_ROOT_DIR\lib\Qt6Core.lib"
# Unsigned CI inspection only. Hardened Windows hosts require code signing.
python -u configure.py --ose --disable-hardening --with-kbuild-path="$PWD\kBuild\kBuild" --with-win-visualcpp-path=$vc `
    --with-win-sdk10-path=$kit --disable-win-ddk --disable-win-nsis --disable-win-msi --disable-win-wix `
    --with-qt-path="$env:QT_ROOT_DIR" --disable-additions --disable-docs --disable-dtrace `
    --disable-validationkit --disable-sdl --disable-python --disable-pylint
$env:LINK = $previousLink
$qt = $env:QT_ROOT_DIR.Replace('\','/')
$opts = "KBUILD_TYPE=release VBOX_WITH_WARNINGS_AS_ERRORS= TOOL_YASM_AS=yasm.exe TOOL_NASM_AS=nasm.exe VBOX_XSLTPROC=xsltproc.exe VBOX_BLD_PYTHON=python.exe VBOX_SVN_REV=$env:GITHUB_RUN_NUMBER VBOX_WITHOUT_HARDENING=1 VBOX_WITH_INSTALLER= VBOX_WITHOUT_ADDITIONS=1 VBOX_WITH_ADDITIONS_PACKING= VBOX_WITHOUT_ADDITIONS_ISO=1 VBOX_WITH_ORACLE_QT= VBOX_WITH_QTGUI=1 PATH_SDK_QT6=$qt PATH_TOOL_QT6=$qt VBOX_PATH_QT=$qt SDK_WINSDK10_VERSION=$ver SDK_WINSDK10_MAX_VERSION=$ver"
# Use one path spelling for both kBuild's generated targets and prerequisites.
$buildRoot = "$PWD/out".Replace('\','/')
$opts += " PATH_OUT_BASE=$buildRoot"
# The short compiler junction does not include Visual Studio's redistributables.
$redist = "$tools\redist"
if (!$env:VCToolsRedistDir) { throw 'MSVC redistributable directory missing' }
New-Item -ItemType Junction -Path $redist -Target $env:VCToolsRedistDir | Out-Null
$redist = $redist.Replace('\','/')
$opts += " PATH_TOOL_VCC143_REDIST=$redist"
foreach ($arch in 'x64', 'x86') {
    $crt = "$redist/$arch/Microsoft.VC143.CRT"
    foreach ($dll in 'msvcp140.dll', 'vcruntime140.dll') {
        if (!(Test-Path "$crt/$dll")) { throw "Missing $crt/$dll" }
    }
    $target = if ($arch -eq 'x64') { 'AMD64' } else { 'X86' }
    $opts += " PATH_TOOL_VCC143${target}_REDIST_CRT=$crt"
}
# Report independent compilation errors together. A failed build still stops packaging.
New-Item -ItemType Directory -Force out | Out-Null
try {
    cmd.exe /d /c "call env.bat && kmk -k -j4 $opts all > out\windows-build.log 2>&1"
} catch {
    if (Test-Path out\windows-build.log) {
        Select-String -Path out\windows-build.log -Pattern 'error [A-Z]+[0-9]+|warning C[0-9]+|not found|No rule to make|kmk: \*\*\*|No such file|not recognized|Error:' |
            Select-Object -First 100 | ForEach-Object { Write-Host "Build log $($_.LineNumber) $($_.Line)" }
        Get-Content out\windows-build.log -Tail 20
    }
    throw
}
$bin = 'out\win.amd64\release\bin'
foreach ($file in 'VirtualBox.exe', 'VBoxManage.exe') {
    if (!(Test-Path "$bin\$file")) { throw "Missing $file" }
}
New-Item -ItemType Directory -Force dist | Out-Null
$zip = 'BaseHV-Desktop-windows-amd64-unsigned-dev.zip'
tar -a -cf "dist\$zip" -C $bin .
$hash = (Get-FileHash "dist\$zip").Hash.ToLowerInvariant()
"$hash  $zip" | Set-Content dist\SHA256SUMS -Encoding ascii
