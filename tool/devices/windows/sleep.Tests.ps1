# The installed app over a sleep of its PC and over a network that goes, inside the machine that windows_sleep.ps1 has made ready and wakes.
# The PC hibernates: Windows tells its programs of the sleep, stops them with its adapters, and its clock jumps.
# What this does not show is in docs/map/platform.md, *Tests*.
BeforeAll {
  . $PSScriptRoot\..\..\..\integration_test\installed\steps.ps1
  $script:page = $env:GLITCH_PAGE
  # Flutter tells its controls through IAccessible: UI Automation finds its window empty.
  Add-Type -ReferencedAssemblies "$PSHOME\Accessibility.dll" -CompilerOptions "-nowarn:CS1701" @'
using System; using System.Runtime.InteropServices; using Accessibility;
public static class AppWindow {
  [DllImport("oleacc.dll")] static extern int AccessibleObjectFromWindow(IntPtr window, uint id, ref Guid kind, [MarshalAs(UnmanagedType.Interface)] out IAccessible found);
  [DllImport("oleacc.dll")] static extern int AccessibleChildren(IAccessible parent, int first, int count, [Out, MarshalAs(UnmanagedType.LPArray, SizeParamIndex = 2)] object[] children, out int got);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr after, string kind, string title);
  [DllImport("user32.dll")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] static extern void mouse_event(uint flags, uint x, uint y, uint data, UIntPtr extra);
  // The last control on the screen whose first line is `label`: a panel stands after what it covers.
  static int[] Find(IAccessible control, string label) {
    int[] place = null;
    try {
      if ((control.get_accName(0) ?? "").Split('\n')[0] == label && (Convert.ToInt32(control.get_accState(0)) & 0x10000) == 0) {
        control.accLocation(out int x, out int y, out int width, out int height, 0);
        if (width > 0) place = new[] { x + width / 2, y + height / 2 };
      }
      var children = new object[control.accChildCount];
      AccessibleChildren(control, 0, children.Length, children, out int got);
      for (int i = 0; i < got; i++) if (children[i] is IAccessible child) place = Find(child, label) ?? place;
    } catch (COMException) { }  // The control went while it was read.
    return place;
  }
  public static bool Click(IntPtr window, string label) {
    var kind = typeof(IAccessible).GUID;
    if (AccessibleObjectFromWindow(FindWindowEx(window, IntPtr.Zero, "FLUTTERVIEW", null), 0xFFFFFFFC, ref kind, out IAccessible all) != 0) return false;
    if (Find(all, label) is not int[] place) return false;
    SetCursorPos(place[0], place[1]);
    foreach (uint button in new uint[] { 2, 4 }) mouse_event(button, 0, 0, 0, UIntPtr.Zero);
    return true;
  }
}
'@
  # Steady is 5 seconds of pages with none missing. What gets past the VPN meanwhile is counted.
  function Wait-Steady([int]$Seconds) {
    $script:missed = Get-Date
    $script:past = 0
    Wait-Until {
      if ((Open-Page) -ne $page) { $script:missed = Get-Date }
      if ((Read-PastVpn) -eq 'open') { $script:past++ }
      ((Get-Date) - $missed).TotalSeconds -ge 5
    } ($Seconds + 5)
  }
  # The internet for a program that insists on the PC's own adapter: 'open', or what Windows says instead.
  function Read-PastVpn {
    $own = (Get-NetIPAddress -InterfaceAlias $ethernet -AddressFamily IPv4 -ErrorAction Ignore | Where-Object IPAddress -NotLike '169.254.*' | Select-Object -First 1).IPAddress
    if (-not $own) { return 'no address' }
    $client = [Net.Sockets.TcpClient]::new([Net.IPEndPoint]::new([ipaddress]$own, 0))
    try { $client.ConnectAsync('1.1.1.1', 443).Wait(1000) ? 'open' : 'no answer' } catch { "$($_.Exception.GetBaseException().SocketErrorCode)" } finally { $client.Dispose() }
  }
  # Clicks what a screen reader calls so in the app's window, once what the last click opened has come to rest.
  function Select-InApp([string]$Label) {
    Start-Sleep -Seconds 1
    $window = (Get-Process glitch | Where-Object MainWindowHandle -NE 0).MainWindowHandle
    Wait-Until { [AppWindow]::Click($window, $Label) } 10 | Should -BeTrue -Because "the window has '$Label'"
  }
  # The copy that is set up connects, and the installer's own build, which a person has, comes over it.
  function Start-Connected([string]$Engine, [string]$Seed) {
    $record = "$records\seed-$Engine$Seed.log"
    Start-Glitch "vpn $Engine `"$record`" $Seed"
    Wait-Until { (Get-Content $record -Tail 1 -ErrorAction Ignore) -match '^(ready|failed)' } 60 | Should -BeTrue
    Get-Content $record -Tail 1 | Should -Be 'ready'
    Install-Glitch Glitch-setup
    Wait-Until { (Open-Page) -eq $page } 30 | Should -BeTrue
  }
}

# Before any sleep: Windows wakes with its sign-in screen, and there nobody presses.
Describe 'Kill switch turned off in Settings while connected' {
  BeforeAll { Install-Glitch seed-setup; Start-Connected xray }

  It 'gives the internet back once the VPN is ended' {
    Measure-Filters | Should -BeGreaterThan 0
    foreach ($label in 'Settings', 'Connection', 'Kill switch') { Select-InApp $label }
    Start-Sleep -Seconds 2
    Open-Page | Should -Be $page
    # The block stands for as long as the session it was put up for.
    foreach ($label in 'Home', 'Disconnect') { Select-InApp $label }
    Wait-Until { (Read-Internet) -eq 'open' } 15 | Should -BeTrue
    Open-Page | Should -BeNullOrEmpty
  }

  AfterAll { Stop-Process -Name glitch -Force -ErrorAction Ignore; Uninstall-Glitch }
}

Describe 'After a sleep on <engine>, <name>' -ForEach @(
  foreach ($engine in 'xray', 'mihomo') {
    @{ engine = $engine; name = 'Kill switch on'; seed = '' }
    @{ engine = $engine; name = 'Kill switch off'; seed = 'open' }
  }
) {
  BeforeAll {
    $script:capture = "sleep-$engine$seed"
    $script:ethernet = (Get-NetAdapter -Physical | Where-Object Status -EQ Up | Select-Object -First 1).Name
    Install-Glitch seed-setup
    Read-PastVpn | Should -Be 'open'
    $from = Get-Date
    Start-Capture $capture
    # The capture has to show a leak before it is asked for none.
    Start-Sleep -Seconds 5
    Start-Connected $engine $seed
    $script:moments = @{ capture = $capture; from = $from; connected = Get-Date }
  }

  It 'opens every page again within 20 seconds, with nobody pressing' {
    # This goes to sleep too, mostly before the command returns, and finds the time gone when it wakes.
    $clock = Get-Date
    shutdown.exe /h
    $LASTEXITCODE | Should -Be 0
    $waited = [Diagnostics.Stopwatch]::StartNew()
    while (((Get-Date) - $clock).TotalSeconds -lt 30 -and $waited.Elapsed.TotalMinutes -lt 5) { $clock = Get-Date; Start-Sleep -Milliseconds 200 }
    $awake = Get-Date
    ($awake - $clock).TotalSeconds | Should -BeGreaterThan 30 -Because 'the PC slept'
    $inTime = Wait-Steady 20
    # How late it was says whether the VPN came back at all.
    if (-not $inTime -and -not (Wait-Steady 90)) { $script:missed = $null }
    $inTime | Should -BeTrue -Because $(if ($missed) { "the last page was missed $([int]($missed - $awake).TotalSeconds) s after the wake" } else { 'no page opened in two minutes' })
    # pktmon sees nothing of an adapter that slept until it is taken down, so here Windows is asked.
    if (-not $seed) { $past | Should -Be 0 }
  }

  It 'opens every page again within 20 seconds of <what>' -ForEach @(
    @{ what = 'a cable that was out for 16'; lose = { Disable-NetAdapter $ethernet -Confirm:$false; Start-Sleep -Seconds 16; Enable-NetAdapter $ethernet } }
    @{ what = 'a new address'; lose = { ipconfig /release $ethernet | Out-Null; Start-Sleep -Seconds 5; ipconfig /renew $ethernet | Out-Null } }
  ) {
    & $lose
    Wait-Steady 20 | Should -BeTrue
    if (-not $seed) { $past | Should -Be 0 }
  }

  AfterAll {
    Stop-Capture $capture
    # Written for windows_sleep.ps1, which reads the packets.
    $times = [ordered]@{}
    $moments.GetEnumerator() | ForEach-Object { $times[$_.Key] = $_.Value -is [datetime] ? $_.Value.ToString('HH:mm:ss.fff') : $_.Value }
    $times.adapters = $adapters
    $times | ConvertTo-Json | Set-Content "$records\$capture.json"
    Stop-Process -Name glitch -Force -ErrorAction Ignore
    Uninstall-Glitch
  }
}
