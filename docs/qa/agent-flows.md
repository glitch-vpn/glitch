<!-- ABOUT: What an agent checks of Glitch through the product itself, alone on a developer's machine, after a
task merges. Each flow names its domains and needs, a setup, and sections that each show one part of the product. -->

# Agent flows

A task's card names on its `Flows:` line the sections of these flows that show its change, as
`AF-NN/<section>`, from the areas the change touches (`docs/map/areas/README.md`); a flow named
without a section is walked whole. After the merge the `qa` agent walks each flow named, on the merged
commit: its Setup, then the named sections and no others, and reports each section as passed, failed
or not run. CI has run the whole suite on the pull request (the `task` skill), so a flow goes through the
product rather than repeating the suite. Every step here an agent can take alone; what needs a person
is in `user-checklists.md`.

No flow here has been walked yet. A step that turns out wrong on the first walk is corrected here in
the same change as the report.

| Id | Flow | Sections | Domains | Time |
|---|---|---|---|---|
| AF-01 | The Windows app, from this commit | launch, first-run, shells, window, connect, disconnect, reattach, inspector, tray | app-ui, platform, vpn, data | 20 min |
| AF-02 | The Android app on the phone or the emulator | install, consent, connect, split-tunnel, disconnect, reattach, self-update-reconnect | app-ui, platform, vpn | 20 min |
| AF-03 | The geo databases on a live connect | slice, accepted, new-folder, blocks, missing, upgrade | vpn, app-ui | 20 min |
| AF-04 | Every string is in all six locales | parity | copy | 2 min |

Times are for the whole flow on a machine whose builds are warm; a cold build adds what the flow says.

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
4. The engine is chosen in the advanced shell, Settings › General › Engine; put it back afterwards.

**Ready when** the window appears and the console holds no exception.

A section that screenshots a screen holds when no screenshot has an overflow stripe and the console
holds no `RenderFlex overflowed` and no exception.

**Afterwards:** disconnect if connected; stop the `glitch` process this flow started, by its id.

### AF-01/launch — The window opens at its shell's frame

1. Screenshot the window; read its client size (`windows-host`, *Running the app*).

**Passed when** the client area is the simple frame, 744×730, or the advanced, 1180×730, matching the
stored setting, and the screenshot holds as Setup says.

### AF-01/first-run — The steps show once

1. On a fresh profile (no app data), launch and screenshot each step: Add servers, Home style, Settings mode. Choose
   List in Home style and Advanced in Settings mode, then Done; screenshot.
2. Close and launch again.

**Passed when** the first launch opens the steps in a 560 column under the window header, with no rail; Skip stands
on Add servers until something is added, then Next, and Skip goes on to Home style; Done lands on Home in the chosen style and the advanced shell; and
the second launch opens Home with no step, and the screenshots hold as Setup says.

### AF-01/shells — Simple and advanced

1. Switch the shell in Settings; screenshot home, info and settings in each. Settings has no shell
   control until B-0020 lands: mark the section not run, naming it.

**Passed when** the window takes the other frame, the rail stays 76 wide, and every screenshot holds.

### AF-01/window — Move, minimise and close

1. Drag the window by its top bar; minimise it; restore it; close it.

**Passed when** the window moves, minimises and restores, and closing does what the platform map says
closing does (`docs/map/platform.md`, *Windows*).

### AF-01/tray — Close to the tray and quit

Driving the tray from a script (Win32 through `ctypes`): send the app's tray window its callback message to open
the menu; the menu runs with `TPM_RETURNCMD`, so a `WM_COMMAND` sent to it chooses nothing — pick an item with the
keyboard (arrows, then Enter). Closing is the main window's `WM_CLOSE`, the same as the header's ×.


1. In Settings › General, check that Minimize to tray on close starts on and Launch at sign-in
   starts off on a fresh Windows profile. Connect to the test server.
2. Close the window, check for the Windows notification, then left-click the tray icon. Close a
   second time and check that the notification does not repeat.
3. Right-click the tray icon. Check the server status and Disconnect, Show window and Quit Glitch
   VPN. Disconnect, then reconnect from the menu. Quit from the menu and repeat by turning off
   Minimize to tray on close and using the window's close button.

**Passed when** a close to the tray leaves the connection up, both quit paths end it, and the icon,
tooltip and actions follow the connection on both light and dark Windows taskbars. Use UC-05 for a
real Windows sign-in.

### AF-01/connect — Connect

1. Pick the test server; press connect.

