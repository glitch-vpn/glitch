# The shipped Windows app, asked from outside. installed.yml builds what it needs and runs it on GitHub:
# it installs a service, blocks the internet and changes the system proxy, so never run it on a PC in use.
BeforeAll {
  . $PSScriptRoot\steps.ps1
  New-Item $records -ItemType Directory -Force | Out-Null
  Start-Process dart "run tool/fake_provider/main.dart --live" -WindowStyle Hidden -RedirectStandardOutput "$records\server.log"
  Wait-Until { curl.exe --silent http://127.0.0.1:18580/ } 60 | Should -BeTrue
  # Only this server says it, and only in this run.
  $script:page = (Select-String "$records\server.log" -Pattern '^Harbor 01 answers: (.+)$').Matches[0].Groups[1].Value

  # GitHub's Windows has no way out over IPv6. This one leads nowhere, and what the PC sends into it is seen.
  $ethernet = (Get-NetRoute 0.0.0.0/0 | Select-Object -First 1).InterfaceIndex
  New-NetIPAddress 2001:db8::2 -InterfaceIndex $ethernet -PrefixLength 64 -DefaultGateway 2001:db8::1 | Out-Null
  New-NetNeighbor 2001:db8::1 -InterfaceIndex $ethernet -LinkLayerAddress 12-34-56-78-9a-bc | Out-Null
}

Describe 'The VPN on <_> with Kill switch on' -ForEach xray, mihomo {
  BeforeAll {
    $script:capture = "kill-switch-$_"
    Install-Glitch seed-setup
    $script:captureStarted = Get-Date
    Start-Capture $capture
    Start-Seed $glitch vpn $_
    $script:switchedOn = [datetime](Select-String $seeded -Pattern '^Kill switch on at (.+)$').Matches[0].Groups[1].Value
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
  }

  It 'comes back by itself after an update' {
    $longPage = Open-LongPage
    Install-Glitch Glitch-setup
    $longPage.HasExited | Should -BeTrue
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    $code = 'data\app.so'
    (Get-FileHash "$env:ProgramFiles\Glitch\$code").Hash | Should -Not -Be (Get-FileHash "$built\seed\$code").Hash
  }

  It 'comes back by itself within 15 seconds when its service dies' {
    $longPage = Open-LongPage
    Stop-Process -Name glitch_vpn_core_service -Force
    Wait-Until { $longPage.HasExited -and (Open-Page) -eq $page } 15 | Should -BeTrue
  }

  It 'comes back once a person who is no administrator starts its stopped service' {
    $longPage = Open-LongPage
    Stop-Service GlitchVpnCore
    Wait-Until { $longPage.HasExited } 5 | Should -BeTrue
    runas.exe /trustlevel:0x20000 'sc.exe start GlitchVpnCore'
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
  }

  It 'is still on 5 seconds after its window is closed' {
    $longPage = Open-LongPage
    (Get-Process glitch).CloseMainWindow() | Should -BeTrue
    Wait-Until { (Get-Process glitch).MainWindowHandle -eq 0 } 5 | Should -BeTrue
    $longPage.WaitForExit(5000) | Should -BeFalse
    Get-Process glitch | Should -HaveCount 1
    Stop-Process -InputObject $longPage
  }

  # The service ends a session 10 seconds after its app.
  It 'never breaks when the app is killed and opened again at once: the page still goes on 15 seconds later' {
    $longPage = Open-LongPage
    Stop-Glitch
    Start-Glitch
    $longPage.WaitForExit(15000) | Should -BeFalse
    Get-Process glitch | Should -HaveCount 1
    Stop-Process -InputObject $longPage
  }

  # A PC that sleeps stops every program at once, and its clock goes on. A real sleep is the person's to check (UC-07).
  # On one engine: the job's 8 minutes do not hold it twice.
  It 'opens every page again within 20 seconds of a minute in which neither it nor its service ran, as after sleep' -Skip:($_ -eq 'mihomo') {
    Add-Type -Namespace Sleep -Name Native -MemberDefinition @'
[DllImport("ntdll.dll")] public static extern int NtSuspendProcess(IntPtr process);
[DllImport("ntdll.dll")] public static extern int NtResumeProcess(IntPtr process);
'@
    $asleep = Get-Process glitch, glitch_vpn_core_service
    $asleep | ForEach-Object { [Sleep.Native]::NtSuspendProcess($_.Handle) | Should -Be 0 }
    try {
      Open-Page | Should -BeNullOrEmpty
      Read-Internet | Should -Not -Be 'open'
      Start-Sleep -Seconds 60
    } finally { $asleep | ForEach-Object { [Sleep.Native]::NtResumeProcess($_.Handle) } }
    # Steady is 5 seconds of pages with none missing.
    $script:missed = Get-Date
    Wait-Until { if ((Open-Page) -ne $page) { $script:missed = Get-Date }; ((Get-Date) - $missed).TotalSeconds -ge 5 } 25 | Should -BeTrue
  }

  It 'ends within 15 seconds of the app, and the internet stays closed' {
    $longPage = Open-LongPage
    Stop-Glitch
    Wait-Until { $longPage.HasExited -and (Get-NetAdapter GlitchVPN).Status -eq 'Disconnected' } 15 | Should -BeTrue
    Open-Page | Should -BeNullOrEmpty
    Read-Internet | Should -Be 'closed'
  }

  # The app makes one attempt by itself, and none for a tunnel lost again within a minute.
  It 'is back by itself within 20 seconds when Windows takes away its adapter; taken again at once it stays off, the internet closed, until a start' {
    Start-Glitch
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    $longPage = Open-LongPage
    Disable-NetAdapter GlitchVPN -Confirm:$false
    Wait-Until { $longPage.HasExited } 10 | Should -BeTrue
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    $longPage = Open-LongPage
    Remove-NetRoute 64.0.0.0/2 -InterfaceAlias GlitchVPN -Confirm:$false
    Wait-Until { $longPage.HasExited } 10 | Should -BeTrue
    # As long as the attempt before took at the most.
    Wait-Until { Open-Page } 15 | Should -BeFalse
    Read-Internet | Should -Be 'closed'
    Stop-Glitch
    Start-Glitch
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    Stop-Glitch
  }

  It 'is gone after an uninstall while connected, and the internet is open' {
    Start-Glitch
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    Measure-Filters | Should -BeGreaterThan 0
    $script:uninstalling = Get-Date
    Uninstall-Glitch
    $script:uninstalled = Get-Date
    Get-Service GlitchVpnCore -ErrorAction Ignore | Should -BeNullOrEmpty
    Test-Path $glitch | Should -BeFalse
    Measure-Filters | Should -Be 0
    Wait-Until { (Read-Internet) -eq 'open' } 10 | Should -BeTrue
  }

  It 'let nothing past it from the moment Kill switch went on, and what watched it sees a leak before and after' {
    $ways = '1.1.1.1 tcp 80', '1.1.1.1 udp 443', '1.1.1.1 tcp 443', '1.1.1.1 udp 53', '1.1.1.1 tcp 53',
      '2606:4700:4700::1111 udp 443', '2606:4700:4700::1111 tcp 443', '2606:4700:4700::1111 udp 53'
    Stop-Capture $capture
    $before = Read-Leaks $capture $captureStarted $switchedOn
    $after = Read-Leaks $capture $uninstalled (Get-Date)
    $ways | Where-Object { $before -notlike "*LEAK $_ *" -or $after -notlike "*LEAK $_ *" } | Should -BeNullOrEmpty -Because "$before$after"
    $leaks = Read-Leaks $capture $switchedOn $uninstalling
    $LASTEXITCODE | Should -Be 0 -Because $leaks
  }
}

Describe 'System proxy' {
  BeforeAll {
    Set-SystemProxy 'proxy.office.example:3128' '*.office.example'
    $script:own = Read-SystemProxy
    Install-Glitch Glitch-setup
    Start-Seed "$built\seed\glitch.exe" systemProxy auto
    Stop-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 5 | Should -BeTrue
  }

  # The app connects at once, as after a press on Connect.
  BeforeEach {
    Start-Glitch --glitch-admin-elevated
    Wait-Until { (Read-SystemProxy) -like '1 127.0.0.1:*' } 20 | Should -BeTrue
    $script:proxy = (Get-ItemProperty $internetSettings).ProxyServer
    Wait-Until { (Open-Page $proxy) -eq $page } 10 | Should -BeTrue
  }

  It "gives the person's own setting back when the app is killed" {
    Stop-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 5 | Should -BeTrue
  }

  It "gives it back at the next start when the app's helper was killed too" {
    Stop-Glitch -Helper
    Stop-Glitch
    Read-SystemProxy | Should -BeLike "1 $proxy *"
    Start-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 10 | Should -BeTrue
    Stop-Glitch
  }

  It 'leaves alone what another program set meanwhile' {
    Set-SystemProxy 'proxy.other.example:8080' ''
    Stop-Glitch
    Wait-Until { -not (Get-Process glitch -ErrorAction Ignore) } 10 | Should -BeTrue
    Read-SystemProxy | Should -BeLike '1 proxy.other.example:8080 *'
    Set-SystemProxy 'proxy.office.example:3128' '*.office.example'
  }

  # Windows says so to the window, and waits for its answer. The helper is gone first, so the app alone gives it back.
  It 'gives it back before Windows signs the person out' {
    Add-Type -Namespace SignOut -Name Native -MemberDefinition '[DllImport("user32.dll")] public static extern IntPtr SendMessage(IntPtr window, uint message, IntPtr ends, IntPtr why);'
    $window = (Get-Process glitch | Where-Object MainWindowHandle -NE 0).MainWindowHandle
    Stop-Glitch -Helper
    $endSession = 0x16
    [SignOut.Native]::SendMessage($window, $endSession, 1, 0) | Out-Null
    Read-SystemProxy | Should -Be $own
    Stop-Process -Name glitch -Force -ErrorAction Ignore
  }

  It 'gives it back when the window is closed and is not kept in the tray' {
    (Get-Process -Id (Get-CimInstance Win32_Process -Filter "Name = 'glitch.exe'" | Where-Object CommandLine -NotMatch '-system-proxy').ProcessId).CloseMainWindow() | Should -BeTrue
    Wait-Until { -not (Get-Process glitch -ErrorAction Ignore) } 10 | Should -BeTrue
    Read-SystemProxy | Should -Be $own
  }

  It 'is on again by itself after an update, and still gives it back' {
    $longPage = Open-LongPage $proxy
    Install-Glitch Glitch-setup
    $longPage.HasExited | Should -BeTrue
    Wait-Until { (Read-SystemProxy) -like '1 127.0.0.1:*' -and (Open-Page (Get-ItemProperty $internetSettings).ProxyServer) -eq $page } 20 | Should -BeTrue
    Stop-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 5 | Should -BeTrue
  }

  It 'gives it back when Glitch is uninstalled while connected, its helper killed' {
    Stop-Glitch -Helper
    Read-SystemProxy | Should -BeLike "1 $proxy *"
    Uninstall-Glitch
    Read-SystemProxy | Should -Be $own
  }
}
