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

  # Windows raises an administrator without asking, whatever the PC had: no check can answer its window.
  $script:policy = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
  $script:consent = (Get-ItemProperty $policy).ConsentPromptBehaviorAdmin
  Set-ItemProperty $policy ConsentPromptBehaviorAdmin 0

  Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
  Add-Type -Namespace Tray -Name Native -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool PostMessage(IntPtr window, uint message, IntPtr place, IntPtr what);
[DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
[DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint x, uint y, uint data, UIntPtr extra);
'@
  # What Windows tells the app of a press on its icon: kTrayCallback of windows_tray.cpp, with the icon's number.
  function Send-ToTray([int]$Press) { [Tray.Native]::PostMessage($window, 0x8052, 0x00100010, 0x10000 -bor $Press) | Should -BeTrue }
  # Clicks an item of the menu that a right click on the icon opens. A screen reader's press needs the app's window in front.
  # A click while the menu is still coming, or with something over it, misses: the menu stays, and is clicked again.
  function Select-InTray([string]$Item) {
    Send-ToTray 0x7B
    $isMenu = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::ClassNameProperty, '#32768')
    $isItem = [Windows.Automation.PropertyCondition]::new([Windows.Automation.AutomationElement]::NameProperty, $Item)
    function Find-Menu { [Windows.Automation.AutomationElement]::RootElement.FindFirst('Children', $isMenu) }
    foreach ($attempt in 1..3) {
      $script:place = $null
      Wait-Until {
        $menu = Find-Menu
        $pressed = if ($menu) { $menu.FindFirst('Descendants', $isItem) }
        $last = $place
        $script:place = if ($pressed) { $pressed.Current.BoundingRectangle }
        $place -and $place -eq $last
      } 5 | Should -BeTrue -Because "the menu has '$Item' and stands still"
      $x, $y = ($place.X + $place.Width / 2), ($place.Y + $place.Height / 2)
      [Tray.Native]::SetCursorPos($x, $y) | Should -BeTrue
      foreach ($button in 2, 4) { [Tray.Native]::mouse_event($button, 0, 0, 0, [UIntPtr]::Zero) }
      if (Wait-Until { -not (Find-Menu) } 1) { return }
    }
    $over = [Windows.Automation.AutomationElement]::FromPoint([Windows.Point]::new($x, $y)).Current
    throw "The menu stays after three clicks on '$Item'. Under the cursor: '$($over.Name)' ($($over.ClassName))."
  }

  # What seed.dart does once it is told, with Kill switch on.
  # Gives the moment before the app heard it.
  function Tell-Glitch([string]$What) {
    $moment = Get-Date
    $script:told = @(Get-Content "$seeded.seen" -ErrorAction Ignore).Count
    Set-Content "$seeded.new" $What
    Move-Item "$seeded.new" "$seeded.do"
    Wait-Until { -not (Test-Path "$seeded.do") } 5 | Should -BeTrue
    $moment
  }
  # Waits until the app shows it, and gives the moment it did.
  function Wait-Shown([string]$Pattern, [int]$Seconds) {
    Wait-Until {
      $script:shown = Get-Content "$seeded.seen" -Tail 1
      $shown -match $Pattern
    } $Seconds | Should -BeTrue -Because "'$Pattern' comes after: $(Get-Content "$seeded.seen" -Tail 5 | Out-String)"
    [datetime]($shown -replace '^(\S+ \S+) .*', '$1')
  }
  # What the app has shown since it was last told something.
  function Read-Shown { Get-Content "$seeded.seen" | Select-Object -Skip $told }
  function Disconnect-Glitch { Tell-Glitch disconnect; Wait-Shown ' disconnected, closed,' 10 }
}

AfterAll { Set-ItemProperty $policy ConsentPromptBehaviorAdmin $consent }

