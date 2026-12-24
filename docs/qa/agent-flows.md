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

AF-06 to AF-10 were walked on a phone when they were written. A step of any flow that a walk shows wrong is
corrected here in the same change as the report.

| Id | Flow | Sections | Domains | Time |
|---|---|---|---|---|
| AF-01 | The Windows app, from this commit | launch, first-run, shells, window, connect, switch, proxy, dns, disconnect, reattach, inspector, tray | app-ui, platform, vpn, data | 20 min |
| AF-02 | The Android app on the phone or the emulator | install, consent, connect, proxy, dead-server, split-tunnel, disconnect, reattach, quick-tile, restart, self-update-reconnect | app-ui, platform, vpn | 20 min |
| AF-03 | The geo databases on a live connect | slice, accepted, new-folder, blocks, missing, first-connect, upgrade | vpn, app-ui | 20 min |
| AF-04 | Every string is in all six locales | parity | copy | 2 min |
| AF-05 | The Windows kill switch holds, on a VM | on, crash, service-stop, service-start, network, app-killed, resume, off, tunnel-lost | platform, vpn | 45 min |
| AF-06 | Adding and removing configurations | link, several, config-text, subscription, refused, outside, details, remove | app-ui, data | 15 min |
| AF-07 | Choosing a server | server, auto, search, favourites, ping, share, edit, delete | app-ui, data, vpn | 12 min |
| AF-08 | Settings | sections, look, mode, rule, rule-undo, groups, dns, engine, addresses, about | app-ui, vpn, data | 20 min |
| AF-09 | Connection info, Logs and the Inspector | counters, logs, logs-share, recording, recording-share, time-limit, in-use | app-ui, vpn | 15 min |
| AF-10 | Diagnostics and the link to another device | check-addresses, run, report, discard, receive, send, link | app-ui, vpn, data | 15 min |
| AF-11 | Windows' proxy setting comes back, on a VM | point, session, killed, killed-both, sign-out, power-off, elevated, downloaded, dialogs, deleted, script, another-client, refused, two-copies, update, uninstall | platform, vpn, release | 90 min |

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

### AF-01/connect — Connect

1. Pick the test server; press connect.

**Passed when** the status reaches connected, the console holds no error, and the exit's IPv4 shows on
the advanced shell's Home panel and in Info's header (the simple shell shows the server's name under
the status instead).

### AF-01/switch — A server change under a live session

Needs `AF-01/connect` first, and a second server in the same list.

1. While connected, pick the other server. Within the first moment the name is the new server's and the
   status still reads Connected; the mascot stays green. If the change is still going after that, the
   status reads Switching, the visor holds the loader, and a press ends the session.
2. Connect again, pick the other server, and press while it says Switching.
3. Connect again and pick a server the engine cannot start (a config that fails as soon as it is asked).

**Passed when** the first change ends on the new server with its counters from zero; the press while
Switching leaves nothing running; the failed change puts the old server's name back, toasts that the
switch did not happen, and leaves that session up. The same words are on Home with Play, the tray and
the notification. A Connect pressed while a cancel or a disconnect is still stopping connects once the stop is done,
from Home, the tray and the tile.

### AF-01/proxy — Loopback SOCKS5 and HTTP

Walk on the test VM using a test server and test credentials. Repeat on xray and mihomo.

1. Start Proxy as a standard user with the VPN service stopped. With catch-all set to proxy, fetch a
   test URL once over SOCKS5 with remote DNS and once over HTTP CONNECT at the saved loopback port.
   Check that the requests use the chosen exit, and try each without credentials.
2. Change the server, then replace a running VPN with Proxy and back. Watch the status, port, traffic
   counters and exit IP. Repeat with System proxy using explicit clients at the same port without credentials.
3. Occupy the chosen port with a test listener and connect. Release the port, enable the Windows kill switch
   and try again. End the app process during a proxy session, then relaunch.
4. While the proxy is listening, press the address under the connect button and on Info, and copy the
   address, the login and the URL. Read the tray tooltip and its menu. With nothing listening, read the
   status on the button home, Play and the advanced details, and change the mode from the chip at the
   bottom of those details.

**Passed when** both protocols carry the test requests, Proxy enforces its configured login, System proxy
accepts requests without a login, and starting either proxy uses no elevation or service start. A replacement
uses the new mode and the VPN-to-proxy change releases the temporary traffic hold. The occupied port and the
kill switch give their own refusals. The Windows proxy and its session record end with the process. The
address opens the same panel on Home and on Info, the copies match what is listening, and the password is
not in the tray. While the proxy runs nothing says Connected: Home, Info, the server's row and the tray name the mode,
and the tray gives the address first with the server's name under it. A proxy that is not running reads as such, and the chip's choice is the mode a later
connect uses.

### AF-01/dns — A proxied name is asked through the proxy

Needs the advanced shell, the engine on xray and a rule set that sends the test site through the VPN.

1. In Routing turn Enable FakeIp off, and in the default group's DNS put `quic://dns.adguard-dns.com` alone into DNS
   through VPN. In Logs choose Info. Connect and open the test site.
