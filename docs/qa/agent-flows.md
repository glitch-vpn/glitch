<!-- ABOUT: What an agent checks of Glitch through the product itself, alone on a developer's machine, after a
task merges. Each flow names its domains and needs, a setup, and sections that each show one part of the product. -->

# Agent flows

A task's card names on its `Flows:` line the sections of these flows that show its change, as
`AF-NN/<section>`, from the areas the change touches (`docs/map/areas/README.md`); a flow named
without a section is walked whole. After the merge the `qa` agent walks each flow named, on the merged
commit: its Setup, then the named sections and no others, and reports each section as passed, failed
or not run. CI has run the whole suite and the scenarios on the pull request (*What runs without a walk*), so a flow
goes through the product rather than repeating them. Every step here an agent can take alone; what needs a person
is in `user-checklists.md`.

What stands here waits for a set of checks to take it over (the `task` skill, section 9). A step that a walk shows
wrong is corrected here in the same change as the report.

| Id | Flow | Sections | Domains | Time |
|---|---|---|---|---|
| AF-01 | The Windows app, from this commit | tray, reattach | app-ui, platform, vpn, data | 20 min |
| AF-02 | The Android app on the phone or the emulator | install, connect, disconnect, reattach, restart, quick-tile, self-update-reconnect | app-ui, platform, vpn | 20 min |
| AF-05 | The Windows kill switch holds, on a VM | on, crash, service-start, network, app-killed, off, tunnel-lost | platform, vpn | 45 min |
| AF-06 | A link from outside the app | outside | app-ui, data | 15 min |
| AF-09 | Logs through the system's share window | logs-share | app-ui, vpn | 15 min |
| AF-11 | Windows' proxy setting comes back, on a VM | point, killed, killed-both, power-off, update, uninstall | platform, vpn, release | 90 min |

Times are the most a whole flow takes; its own text says what the builds add or save.

## What runs without a walk

CI runs each of these on a pull request that touches the code (`docs/map/release.md`, *What CI runs*).

- **The scenarios**, `integration_test/`, a person's path on a real session: on Windows, from an administrator's shell,
  `flutter test integration_test/<file> -d windows`, one file a command; on Android
  `dart pub global run patrol_cli:main test --target integration_test/<file>`, on a test device with no VPN on and
  with the `patrol_cli` that `ci.yml` names.
- **The engines' tests**, `test/engines`, the app's code over the pinned core with no device, on Linux:
  `docs/map/vpn.md`, *Tests*.
- **The Windows runner's own tests and Android's**, with no session: `docs/map/platform.md`, *Tests*.

## How a flow is laid out

Each flow opens with its **Domains**, what it **Needs** and its **Time**. Its **Setup** is what every
section needs: a build, a running app. It is walked once, first; where its **Ready when** fails, the
flow fails before any section. **Afterwards** stops and puts back what the flow started, whichever
sections ran.

Each section, `AF-NN/<section>`, shows one part of the product on its own, with its own steps and its
own **Passed when**. Sections are walked in the order written, each from what Setup left. Read the
named ones before walking Setup: one that needs another's work says so.

## Before any flow

- Load `setup`, then the skills the flow's **Needs** names. A flow or a section this
  machine cannot run is reported as not run, with what is missing.
- The app is started from `tool/qa/main_marionette.dart` (`flutter run -t`, or the Android build in the
  `marionette` skill) and its screens are tapped, typed into and read through the `marionette` CLI;
  a step names a control by its text. System surfaces (consent, installer, notifications, tray, UAC)
  stay on adb, screenshots and the window tools.
- Build from the merged commit, and check the build holds it: the binary's time is later than the
  commit's, and `dart run build_runner build --delete-conflicting-outputs` and `dart run slang` leave
  the tree's content unchanged: slang rewrites its date line and build_runner may write LF line endings,
  so compare with `git diff --ignore-cr-at-eol` and restore those files. Run that check in a fresh
  worktree of the commit, not the main checkout, where build_runner can sit idle for good (B-0557).
