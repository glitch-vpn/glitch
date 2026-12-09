# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Real-time screenshots over CDP, for running CSS animations: --virtual-time-budget does not step
# compositor animations (opacity), so shot.ps1 can catch a loop in a state it never shows.
#   live-shot.ps1 -File <page.html> -Out live-f16 -Count 6 -EveryMs 400 -WaitMs 8000
# Writes <Out>-<n>.png into -OutDir, or into glitch-design-shots under the system's temp folder.
param(
  [Parameter(Mandatory = $true)][string]$File,
  [Parameter(Mandatory = $true)][string]$Out,
  [string]$OutDir = "",
  [int]$Width = 1240,
  [int]$Height = 900,
  [int]$WaitMs = 8000,
  [int]$Count = 6,
  [int]$EveryMs = 400,
  [int]$Port = 9333
)
$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "chrome.ps1")
$chrome = Find-Chrome
$File = (Resolve-Path -LiteralPath $File).ProviderPath
$shots = Get-OutputDir $OutDir
$chromeProfile = New-ChromeProfile
$url = ([System.Uri]$File).AbsoluteUri
Invoke-WithChromeLock {
  $null = Start-Process -FilePath $chrome -PassThru -ArgumentList @(
    # --disable-extensions: chrome.py says why.
    "--headless=new", "--disable-gpu", "--hide-scrollbars", "--no-first-run", "--disable-extensions",
    "--allow-file-access-from-files",
    "--remote-debugging-port=$Port", "--user-data-dir=`"$chromeProfile`"", "--window-size=$Width,$Height", "`"$url`"")
  try {
    Start-Sleep -Milliseconds $WaitMs
    $page = (Invoke-RestMethod "http://127.0.0.1:$Port/json") | Where-Object { $_.type -eq "page" } | Select-Object -First 1
    $ws = New-Object System.Net.WebSockets.ClientWebSocket
    $ct = [System.Threading.CancellationToken]::None
    $ws.ConnectAsync([Uri]$page.webSocketDebuggerUrl, $ct).Wait()
    for ($n = 1; $n -le $Count; $n++) {
      $msg = [System.Text.Encoding]::UTF8.GetBytes('{"id":' + $n + ',"method":"Page.captureScreenshot","params":{"format":"png"}}')
      $ws.SendAsync((New-Object System.ArraySegment[byte] -ArgumentList @(, $msg)), "Text", $true, $ct).Wait()
      $buffer = New-Object byte[] 1048576
      $stream = New-Object System.IO.MemoryStream
      do {
        $result = $ws.ReceiveAsync((New-Object System.ArraySegment[byte] -ArgumentList @(, $buffer)), $ct).Result
        $stream.Write($buffer, 0, $result.Count)
      } while (-not $result.EndOfMessage)
      $json = [System.Text.Encoding]::UTF8.GetString($stream.ToArray())
      $data = [regex]::Match($json, '"data":"([^"]+)"').Groups[1].Value
      $target = Join-Path $shots ("$Out-$n.png")
      [System.IO.File]::WriteAllBytes($target, [Convert]::FromBase64String($data))
      "saved $target"
      Start-Sleep -Milliseconds $EveryMs
    }
    $ws.Dispose()
  } finally {
    Get-CimInstance Win32_Process -Filter "Name='chrome.exe'" | Where-Object { $_.CommandLine -like "*$chromeProfile*" } |
      ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Milliseconds 500
    Remove-Item -Recurse -Force $chromeProfile -ErrorAction SilentlyContinue
  }
}