# First, while the app has no data: with some the window mostly draws even where a second start breaks it.
Describe 'The first start, pressed twice' {
  BeforeAll { Install-Glitch Glitch-setup }

  # Guards against a window that never comes or stays black for good, not against a slow one: a computer kept busy
  # drew its first frame 72 seconds after the start.
  It 'opens one window, and it does not stay black for good' {
    Add-Type -AssemblyName System.Drawing
    # Not by UI Automation: once it has looked at this window, it finds every menu of the checks after this one empty.
    Add-Type -Namespace Window -Name Native -MemberDefinition '[DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr window, int[] edges);'
    function Get-Window { (Get-Process glitch -ErrorAction Ignore | Where-Object MainWindowHandle -NE 0).MainWindowHandle }
    function Measure-Colours {
      $edges = [int[]]::new(4)
      [Window.Native]::GetWindowRect((Get-Window), $edges) | Should -BeTrue
      $left, $top, $right, $bottom = $edges
      $picture = [Drawing.Bitmap]::new($right - $left - 40, $bottom - $top - 40)
      [Drawing.Graphics]::FromImage($picture).CopyFromScreen($left + 20, $top + 20, 0, 0, $picture.Size)
      $colours = foreach ($x in 0..99) { foreach ($y in 0..99) { $picture.GetPixel($x * $picture.Width / 100, $y * $picture.Height / 100).ToArgb() } }
      @($colours | Select-Object -Unique).Count
    }
    1..2 | ForEach-Object { [Diagnostics.Process]::Start($glitch) }
    Wait-Until { Get-Window } 120 | Should -BeTrue -Because 'the window comes'
    # A window that never drew is one colour throughout. The second look is for one still fading in: what is behind shows through it.
    Wait-Until { (Measure-Colours) -gt 5 -and $(Start-Sleep -Seconds 1; (Measure-Colours) -gt 5) } 60 | Should -BeTrue -Because 'the window that came does not stay black'
    # The second start ends once the first has answered it.
    Wait-Until { @(Get-Process glitch).Count -eq 1 } 60 | Should -BeTrue -Because 'the second start ends in the first one''s window'
  }

  AfterAll {
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    Uninstall-Glitch
    Remove-Item "$env:APPDATA\app.glitch.vpn", "$env:LOCALAPPDATA\app.glitch.vpn" -Recurse -Force
  }
}

Describe "Windows' own tools and modules" {
  BeforeAll {
    $module = "$([Environment]::GetFolderPath('MyDocuments'))\WindowsPowerShell\Modules\OfTheAccount"
    $loaded = "$records\module-loaded.txt"
    Install-Glitch Glitch-setup
    Start-Glitch
    Wait-Until { Get-Process glitch -ErrorAction Ignore } 20 | Should -BeTrue
    New-Item $module -ItemType Directory -Force | Out-Null
    $commands = 'Get-CimInstance', 'Invoke-CimMethod', 'Get-Process', 'Start-Process', 'Stop-Process', 'Get-Service' | ForEach-Object { "function $_ {}" }
    Set-Content "$module\OfTheAccount.psm1" (@("Set-Content '$loaded' 'loaded'") + $commands)
    # Runs it with the module path of an account.
    function Invoke-AsAccount([scriptblock]$Action) {
      $path, $policy = $env:PSModulePath, $env:PSExecutionPolicyPreference
      $env:PSModulePath = [Environment]::GetEnvironmentVariable('PSModulePath', 'Machine')
      $env:PSExecutionPolicyPreference = 'Bypass'
      try { & $Action } finally {
        $env:PSModulePath, $env:PSExecutionPolicyPreference, $env:COMPLUS_InstallRoot = $path, $policy, $null
      }
    }
    Invoke-AsAccount { Start-Process powershell.exe '-NoProfile -NonInteractive -Command "Get-CimInstance Win32_Process"' -Wait -WindowStyle Hidden }
    $loaded | Should -Exist -Because 'PowerShell finds the module in Documents'
    Remove-Item $loaded
  }

  # The .NET runtime is sought in COMPLUS_InstallRoot, and there is none: PowerShell does not start with it.
  It 'are all that an update uses, and the app is open again after it' {
    Invoke-AsAccount { $env:COMPLUS_InstallRoot = $records; Install-Glitch Glitch-setup }
    $loaded | Should -Not -Exist
    Wait-Until { (Get-CimInstance Win32_Process -Filter "Name = 'glitch.exe'").CommandLine -match '--after-update' } 20 | Should -BeTrue
    (Get-Service GlitchVpnCore).Status | Should -Be 'Running'
  }

  It 'are all that an uninstall uses, and the app and its service are gone after it' {
    Invoke-AsAccount { $env:COMPLUS_InstallRoot = $records; Uninstall-Glitch }
    $loaded | Should -Not -Exist
    Get-Process glitch -ErrorAction Ignore | Should -BeNullOrEmpty
    Get-Service GlitchVpnCore -ErrorAction Ignore | Should -BeNullOrEmpty
    Test-Path $glitch | Should -BeFalse
  }

  AfterAll {
    Remove-Item $module -Recurse -Force -ErrorAction Ignore
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    if (Test-Path "$env:ProgramFiles\Glitch\unins000.exe") { Uninstall-Glitch }
    Remove-Item "$env:APPDATA\app.glitch.vpn", "$env:LOCALAPPDATA\app.glitch.vpn" -Recurse -Force -ErrorAction Ignore
  }
}

