# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Headless screenshot from disk, with no local server: a page in design/, or one spec card or
# screen through xp-preview.html, which reads design/ beside it.
#   shot.ps1 -Query "spec=K3&theme=dark" -Out k3-dark.png [-Width 1400] [-Height 900]
#   shot.ps1 -Query "screen=AS1&w=900&h=730&r=16" -Out as1.png -Width 960 -Height 790
#   shot.ps1 -Page index.html -Query "theme=dark&zoom=1#F12" -Out f12.png -Width 1700 -Height 2400
# -Scrollbars keeps scrollbars visible, to catch stray overflow. -Scale 2 renders at 2x for layout
# review. The shot lands in -OutDir, or in glitch-design-shots under the system's temp folder.
param(
  [string]$Query = "",
  [string]$Page = "",
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$OutDir = "",
  [int]$Width = 1400,
  [int]$Height = 900,
  [switch]$Scrollbars,
  [int]$Scale = 1
)
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "chrome.ps1")
$chrome = Find-Chrome
$target = Join-Path (Get-OutputDir $OutDir) $Out
Remove-Item -LiteralPath $target -ErrorAction SilentlyContinue
$chromeProfile = New-ChromeProfile
if ($Page) { $file = Join-Path $Design $Page } else { $file = Join-Path $DesignTool "xp-preview.html" }
$url = ([System.Uri]$file).AbsoluteUri
if ($Query) { $url = "$url`?$Query" }
$chromeArgs = @(
  "--headless=new", "--disable-gpu", "--no-first-run",
  # chrome.py says why: every fresh profile otherwise leaves unpacked extensions in the temp folder.
  "--disable-extensions",
  "--allow-file-access-from-files",
  "--user-data-dir=`"$chromeProfile`"", "--window-size=$Width,$Height", "--force-device-scale-factor=$Scale",
  "--virtual-time-budget=25000", "--screenshot=`"$target`"",
  "`"$url`""
)
if (-not $Scrollbars) { $chromeArgs = @("--hide-scrollbars") + $chromeArgs }
$process = Invoke-WithChromeLock {
  $started = Start-Process -FilePath $chrome -ArgumentList $chromeArgs -Wait -PassThru -NoNewWindow -RedirectStandardError "$chromeProfile.err"
  Remove-Item -Recurse -Force $chromeProfile, "$chromeProfile.err" -ErrorAction SilentlyContinue
  $started
}
if (Test-Path -LiteralPath $target) { "saved $target" } else { "FAILED (exit $($process.ExitCode))"; exit 1 }
