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
| AF-05 | The Windows kill switch holds, on a VM | on, service-start, network, off, tunnel-lost | platform, vpn | 45 min |
| AF-11 | Windows' proxy setting comes back, on a VM | point, power-off | platform, vpn, release | 90 min |

Times are the most a whole flow takes; its own text says what the builds add or save.

## What runs without a walk

CI runs each of these on a pull request that touches the code (`docs/map/release.md`, *What CI runs*).

- **The scenarios**, `integration_test/`, a person's path on a real session: on Windows, from an administrator's shell,
  `flutter test integration_test/<file> -d windows`, one file a command; on Android
  `dart pub global run patrol_cli:main test --target integration_test/<file>`, on a test device with no VPN on and
  with the `patrol_cli` that `ci.yml` names.
- **The checks that outlive the app**, `integration_test/outlives`, on Android: the tile with the app closed, Disconnect
  in the notification, a crash, a link from another app, an update over a connected app. A test in another package
  presses a release build, on an emulator: `docs/map/release.md`, *What CI runs*, and the job in `ci.yml` for how
  its two apps are built.
- **The engines' tests**, `test/engines`, the app's code over the pinned core with no device, on Linux:
  `docs/map/vpn.md`, *Tests*.
- **The installed app's checks**, `integration_test/installed`, the shipped Windows app asked from outside, on GitHub's
  Windows alone, never on a PC in use: `docs/map/release.md`, `installed.yml`.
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

## AF-05 The Windows kill switch holds, on a VM

- **Domains:** platform, vpn
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host; the release installer; a subscription added
  for testing; Python on the host. The probe and the two readers are `client.cs`, `leaks.py` (with the reader `pcap.py`) and
  `timeline.py`, in `tool/qa/kill_switch/`; each says in its header how it is started.
- **Shell:** PowerShell on the host; what runs inside the machine goes through PowerShell Direct
  (`Invoke-Command -VMName <machine> -Credential <its administrator>`), which the block does not cut.
- **Time:** 45 min.

A leak is a packet this machine sends through its own adapter to anything but the VPN server or the local network, and
any DNS lookup but the server's, even to the local resolver. The service itself looks the server's name up there once
per connect. Local traffic (DHCP, mDNS, SSDP, neighbours) is allowed too. A reset that carries nothing, of a connection
made before the switch went on, is no leak: Windows sends it past any filter.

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
   <the server's address>,<its name> [HH:MM:SS-HH:MM:SS]` and `python timeline.py <log>`, run from that folder. The server's address is the remote one in
   `Get-NetTCPConnection -OwningProcess <the service's id>` while Connected.
   The window starts as the switch goes on, so that `leaks.py` knows the connections made before it.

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

### AF-05/service-start — Connect brings back a disabled service

Needs the installed app, signed in as an unelevated user, not connected, and the service stopped and disabled
(`sc.exe config GlitchVpnCore start= disabled`).

1. Connect, and No to Windows' question: Home says «VPN service not running», and nothing asks again by itself.
2. Connect, and Yes: Home reads Connected; `sc.exe qc GlitchVpnCore` reads `AUTO_START`. The same from the tray's
   menu with the window closed, where the question comes to the front by itself.
3. Disabled again, with Connect on launch on, start the app: no question, and Home says the service is not running.

### AF-05/network — The network goes away and comes back

Needs the switch on and Connected, as AF-05/on leaves it; so does AF-05/off.

1. Start the capture. On the host, `Disconnect-VMNetworkAdapter -VMName <machine>`; after 16 seconds,
   `Connect-VMNetworkAdapter -VMName <machine> -SwitchName 'Default Switch'`; wait 25 seconds.
2. Inside the machine, `ipconfig /release Ethernet`, five seconds, `ipconfig /renew Ethernet`; wait 20 seconds.

**Passed when** there are no leaks; Home reads Reconnecting while the network is gone and Connected after it returns;
HTTPS passes again within a few seconds with the tunnel's tag and nobody pressing anything.

### AF-05/off — The switch off gives the internet back

1. Start the capture while Connected. Turn the switch off in Settings › Connection; wait ten seconds.
2. Press Disconnect; wait 12 seconds; inside the machine, `netsh wfp show filters file=C:\walk\filters.xml`.

**Passed when** nothing but the server is reached until Disconnect; HTTPS passes with the direct tag within a second
or so after it; the filters' file does not name Glitch.

### AF-05/tunnel-lost — The tunnel is taken away under a session

Walk it on xray and on mihomo, with the switch off and with it on.

1. Connected, as an administrator inside the machine, `Disable-NetAdapter` on the tunnel's adapter. Read Home; open a
   page every second.
2. Within the minute after, disable it once more. Read Home and the tray; open a page; press Retry on Home.
3. A minute later, disable both of Glitch's adapters at once (with the switch on), then `pnputil /remove-device` the
   tunnel's. Leave a minute between the two.
4. Wait a minute, minimise the window to the tray and delete one of the tunnel's routes twice, ten seconds apart:
   `route delete 64.0.0.0 mask 192.0.0.0`.
5. Connect again; change the server; `ipconfig /release Ethernet`, five seconds, `ipconfig /renew Ethernet`.

**Passed when** at steps 1 and 3 Home reads Reconnecting and is Connected again with no press, no toast and no notice,
and the page opens through the server within about fifteen seconds, with the switch on never directly; at step 2 Home stays
down, and Home and the tray's menu and tooltip say «VPN stopped by the system»; the page opens directly with the switch
off, and with it on does not, Home reading «Internet blocked by kill switch»; Retry connects though the adapter is still
disabled; at step 4 the first loss is mended in silence and for the second Windows shows the tray's notice with the same
words; at step 5 nothing ends the session.

## AF-11 Windows' proxy setting comes back, on a VM

- **Domains:** platform, vpn, release
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host: every section changes the proxy setting a
  person's programs use. The release installer; a server added for testing. power-off is walked on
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