- A connection a flow makes goes through a server the person has added for testing; a flow never
  adds a real subscription of its own, and never prints a config link, a key or a subscription address
  into its report. For subscription walks, use the local fake provider (`docs/qa/fake-provider.md`).
- Leave the machine as found: disconnect what the flow connected, stop what it started, by its id, and
  touch nothing it did not start — the installed Glitch and its service included.

## AF-01 The Windows app, from this commit

- **Domains:** app-ui, platform, vpn, data
- **Needs:** Windows with the Flutter desktop toolchain; `windows-host`; a server added for testing.
- **Shell:** PowerShell.
- **Time:** 20 min cold, 8 warm.

**Setup**

1. Note what already runs and leave it alone: `Get-Process glitch -ErrorAction SilentlyContinue`,
   `Get-Service GlitchVpnCore -ErrorAction SilentlyContinue`. A debug build runs a core of its own and
   leaves the installed service as it found it.
2. `flutter build windows --debug -t tool/qa/main_marionette.dart`; compare the time of
   `build\windows\x64\runner\Debug\glitch.exe` with the merged commit's.
3. Start it as the `marionette` skill says. A section that connects needs the app elevated from its
   start: an administrator shell runs `flutter run` with `--vmservice-out-file` (`marionette`, Windows).

**Ready when** the window appears and the console holds no exception.

**Afterwards:** disconnect if connected; stop the `glitch` process this flow started, by its id.

### AF-01/tray — Close to the tray and quit

Driving the tray from a script (Win32 through `ctypes`): send the app's tray window its callback message to open
the menu; the menu runs with `TPM_RETURNCMD`, so a `WM_COMMAND` sent to it chooses nothing — pick an item with the
keyboard (arrows, then Enter). Closing is the main window's `WM_CLOSE`, the same as the header's ×.

1. On a fresh Windows profile, open Settings › General. Minimize to tray on close starts on.
   Launch at sign-in and Connect on launch follow it, both off. Connect to the test server.
2. Close the window, check for the Windows notification, then left-click the tray icon. Close a
   second time and check that the notification does not repeat.
3. Right-click the tray icon. Check the server status and Disconnect, Show window and Quit Glitch
   VPN. Disconnect, then reconnect from the menu. Quit from the menu and repeat by turning off
   Minimize to tray on close and using the window's close button.
4. With the Windows service running, leave Launch at sign-in off. Turn on Connect on launch,
   quit and start Glitch again. Check that it connects to the selected server. In the other
   desktop mode, turn Connect on launch off, quit and start again. Check that it stays off
   and Glitch stays disconnected. Launch at sign-in stays off throughout.

**Passed when** a close to the tray leaves the connection up, both quit paths end it, and the icon,
tooltip and actions follow the connection on both light and dark Windows taskbars. Use UC-05 for a
real Windows sign-in.

### AF-01/reattach — A relaunch over a live tunnel

1. Connect. While connected, stop the app's process by its id; start it again.

**Passed when** the restarted app reads connected, with the same server and external IP, without a
new connect.

## AF-02 The Android app on the phone or the emulator

- **Domains:** app-ui, platform, vpn
- **Needs:** a phone on `adb` or an emulator, and a television for `AF-02/connect`; `android-device`; a server added
  for testing.
- **Time:** 20 min cold, 8 warm.

**Setup**

1. `adb devices -l`; with more than one device, every command names `-s <serial>`.
2. `flutter build apk --debug -t tool/qa/main_marionette.dart`, then `adb install -r build\app\outputs\flutter-apk\app-github-debug.apk`
   (the `github` flavour is the default: `docs/map/release.md`).
3. Start the app; keep `adb logcat` for its process running into a file.

**Ready when** the app's main screen is drawn.

**Afterwards:** disconnect; stop the logcat; leave the app installed.

### AF-02/install — It installs over the last build

1. The install in Setup.