**Passed when** the status reaches connected, the console holds no error, and the exit's IPv4 shows on
the advanced shell's Home panel and in Info's header (the simple shell shows the server's name under
the status instead).

### AF-01/disconnect — Disconnect

1. Press the connect button again.

**Passed when** the status returns to disconnected and the line under the button is empty but keeps
its height.

### AF-01/reattach — A relaunch over a live tunnel

Needs `AF-01/connect` first.

1. While connected, stop the app's process by its id; start it again.

**Passed when** the restarted app reads connected, with the same server and external IP, without a
new connect.

### AF-01/inspector — The Routing Inspector turns off on leaving

Advanced shell only.

1. Open the Routing Inspector while connected; make traffic (on the phone `adb shell curl <url>`); leave it.
2. Make more traffic while away from it, then open it again.

**Passed when** connections made while it is open appear, and those made while away from it do not appear
on reopening. Nothing prints when the inspector is turned off, so the console is no evidence.

## AF-02 The Android app on the phone or the emulator

- **Domains:** app-ui, platform, vpn
- **Needs:** a phone on `adb` or an emulator; `android-device`; a server added for testing.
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

### AF-02/consent — The system's VPN consent

1. On a fresh install, press connect; accept the system dialog.

**Passed when** the dialog appears once, and connecting continues after it.

### AF-02/connect — Connect

1. Pick the test server. Where the change concerns one engine, set it first in Settings › Engine (advanced
   settings on); the engine that ran shows only in the core's log, under Info › Logs with a level above Off.
2. Press connect.

**Passed when** the status reaches connected, `adb shell dumpsys connectivity` reads «VPN CONNECTED»
(Android 10 and older: `type: VPN[], state: CONNECTED`), the IPv4 on Info is the server's exit rather than the device's own, and logcat holds no exception from
the app. The status bar's VPN mark differs by ROM: a key on stock Android, a «VPN» badge on MIUI.

### AF-02/dead-server — A server that never answers

1. Import a made-up AmneziaWG config whose endpoint is unroutable (`Endpoint = 192.0.2.10:51820`, a private
   and a peer key of 32 random bytes in base64 each — no real credential); connect to it.
2. Wait 30 s; then delete the made-up server.

**Passed when** the status leaves Connected for Reconnecting within about 30 s and holds it, the tunnel stays
up (nothing goes around it), and the counters read 0. A link the core reports down reads Reconnecting whether
or not it was ever up (B-0642): a walk of the liveness checks both a link that drops and one that never comes up.

### AF-02/split-tunnel — An app outside the tunnel

1. In Routing, mark one installed app to bypass the VPN; reconnect.

**Passed when** the screen says the change applies on the next connection, and after the reconnect
`adb shell dumpsys connectivity` lists the app outside the VPN's network.

### AF-02/disconnect — Disconnect

1. Press the connect button again.

**Passed when** the status returns to disconnected, the status bar's VPN mark goes, and
`dumpsys connectivity` no longer reads «VPN CONNECTED» or `type: VPN[], state: CONNECTED`.

### AF-02/reattach — Back over a live tunnel

Needs `AF-02/connect` first.

1. While connected, leave the app with Back until its activity finishes
   (`adb shell input keyevent KEYCODE_BACK`), then open it again from the launcher. A force-stop
   ends the tunnel too and is not this check.

**Passed when** the app reads connected, with the same server, without a new connect.

### AF-02/self-update-reconnect — Reconnect after an in-app update

Needs the `github` flavour and two debug APKs built from this commit with the same debug signing key:
an older version and a newer version (bumped `versionCode` and `versionName`).

1. Install the older `github` debug APK (`adb install -r`), connect to the test server (`AF-02/connect`),
   and start the update to the newer APK through the app's update window (granting «Install unknown apps»
   if prompted and confirming Android's installer). Do not reopen the app after the install finishes.
2. Wait 15 s (about 40 s on a TV, where the first start alone takes about 15 s) and check `adb shell dumpsys connectivity` and logcat.
3. Enable «Always-on VPN» for Glitch in Android's VPN settings, confirm it is connected, and repeat
   the in-app update to a newer `versionCode` without reopening the app; check `dumpsys connectivity` and
   logcat after 15 s. Disable always-on VPN afterwards.

**Passed when** in both runs Android replaces the package, the tunnel reconnects to the same server on its
own (`dumpsys connectivity` reads «VPN CONNECTED» or `type: VPN[], state: CONNECTED` without launching the
UI), and under always-on VPN the system start does not tear the tunnel down or leave an exception in logcat.

## AF-03 The geo databases on a live connect

