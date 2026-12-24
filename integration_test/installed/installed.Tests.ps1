# The shipped Windows app, asked from outside. installed.yml builds what it needs and runs it on GitHub:
# it installs a service, blocks the internet and changes the system proxy, so never run it on a PC in use.
BeforeAll {
  . $PSScriptRoot\steps.ps1
  New-Item $records -ItemType Directory -Force | Out-Null
  Start-Process dart "run tool/fake_provider/main.dart --live" -WindowStyle Hidden -RedirectStandardOutput "$records\server.log"
  Wait-Until { curl.exe --silent http://127.0.0.1:18580/ } 60 | Should -BeTrue
}

Describe 'The VPN with Kill switch on' {
  BeforeAll {
    Start-Capture open
    Start-Sleep 5
    $script:seenWithoutKillSwitch = Stop-Capture open
    $script:leakSeen = $LASTEXITCODE
    Install-Glitch seed-setup
    Start-Seed $glitch vpn | Should -BeTrue
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
    Start-Capture kill-switch
  }

  It 'is watched by a capture that does see a leak' {
    $leakSeen | Should -Be 1 -Because $seenWithoutKillSwitch
  }

  It 'comes back by itself after an update' {
    Install-Glitch Glitch-setup
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    $code = 'data\app.so'
    (Get-FileHash "$env:ProgramFiles\Glitch\$code").Hash | Should -Not -Be (Get-FileHash "$built\seed\$code").Hash
  }

  It 'comes back by itself within 15 seconds when its service dies' {
    Stop-Process -Name glitch_vpn_core_service -Force -PassThru | Wait-Process
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
  }

  It 'stays on when the window is closed' {
    (Get-Process glitch).CloseMainWindow() | Should -BeTrue
    Wait-Until { (Get-Process glitch).MainWindowHandle -eq 0 } 5 | Should -BeTrue
    Start-Sleep 3
    Get-Process glitch | Should -HaveCount 1
    Open-Page | Should -Be $page
  }

  It 'never breaks when the app is killed and opened again at once' {
    Stop-Glitch
    Start-Glitch
    1..20 | ForEach-Object { Start-Sleep -Milliseconds 500; Open-Page } | Should -Be (@($page) * 20)
  }

  It 'lets a person who is no administrator start its service' {
    sc.exe sdshow GlitchVpnCore | Out-String | Should -Match '\(A;;\w*RP\w*;;;IU\)'
  }

  It 'ends with the app, and the internet stays closed' {
    Stop-Glitch
    Start-Sleep 15
    Open-Page | Should -BeNullOrEmpty
    Test-Internet | Should -BeFalse
  }

  It 'keeps the internet closed when Windows takes its adapter away, and connects again once it is back' {
    Start-Glitch
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    Disable-NetAdapter GlitchVPN -Confirm:$false
    Wait-Until { -not (Open-Page) } 5 | Should -BeTrue
    Test-Internet | Should -BeFalse
    Enable-NetAdapter GlitchVPN -Confirm:$false
    Stop-Glitch
    Start-Glitch
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
  }

  It 'let nothing past the VPN through all of that' {
    $leaks = Stop-Capture kill-switch
    $LASTEXITCODE | Should -Be 0 -Because $leaks
  }

  It 'is gone after an uninstall while connected, and the internet is open' {
    Measure-Filters | Should -BeGreaterThan 0
    Uninstall-Glitch
    Get-Service GlitchVpnCore -ErrorAction Ignore | Should -BeNullOrEmpty
    Measure-Filters | Should -Be 0
    Test-Internet | Should -BeTrue
  }

  AfterAll { Save-Screen kill-switch; if (Test-Path $uninstaller) { Uninstall-Glitch } }
}

Describe 'System proxy' {
  BeforeAll {
    Set-SystemProxy 1 'proxy.office.example:3128' '*.office.example'
    $script:own = Read-SystemProxy
    Install-Glitch Glitch-setup
    Start-Seed "$built\seed\glitch.exe" systemProxy | Should -BeTrue
    Stop-Glitch
    Wait-Until { -not (Get-Process glitch -ErrorAction Ignore) } 10 | Should -BeTrue
    Read-SystemProxy | Should -Be $own
  }

  # The app connects at once, as after a press on Connect.
  BeforeEach {
    Start-Glitch --glitch-admin-elevated
    Wait-Until { (Read-SystemProxy) -like '1 127.0.0.1:*' } 20 | Should -BeTrue
  }

  It "gives the person's own setting back when the app is killed" {
    Stop-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 5 | Should -BeTrue
  }

  It "gives it back at the next start when the app's helper was killed too" {
    Stop-Glitch -HelperFirst
    Read-SystemProxy | Should -Not -Be $own
    Start-Glitch
    Wait-Until { (Read-SystemProxy) -eq $own } 10 | Should -BeTrue
    Stop-Glitch
  }

  It 'gives it back when Glitch is uninstalled while connected' {
    Uninstall-Glitch
    Read-SystemProxy | Should -Be $own
  }

  AfterAll {
    Save-Screen system-proxy
    if (Test-Path $uninstaller) { Uninstall-Glitch }
    Set-SystemProxy 0 '' ''
  }
}