**Passed when** `adb install -r` answered `Success` and the app opened with the configs it had.

### AF-02/connect — Connect on a television

The scenarios connect on a phone and on Windows; none runs on a television.

1. By the remote's keys alone (`adb shell input keyevent`) pick the test server and press Connect.

**Passed when** the status reaches connected, and `adb shell dumpsys connectivity` reads «VPN CONNECTED»
(Android 10 and older: `type: VPN[], state: CONNECTED`).

### AF-02/disconnect — Disconnect

1. Press the connect button again.

**Passed when** the status returns to disconnected, the status bar's VPN mark goes, and
`dumpsys connectivity` no longer reads «VPN CONNECTED» or `type: VPN[], state: CONNECTED`.

### AF-02/reattach — Back over a live tunnel

1. Connect. While connected, leave the app with Back until its activity finishes
   (`adb shell input keyevent KEYCODE_BACK`), then open it again from the launcher. A force-stop
   ends the tunnel too and is not this check.
2. Leave it the same way, press Disconnect in the notification, and open the app after it.
3. Press the tile with the app's process ended, and open the app while it connects (`AF-02/quick-tile`).

**Passed when** at step 1 the app reads connected, with the same server, without a new connect; at step 2 the
notification and the status bar's VPN mark go within a second with no app opened, and the app reads Not connected; at step 3 it reads Connecting (it may read Connected for a moment first), then Connected, its
counters move, and its Disconnect ends the session.

### AF-02/restart — The VPN comes back after its process died

Needs a debug build, and a phone where `adb shell am crash <package>` ends the process. On MIUI the app needs
Autostart allowed.

1. Connect; `adb shell am crash <package>`; read `dumpsys connectivity` and the notifications every second for 20 s.
2. Within a minute of the return, crash it again and read the same.
3. Connect by hand, press Disconnect in the notification and crash the process at once.
4. Connect, crash it, and start another app's VPN within the second.

**Passed when** at step 1 the tunnel is back within a few seconds with one notification and nothing opened, and Logs hold
an automatic start by service restart that connected; at step 2 nothing comes back and no notification stays; at step 3
it stays off; at step 4 the other app's VPN stays up and Logs hold the start as failed with `AnotherVpnActive`.

### AF-02/quick-tile — The tile and the launcher's shortcut connect and disconnect

Needs a server chosen on Home and the VPN consent given; `<package>` is the debug build's,
`io.github.glitchvpn.glitch.debug`. Not on a television, and not with the app disguised.

1. Put the tile in the shade and open it:
   `adb shell cmd statusbar add-tile <package>/io.github.glitchvpn.glitch.QuickTileService`,
   `adb shell cmd statusbar expand-settings`. Read it with
   `adb shell dumpsys activity service com.android.systemui/.SystemUIService`, the `custom(<package>/...)` tile: its
   state (`STATE_INACTIVE`, `STATE_ACTIVE`, `STATE_UNAVAILABLE`), label «Glitch» and secondary label.
2. With the tunnel down and the app's process ended (`adb shell am force-stop <package>`), press the tile:
   `adb shell cmd statusbar click-tile <package>/io.github.glitchvpn.glitch.QuickTileService`. Read the tile every
   second for 20 s, and `dumpsys connectivity`.
