# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# What the PowerShell design tools share, dot-sourced: the repository's folders, the Chrome to run,
# the lock that keeps one headless Chrome at a time, and where output goes.

$DesignTool = $PSScriptRoot
$Repo = Split-Path (Split-Path $DesignTool -Parent) -Parent
$Design = Join-Path $Repo "design"

function Find-Chrome {
  if ($env:CHROME) {
    if (Test-Path -LiteralPath $env:CHROME -PathType Leaf) { return $env:CHROME }
    throw "CHROME names $env:CHROME, which is not a file"
  }
  $bases = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA) | Where-Object { $_ }
  foreach ($base in $bases) {
    $candidate = Join-Path $base "Google\Chrome\Application\chrome.exe"
    if (Test-Path -LiteralPath $candidate -PathType Leaf) { return $candidate }
  }
  throw "No Chrome found: set CHROME to the browser executable"
}

# The same name chrome.py takes, so every tool waits for the others.
function Invoke-WithChromeLock([scriptblock]$Body) {
  $lock = New-Object System.Threading.Mutex($false, "Local\xp-headless-chrome")
  try { [void]$lock.WaitOne() } catch [System.Threading.AbandonedMutexException] {}
  try { & $Body } finally { $lock.ReleaseMutex(); $lock.Dispose() }
}

function Get-OutputDir([string]$Named) {
  if (-not $Named) { $Named = Join-Path ([System.IO.Path]::GetTempPath()) "glitch-design-shots" }
  New-Item -ItemType Directory -Force $Named | Out-Null
  (Resolve-Path -LiteralPath $Named).ProviderPath
}

function New-ChromeProfile { Join-Path ([System.IO.Path]::GetTempPath()) ("xp-chrome-" + [guid]::NewGuid().ToString("N")) }
