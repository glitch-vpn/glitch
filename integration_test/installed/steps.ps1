# What a person does with the installed app, and what another program on the PC sees.
$built = "$PSScriptRoot\..\..\build\installed"
$records = "$built\records"
$glitch = "$env:ProgramFiles\Glitch\glitch.exe"
$uninstaller = "$env:ProgramFiles\Glitch\unins000.exe"
$page = 'through Harbor 01'
$internetSettings = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'

# A site only the VPN's server serves, as another program reads it.
function Open-Page { curl.exe --silent --max-time 3 http://a-site.glitch.test }

function Test-Internet { $null = curl.exe --silent --max-time 3 http://1.1.1.1; $LASTEXITCODE -eq 0 }

function Wait-Until([scriptblock]$Condition, [int]$Seconds) {
  $deadline = (Get-Date).AddSeconds($Seconds)
  while (-not (& $Condition)) { if ((Get-Date) -gt $deadline) { return $false }; Start-Sleep -Milliseconds 200 }
  $true
}

function Install-Glitch([string]$Setup) { Start-Process "$built\$Setup.exe" "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /LOG=`"$records\$Setup.log`"" -Wait }

function Uninstall-Glitch { Start-Process $uninstaller "/VERYSILENT /SUPPRESSMSGBOXES /LOG=`"$records\uninstall.log`"" -Wait }

# Through Explorer, as a click on its icon does.
function Start-Glitch([string]$Arguments, [string]$Program = $glitch) {
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\..\installer\inno\start_as_desktop_user.ps1" -File $Program -Arguments $Arguments
}

# seed.dart sets the app up in $Mode. True once it is ready.
function Start-Seed([string]$Program, [string]$Mode) {
  Start-Glitch "$Mode `"$records\seed-$Mode.log`"" $Program
  Wait-Until { (Get-Content "$records\seed-$Mode.log" -Tail 1 -ErrorAction Ignore) -match '^(ready|failed)' } 60 | Out-Null
  (Get-Content "$records\seed-$Mode.log" -Tail 1) -eq 'ready'
}

# The helper that gives the system proxy back is the same program, and lives on.
function Stop-Glitch([switch]$HelperFirst) {
  $running = Get-CimInstance Win32_Process -Filter "Name = 'glitch.exe'"
  if ($HelperFirst) { $running | Where-Object CommandLine -Match '-system-proxy' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force } }
  $running | Where-Object CommandLine -NotMatch '-system-proxy' | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
}

function Read-SystemProxy { Get-ItemProperty $internetSettings | ForEach-Object { "$($_.ProxyEnable) $($_.ProxyServer) $($_.ProxyOverride)" } }

function Set-SystemProxy([int]$On, [string]$Server, [string]$Exceptions) {
  Set-ItemProperty $internetSettings ProxyEnable $On
  Set-ItemProperty $internetSettings ProxyServer $Server
  Set-ItemProperty $internetSettings ProxyOverride $Exceptions
}

function Measure-Filters {
  netsh wfp show filters file="$records\filters.xml" | Out-Null
  @(Select-String -Path "$records\filters.xml" -Pattern Glitch).Count
}

# Every packet of the PC, while client.cs keeps asking the internet for something.
function Start-Capture([string]$Name) {
  pktmon start --capture --comp nics --pkt-size 160 --file-name "$records\$Name.etl" | Out-Null
  Remove-Item "$records\stop" -ErrorAction Ignore
  Start-Process "$built\client.exe" "`"$records\$Name.log`" `"$records\stop`""
}

# What left the PC past the VPN. $LASTEXITCODE is 1 when anything did.
function Stop-Capture([string]$Name) {
  New-Item "$records\stop" -Force | Out-Null
  pktmon stop | Out-Null
  pktmon etl2pcap "$records\$Name.etl" --out "$records\$Name.pcapng" | Out-Null
  $adapter = Get-NetAdapter -Physical | Where-Object Status -EQ Up | Select-Object -First 1
  python "$PSScriptRoot\..\..\tool\qa\kill_switch\leaks.py" "$records\$Name.pcapng" ($adapter.MacAddress -replace '-') 127.0.0.1 | Out-String
}

function Save-Screen([string]$Name) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing
  $screen = [Windows.Forms.SystemInformation]::VirtualScreen
  $picture = [Drawing.Bitmap]::new($screen.Width, $screen.Height)
  [Drawing.Graphics]::FromImage($picture).CopyFromScreen($screen.Location, [Drawing.Point]::Empty, $screen.Size)
  $picture.Save("$records\$Name.png")
}
