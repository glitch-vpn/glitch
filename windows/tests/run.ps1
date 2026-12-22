# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Builds and runs the runner's tests with the CMake of the installed Visual Studio,
# which is not on PATH. They change no setting of the machine: what they write
# to the registry is under HKCU\Software\GlitchRunnerTests, and goes with them.

$ErrorActionPreference = 'Stop'

$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$cmake = & $vswhere -latest -products * -find 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'
if (-not $cmake) { throw 'Visual Studio has no CMake tools installed.' }
$ctest = Join-Path (Split-Path $cmake) 'ctest.exe'
$build = Join-Path $PSScriptRoot '..\..\build\windows_tests'

& $cmake -S $PSScriptRoot -B $build
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $cmake --build $build --config Debug
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $ctest --test-dir $build -C Debug --output-on-failure
exit $LASTEXITCODE
