# Puts a Windows with the installed app to sleep and wakes it, four times: on each engine, with Kill switch on and off.
# Nobody presses. Run on the host in Windows PowerShell, by an account in «Hyper-V Administrators»:
#
#   $env:GLITCH_VM_PASSWORD = ...; tool\devices\windows\windows_sleep.ps1 -Machine <name> [-Checkpoint clean]
#
# build\installed holds seed-setup.exe, Glitch-setup.exe and client.exe, built as installed.yml builds them. The machine
# goes back to its checkpoint before and after, so only one that nobody uses is named here. Prints a row a check, and
# ends with 1 where one failed.
param(
  [Parameter(Mandatory)][string]$Machine,
  [string]$Checkpoint = 'clean',
  [string]$User = 'glitch',
  [int]$AsleepSeconds = 90
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..\..").Path
$ready = "$root\build\devices\windows"
$pwshVersion = '7.6.1'
$pesterVersion = '5.9.0'
$credential = [pscredential]::new($User, (ConvertTo-SecureString $env:GLITCH_VM_PASSWORD -AsPlainText -Force))

function Wait-For([scriptblock]$Condition, [int]$Seconds, [string]$What) {
  $until = (Get-Date).AddSeconds($Seconds)
  while (-not (& $Condition)) { if ((Get-Date) -gt $until) { throw "$What did not come in $Seconds s" }; Start-Sleep -Milliseconds 500 }
}
function Open-Machine {
  $script:session = $null
  Wait-For { $script:session = New-PSSession -VMName $Machine -Credential $credential -ErrorAction Ignore; $session } 180 'the machine'
}
# At its checkpoint and off. A checkpoint of a running machine comes back saved, a moment after it reads as off.
function Reset-Machine {
  if ((Get-VM $Machine).State -notin 'Off', 'Hibernated') { Stop-VM $Machine -TurnOff -Force }
  Restore-VMSnapshot -VMName $Machine -Name $Checkpoint -Confirm:$false
  Start-Sleep -Seconds 5
  if ((Get-VM $Machine).State -ne 'Off') { Stop-VM $Machine -TurnOff -Force }
  Wait-For { (Get-VM $Machine).State -eq 'Off' } 30 'the machine at rest'
}
# Hyper-V lets a machine hibernate only where its settings say so, and its memory is fixed. Set while it is off.
function Enable-Hibernation {
  Set-VMMemory $Machine -DynamicMemoryEnabled $false
  $system = Get-CimInstance -Namespace root\virtualization\v2 Msvm_ComputerSystem -Filter "ElementName='$Machine'"
  $settings = Get-CimAssociatedInstance $system -ResultClassName Msvm_VirtualSystemSettingData | Where-Object VirtualSystemType -EQ 'Microsoft:Hyper-V:System:Realized'
  $settings.EnableHibernation = $true
  $text = [Text.Encoding]::Unicode.GetString([Microsoft.Management.Infrastructure.Serialization.CimSerializer]::Create().Serialize($settings, 'None'))
  $service = Get-CimInstance -Namespace root\virtualization\v2 Msvm_VirtualSystemManagementService
  $answer = Invoke-CimMethod -InputObject $service -MethodName ModifySystemSettings -Arguments @{ SystemSettings = $text }
  if ($answer.ReturnValue -notin 0, 4096) { throw "The machine's settings were refused: $($answer.ReturnValue)" }
}

New-Item $ready -ItemType Directory -Force | Out-Null
$pwsh = "$ready\PowerShell-$pwshVersion-win-x64.zip"
if (-not (Test-Path $pwsh)) { Invoke-WebRequest "https://github.com/PowerShell/PowerShell/releases/download/v$pwshVersion/PowerShell-$pwshVersion-win-x64.zip" -OutFile $pwsh -UseBasicParsing }
if (-not (Test-Path "$ready\modules\Pester\$pesterVersion")) { New-Item "$ready\modules" -ItemType Directory -Force | Out-Null; Save-Module Pester -RequiredVersion $pesterVersion -Path "$ready\modules" }

$server = $null
$rows = @()
try {
  Reset-Machine
  Enable-Hibernation
  Start-VM $Machine
  Open-Machine

  # The server stays awake, as a real one does. The machine reaches this computer through its own adapter.
  $gateway = Invoke-Command $session { (Get-NetRoute 0.0.0.0/0 | Select-Object -First 1).NextHop }
  $server = Start-Process dart "run tool/fake_provider/main.dart --port 18592 --live --address $gateway" -WorkingDirectory $root -WindowStyle Hidden -PassThru -RedirectStandardOutput "$ready\server.log"
  Wait-For { (Get-Content "$ready\server.log" -ErrorAction Ignore) -match '^Fake provider listening' } 60 'the server'
  $page = (Select-String "$ready\server.log" -Pattern '^Harbor 01 answers: (.+)$').Matches[0].Groups[1].Value
  # The provider listens on loopback alone, so its answer goes along as a file served inside, at the port the app asks.
  $subscription = (Invoke-WebRequest http://127.0.0.1:18592/sub/live -Headers @{ 'x-hwid' = 'made-up' } -UseBasicParsing).Content

  Invoke-Command $session { New-Item C:\glitch\build\installed, C:\glitch\pwsh, C:\glitch\modules -ItemType Directory -Force | Out-Null; powercfg /hibernate on; if ($LASTEXITCODE) { throw 'This machine cannot hibernate' } }
  Copy-Item $pwsh C:\glitch\pwsh.zip -ToSession $session
  Copy-Item "$ready\modules\Pester" C:\glitch\modules -Recurse -ToSession $session
  foreach ($file in 'seed-setup.exe', 'Glitch-setup.exe', 'client.exe') { Copy-Item "$root\build\installed\$file" C:\glitch\build\installed -ToSession $session }
  foreach ($file in 'integration_test\installed\steps.ps1', 'installer\inno\start_as_desktop_user.ps1', 'tool\devices\windows\sleep.Tests.ps1') {
    Invoke-Command $session { New-Item (Split-Path "C:\glitch\$using:file") -ItemType Directory -Force | Out-Null }
    Copy-Item "$root\$file" "C:\glitch\$file" -ToSession $session
  }
  Invoke-Command $session {
    Expand-Archive C:\glitch\pwsh.zip C:\glitch\pwsh
    New-Item C:\glitch\build\installed\records -ItemType Directory -Force | Out-Null
    Set-Content C:\glitch\subscription.txt $using:subscription -NoNewline
    Set-Content C:\glitch\checks.ps1 @'
$answer = [IO.File]::ReadAllBytes('C:\glitch\subscription.txt')
$provider = [Net.HttpListener]::new(); $provider.Prefixes.Add('http://127.0.0.1:18580/'); $provider.Start()
Start-ThreadJob { while ($true) { $asked = ($using:provider).GetContext(); $asked.Response.OutputStream.Write($using:answer); $asked.Response.Close() } } | Out-Null
$env:PSModulePath += ';C:\glitch\modules'
Import-Module Pester
$checks = New-PesterConfiguration
$checks.Run.Path = 'C:\glitch\tool\devices\windows'
$checks.Run.PassThru = $true
$checks.Output.Verbosity = 'Detailed'
$ran = Invoke-Pester -Configuration $checks *>&1 | Tee-Object C:\glitch\build\installed\records\checks.log | Where-Object { $_ -is [Pester.Run] }
@($ran.Tests | ForEach-Object { @{ check = $_.ExpandedPath; outcome = "$($_.Result)"; why = "$($_.ErrorRecord)" } }) | ConvertTo-Json -AsArray | Set-Content C:\glitch\ran.json
shutdown.exe /s /t 5
'@
    # In the session of the person signed in, elevated: the app is started through that desktop. Its own window would
    # stand over the app's.
    $action = New-ScheduledTaskAction -Execute C:\glitch\pwsh\pwsh.exe -Argument '-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File C:\glitch\checks.ps1'
    [Environment]::SetEnvironmentVariable('GLITCH_PAGE', $using:page, 'Machine')
    Register-ScheduledTask glitch-sleep -Action $action -Principal (New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Highest) -Force | Out-Null
    Start-ScheduledTask glitch-sleep
  }

  # It is left hibernated for a while, and started, until it turns itself off with its checks done. No session is held
  # meanwhile: Windows crashes in Hyper-V's own driver as it wakes with one open.
  Remove-PSSession $session
  Wait-For {
    if ((Get-VM $Machine).State -eq 'Hibernated') { Start-Sleep -Seconds $AsleepSeconds; Start-VM $Machine }
    (Get-VM $Machine).State -eq 'Off'
  } 3600 'the end of the checks'
  Start-VM $Machine
  Open-Machine
  Copy-Item C:\glitch\ran.json, C:\glitch\build\installed\records\* $ready -FromSession $session -ErrorAction Continue
  $rows += Get-Content "$ready\ran.json" -Raw | ConvertFrom-Json | ForEach-Object { $_ } | ForEach-Object { [pscustomobject]@{ Check = $_.check; Outcome = if ($_.outcome -eq 'Passed') { 'passed' } else { "failed: $($_.why)" } } }

  # With Kill switch off the PC is open whenever the VPN is not up, so only the others are read.
  foreach ($file in Get-ChildItem "$ready\sleep-*.json" -Exclude *open.json) {
    $times = Get-Content $file.FullName -Raw | ConvertFrom-Json
    function Read-Capture([string]$Name, [string]$Window) {
      python "$root\tool\qa\kill_switch\leaks.py" "$ready\$Name.pcapng" $times.adapters $gateway $Window --open-before "$ready\$($times.capture)-open-before.txt" | Out-String
    }
    $sees = (Read-Capture $times.capture "$($times.from)-$($times.connected)") -like '*LEAK 1.1.1.1*'
    # From the connect to the end, but for the time from a wake to the adapter's next start, which pktmon does not see.
    $said = Read-Capture $times.capture "$($times.connected)-23:59:59"
    $held = $LASTEXITCODE -eq 0 -and $said -match 'to the server [1-9]'
    $rows += [pscustomobject]@{ Check = "$($times.capture): nothing past the VPN"; Outcome = if (-not $sees) { 'failed: the capture sees no leak before the VPN either' } elseif ($held) { 'passed' } else { "failed: $said" } }
  }
} finally {
  if ($server) { taskkill.exe /t /f /pid $server.Id | Out-Null }
  Reset-Machine
}
$rows | ForEach-Object { "| $($_.Check) | $($_.Outcome) |" }
if (-not $rows -or ($rows | Where-Object Outcome -NE 'passed')) { exit 1 }