- **Domains:** vpn, app-ui
- **Needs:** Windows (AF-01's build) or the phone (AF-02's); network access to the default geo
  addresses. On Android the folders are `<app data>/cache/geo/versions/<hash>/`, read with `run-as` on
  the debug build; no core line about geo reaches logcat.
- **Time:** 20 min.

**Setup**

1. AF-01's Setup, or AF-02's Setup when walked on the phone.
2. Add a rule naming a `geosite:` tag to the user's group: Settings › Routing expands in place; past the
   provider's group and the geo cards, the user's group has Add rule (kind `geosite`, the value, the
   outcome, the check).

**Ready when** the geo card shows both files downloaded.

### AF-03/slice — The files are sliced to the tags in use

1. Connect with the mihomo engine pinned.

**Passed when** a new folder appears under the app's cache directory holding `geoip.dat` and
`geosite.dat`, each far smaller than its download.

### AF-03/accepted — mihomo takes the slices

1. The connect above.

**Passed when** the status reaches connected and no geo warning toast appears.

### AF-03/new-folder — A changed rule writes a new folder

1. Disconnect; add a second `geosite:` tag; connect again.

**Passed when** the connect uses a new folder, and the old one is gone after the next connect.

### AF-03/blocks — A user's geo rule takes effect on each engine

1. Add a `reject` rule for a `geosite:` tag the file holds (`category-ads-all`); connect on an xray
   server, then on a mihomo one.
2. From the shell (on the phone, `adb shell curl`), fetch a domain on that list and an ordinary one.

**Passed when** the listed domain is refused and the ordinary one answers, on both engines.

### AF-03/missing — A tag the file lacks drops its rule only

1. Add a rule naming a tag the file lacks; the routing screen marks it missing. Connect.

**Passed when** the connect succeeds, that rule does nothing, and AF-03/blocks still holds.

### AF-03/upgrade — An install over an older build rebuilds the slice

1. With a geo rule in use and a populated cache, install this build over the previous one (`adb install
   -r` on the phone); connect without changing a rule.

**Passed when** a new version folder is written for the connect and AF-03/blocks holds on it.

## AF-04 Every string is in all six locales

- **Domains:** copy
- **Needs:** nothing beyond the checkout.
- **Time:** 2 min.

**Setup:** none.

### AF-04/parity — Every key in every locale

1. `dart run slang`, then `flutter test test/i18n/translation_parity_test.dart`.

**Passed when** slang leaves the tree unchanged and the test passes.

## AF-05 The Windows kill switch holds, on a VM

- **Domains:** platform, vpn
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host; the release installer; a subscription added
  for testing; Python on the host. The probe and the two readers are `client.cs`, `leaks.py` (with the reader `pcap.py`) and
  `timeline.py`, in `tool/qa/kill_switch/`; each says in its header how it is started.
- **Shell:** PowerShell on the host; what runs inside the machine goes through PowerShell Direct
  (`Invoke-Command -VMName <machine> -Credential <its administrator>`), which the block does not cut.
- **Time:** 40 min.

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

### AF-05/service-stop — The service is stopped and started

1. Start the capture. Inside the machine, `sc.exe stop GlitchVpnCore`; wait 25 seconds, with Settings › Connection open
   for the last five.
2. `sc.exe start GlitchVpnCore`; wait 20 seconds, pressing nothing.

**Passed when** there are no leaks; Home reads Reconnecting while the service is stopped, never Connected; the Kill
switch row reads «The VPN service isn't running» while it is stopped and shows the switch on again after it starts; the
app connects by itself after the start.

After 45 seconds without the service the app says «The VPN service isn't running» once; this section stops short of
that, and a longer stop shows it.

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

### AF-05/resume — The machine is saved and started

The machine has no sleep state (`powercfg /a`), so this is Hyper-V's save and not a laptop's sleep: a real sleep and
resume needs a PC.

1. Connect. Start the capture. On the host, `Save-VM <machine>`; after a minute, `Start-VM <machine>`; wait 45 seconds.

**Passed when** there are no leaks and HTTPS passes steadily again within about 20 seconds, with the tunnel's tag.

### AF-05/off — The switch off gives the internet back

1. Start the capture while Connected. Turn the switch off in Settings › Connection; wait ten seconds.
2. Press Disconnect; wait 12 seconds; inside the machine, `netsh wfp show filters file=C:\walk\filters.xml`.

**Passed when** nothing but the server is reached until Disconnect; HTTPS passes with the direct tag within a second
or so after it; the filters' file does not name Glitch.