# While Windows' own filters hold, an update may speak to nothing but the subscription's servers. seed.dart does here what a
# file tells it: no other program can press Update. Between two connects stay under a minute, or GitHub cancels the job.
Describe 'Updates with Kill switch on and no VPN' {
  BeforeAll {
    Install-Glitch seed-setup
    $script:updatesCaptured = Get-Date
    Start-Capture updates
    # A list that anybody may read, of a server that is not there.
    $list = "https://raw.githubusercontent.com/$env:GITHUB_REPOSITORY/$env:GITHUB_SHA/integration_test/installed/dead_servers.txt"
    Start-Seed $glitch vpn xray $list updates
    $script:updatesClosed = [datetime](Select-String $seeded -Pattern '^Kill switch on at (.+)$').Matches[0].Groups[1].Value
    $script:service = (Get-Process glitch_vpn_core_service).Id
    $script:kestrel = (Select-String "$records\server.log" -Pattern '^Kestrel 02 is on port (\d+)$').Matches[0].Groups[1].Value

    function Connect-Glitch { Tell-Glitch connect; Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue }
    # What the service holds of a relay: its connection to the server that carries the lists, and the port the app is given.
    function Get-Relay([string]$State) {
      Get-NetTCPConnection -OwningProcess $service -ErrorAction Ignore | Where-Object {
        ($State -ne 'Listen' -and $_.State -eq 'Established' -and $_.RemotePort -eq $kestrel) -or
        ($State -ne 'Established' -and $_.State -eq 'Listen' -and $_.LocalPort -in $relayPorts)
      }
    }
    # Ends with a list that never ends on its way through that server. A ping's connection is gone within the second, and a
    # press while an update runs changes nothing.
    function Start-EndlessUpdate {
      Wait-Until { Tell-Glitch 'update slow.glitch.test' | Out-Null; Start-Sleep -Seconds 1; Get-Relay Established } 15 | Should -BeTrue
      $script:relayPorts = (Get-NetTCPConnection -OwningProcess $service -State Listen -LocalAddress 127.0.0.1).LocalPort
      Get-Relay Listen | Should -Not -BeNullOrEmpty
    }
    function Wait-RelayGone {
      Wait-Until { -not (Get-Relay) } 5 | Should -BeTrue
      (Get-Process glitch_vpn_core_service).Id | Should -Be $service
    }
    function Measure-Given([string]$Path) { @(Select-String -Path $Path -Pattern '^gave dead_servers\.txt$').Count }

    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
    # Both lists are only behind the VPN's servers. The first of them comes through the VPN.
    foreach ($behind in 'provider.glitch.test', 'slow.glitch.test') { Tell-Glitch "add $behind"; Wait-Shown "updated: .*$behind" 15 }
  }

  It 'bring a list through a server of the subscription, and nothing is asked' {
    Disconnect-Glitch
    Tell-Glitch 'age provider.glitch.test'
    Wait-Shown 'updated: (?!.*provider\.glitch\.test)' 5
    Tell-Glitch 'update provider.glitch.test'
    Wait-Shown 'updated: .*provider\.glitch\.test' 15
    Read-Shown | Should -Not -Match 'asks:'
  }

  It 'ask once the servers are dead: nothing goes after Cancel, and after Update the list comes' {
    Tell-Glitch 'age raw.githubusercontent.com'
    Wait-Shown 'updated: (?!.*raw\.githubusercontent\.com)' 5
    Tell-Glitch 'update raw.githubusercontent.com'
    Wait-Shown 'asks: ' 15
    Tell-Glitch 'press Cancel'
    Wait-Shown 'updated: [^,]*$' 5
    # A list that is let past comes in less.
    Start-Sleep -Seconds 3
    Read-Shown | Should -Not -Match 'updated: [^,]*raw\.githubusercontent\.com'
    Tell-Glitch 'update raw.githubusercontent.com'
    Wait-Shown 'asks: ' 15
    $received = 'updated: [^,]*raw\.githubusercontent\.com[^,]*$'
    $retry = 'toast: (?<toast>.+ / Try again), updated: [^,]*$'
    $script:failedAt = $null
    $script:letOut = Tell-Glitch 'press Update'
    $script:letIn = Wait-Shown "$received|$retry" 20
    if ($shown -notmatch $received -and $shown -match $retry) {
      Write-Host "::warning::raw.githubusercontent.com: $($Matches.toast)"
      $script:failedAt = $letIn
      Tell-Glitch 'press Try again'
      Wait-Shown 'asks: ' 15
      $script:letOutAgain = Tell-Glitch 'press Update'
      $script:letIn = Wait-Shown $received 20
    }
    Start-Sleep -Seconds 3
    Connect-Glitch
  }

  It 'are cut by Connect, which they do not hold up' {
    Disconnect-Glitch
    Start-EndlessUpdate
    (Measure-Command { Connect-Glitch }).TotalSeconds | Should -BeLessThan 10
    Wait-RelayGone
  }

  It 'go on by themselves through a server chosen for them' {
    Disconnect-Glitch
    Tell-Glitch 'age provider.glitch.test'
    Wait-Shown 'updated: (?!.*provider\.glitch\.test)' 5
    Tell-Glitch 'through provider.glitch.test'
    Wait-Shown 'updated: .*provider\.glitch\.test' 15
    Read-Shown | Should -Not -Match 'asks:'
  }

  # The service leaves loopback on this PC (wayOutside), with no adapter to bind.
  It 'go through an AmneziaWG server, and nothing is asked' {
    $conf = "$records\server-for-updates.conf"
    $server = Start-Process "$built\awg_server.exe" "-files `"$PSScriptRoot`" 3.1" -PassThru -WindowStyle Hidden -RedirectStandardOutput $conf
    try {
      Wait-Until { (Get-Content $conf -Tail 1) -like '# Serving *' } 5 | Should -BeTrue
      # Keep a config snapshot while the server appends requests to stdout.
      Copy-Item $conf "$conf.copy"
      Tell-Glitch "add 203.0.113.1/dead_servers.txt through $conf.copy"
      Wait-Shown 'updated: .*203\.0\.113\.1' 20
      Read-Shown | Should -Not -Match 'asks:'
      $added = Measure-Given $conf
      $added | Should -BeGreaterThan 0
      Tell-Glitch 'update 203.0.113.1'
      Wait-Until { (Measure-Given $conf) -gt $added -and ((Read-Shown) -match 'applied: 203\.0\.113\.1$') } 15 | Should -BeTrue
      Read-Shown | Should -Not -Match 'asks:'
    } finally { Stop-Process -InputObject $server }
    Tell-Glitch 'through provider.glitch.test'
  }

  It 'are cut when Kill switch goes off' {
    Start-EndlessUpdate
    $script:updatesOpened = Tell-Glitch open
    Wait-Shown ' disconnected, open,' 5
    Wait-RelayGone
    Tell-Glitch close
    $script:updatesClosedAgain = Wait-Shown ' disconnected, closed,' 10
  }

  It 'are cut within 5 seconds of the app, and the internet stays closed' {
    Start-EndlessUpdate
    Stop-Glitch
    Wait-RelayGone
    Read-Internet | Should -Be 'closed'
  }

  It 'let nothing out until Update was pressed on the question' {
    $script:updatesEnded = Get-Date
    Stop-Capture updates
    Read-Leaks updates $updatesCaptured $updatesClosed | Should -Match 'LEAK 1\.1\.1\.1 tcp 443' -Because 'the capture sees what goes out while nothing stops it'
    Read-Leaks updates $updatesClosed $letOut | Should -Match '\| LEAKS 0\b'
  }

  It 'let only the requested list out while each permission holds' {
    $from = $letOut
    if ($failedAt) {
      Read-Leaks updates $from $failedAt raw.githubusercontent.com | Should -Match '\| LEAKS 0\b'
      Read-Leaks updates $failedAt $letOutAgain | Should -Match '\| LEAKS 0\b'
      $from = $letOutAgain
    }
    $download = Read-Leaks updates $from $letIn raw.githubusercontent.com
    $download | Should -Match '\| LEAKS 0\b'
    $download | Should -Match "sent directly by a rule: \{.*'tcp', 443\)"
  }

  It 'let nothing out after it' {
    Read-Leaks updates $letIn $updatesOpened | Should -Match '\| LEAKS 0\b'
    Read-Leaks updates $updatesClosedAgain $updatesEnded | Should -Match '\| LEAKS 0\b'
  }

  AfterAll {
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    Uninstall-Glitch
    Remove-Item "$env:APPDATA\app.glitch.vpn", "$env:LOCALAPPDATA\app.glitch.vpn" -Recurse -Force
  }
}

# The name is a root server's, for its address that never changes: DNS over HTTPS gives it to the app from the internet, and here
# the PC has that address itself. The network's DNS server is Google's, which the PC takes too: its answer comes first.
Describe 'A server given by a name, with Kill switch on' {
  BeforeAll {
    $serverName = 'a.root-servers.net'
    $serverAddress = '198.41.0.4'
    $networkDns = '8.8.8.8'
    # The runner reaches GitHub by its own DNS server. installed.yml gives it back from this file when the checks are cut off.
    $script:dnsBefore = Get-DnsClientServerAddress -InterfaceIndex $ethernet -AddressFamily IPv4
    $dnsBefore | Select-Object InterfaceIndex, ServerAddresses | Export-Clixml "$records\dns-before.xml"

    # Without the first an added address ends DHCP, and with it the runner's own. Azure answers for every address, so Windows
    # would take each of these for a duplicate.
    netsh interface ipv4 set interface $ethernet dhcpstaticipcoexistence=enabled
    Set-NetIPInterface -InterfaceIndex $ethernet -AddressFamily IPv4 -DadTransmits 0
    foreach ($address in $serverAddress, $networkDns) {
      netsh interface ipv4 add address $ethernet "$address/32" store=active skipassource=true
      Wait-Until { (Get-NetIPAddress $address -ErrorAction Ignore).AddressState -eq 'Preferred' } 10 | Should -BeTrue -Because "the PC has $address"
    }
    $script:namedServer = Start-Process dart "run integration_test/installed/named_server.dart $serverName $serverAddress $networkDns" -WindowStyle Hidden -PassThru -RedirectStandardOutput "$records\named-server.log" -RedirectStandardError "$records\named-server-errors.log"
    Wait-Until { Select-String "$records\named-server.log" -Pattern '^Named 03 is ' } 60 | Should -BeTrue
    $script:namedPage = (Select-String "$records\named-server.log" -Pattern '^Named 03 answers: (.+)$').Matches[0].Groups[1].Value
    $script:namedLink = (Select-String "$records\named-server.log" -Pattern '^Named 03 is (.+)$').Matches[0].Groups[1].Value
    $namedLink | Should -BeLike "*@${serverName}:*"
    function Read-Address([string]$Dns) { (Resolve-DnsName $serverName -Type A -Server $Dns -DnsOnly).IPAddress }
    Read-Address 127.0.0.1 | Should -Be $serverAddress
    Read-Address $networkDns | Should -Be '192.0.2.1'

    Install-Glitch seed-setup
    Start-Seed $glitch vpn xray told named
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
  }

  Context 'on <_>' -ForEach xray, mihomo {
    BeforeAll { $script:engine = $_ }

    # xray turns to the other address once two probes of the false one have failed, 11 seconds after the start.
    It 'connects and opens a page where <network>' -ForEach @(
      @{ network = "the PC's only DNS server is a program of its own"; dns = '127.0.0.1'; seconds = 15 }
      @{ network = "the network's DNS gives a false address for it, and first"; dns = '8.8.8.8'; seconds = 30 }
    ) {
      Disconnect-Glitch
      Set-DnsClientServerAddress -InterfaceIndex $ethernet -ServerAddresses $dns
      Clear-DnsClientCache
      Tell-Glitch "connect $engine $namedLink"
      $opened = Wait-Until { (Open-Page) -eq $namedPage } $seconds
      $opened | Should -BeTrue -Because "the app showed: $(Read-Shown | Out-String)"
    }
  }

  AfterAll {
    Set-DnsClientServerAddress -InterfaceIndex $ethernet -ServerAddresses $dnsBefore.ServerAddresses
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    Uninstall-Glitch
    Remove-Item "$env:APPDATA\app.glitch.vpn", "$env:LOCALAPPDATA\app.glitch.vpn" -Recurse -Force
    # Ends dart's own child too, which holds the two DNS servers.
    taskkill.exe /PID $namedServer.Id /T /F
    foreach ($address in $serverAddress, $networkDns) { netsh interface ipv4 delete address $ethernet $address }
  }
}

# Windows leaves an open connection on the adapter it was opened on. The far end is on the internet, where the other captures look
# too: a packet to an address of the PC's own never reaches the adapter, and a route to a made-up one would win over the tunnel's.
Describe 'What was open before Connect, with Kill switch off' {
  BeforeAll {
    $script:own = (Get-NetIPAddress -InterfaceIndex $ethernet -AddressFamily IPv4).IPAddress
    function Disconnect-Open {
      Tell-Glitch disconnect
      Wait-Shown ' disconnected, open,' 10
      Wait-Until { (Find-NetRoute -RemoteIPAddress 1.1.1.1 | Select-Object -First 1).InterfaceIndex -eq $ethernet } 5 | Should -BeTrue
    }
    function Measure-AskedOfServer { @(Select-String "$records\server.log" -Pattern '^Harbor 01 was asked for 1\.1\.1\.1:80$').Count }

    Install-Glitch seed-setup
    Start-Seed $glitch vpn xray 'open told' older
    Wait-Until { (Open-Page) -eq $page } 15 | Should -BeTrue
    Disconnect-Open
  }

  It 'goes on through the VPN on <_>, the local network is left alone, and nothing is in the way after Disconnect' -ForEach xray, mihomo {
    $name = "older-$_"
    $log = "$records\$name.txt"
    $stop = "$records\$name.stop"
    Start-Capture $name -Quiet
    $opening = Get-Date
    $program = Start-Process python "-u `"$PSScriptRoot\older_connections.py`" $own `"$stop`"" -PassThru -WindowStyle Hidden -RedirectStandardOutput $log -RedirectStandardError "$records\$name-errors.txt"
    try {
      foreach ($kept in 'tcp', 'udp', 'local') {
        Wait-Until { Select-String $log -Pattern " $kept answered$" } 10 | Should -BeTrue -Because "$kept is answered before Connect"
      }
      $askedBefore = Measure-AskedOfServer
      $connecting = Tell-Glitch "connect $_"
      $settled = (Wait-Shown ' connected, open,' 20).AddSeconds(4)
      Start-Sleep -Seconds 8
      $asked = Measure-AskedOfServer
      $disconnecting = Get-Date
      Disconnect-Open
      $disconnected = Get-Date
      New-Item $stop
      $program.WaitForExit(15000) | Should -BeTrue
    } finally { if (-not $program.HasExited) { Stop-Process -InputObject $program } }
    Stop-Capture $name
    $said = Get-Content $log

    # The capture sees both sockets before the VPN, and still sees what leaves after it.
    $before = Read-Leaks $name $opening $connecting
    $before | Should -Match 'LEAK 1\.1\.1\.1 tcp 80 '
    $before | Should -Match 'LEAK 1\.1\.1\.1 udp 443 '
    Read-Leaks $name $settled $disconnecting | Should -Not -Match 'LEAK 1\.1\.1\.1 (tcp 80|udp 443) '
    Read-Leaks $name $disconnected (Get-Date) | Should -Match 'LEAK 1\.1\.1\.1 udp 443 '

    foreach ($kept in 'tcp', 'udp') {
      $first, $next = @($said -match " $kept opened from ") -replace '.* '
      $first | Should -Be $own
      @($next)[0] | Should -Not -BeNullOrEmpty -Because "$kept is opened again: $($said | Out-String)"
      @($next)[0] | Should -Not -Be $own
    }
    $asked | Should -BeGreaterThan $askedBefore
    $said -match ' local broke ' | Should -BeNullOrEmpty
    $said | Where-Object { $_ -like '* local answered' -and $_ -gt ('{0:HH:mm:ss.fff}' -f $settled) } | Should -Not -BeNullOrEmpty
    $said[-1] | Should -BeLike '* again answered'
  }

  AfterAll {
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    Uninstall-Glitch
    Remove-Item "$env:APPDATA\app.glitch.vpn", "$env:LOCALAPPDATA\app.glitch.vpn" -Recurse -Force
  }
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

  # A WireGuard server answers whoever greeted it last with a pair of keys: a greeting of the ping's own takes 15 seconds
  # of pages. First, while the copy that presses Ping is the one that runs.
  It 'loses no page of a WireGuard server while the app pings it' {
    $kind = @{ xray = 'WireGuard'; mihomo = '3.1' }[$_]
    $conf = "$records\server-in-use-$_.conf"
    # mihomo's UDP goes out by the PC's own adapter, from which 127.0.0.1 is out of reach.
    $own = (Get-NetIPAddress -InterfaceIndex $ethernet -AddressFamily IPv4).IPAddress
    $server = Start-Process "$built\awg_server.exe" "-address $own $kind" -PassThru -WindowStyle Hidden -RedirectStandardOutput $conf
    function Open-ServersPage { curl.exe --silent --max-time 4 --noproxy '*' http://203.0.113.1 }
    try {
      Wait-Until { (Get-Content $conf -Tail 1) -like '# Serving *' } 5 | Should -BeTrue
      Copy-Item $conf "$seeded.new"; Move-Item "$seeded.new" "$seeded.server"
      Wait-Until { Open-ServersPage } 20 | Should -BeTrue
      New-Item "$seeded.ping"
      # The last page is asked for after the pings.
      $clock = [Diagnostics.Stopwatch]::StartNew()
      $pages = do { $pinged = Test-Path "$seeded.pinged"; "$(Open-ServersPage)" } until ($pinged -or $clock.Elapsed.TotalSeconds -gt 60)
      $pinged | Should -BeTrue -Because 'the app ends its pings within a minute'
      $pages | Select-Object -Unique | Should -Be "from the server of $kind"
      Get-Content "$seeded.pinged" | Should -Match '^\d+ \d+$'
      Remove-Item "$seeded.server"
      Wait-Until { -not (Test-Path "$seeded.ping") -and (Open-Page) -eq $page } 15 | Should -BeTrue
    } finally { Stop-Process -InputObject $server }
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

  # The app needs an administrator then, whom the checks have Windows raise without asking. A person's own answer to
  # that window is theirs to see.
  It 'comes back on Connect when its service is disabled in Windows, and not by a start of the app' -Skip:($_ -eq 'mihomo') {
    Stop-Glitch
    sc.exe config GlitchVpnCore start= disabled | Out-Null
    Stop-Service GlitchVpnCore
    Start-Glitch
    Wait-Until { Open-Page } 10 | Should -BeFalse
    (Get-Service GlitchVpnCore).StartType | Should -Be 'Disabled'
    $window = (Get-Process glitch | Where-Object MainWindowHandle -NE 0).MainWindowHandle
    Select-InTray 'Connect'
    Wait-Until { (Open-Page) -eq $page } 20 | Should -BeTrue
    (Get-Service GlitchVpnCore).StartType | Should -Be 'Automatic'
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

  # A PC that sleeps stops every program at once, and its clock goes on. tool/devices/windows takes a machine to a sleep of its own.
  # On one engine: it takes over a minute of the 12 that the checks have.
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

  # WinINET is what most programs read the setting through. The VPN's server closes whatever is not its own site.
  It 'takes a program of the PC through the server, and to an address of the local network past it' {
    function Read-ThroughWindows([string]$Address) { $asked = New-Object -ComObject Msxml2.XMLHTTP; $asked.open('GET', $Address, $false); $asked.send(); $asked.responseText }
    Read-ThroughWindows $site | Should -Be $page
    $own = (Get-NetIPAddress -InterfaceIndex (Get-NetRoute 0.0.0.0/0 | Select-Object -First 1).InterfaceIndex -AddressFamily IPv4).IPAddress
    $router = Start-Process python "-m http.server 18599 --directory `"$PSScriptRoot`"" -WindowStyle Hidden -PassThru
    try {
      Wait-Until { curl.exe --silent --noproxy '*' "http://${own}:18599/steps.ps1" } 10 | Should -BeTrue
      Read-ThroughWindows "http://${own}:18599/steps.ps1" | Should -BeLike '*What a person does with the installed app*'
    } finally { Stop-Process -InputObject $router }
    Stop-Glitch
  }

  It "does in the tray's menu what each of its items says" {
    $window = (Get-Process glitch | Where-Object MainWindowHandle -NE 0).MainWindowHandle
    Select-InTray 'Disconnect'
    Wait-Until { (Read-SystemProxy) -eq $own } 10 | Should -BeTrue
    Open-Page $proxy | Should -BeNullOrEmpty
    Select-InTray 'Connect'
    Wait-Until { (Read-SystemProxy) -like '1 127.0.0.1:*' -and (Open-Page $proxy) -eq $page } 15 | Should -BeTrue
    Select-InTray 'Quit Glitch'
    Wait-Until { -not (Get-Process glitch -ErrorAction Ignore) } 10 | Should -BeTrue
    Read-SystemProxy | Should -Be $own
  }

  # What a power cut leaves: neither the app nor its helper lived to give it back. Windows runs the command at the sign-in.
  It 'gives it back at the next sign-in when the power was cut' {
    Stop-Glitch -Helper
    Stop-Glitch
    Read-SystemProxy | Should -BeLike "1 $proxy *"
    Start-Process runonce.exe '/AlternateShellStartup'
    Wait-Until { (Read-SystemProxy) -eq $own } 15 | Should -BeTrue
    Wait-Until { -not (Get-Process glitch -ErrorAction Ignore) } 10 | Should -BeTrue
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