2. Replace the value with `https://9.9.9.9/dns-query`, reconnect and open another site.

**Passed when** both sites open; at step 1 Logs say that proxied names are asked of 1.1.1.1, and at step 2 they do not.
Put the DNS, Enable FakeIp and the log level back.

### AF-01/disconnect — Disconnect

1. Press the connect button again.

**Passed when** the status returns to disconnected and the line under the button is empty but keeps
its height.

### AF-01/reattach — A relaunch over a live tunnel

Needs `AF-01/connect` first.

1. While connected, stop the app's process by its id; start it again.

**Passed when** the restarted app reads connected, with the same server and external IP, without a
new connect.

### AF-01/inspector — A recording goes on when its screen is left

Advanced shell only.

1. While connected, open the Routing Inspector and press Start recording; open a site; leave the Inspector.
2. Open another site while away from it, then open the Inspector again.
3. Press Stop and open a third site.

**Passed when** the first two sites are listed and the clock went on counting down while the screen was closed, and the
third site is not listed.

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

1. Pick the test server. Where the change concerns one engine, set it first in Settings › Connection › Engine (advanced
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
2. Leave it the same way, press Disconnect in the notification, and open the app after it.
3. Press the tile with the app's process ended, and open the app while it connects (`AF-02/quick-tile`).

**Passed when** at step 1 the app reads connected, with the same server, without a new connect; at step 2 the
notification and the status bar's VPN mark go within a second with no app opened, and the app reads Not connected; at step 3 it reads Connecting (it may read Connected for a moment first), then Connected, its
counters move, and its Disconnect ends the session.

### AF-02/restart — The VPN comes back after its process died

Needs `AF-02/connect` first, a debug build, and a phone where `adb shell am crash <package>` ends the process. On MIUI the
app needs Autostart allowed.

1. While connected, `adb shell am crash <package>`; read `dumpsys connectivity` and the notifications every second for 20 s.
2. Within a minute of the return, crash it again and read the same.
3. Connect by hand, press Disconnect in the notification and crash the process at once.
4. Connect, crash it, and start another app's VPN within the second.

**Passed when** at step 1 the tunnel is back within a few seconds with one notification and nothing opened, and Logs hold
an automatic start by service restart that connected; at step 2 nothing comes back and no notification stays; at step 3
it stays off; at step 4 the other app's VPN stays up and Logs hold the start as failed with `AnotherVpnActive`.

### AF-02/proxy — A proxy in the foreground service

Use a test phone with a test server and credentials. Repeat on xray and mihomo.

1. With VPN consent absent, connect in Proxy. Use an HTTP and SOCKS5 client on the phone, or forward the
   device's test port with `adb forward` and use clients on the test host. Send a request through each protocol
   with and without the saved login and compare the exit with the app's exit IP.
2. Finish the activity with Back and reopen it. Disconnect and start from the tile and the launcher shortcut.
   Exercise boot, package update and Connect on launch with their switches enabled.
   With VPN chosen and its consent absent, reboot with Connect on launch on, and open the app after it. Then, over a
   running proxy, choose VPN, press Disconnect in the shade while the disclosure stands, return and press Continue.
3. Connect in VPN mode, replace it with Proxy and replace it back. Check the Android app rule in the routing
   preview with Proxy selected. Enable Android always-on for the test app and ask for a proxy start.
4. Bind the proxy port in a test app and try to start Glitch on it.
5. While the proxy is connected, read the foreground notification and press the address on Home
   and on Info. Swipe the app away, open it again and press the address. Disconnect and read the status.

**Passed when** proxy starts skip VPN disclosure and consent, the foreground service keeps the port available
after the activity finishes, and reopening recovers the same mode and port. With Proxy selected the app rule
needs a VPN and the saved catch-all applies. The Android VPN interface goes away when the replacement proxy
runs. Always-on declines the proxy and records the reason. The bind conflict names the chosen port. Without the
consent the reboot asks nothing, the launch shows the disclosure once, and each is logged as
«no VPN consent». The proxy goes on behind the disclosure, and Continue after the Disconnect brings neither Android's dialog nor a connection.
The notification's title names the proxy address while it runs, with no Connected under it, and Home and Info open the
same panel. The reopened app gives the same address, login and password.

### AF-02/quick-tile — The tile and the launcher's shortcut connect and disconnect

Needs a server chosen on Home and the VPN consent given (`AF-02/consent`); the package below is the debug build's,
`<package>` is `io.github.glitchvpn.glitch.debug`. Not on a television, and not with the app disguised.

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
- **Needs:** Windows (AF-01's build) or the phone (AF-02's); no network but the
  provider's server is needed for the app's own geo files. On Android the folders are `<app data>/cache/geo/versions/<hash>/`, for a start from the tile with the app closed `<app data>/cache/geo/system_start/versions/<hash>/`, read with `run-as` on
  the debug build; no core line about geo reaches logcat.
- **Time:** 20 min.

**Setup**

1. AF-01's Setup, or AF-02's Setup when walked on the phone.
2. Add a rule naming a `geosite:` tag to the user's group: open Settings › Routing. Past the
   provider's group and the geo cards, the user's group has Add rule (kind `geosite`, the value, the
   outcome, the check).

**Ready when** the rule stands in the group with no line of a missing file.

### AF-03/slice — The files are sliced to the tags in use

1. Connect with the mihomo engine pinned.

**Passed when** a new folder appears under the app's cache directory holding a file for
each kind of geo rule in use, far smaller than the whole list.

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

### AF-03/first-connect — A file not there yet does not hold the connect

1. On Windows with a clean profile, turn the Kill switch and Ads and trackers on, disconnected; Connect.
2. Once «Applies on next connection» rises, press Reconnect.

**Passed when** the first connect succeeds with no toast, Home says «Downloading…» until the file is there, the notice rises
once, and after the Reconnect a domain of the list is refused.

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

## AF-06 Adding and removing configurations

- **Domains:** app-ui, data
- **Needs:** the phone on `adb`, or an emulator; `android-device`, `marionette`; the fake provider (`fake-provider.md`).
- **Time:** 15 min, the build not counted.

**Setup**

1. Install and start the app as AF-02's Setup does. On a fresh install press Skip, then Next, choose Advanced and press
   Done.
2. In Settings › General › Language choose English: the steps name controls by their English text.
3. Start the fake provider and forward its port: `adb -s <serial> reverse tcp:18580 tcp:18580`.
4. Make up three links to `192.0.2.31`, `.32` and `.33`:
   `vless://00000000-0000-4000-8000-000000000001@192.0.2.31:443?type=tcp&security=tls&sni=walk1.example#Walk%201`,
   with the number changed in each.

Typing, toasts and the keyboard have their traps: `marionette`, *Traps on the phone*, and *PowerShell 5.1* for a value
holding `&` or a newline. The system's Back closes a whole sheet, not one step of it; on Home it leaves the app. Undo in a
toast is pressed in the same command as the delete before it.

**Ready when** Home is drawn and `http://127.0.0.1:18580/` answers on this machine.

**Afterwards:** delete what the sections added, stop the provider, `adb -s <serial> reverse --remove tcp:18580`.

### AF-06/link — One pasted link

1. Press Add configuration in the top bar; put the first link into «Paste config or subscription link».
2. Press Add.

**Passed when** the sheet closes, a toast reads «1 added», and Home has a server row in place of «No servers».

### AF-06/several — Several links, one of them broken

Needs `AF-06/link` first.

1. Press Add configuration; paste four lines: the first link again, the other two, and `vless://walk-four#Broken`.
2. Press Add, then open the server row on Home.

**Passed when** the toast reads «2 added», «1 already in the group», «1 could not be read», and My own servers counts
3 servers.

### AF-06/config-text — A config file's text, and a text that is no config

The phone has no import from a file; the file's text is pasted.

1. Press Add configuration; paste a WireGuard config made up of `[Interface]` (a random 32-byte key in base64,
   `Address = 10.7.0.2/32`) and `[Peer]` (another key, `Endpoint = 192.0.2.10:51820`, `AllowedIPs = 0.0.0.0/0`). Press
   Add.
2. Press Add configuration; type `garbage text`; press Add.

**Passed when** the first adds a server (toast «1 added»), and the second leaves the sheet open with the text in the
field and «No link or config found» under it.

### AF-06/subscription — A subscription

Scenario `provider-a`.

1. Press Add configuration; type `http://127.0.0.1:18580/sub/provider-a`; read the line under the field; press Add.
2. Read «Subscription added»; press Done; open the server row on Home.

**Passed when** the field warned «insecure http link»; the sheet names Northwind Fake with Servers 3, Traffic limit
100 GB and an expiry date, its address hidden past the host; and Northwind Fake is in «Choose a provider».

### AF-06/refused — A subscription the provider refuses

Scenarios `403` and `provider-a`, neither stored yet.

1. Press Add configuration; type `http://127.0.0.1:18580/sub/403`; press Add.
2. Read the sheet; change the end of the link in the field to `provider-a`; press Add; read the sheet; press Done.
3. Do step 1 again and close the sheet with Back.

**Passed when** at step 1 the sheet says «Rejected by the provider (403)», nowhere «valid» or «added», and offers Later and
Paste link; at step 2 «Subscription added» shows with Servers 3, and «Choose a provider» has one new row, not two; at step 3
the sheet closes with no question.

### AF-06/outside — A link from outside the app

Scenario `provider-b`.

1. `adb -s <serial> shell am start -a android.intent.action.VIEW -d 'glitch://add/http://127.0.0.1:18580/sub/provider-b' <package>`.
2. Read Add configuration and the provider's log; then press Add, and Done.

**Passed when** the sheet shows the address hidden past the host with its http warning; the log has no request for
`provider-b` before Add and one after it; and Southstar Fake is added.

### AF-06/details — A subscription's details and its refresh

Needs `AF-06/subscription` first. Scenario `provider-a`, changed while it runs.

1. `curl -X POST http://127.0.0.1:18580/control -d '{"scenario":"provider-a","title":"Northwind Renamed","announce":"Walk notice"}'`.
2. Open the server row on Home; press More options beside Northwind Fake, then Details.
3. Press Show address, then Update.
4. Choose 4 h under Interval; close the sheet and open Details again.
5. Put the provider back: `-d '{"reset":true}'`.

**Passed when** the address shows whole only after Show address; Update brings a toast with the new name and «Walk
notice», and moves Updated to now; and 4 h is still chosen.

### AF-06/remove — Removing a provider

Needs `AF-06/outside` first.

1. Open the server row on Home; press More options beside Southstar Fake, then Delete.
2. Press Cancel; then do it again and press Delete.

**Passed when** the dialog «Delete provider?» names Southstar Fake and says its servers and routing group go too; Cancel
leaves the row; Delete takes it away and leaves the other providers as they were.

## AF-07 Choosing a server

- **Domains:** app-ui, data, vpn
- **Needs:** what AF-06 needs; `AF-07/ping` a subscription with servers that answer, added for testing.
- **Time:** 12 min, the build not counted.

**Setup**

1. AF-06's Setup, then its `link`, `several` and `subscription` sections.

Home's style is Button (Settings › Interface › Home style). The providers stand in the order of their pings, so list them before
pressing a More options.

**Ready when** «Choose a provider», opened from Home's server row, lists My own servers and Northwind Fake.

**Afterwards:** AF-06's.

### AF-07/server — Choose a server

1. Open Home's server row, then Northwind Fake; press Northwind NL-2.

**Passed when** the sheet closes and the row on Home reads Northwind NL-2 over Northwind Fake.

### AF-07/auto — Auto, of one provider and of all

1. Open the server row, then Northwind Fake; press Auto. Read Home.
2. Open the row again and press Auto in «Choose a provider». Read Home.

**Passed when** Home reads Auto over Northwind Fake after the first, and Auto with no provider after the second.

### AF-07/search — Search

1. Open the server row; type `walk` into «Search by name, protocol or country».
2. Replace it with `zzz`; then clear it.
3. Open Northwind Fake and do the same with `nl` and `zzz` in its own search.

**Passed when** `walk` lists the own servers alone and `nl` Northwind NL-2 alone; `zzz` reads «No servers found» in both
places; and an empty field brings the list back.

### AF-07/favourites — Favourites

1. Open Northwind Fake; press Add to favourites on Northwind NL-2. Press Back, then Favourites.
2. Press Remove from favourites; press Back.

**Passed when** Favourites counts 1 server and lists Northwind NL-2 under its provider's name, and keeps its
outlined star until Back. Favourites then disappears unless the choice or session still uses it.

### AF-07/ping — Ping all, and Stop

Needs a subscription with servers that answer.

1. Open the server row; press Ping all, and at once Stop ping in its place.
2. Press Ping all again and wait until the button reads Ping all.

**Passed when** the button counts «Stop ping, 0 of …» while the run goes and Stop ends it at once; after the second run
the provider that answers has a ping in ms, and the made-up ones read n/a.

### AF-07/share — Share an own server

1. Open My own servers; hold Walk 1 until its menu opens; press Share.

**Passed when** the sheet shows a QR code and the link as it was pasted, with Copy and Share.

### AF-07/edit — Rename an own server and edit its config

1. Open My own servers; hold Walk 1; press Rename; type `Walk Renamed`; press Save (the tick).
2. Hold it again; press Edit config. Replace the text with `nothing`; press Save.
3. Replace it with the server's link, its port changed to 8443; press Save.
4. Open Edit config on it again.

**Passed when** Rename opens the field with the keyboard up and the row reads Walk Renamed; the first Save of the config
keeps the sheet open with «unsupported format» and the second closes it; and the config opened again has port 8443, the
new name kept.

### AF-07/delete — Delete an own server, and Undo

1. Open My own servers; hold a server; press Delete, then Cancel.
2. Do it again with Delete; press Undo in the toast.

**Passed when** «Delete server?» names the server and Cancel keeps it; Delete takes the row away with «Server deleted»;
and Undo brings it back in its place.

## AF-08 Settings

- **Domains:** app-ui, vpn, data
- **Needs:** what AF-06 needs; `AF-08/rule` and `AF-08/engine` a subscription with servers that answer, in two
  countries, added for testing.
- **Time:** 20 min, the build not counted.

**Setup**

1. AF-06's Setup and its `subscription` section; Settings › General › Advanced settings on.

The Settings list is scrolled with `adb shell input swipe`, and a field that checks its value does so once the sheet's
title is tapped (`marionette`, *Traps on the phone*).

**Ready when** Settings shows General, then Interface, Notifications, Connection and Routing, then About.

**Afterwards:** put Language, App theme, Engine, Download updates and Ping address back; delete the groups and rules the
sections made; disconnect; then AF-06's.

### AF-08/sections — Phone navigation

1. Check the four links in Standard and Advanced. Open each, use the header arrow and repeat with Android Back.
2. In Connection scroll to Ping address, open the sheet and dismiss it. Return to the list.
3. With at least one notice in the centre, open the bell and choose Notification settings from its menu.
   Open VPN status and return from Android.
4. In Standard with extra routing rules, scroll Advanced settings out of view. Open Routing and tap More rules.
5. Deny notifications and enable Start automatically. Follow the update window's link to Connection.
   Go Back immediately, reopen Connection and turn the switch off, then on. Grant notifications and return.
6. Where the window can resize, widen it to the tablet layout, select Interface, then narrow it again.

**Passed when** each link opens its own screen. Back restores the list position and keyboard focus to its link.
More rules reveals and focuses Advanced settings. The sheet keeps the row in view. Reopening Connection leaves
Start automatically unhighlighted. VPN status warns just below it only while it is on and permission is missing.
The bar stays on Settings with Play in the same place in List mode. Notifications shows VPN status once.
Battery usage and Xiaomi Autostart stay in Connection. Both width changes keep the selected section.

### AF-08/mode — Connection mode and the proxy panel

AF-01/proxy connects. It does not open these screens.

1. Open Settings › Connection. On the desktop that is the Connection tab.
2. Choose Proxy. Open the Proxy row. Set the port to 10809 and close the panel.
3. Choose VPN.

**Passed when** the segments are VPN and Proxy, and System proxy on Windows; the panel shows the port and,
except in System proxy, the login, with the password visible; a taken port is told on the port row; closing
a changed panel while connected reconnects once, on the desktop also when Home was opened from the rail before
the drawer closed; choosing VPN while connected reconnects at once. In Standard a proxy mode says that apps outside
the proxy connect directly. Kill switch is not listed in a proxy mode, unless it is on (Windows) or Android blocks
connections without VPN: then the mode warns, and turning it off removes the row. The
tablet opens the panel in a drawer on the right. The television's Connection shows no mode.

### AF-08/look — Theme and language

1. Open Settings › Interface › App theme and choose Light Neutral. Go back to General and choose Deutsch
   under Language, then English again.
2. Stop the app (`adb shell am force-stop <package>`) and start it; screenshot Settings.

**Passed when** each choice repaints the whole screen at once, and both are kept after the restart.

### AF-08/rule — Rules: add, refuse, through a server, edit

Needs a connection: add the subscription for testing, choose its Auto and connect (`AF-02/consent`).

1. Press Routing, then New group; name it `Walk group`; press Create; press the group's row.
2. Press Add rule: type domain, value `bad,domain`; read the line under it; change the value to `example.com`, press
   Block and Add.
3. Press Add rule: value `example.org`, Server, «Choose a server», one in another country than the connection's; press
   Add.
4. Press the second rule; change its value to `api.ipify.org`; press Save, then Reconnect in the toast.
5. `adb shell curl -s -m 8 https://example.com`, `… https://api.ipify.org` and `… https://ifconfig.me/ip`.

**Passed when** the bad value reads «Must not contain characters: ,»; both rules are in the table, the second with its
server's name; each change says «Applies on next connection»; and after the reconnect `example.com` gets no answer,
`api.ipify.org` names the other server's address and `ifconfig.me` the one Info shows.

### AF-08/rule-undo — Remove a rule, and Undo

Needs `AF-08/rule` first.

1. Press the Block rule, then Delete; press Undo in the toast.
2. Do the same with the rule through a server.

**Passed when** each is gone with «Rule removed», and Undo brings each back with its value, its action and its server.

### AF-08/groups — The order of groups, and deleting one

Needs `AF-08/rule` first.

1. Drag Walk group up one place by its handle: hold it 0.8 s before moving, with `input motionevent` DOWN, MOVE and UP
   (`input swipe` scrolls the page instead).
2. Press «See what applies to a server»; read Groups and Block; close it.
3. Press Walk group, its More options, then Delete, and Delete in the dialog.

**Passed when** the numbers change with the order; What applies lists the groups in it and `example.com` from Walk group;
the dialog says its rules go with it; and the group is gone with the others kept.

### AF-08/dns — DNS of a group

1. Routing › New group, name `Walk DNS`, Create; press its row, then DNS.
2. Type `not-a-server!` into DNS through VPN; tap the sheet's title. Replace it with `9.9.9.9`; tap the title; close it.
3. Press «See what applies to a server». Delete the group.

**Passed when** the first value reads «Not a DNS server address», the second is kept, and What applies shows 9.9.9.9
«From Walk DNS» through the VPN.

### AF-08/engine — The engine

Needs a connection: add the subscription for testing, choose its Auto and connect (`AF-02/consent`).

1. Open Settings › Connection › Engine and choose Mihomo. Disconnect and connect on Home.
2. Info › Logs, Debug; `adb shell curl -s https://example.com`; Pause; press a line that starts with `[TCP]`. Then
   Resume and Off.
3. Put Engine back to Auto.

**Passed when** Settings shows Mihomo at once, the connection comes up, and the line's Component reads mihomo.

### AF-08/addresses — Download updates and Ping address

Scenario `provider-a`.

1. Open Settings › Connection › Download updates, Through my proxy; type `not a proxy`; tap the description. Replace it with
   `http://127.0.0.1:9`; tap the description; close the sheet.
2. On Home open Northwind Fake; press Update. Read the toast and the provider's log.
3. Put Download updates back to Direct and press Update again.
4. Open Settings › Connection › Ping address, Custom; type `ftp://example.com`; press Save. Replace it with
   `https://www.gstatic.com/generate_204`; press Save. Put Default back.

**Passed when** the bad proxy reads «Not a proxy address»; through the dead one the toast says «1 subscription couldn't be
updated» and the log has no request; Direct updates; and the bad ping address reads «Only http and https addresses are
supported» while the good one shows in the row.

### AF-08/about — Versions, the update check and the licences

1. Read the versions under About; press Check now.
2. Press Open-source licences, then Xray-Core; press Back; scroll the list to its end.

**Passed when** the list reaches its end; Glitch, Core, Xray-Core and Mihomo each show a version; Check now
answers under App updates — «Up to date», a version, or «Couldn't reach GitHub»; and the licence opens with
its text.

## AF-09 Connection info, Logs and the Inspector

- **Domains:** app-ui, vpn
- **Needs:** what AF-06 needs; a subscription with servers that answer, added for testing.
- **Time:** 15 min, the build not counted.

**Setup**

1. AF-06's Setup; add the subscription for testing. Settings › Connection › Engine on Auto, and no rules of your own.
2. Choose the subscription's own Auto and connect (`AF-02/consent`): every section goes through its servers. The app then
   asks about notifications: press Not now.

Traffic is made from the shell user, which is inside the tunnel: `adb shell curl -s -o /dev/null <url>`.
The sections are read on Xray-Core, which Auto picks for VLESS servers (a route's Engine row names it). Mihomo's
connections are polled, so one shorter than 0.7 s leaves no route.

**Ready when** Home reads Connected.

**Afterwards:** Logs back to Off; stop a recording that runs; disconnect; then AF-06's.

### AF-09/counters — The card and its counters

1. Open Info. Fetch `https://speed.cloudflare.com/__down?bytes=10000000` and read the card again.
2. `adb shell curl -s https://api.ipify.org`.
3. Disconnect on Home, read Info, connect again.

**Passed when** Downloaded grows by about 10 MB and Duration runs; IPv4 is the address ipify answers; and disconnected,
the card reads Disconnected with a dash for each figure.

### AF-09/logs — Logs: the level, search, a line, clear

1. Info › Logs: press Clear, then Debug; fetch `https://example.com`; press Pause.
2. Type `example` into Search logs; press a line; press Copy JSON; close it.
3. Clear the search; press Resume, Off and Clear.

**Passed when** lines come at Debug with IP addresses masked (`1.1.*.*`); the search leaves the lines naming example.com;
the line opens with Level, Component and Message; and after Off and Clear the list is empty and stays so.

### AF-09/logs-share — Sharing the logs

1. Logs: Clear, Debug; fetch `https://example.com`; Pause; search `example`; press Share in the top bar.
2. Read the preview; press Share in the sheet; cancel the system's sheet. Then Resume, Off and Clear.

**Passed when** the preview holds the lines the search left and no IP address, and the system's sheet opens with a
`.txt` file.

### AF-09/recording — A recording, its filter and its search

1. Info › Routing Inspector: read it, then press Start recording.
2. Fetch `https://example.com` and `https://example.org`.
3. Press direct, proxy and All; type `example.org` into Search hosts.
4. Press the route left; read it; close it. Press Stop.

**Passed when** the screen says «Nothing recorded» before; the clock counts down from five minutes; both hosts are listed;
each filter keeps its own outcome alone, «No routes» where there is none; and the route opens with Port, Network,
Outbound, Engine and Time.

### AF-09/recording-share — Sharing a recording

Needs `AF-09/recording` first.

1. Press Share in the top bar; turn Hide app names on; press Share in the sheet; cancel the system's sheet.

**Passed when** the preview holds the routes the search left, and the system's sheet opens with `glitch-routes-….txt`.

### AF-09/time-limit — A recording ends by itself

1. Start a recording and note the time. Press Back: the Routing Inspector row shows the time left.
2. Walk another section, or wait, until five minutes have passed. Open the Inspector.
3. Press Start recording, then Stop, then Clear.

**Passed when** the Inspector offers Start recording and counts its routes, none later than five minutes after the start;
Stop ends a recording at once; and Clear empties the list.

### AF-09/in-use — Deleting the provider in use disconnects

1. On Home open the server row; More options beside the connected provider; Delete, and Delete in the dialog.

**Passed when** the dialog says the VPN will disconnect, one press leaves Home disconnected and the provider is gone.

## AF-10 Diagnostics and the link to another device

- **Domains:** app-ui, vpn, data
- **Needs:** what AF-06 needs; a subscription with servers that answer, added for testing.
- **Time:** 15 min, the build not counted.

One phone shows the form, the refusal and a link's hand-over; data passing to a TV or another device needs the second
device and is not walked here.

**Setup**

1. AF-06's Setup and its `subscription` section; add the subscription for testing.

**Ready when** Settings › About has Support with Collect diagnostics enabled.

**Afterwards:** delete the check address added and the reports saved to Downloads; then AF-06's.

### AF-10/check-addresses — The check addresses

1. Collect diagnostics; press Check addresses to unfold it; press Edit.
2. Press Delete beside an address, and Undo in the toast.
3. Scroll down; press Add address; scroll to the new field, type `ftp://bad` and tap the sheet's title. Replace it with
   `https://example.com`; tap the title; press Done.

**Passed when** Undo brings the address back in its place; the bad one reads «Only http and https addresses
are supported»; and the good one is kept.

### AF-10/run — A whole run

1. Collect diagnostics; choose the subscription for testing; press Run. Wait for step 3: a few seconds for a server that
   answers, over a minute for one that does not.

**Passed when** the servers are checked one after another with Ping, Connect and Checks each, and step 3 says «… of …
servers answering» over the same rows.

### AF-10/report — Stop a run and save its report

1. Run on the subscription for testing; after two servers press Stop.
2. Press Save, and save in the system's window. Read the file: `adb exec-out cat /sdcard/Download/glitch-diagnostics-….json`.
3. Press Share; cancel the system's sheet. Close the sheet.

**Passed when** step 3 says «Stopped at 2 of …»; the file is JSON of format `glitch-diagnostics` with those servers by
name, host and port and no share link, key or subscription address; the system's sheet opens on Share; and the saved
report closes without a question.

### AF-10/discard — Servers that do not answer, and an unsaved report

1. Run on Northwind Fake; once the first server has an outcome (over a minute) press Stop.
2. Close the sheet; press Cancel; close it again and press Discard.

**Passed when** the result says «0 of 1 server answering» with «Timed out»; «Discard the report?» asks before it goes; and
Cancel keeps it.

### AF-10/receive — Receive from TV, with no TV there

1. Settings › About › Receive from TV. Type `nonsense` into Address and `12` into Code; press Connect.
2. Replace them with `192.168.253.253:45871`, an address nothing holds, and `8ZDRH3`; press Connect; wait ten seconds.

**Passed when** Connect does nothing on the first, and the second ends in «TV not reached» and «Same network on both
devices», with both values kept.

### AF-10/send — Send to TV, with no TV there

1. On Home open the server row; More options beside Northwind Fake; Send to TV.
2. Type the address and the code of `AF-10/receive`; press Connect; wait ten seconds.

**Passed when** the sheet names Northwind Fake and 3 servers, and ends in «TV not reached» with both values kept.

### AF-10/link — A device's link from outside

1. `adb -s <serial> shell am start -a android.intent.action.VIEW -d 'glitch://link/to-listener/192.168.253.253:45871/8ZDRH3' <package>`.

**Passed when** Send to TV opens with the address and the code (`8ZD-RH3`) filled, and nothing connects before Connect.

## AF-11 Windows' proxy setting comes back, on a VM

- **Domains:** platform, vpn, release
- **Needs:** the walk machine in Hyper-V (`windows-vm`), never the host: every section changes the proxy setting a
  person's programs use. The release installer and the portable ZIP of the same commit; a server added for testing.
  killed, power-off, sign-out and dialogs are walked on Windows 10 too.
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

### AF-11/session — The setting follows the session

1. Run `Read-Proxy` every 100 ms into a file, with the time, then disconnect and connect. Compare the times with the
   status on Home.
2. Connected, open the Proxy row in Settings › Connection, set another port and close the panel.
3. Connected, choose Proxy, then VPN, then System proxy again, waiting for Home to settle after each.
4. Connected, quit from the tray. Start the app, connect, and quit with the window's close where Minimize on close is off.
5. Take the port with another program (`[Net.Sockets.TcpListener]::new('127.0.0.1', <port>).Start()`) and connect.
6. Connected in VPN mode in the installed copy, stop and start the service `GlitchVpnCore` as an administrator, and wait
   for Home to read connected.
7. Connected, start a loop that takes the port as soon as it is free, change the server and minimise the window at once.
   Repeat until the loop gets the port first.
8. Connected, with step 1's file running, set a port another program listens at. Then, connected again in the portable
   copy, choose VPN and answer No to Windows' prompt.

**Passed when** at step 1 the setting is ours before Home says the proxy runs, and the person's before Home says it does
not; at step 2 it is ours at the new port; at step 3 it is the person's in Proxy and in VPN, and ours again after; at step 4 it comes back
each time; at step 5 the start ends with «Port <port> in use» and the setting never changes; at step 6
it never changes;
at step 7 it comes back and a notice says «System proxy not running»;
at step 8 Home does not say the proxy runs while the setting is the person's, past the 0.4 s a change of session is
not shown: either the session ends and the setting stays the person's, or the old session goes on and Home says so
once the setting is ours again.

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

### AF-11/sign-out — Signing out

1. Sign out while connected, and read the setting before signing in, inside the machine over PowerShell Direct as
   another administrator: `reg load HKU\walk C:\Users\<console user>\NTUSER.DAT`, the same values under `HKU\walk`, then
   `reg unload HKU\walk`. The path is the machine's, never the host's.
2. Sign in, connect, open Notepad with unsaved text, start a restart from the Start menu, and cancel it at the
   «This app is preventing…» screen.
3. Start the app afresh, suspend `explorer.exe` (Resource Monitor), press Connect, and run `shutdown /l` within three
   seconds.

**Passed when** it came back before the sign-in, at step 3 too, and Windows never said the app holds the sign-out; after the cancelled restart the app either is still connected with the
setting ours, or has disconnected with the setting back, never connected with the setting back.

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

### AF-11/elevated — The portable copy as administrator

1. Start the portable copy elevated, as the console user, and connect. Read the setting for two minutes.
2. Disconnect, connect again, and quit from the tray.
3. Start it elevated again, connect, and `Stop-Process -Force` it from an elevated prompt. Read the setting after ten
   seconds, then start the app without elevation.
4. Run step 3 again, and end the app and its watcher (`glitch.exe --watch-system-proxy=…`) in one command.
5. Run step 4 up to the kill, then sign out and in instead of starting the app.

**Passed when** at step 1 the setting stays ours with Record True; at step 2 it comes back each time; at step 3 it comes
back at once where Windows lets the unelevated watcher wait for the elevated app, as for an administrator's own account
(walked, 2026-12-22), and else at the start; at step 4 it stays ours until the start; at step 5 it comes back after the
sign-in.

### AF-11/downloaded — The portable ZIP from a browser

1. Download the portable ZIP in Edge inside the machine, so that it carries the mark of the web, extract it in Explorer,
   start it and allow it once, then connect. Look at the screen for a minute.
2. Kill the app.

**Passed when** no warning shows for the second process, the connect succeeds, and the setting comes back at step 2.

### AF-11/dialogs — Windows' own dialogs saved unedited

1. Connected, open Settings › Proxy › Manual proxy setup › Edit and press Save. Disconnect.
2. Connect, open `inetcpl.cpl` › Connections › LAN settings, press OK in both windows. Kill the app.

**Passed when** it comes back at both steps, `*.office.example` included.

### AF-11/deleted — The portable folder is deleted after a crash

1. Connect in the portable copy, `taskkill /f /im glitch.exe`, delete its folder, then sign out and in.
2. Turn the manual proxy off in Settings › Proxy.

**Passed when** the setting stays ours after the sign-in, which is the documented gap, and Edge opens a site after step 2.

### AF-11/script — A script and automatic detection stood there

1. Disconnect. Set a script address of `http://wpad.example/proxy.pac` and turn the manual proxy off, with automatic
   detection on. Keep what `Read-Proxy` answers as the person's setting. Connect, then kill the app as AF-11/killed does.
2. Connect again, turn automatic detection on in Settings, and disconnect.
3. Add a dial-up connection (`rasphone -a`), keep its value under `Connections`, connect and disconnect.

**Passed when** it comes back each time, the script's address and detection included; the dial-up connection's value
points at the port while connected and has its earlier flags and texts after.

### AF-11/another-client — Another client changes it meanwhile

1. Connected, set a manual proxy of `127.0.0.1:2080` in Settings, as another client would. Look at what the app calls
   the session, change the server, look again, then disconnect.
2. Connect, turn the manual proxy off in Settings, look at the app, and kill it.
3. Connect, write `ProxyServer` as `127.0.0.1:2080` straight into the account's `Internet Settings` key, and look.
4. Connect, sleep the machine and wake it; then set the proxy of step 1 and look.
5. Connect, set the proxy of step 1, then set the app's port to one another program listens at.

**Passed when** `127.0.0.1:2080` stays at step 1, and the proxy stays off at step 2, with Record False and no SignIn.
At steps 1 to 4 Home and the tray say Proxy with the address within a second of the change, and Copy as URL gives
`http://127.0.0.1:<port>`; before the change, and after a connect, a reconnect and a wake with no change, it is called that. At step 5
`127.0.0.1:2080` stays. Connecting after step 1 and disconnecting gives `127.0.0.1:2080` back.

### AF-11/refused — A policy, and another account

1. Disconnect. As an administrator set `ProxySettingsPerUser` to the DWORD 0 under
   `HKLM\Software\Policies\Microsoft\Windows\CurrentVersion\Internet Settings`, connect, then remove it.
2. Quit the app, since a running copy would take the second start. Start it as another administrator
   (`runas /user:`), and connect.
3. Connect as the console user, set the policy of step 1, disconnect, remove the policy, and start the app again.

**Passed when** both connects end with «Windows refused the system proxy» and Proxy mode under it, said once, Home never
says the proxy runs, nothing listens on the port after (`Get-NetTCPConnection -LocalPort <port> -State Listen`), and the
person's setting does not change; a connect after step 1's policy is removed succeeds; at step 3 Record is
True after the disconnect, and the setting comes back at the start.

### AF-11/two-copies — The installed copy and a portable one

1. Connect in the installed copy, `taskkill /f /im glitch.exe`, start the portable copy and connect there on another
   port; disconnect.
2. Connect in the portable copy and uninstall the installed one, answering No to keeping the data; then disconnect in
   the portable copy.

**Passed when** the person's setting comes back each time, never the first copy's address, and at step 2 only at the
portable copy's Disconnect: the uninstall leaves it ours while that copy is connected.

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
