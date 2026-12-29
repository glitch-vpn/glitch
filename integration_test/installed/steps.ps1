# What a person does with the installed app, and what another program on the PC sees. At most 80 lines.
$built = "$PSScriptRoot\..\..\build\installed"
$records = "$built\records"
$glitch = "$env:ProgramFiles\Glitch\glitch.exe"
$site = 'http://a-site.glitch.test'
$internetSettings = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'

function Wait-Until([scriptblock]$Condition, [int]$Seconds) {
  $clock = [Diagnostics.Stopwatch]::StartNew()
  while (-not (& $Condition)) { if ($clock.Elapsed.TotalSeconds -gt $Seconds) { return $false }; Start-Sleep -Milliseconds 100 }
  $clock.Elapsed.TotalSeconds -le $Seconds
}
# A site only the VPN's server serves, as another program reads it: past any proxy, or through Windows' own.
function Open-Page([string]$Proxy) { curl.exe --silent --max-time 3 --noproxy ($Proxy ? '' : '*') --proxy $Proxy $site }
# A page that goes on for as long as the session it was opened in. The program ends 2 seconds after the page stops.
function Open-LongPage([string]$Proxy) {
  Remove-Item "$records\long-page.txt" -ErrorAction Ignore
  $reader = Start-Process curl.exe "-sN --speed-limit 1 --speed-time 2 --noproxy `"$($Proxy ? '' : '*')`" --proxy `"$Proxy`" -o `"$records\long-page.txt`" $site/stay" -PassThru -WindowStyle Hidden
  Wait-Until { (Get-Content "$records\long-page.txt" -ErrorAction Ignore) -like "$page..*" } 5 | Should -BeTrue
  $reader
}
# 'open', 'closed' where Windows itself refuses the way out over IPv4 and IPv6, or whatever else came of it.
function Read-Internet {
  $answers = foreach ($address in [ipaddress[]]('1.1.1.1', '2606:4700:4700::1111')) {
    $client = [Net.Sockets.TcpClient]::new($address.AddressFamily)
    try { $client.ConnectAsync($address, 443).Wait(3000) ? 'open' : 'no answer' } catch { "$($_.Exception.GetBaseException().SocketErrorCode)" }
  }
  if ($answers[0] -eq 'open') { 'open' } elseif ("$answers" -eq 'AccessDenied AccessDenied') { 'closed' } else { "$answers" }
}
function Install-Glitch([string]$Setup) {
  (Start-Process "$built\$Setup.exe" "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /LOG=`"$records\$Setup.log`"" -Wait -PassThru).ExitCode | Should -Be 0
}
function Uninstall-Glitch { Start-Process "$env:ProgramFiles\Glitch\unins000.exe" "/VERYSILENT /SUPPRESSMSGBOXES /LOG=`"$records\uninstall.log`"" -Wait }
# Through Explorer, as a click on its icon does.
function Start-Glitch([string]$Arguments, [string]$Program = $glitch) {
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$PSScriptRoot\..\..\installer\inno\start_as_desktop_user.ps1" -File $Program -Arguments $Arguments
}
# seed.dart sets the app up, and says how it went.
function Start-Seed([string]$Program, [string]$Mode, [string]$Engine, [string]$Rest, [string]$Name = "$Mode-$Engine") {
  $script:seeded = "$records\seed-$Name.log"
  Start-Glitch "$Mode $Engine `"$seeded`" $Rest" $Program
  Wait-Until { (Get-Content $seeded -Tail 1 -ErrorAction Ignore) -match '^(ready|failed)' } 60 | Should -BeTrue
  Get-Content $seeded -Tail 1 | Should -Be 'ready'
}
# The helper that gives the system proxy back is the same program, and lives on.
function Stop-Glitch([switch]$Helper) {
  $running = Get-CimInstance Win32_Process -Filter "Name = 'glitch.exe'" | Where-Object { ($_.CommandLine -match '-system-proxy') -eq $Helper }
  $running | Should -HaveCount 1
  Stop-Process -Id $running.ProcessId -Force -PassThru | Wait-Process
}
# Windows keeps the setting as values and once more as the connection's record. Automatic detection is on.
function Set-SystemProxy([string]$Server, [string]$Exceptions) {
  $texts = foreach ($text in $Server, $Exceptions, '') { [BitConverter]::GetBytes($text.Length) + [Text.Encoding]::ASCII.GetBytes($text) }
  Set-ItemProperty "$internetSettings\Connections" DefaultConnectionSettings ([byte[]](@(70, 0, 0, 0, 1, 0, 0, 0, ($Server ? 11 : 9), 0, 0, 0) + $texts + @(0) * 32))
  @{ ProxyEnable = [int][bool]$Server; ProxyServer = $Server; ProxyOverride = $Exceptions }.GetEnumerator() | ForEach-Object { Set-ItemProperty $internetSettings $_.Key $_.Value }
}
# All of it, and what the app keeps beside it while the setting is the app's.
function Read-SystemProxy {
  $values = Get-ItemProperty $internetSettings
  $kept = (Test-Path HKCU:\Software\Glitch\SystemProxy), (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce -ErrorAction Ignore).'!GlitchSystemProxy'
  "$($values.ProxyEnable) $($values.ProxyServer) $($values.ProxyOverride) $($values.AutoConfigURL) $([BitConverter]::ToString((Get-ItemProperty "$internetSettings\Connections").DefaultConnectionSettings, 8)) $kept"
}
# Whatever the app's service left in Windows' firewall: by its name, or by the provider the core puts it under.
function Measure-Filters {
  netsh wfp show state file="$records\filters.xml" | Should -Not -BeNullOrEmpty
  @(Select-String "$records\filters.xml" -Pattern '<name>.*Glitch', 6c1c7b00-0179-4a6e).Count
}
# Every packet of the PC, while client.cs keeps asking the internet for something unless $Quiet. What was open already is written down.
function Start-Capture([string]$Name, [switch]$Quiet) {
  $script:adapters = ((Get-NetAdapter | Where-Object Status -EQ Up).MacAddress -replace '-') -join ','
  pktmon start --capture --comp nics --pkt-size 512 --file-name "$records\$Name.etl" | Out-Null
  Get-NetTCPConnection | ForEach-Object { "$($_.LocalPort) $($_.RemoteAddress) $($_.RemotePort)" } | Set-Content "$records\$Name-open-before.txt"
  Remove-Item "$records\stop" -ErrorAction Ignore; Clear-DnsClientCache
  if (-not $Quiet) { Start-Process "$built\client.exe" "`"$records\$Name.log`" `"$records\stop`"" }
}
function Stop-Capture([string]$Name) { New-Item "$records\stop"; pktmon stop; pktmon etl2pcap "$records\$Name.etl" --out "$records\$Name.pcapng" }
# What left the PC past the VPN between two moments, but for $Direct, which seed.dart's rule sends directly. $LASTEXITCODE is 1 when anything did.
function Read-Leaks([string]$Name, [datetime]$From, [datetime]$To, [string]$Direct = 'actions.githubusercontent.com') {
  python "$PSScriptRoot\..\..\tool\qa\kill_switch\leaks.py" "$records\$Name.pcapng" $adapters 127.0.0.1 ('{0:HH:mm:ss.fff}-{1:HH:mm:ss.fff}' -f $From, $To) --open-before "$records\$Name-open-before.txt" --direct $Direct | Out-String
}
