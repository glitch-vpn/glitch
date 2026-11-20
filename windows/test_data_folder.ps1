# ABOUTME: Checks the Windows data folder from the executable's version resource.
# ABOUTME: Reading the resource keeps the database and secure storage unopened.

param(
    [Parameter(Mandatory)]
    [ValidateSet('Debug', 'Release')]
    [string]$BuildMode
)

$ErrorActionPreference = 'Stop'

$executablePath = Join-Path $PSScriptRoot "../build/windows/x64/runner/$BuildMode/glitch.exe"
$executable = Get-Item -LiteralPath $executablePath
$versionResource = $executable.VersionInfo
$dataFolder = "$($versionResource.CompanyName)\$($versionResource.ProductName)"

$expectedFolder = if ($BuildMode -eq 'Debug') {
    'app.glitch.vpn.debug\Glitch'
} else {
    'app.glitch.vpn\Glitch'
}

if ($dataFolder -cne $expectedFolder) {
    throw "$BuildMode data folder is %APPDATA%\$dataFolder. Expected %APPDATA%\$expectedFolder."
}

Write-Output "$BuildMode data folder is %APPDATA%\$dataFolder."
