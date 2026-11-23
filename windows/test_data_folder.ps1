# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Checks the Windows data folder from the executable's version resource, which
# leaves the database and secure storage unopened.

param(
    [Parameter(Mandatory)]
    [ValidateSet('Debug', 'Profile', 'Release')]
    [string]$BuildMode
)

$ErrorActionPreference = 'Stop'

$executablePath = Join-Path $PSScriptRoot "../build/windows/x64/runner/$BuildMode/glitch.exe"
$executable = Get-Item -LiteralPath $executablePath
$versionResource = $executable.VersionInfo
$dataFolder = "$($versionResource.CompanyName)\$($versionResource.ProductName)"

$expectedFolder = if ($BuildMode -ne 'Release') {
    'app.glitch.vpn.debug\Glitch'
} else {
    'app.glitch.vpn\Glitch'
}

if ($dataFolder -cne $expectedFolder) {
    throw "$BuildMode data folder is %APPDATA%\$dataFolder. Expected %APPDATA%\$expectedFolder."
}

Write-Output "$BuildMode data folder is %APPDATA%\$dataFolder."