3. Press it again to disconnect; read it and `dumpsys connectivity`.
4. `adb shell dumpsys shortcut <package>` lists one dynamic shortcut, «Connect» while down and «Disconnect» while
   connecting or connected, with the control centre closed. End the session by each other way in turn (the notification's
   Disconnect, Disconnect in the app, another VPN app's tunnel taking over, `am force-stop`) and read the shortcut and the
   tile again each time: all but the force stop bring both to «Connect» and «Not connected» with no app opened. After the
   force stop they keep the old word; press the stale shortcut from a launcher's long press, and after another force stop
   while connected the lit tile: nothing connects, no other VPN app is touched, and both read «Connect» and «Not
   connected» afterwards. Press the tile while it says «Connecting…», and the
   shortcut as well: each cancels the connect.
   With no app running, press the tile while connected and press it again while it says «Disconnecting…»: the session
   ends and a new one connects, with no third press. The same with two more presses on «Disconnecting…» connects once. The
   notification shows no Disconnect while it says «Disconnecting…»; press it once it says «Connecting…» and nothing
   stays connected.
5. With no server (a fresh install) the tile reads `STATE_UNAVAILABLE` with «No server» and the dump holds no shortcut.
   With another app's VPN up and Glitch's consent on record, a press that is not a connect (a stale «Disconnect», or a
   press while connecting) leaves that VPN up. Another app's tunnel does not take the consent away; Settings › VPN › Glitch › «Forget VPN» does: then a press opens the app
   and it goes on by itself to the VPN disclosure and Android's question, with no second press on Home. Lock the phone and
   press: Android asks for the unlock, then acts what the tile said when pressed (press a lit tile, and end the session
   from the notification before unlocking: nothing connects). An outside `adb shell am start -n
   <package>/io.github.glitchvpn.glitch.MainActivity --ez io.github.glitchvpn.glitch.CONNECT true` connects nothing. After
   a declined consent opened by a press, reopen the app from Recents: it does not go on to Connect.
6. Switch the launcher identity to Weather in Settings › Interface, and look at the shade at once, then every second for 5 s: the
   tile reads `STATE_UNAVAILABLE`, named as the launcher is (Fast Weather) with a plain ring, never Glitch's name or
   mask; later its component is disabled and the dump holds no shortcut. Back to Glitch, the
   shortcut returns by itself; so does the tile on MIUI, and where it does not, add it again from the shade's editor
   (`adb shell cmd statusbar add-tile ...`). Pin the shortcut from the launcher before the switch: under Weather the pin
   is disabled (the launcher greys it or says it is unavailable) and pressing it does nothing; back to Glitch it works.
   Restart the device while connected: the tile reads «Not connected» and the shortcut «Connect» after the boot.

**Passed when** step 2 reads «Connecting…» within a second, then the server's name with `STATE_ACTIVE`, and
`dumpsys connectivity` reads «VPN CONNECTED», with no UI opened; step 3 ends in «Not connected» and no VPN network; the
shortcut's word follows the state; and logcat holds no exception from the app.

### AF-02/self-update-reconnect — Reconnect after an in-app update

Needs the `github` flavour and two debug APKs built from this commit with the same debug signing key:
an older version and a newer version (bumped `versionCode` and `versionName`).

1. Install the older `github` debug APK (`adb install -r`), connect to the test server,
   and start the update to the newer APK through the app's update window (granting «Install unknown apps»
   if prompted and confirming Android's installer). Do not reopen the app after the install finishes.
2. Wait 15 s (about 40 s on a TV, where the first start alone takes about 15 s) and check `adb shell dumpsys connectivity` and logcat.
3. Enable «Always-on VPN» for Glitch in Android's VPN settings, confirm it is connected, and repeat
   the in-app update to a newer `versionCode` without reopening the app; check `dumpsys connectivity` and
   logcat after 15 s. Disable always-on VPN afterwards.

**Passed when** in both runs Android replaces the package, the tunnel reconnects to the same server on its
own (`dumpsys connectivity` reads «VPN CONNECTED» or `type: VPN[], state: CONNECTED` without launching the
UI), and under always-on VPN the system start does not tear the tunnel down or leave an exception in logcat.

## AF-05 The Windows kill switch holds, on a VM

- **Domains:** platform, vpn
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host; the release installer; a subscription added
  for testing; Python on the host. The probe and the two readers are `client.cs`, `leaks.py` (with the reader `pcap.py`) and
  `timeline.py`, in `tool/qa/kill_switch/`; each says in its header how it is started.
- **Shell:** PowerShell on the host; what runs inside the machine goes through PowerShell Direct
  (`Invoke-Command -VMName <machine> -Credential <its administrator>`), which the block does not cut.
- **Time:** 45 min.

A leak is a packet this machine sends through its own adapter to anything but the VPN server or the local network, and
any DNS lookup of the probe's names, even to the local resolver. The service itself looks the server's name up at the
local resolver once per connect: that one is allowed. Local traffic (DHCP, mDNS, SSDP, neighbours) is allowed too.

**Setup**

1. Start the machine from its `clean` checkpoint. Copy the installer in and run it:
   `Start-Process setup.exe '/VERYSILENT /SUPPRESSMSGBOXES /NORESTART' -Wait`. `Get-Service GlitchVpnCore` reads
   Running, Automatic; `sc.exe qsidtype GlitchVpnCore` reads UNRESTRICTED.
2. Build the probe on the host and copy it to `C:\walk\client.exe`:
   `C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe -nologo -target:winexe -out:client.exe client.cs`
   (a console build opens a window over the app). It loops TCP by address, DNS over UDP by address, name lookups, HTTPS
   by name, ping and TCP over IPv6, and logs each attempt. Windows' OneDrive offer can cover the app too: end
   `OneDrive.exe`.
3. Start `C:\Program Files\Glitch\glitch.exe` as the console user (`windows-vm`, *The app in it*). Add the
   subscription, finish the first run, and choose one server that answers, not Auto.
4. Each section captures on the machine's own adapter and runs the probe as the console user, unelevated. Inside the
   machine, to start:

   ```powershell
   Remove-Item C:\walk\stop -ErrorAction SilentlyContinue
   $id = (pktmon comp list | Select-String '^\s*(\d+)\s+\S+\s+Microsoft NetVsc').Matches[0].Groups[1].Value
   pktmon start --capture --comp $id --pkt-size 160 --file-size 1024 --file-name C:\walk\<section>.etl
   $action = New-ScheduledTaskAction -Execute C:\walk\client.exe -Argument 'C:\walk\<section>.log C:\walk\stop'
   $user = New-ScheduledTaskPrincipal -UserId <console user> -LogonType Interactive -RunLevel Limited
   Register-ScheduledTask walk-client -Action $action -Principal $user -Force; Start-ScheduledTask walk-client
   ```

   and to stop:

   ```powershell
   'x' | Set-Content C:\walk\stop; Start-Sleep 4; pktmon stop
   pktmon etl2pcap C:\walk\<section>.etl --out C:\walk\<section>.pcapng
   ```

   Copy both files out and read them on the host: `python leaks.py <pcapng> <the adapter's MAC, no dashes>
   <the server's address> [HH:MM:SS-HH:MM:SS]` and `python timeline.py <log>`, run from that folder. The server's address is the remote one in
   `Get-NetTCPConnection -OwningProcess <the service's id>` while Connected.
   `leaks.py` lists lookups of other names at the local resolver on a line of their own, not as leaks: while the switch
   holds, that line names the server alone.

Only the HTTPS probe shows that traffic really went through: while a tunnel is up, the engine itself accepts TCP and
answers DNS, so the others succeed with the cable out. Its `exit-…` tag is a hash of the address the far side saw, one
for the direct way and another for the tunnel. Ping gets no answer through the tunnel. After a save and start the
capture's own clock lags by the time the machine was saved.

**Ready when** a ten-second capture with the switch off and no VPN shows the probe's packets to `1.1.1.1`, `8.8.8.8` and
`9.9.9.9` as leaks: the capture can see one.

**Afterwards:** turn the switch off, disconnect, restore `clean` and turn the machine off.

### AF-05/on — The switch blocks, and the tunnel is the only way out

1. Start the capture. In Settings › Connection press Kill switch, Turn on, then Keep within 15 seconds: the dialog moves
   between its two steps, so read where Keep is before pressing it.
2. Wait 20 seconds, look at Home, press Connect, wait 15 seconds, stop the capture.

**Passed when** the leaks end as the switch turns on and there are none after it; Home reads «Internet blocked by kill
switch» while not connected; after Connect HTTPS passes with the tunnel's tag and the only address reached is the server's.

### AF-05/crash — The core dies in a session

Needs the switch on and Connected, as AF-05/on leaves it; so does every section below.

1. Start the capture, wait five seconds, and inside the machine run `taskkill /f /im glitch_vpn_core_service.exe`.
2. Watch Home for a minute, pressing nothing. Windows starts the service again after 1 second, after 1 more the second
   time and after 5 from the third on. Home reads Reconnecting within a second of the death, and the app connects by
   itself about 1.5 seconds after the service is back.

**Passed when** there are no leaks from the death to the new session; Home stops reading Connected once the session is
gone, and reads Reconnecting, then Connected, without a press; HTTPS passes again with the tunnel's tag.

### AF-05/service-start — Connect starts a stopped service

Needs the installed app, signed in as an unelevated user, not connected.

1. `sc.exe stop GlitchVpnCore` as an administrator; the service reads `STOPPED`.
2. In the app, Connect on Home.

**Passed when** no administrator prompt appears and the app is not restarted; Home reads Connecting, then Connected;
`sc.exe query GlitchVpnCore` reads `RUNNING`. With the service disabled first (`sc.exe config GlitchVpnCore start=
disabled`), Connect says «The VPN service isn't running» and raises no prompt either; set it back to `start= auto`.

### AF-05/network — The network goes away and comes back

1. Start the capture. On the host, `Disconnect-VMNetworkAdapter -VMName <machine>`; after 16 seconds,
   `Connect-VMNetworkAdapter -VMName <machine> -SwitchName 'Default Switch'`; wait 25 seconds.
2. Inside the machine, `ipconfig /release Ethernet`, five seconds, `ipconfig /renew Ethernet`; wait 20 seconds.

**Passed when** there are no leaks; Home reads Reconnecting while the network is gone and Connected after it returns;
HTTPS passes again within a few seconds with the tunnel's tag and nobody pressing anything.

### AF-05/app-killed — The app's process is ended

1. Start the capture. Inside the machine, `taskkill /f /im glitch.exe`; wait 30 seconds.
2. Start the app again as Setup does, and look at Home.

**Passed when** there are no leaks; the session ends within about ten seconds of the app; the reopened app reads
«Not connected» and «Internet blocked by kill switch».

### AF-05/off — The switch off gives the internet back

1. Start the capture while Connected. Turn the switch off in Settings › Connection; wait ten seconds.
2. Press Disconnect; wait 12 seconds; inside the machine, `netsh wfp show filters file=C:\walk\filters.xml`.

**Passed when** nothing but the server is reached until Disconnect; HTTPS passes with the direct tag within a second
or so after it; the filters' file does not name Glitch.

### AF-05/tunnel-lost — The tunnel is taken away under a session

Walk it on xray and on mihomo, with the switch off and with it on.

1. Connected, as an administrator inside the machine, `Disable-NetAdapter` on the tunnel's adapter. Read Home and the
   tray; open a page.
2. Enable the adapter, press Retry on Home, and open a page as soon as it reads Connected.
3. Minimise the window to the tray and delete one of the tunnel's routes: `route delete 64.0.0.0 mask 192.0.0.0`.
4. Connect again; change the server; `ipconfig /release Ethernet`, five seconds, `ipconfig /renew Ethernet`.

**Passed when** at step 1 Home leaves Connected within about four seconds, and the toast and the tray's menu and tooltip
say «VPN stopped by the system»; the page opens directly with the switch off, and with it on does not,
Home reading «Internet blocked by kill switch»; at step 2 it connects, the page opens through the server and no error's
toast is left; at step 3 Windows shows the tray's notice with the same words; at step 4 nothing ends the session.

## AF-06 A link from outside the app

- **Domains:** app-ui, data
- **Needs:** the phone on `adb`, or an emulator; `android-device`, `marionette`; the fake provider (`fake-provider.md`).
- **Time:** 15 min, the build not counted.

**Setup**

1. Install and start the app as AF-02's Setup does. On a fresh install press Skip, then Next, choose Advanced and press
   Done.
2. In Settings › General › Language choose English: the steps name controls by their English text.
3. Start the fake provider and forward its port: `adb -s <serial> reverse tcp:18580 tcp:18580`.

Typing, toasts and the keyboard have their traps: `marionette`, *Traps on the phone*, and *PowerShell 5.1* for a value
holding `&` or a newline.

**Ready when** Home is drawn and `http://127.0.0.1:18580/` answers on this machine.

**Afterwards:** delete what the section added, stop the provider, `adb -s <serial> reverse --remove tcp:18580`.

### AF-06/outside — A link from outside the app

Scenario `provider-b`.

1. `adb -s <serial> shell am start -a android.intent.action.VIEW -d 'glitch://add/http://127.0.0.1:18580/sub/provider-b' <package>`.
2. Read Add configuration and the provider's log; then press Add, and Done.

**Passed when** the sheet shows the address hidden past the host with its http warning; the log has no request for
`provider-b` before Add and one after it; and Southstar Fake is added.

## AF-09 Logs through the system's share window

- **Domains:** app-ui, vpn
- **Needs:** the phone on `adb`, or an emulator; `android-device`, `marionette`; a subscription with servers that
  answer, added for testing.
- **Time:** 15 min, the build not counted.

**Setup**

1. AF-06's Setup without the fake provider; add the subscription for testing.
2. Choose the subscription's own Auto and connect, accepting Android's VPN dialog. The app then asks about
   notifications: press Not now.

Traffic is made from the shell user, which is inside the tunnel: `adb shell curl -s -o /dev/null <url>`.

**Ready when** Home reads Connected.

**Afterwards:** Logs back to Off; disconnect; delete the subscription.

### AF-09/logs-share — Sharing the logs

1. Info › Logs: Clear, Debug; fetch `https://example.com`; Pause; search `example`; press Share in the top bar.
2. Read the preview; press Share in the sheet; cancel the system's sheet. Then Resume, Off and Clear.

**Passed when** the preview holds the lines the search left and no IP address, and the system's sheet opens with a
`.txt` file.

## AF-11 Windows' proxy setting comes back, on a VM

- **Domains:** platform, vpn, release
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host: every section changes the proxy setting a
  person's programs use. The release installer; a server added for testing. killed and power-off are walked on
  Windows 10 too.
- **Shell:** PowerShell on the host, and inside the machine as the console user: the setting is each account's own.
- **Time:** 90 min.

**Setup**

1. Start the machine from its `clean` checkpoint, install, and add the server, as AF-05's Setup does.
2. Inside the machine, as the console user, define what each section reads:

   ```powershell
   function Read-Proxy {
     $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
     $all = Get-ItemProperty $key
     [pscustomobject]@{
       Server = $all.ProxyServer; Exceptions = $all.ProxyOverride; Script = $all.AutoConfigURL
       # 1 direct, 2 manual proxy, 4 script, 8 automatic detection, added together.
       Flags = (Get-ItemProperty "$key\Connections").DefaultConnectionSettings[8]
       Record = Test-Path HKCU:\Software\Glitch\SystemProxy
       SignIn = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce).'!GlitchSystemProxy'
     }
   }
   Get-CimInstance Win32_Process -Filter "Name = 'glitch.exe'" | Select-Object ProcessId, ParentProcessId, CommandLine
   ```

3. In Settings › Network & internet › Proxy set a manual proxy that works from the machine, never an invented address,
   so that Edge opens a site through the person's own setting, with the exception
   `*.office.example`, and leave automatic detection on. Keep what `Read-Proxy` answers: it is **the person's setting**.
4. Choose System proxy in the app and connect.

**Ready when** `Read-Proxy` answers the app's `127.0.0.1:<port>`, Flags 3, Record True and a SignIn command, and a
second `glitch.exe` runs with `--watch-system-proxy`, its parent `explorer.exe`.

A section **comes back** when `Read-Proxy` answers the person's setting in every field, with Record False and no
SignIn, and no `glitch.exe` is left but what the section started. Each section starts connected, as Setup leaves it.

**Afterwards:** restore `clean` and turn the machine off.

### AF-11/point — Connect points Windows, Disconnect puts it back

1. Open a site in Edge, then the router's page by its address, `http://<gateway>/`, with a server on xray and with one on
   mihomo. Open the same address from a program on WinINET (`(New-Object -ComObject Msxml2.XMLHTTP)`: `open`, `send`,
   `status`). Reconnect, and change the server.
2. Disconnect.

**Passed when** Edge goes out through the server; the router's page opens each time, and Connection info's Inspector
shows it going direct; `Exceptions` reads `localhost;127.0.0.1;<local>`; the setting stays ours
through the reconnect and the change of server; it comes back at Disconnect, and Edge opens a site with no restart.

### AF-11/killed — The app is killed

1. `Stop-Process -Force -Id <the glitch.exe without the switch>`; read the setting after two seconds.

2. Start the app and connect. In Task Manager › Processes choose the app's row and press End task; read the setting.
3. The same from Details › End process tree.

**Passed when** it comes back each time and Edge opens a site.

### AF-11/killed-both — The app is killed with its watcher

1. `taskkill /f /im glitch.exe`; read the setting: it is still ours.
2. Start the app, and do not connect.
3. Connect, run step 1 again, then sign out and in without starting the app.

**Passed when** it comes back at step 2 before Home is drawn, and at step 3 after the sign-in.

### AF-11/power-off — The power is cut

1. Ten seconds after connecting, `Stop-VM -TurnOff` on the host. Start the machine and sign in; do not start the app.
2. Turn on launch at sign-in, connect, cut the power and sign in. Choose Connect in the tray's menu as soon as the icon
   shows, and read the setting once the app has connected and a minute has passed. Compare `Record`'s process start with the time RunOnce ran
   (Shell-Core 9707): the step counts only when the app pointed first, so repeat it until it did.
3. Turn it off, connect, cut the power, and before the sign-in deny the console user writing to
   `Internet Settings\Connections` in its loaded registry. Sign in, read `SignIn` after half a minute, allow the writing
   again, and sign out and in.

**Passed when** at step 1 it comes back within a minute of the sign-in with no window shown; at step 2 the setting is
ours, and SignIn holds `--restore-system-proxy-at-sign-in` again; at step 3 SignIn holds `--restore-system-proxy` after
the first sign-in, and it comes back after the second.

### AF-11/update — An update over a connected app

1. Run the installer again with `/VERYSILENT /SUPPRESSMSGBOXES /NORESTART`.
2. With the app connected in a second signed-in account's session, run it again from the first.
3. Connect, `taskkill /f /im glitch.exe`, and run it again.
4. From `clean`, install the last release without System proxy, start it, and run this installer over it.

**Passed when** at step 1 the app is back, connected, with the setting ours, and Disconnect gives the person's back;
at step 2 the second account's setting comes back though its app is not started again; at step 3 it comes back once
Setup has finished, and the app is not started; at step 4 the update ends by itself, with no second window of the old app.

### AF-11/uninstall — An uninstall gives it back

1. Connected, with the watcher killed first so that the uninstaller is the one to do it, uninstall with `/VERYSILENT`.
2. From `clean` again: pointed in two accounts' sessions, with the watchers alive, uninstall from the first. Read the
   second account's setting in its own session.
3. Once more with another client's address set after the app's.

**Passed when** it comes back at step 1 for the uninstalling account and at step 2 for both, each by its own watcher,
and Edge opens a site in each; at step 3 the other client's address stays. With the second account's watcher killed
first, its setting stays ours, after a sign-in too, until it starts a portable copy or turns the proxy off by hand:
that is the documented gap, not a failure.
