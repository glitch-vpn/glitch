<!-- ABOUT: The vpn domain: the wrapper over the glitch_vpn_core plugin — connect, engines, routing assembly,
split tunnelling and the geo databases. Its rules and traps, then its map. -->

# vpn

How the core is pinned, and what of it is never edited: AGENTS.md, *Hard rules*. What crosses into
the rest of the app: `docs/map/README.md`, *The core and the app*.

## Rules and traps

### The plugin is the only way in

Only `lib/data/vpn/` calls the VPN plugin. A widget or a notifier asks `VpnService`
(`lib/data/vpn/vpn_service.dart`), never the plugin. Session transitions use `GlitchVpnCore.instance`;
the Windows quit path uses the plugin's FFI stop only if startup has not replayed a live session.

The authority on what the plugin does is its own `CLAUDE.md` and source, in the pub cache under
`git/glitch_vpn_core_plugin-<ref>/` — not the app's reading of its Dart surface. Two reviews once
agreed that the core loses the server selection after process death, both reading
`glitch_vpn_core.dart` alone; the plugin's `CLAUDE.md` says the core replays it.

The core's Go module notices (`THIRD_PARTY_GO_MODULES.txt`, which the core's `make notices` writes at its tag) come as
a plugin asset, `coreGoModuleNoticesAsset`, copied from the core's tag on every bump; the licences list registers
it as one entry (`docs/map/app-ui.md`, *Open-source licences*).

Native libraries are fetched by the platform builds, pinned by `libglitchcore_version` and
`libglitchcore_sha256` in the plugin's `pubspec.yaml`. How unreleased core work builds: AGENTS.md,
*A build does not run what it did not generate*.

A tag of the core or the plugin needs a green run of the `CI` workflow on that commit with the event `merge_group`: the
merge queue tests the commit that lands on `main`, under the same SHA. A green run on the pull request is not that run (the
core's checks only the format and the module notices there), and the newest run on `main` may be `Wiki`, which passes in
seconds (2026-12-07).

### What «connected» means

«Connected» says the core is up. A VPN session carries traffic from the device's tunnel, and a proxy
session carries connections to its loopback port. Whether a config works is the provider's, not a state the client shows (the
person, 2026-11-30). With no network under the device, an engine that comes up at once, as AmneziaWG
does, reads connected with 0 B moved (B-0598), and that is expected.

### Why there is no VPN

One place knows it, `lib/data/connect_cause.dart`, and Home, the tray and the shell read it from there. `ConnectFailure.cause`
sorts every failure into a `FailedConnectCause` by an exhaustive switch, with the one step that helps where another
Connect does not; null is no cause: a change the running session outlives, a choice, a start taken back.
`standingConnectFailureProvider` keeps the last failed connect until the next start, a disconnect, another choice, or another mode
or port. The home controller tells it what a start came to, and it hears the status stream's refusals, the core's load and
`ServiceResume` itself; while it holds one, `connectionPhase` reads error even where the core was never asked.
Nothing toasts what it holds, except the shell for a person who is not on Home.

`deviceOfflineProvider` is the system's word that there is no network beneath the VPN (`DeviceNetwork`). It is said before a connect,
and over a session only once the core reports the link down, since a server on the local network needs no way out. It gives way only to
what the device itself forbids.

The app only names it. Connect with no network starts a session as ever: both engines come up without one, and find the server, by its
address or its name, once there is a network, as after a loss. What needs the name to start does not: a server in the clear
that xray judges by its address, and a hop of a chain over UDP on mihomo. That is a failed start, which nothing makes again.

Of a server that does not answer nothing is known, and «Reconnecting» stays.

On Android a connect that failed with no interface on the screen, from the tile or with the device, leaves a notification in the tunnel's
channel (`lib/app/connect_failure_notice.dart`), since the service takes its own away. The native half is in `packages/hand_disconnect`: a headless
engine has the plugins and none of `MainActivity`'s channels. A session that comes up in any later process or a tap takes it away; none is posted under a disguise. A tap shows Home,
as does a press on a Windows notice about the connection.

### Proxy sessions

Home reads the connection preferences for each start and hands them to `VpnService.connect`.
Proxy and System proxy open
SOCKS5 and HTTP on the same port at `127.0.0.1`. Proxy uses the stored login when Auth is on. System
proxy is a Windows mode and opens the listener without authentication. Windows starts the engine in the
app process without elevation or starting the installed service.
Android starts the plugin's foreground service without VPN consent for a proxy. The tile and shortcut
use the last mode published by the app to decide whether to open it for disclosure.

A press or a change of mode that enters the VPN without the grant asks for it first and starts after it, so a running
proxy goes on behind the question (`docs/map/app-ui.md`, *The permission screens*). The answer the press decided on can
be out of date, so a start that has no VPN to take over from and that Android has not just granted the consent for
reads the grant itself (`_lacksVpnConsent`): a pick or a Reconnect that enters the VPN from a proxy with no question,
or a Connect that found a proxy mode chosen and VPN by the time it began. Without the grant it is `VpnConsentMissing`: the core is not asked, the running proxy and its choice stand, and the person reads
that the permission was denied.
A start by the system (boot, an update, a restart, the tile or the shortcut with no interface) or by Connect on launch
reads the grant if the chosen mode is VPN: without it the start is logged as «no VPN consent» and nothing is asked.
Connect on launch has the person in front of it: once it is logged and other automatic starts may run, Home asks as for
a tile press (`launchLacksConsentProvider`), unless the question has already stood in this process. The grant is read
before the look at the running session and the disconnect by hand, and nothing is awaited between that look and the
start, so what the person does meanwhile counts. A core that failed to load is logged as that, whatever the grant.
A start decided for a proxy carries that decision (`vpnRefusal`): where the mode has become VPN by the time the start
reads its settings, it is logged as cancelled and starts nothing.
Always-on starts require a tunnel and are logged as declined when either proxy mode is selected.

On Windows, when the installed service is running, a proxy start waits for event 601 for a bounded time before it reads the block, so a start at launch does not come up under a block the service has not reported yet. The Windows traffic block reported by event 601 refuses a proxy before handover. For a bind conflict
both engines report `[engine] Port in use: 127.0.0.1:<port>` on the status stream. The app gives that
port its own failure and leaves the choice of another port to the user. The engines use their in-process
exit diallers for the exit-IP echo and liveness checks in either session type. A proxy session's traffic
and speed figures come from the same stats stream as a VPN's.

### System proxy follows the session

`SystemProxySession` (`lib/data/vpn/system_proxy_session.dart`) makes every call of `SystemProxy`, for `VpnService`
alone; Home, the tray and the installer never decide where Windows points. How Windows is changed and what puts it back
once the app is gone is `docs/map/platform.md`, *The system proxy*.

- On Windows `VpnService.status` and `onStatusChanged` are its relay of the core's. A System proxy session whose
  listener is up reads connecting until Windows points at it, so nothing may read the plugin's status past `VpnService`.
  It reads connecting again from the moment a change of the port or the mode gives the setting back.
- The rule: `connected` in System proxy points; `connecting` with the same mode and port leaves the setting; anything
  else restores. A session of another mode makes no call.
- A point waits for the core's answer to the start as well as for `connected`: until then a `connected` can be the
  replaced session's.
- `disconnect` and `stopForQuit` restore before they ask the core to stop, and wait two seconds at most
  (`restoreLimit`); the restore goes on past that, and the next end asks again. A quit waits once. Nothing is pointed
  once it has begun.
- A change of server keeps the setting. A change of the port or the mode restores after `confirmStart`, before the core
  stops the old listener; the new port is pointed at once it is served. Where the core refuses the replace and the old
  session runs on, Windows points at it again, and the session reads connected once that is confirmed. A session that
  had lost the setting stays a plain proxy: a refused replace takes nothing back. Only the start that handed over last
  answers for the handover.
- A point that is refused or fails restores, stops the core and ends the session in `error` with
  `systemProxyRefusedReason`, which `onEngineRefused` tells as `SystemProxyRefused`. It reads connecting until the core
  has stopped, then the error. A call that throws is a failed one.
- `notOurs` is no failure: the session goes on, and `ActiveConnection.namedProxy` calls it a plain proxy, so Home,
  Info and the tray say Proxy with the address, whose URL can be copied. `HomeController` compares a chosen mode with the one the session was started in, since that
  listener asks for no login. The runner tells of a setting taken while connected (`SystemProxy.onTaken`), which reads
  the same.
- An end nobody asked for, an error or not, raises a notice from the tray, once, with the window out of sight: programs
  go direct from that moment. A session that had lost the setting raises none.
- A point answered after its session ended is undone by one more restore, unless a later point has been sent.
- A restore that failed is tried again at the next end or start in another mode.
- The Windows service coming back starts a VPN, which touches the setting only where a restore is still owed.

### Reattach, and what the core owns

- `initialize()` is idempotent and runs on every UI restore: it re-registers the FFI callbacks after
  process death and restores `connected` through `ActiveEngine()`. On reattach — a hot restart, a
  relaunch over a live tunnel, the Windows service — the core replays `connected`, the server
  selection (302), the external IP (303) and the stats once the status port is registered, and
  `initialize()` registers it.
- The server selection names its pick by `index`, the position in the link list `connect()` was
  passed, and carries no database id. Two links on one host, port and protocol differ only there, so
  the connect records the ids of the rows it handed over, in that order (`connectPoolFor`,
  `ConnectPool.serverIds`, stored in `app_settings.connected_server_ids` beside the selection, the
  `SessionRouting` and the core's mark), and
  the live server is the row whose id sits at the core's index. The record survives the process only
  while its session does: a relaunch keeps it when the core, once `initialize()` has replayed, reports
  a session (`connected`, `connecting` or a server selection). Android asks the plugin what kind of
  session it holds. A tunnel clears a stored proxy. A proxy keeps the stored port when known. Until
  the plugin answers, the session is not treated as a tunnel. A session that a headless start brings up after the
  interface opened is taken on the same way when it is reported connecting or connected (`adoptReported`), unless the
  interface has a start of its own by then. A headless start stores its record before the core has anything to replay, so
  an interface that opens in between clears it as a dead session's and gives it back when it takes that session on. Its
  proxy's login is stored later than that, so the record is read once more when the session is reported connected. A Windows proxy dies with the process,
  so its old record is stale even if the Windows service replays a tunnel. `runningProxyProvider`
  exposes the handover and restore from `ActiveConnection`. After a start settles, `ActiveConnection`
  retains the plugin's reported proxy credentials in memory and stores their digest with the session record, never
  the login or the password. A refused replacement restores the previous session's credentials. The plugin's Android
  reattach response only reports the session kind, so a new isolate finds the login by that digest in the settings
  (`SessionProxy.withLoginOf`); one changed since is not the listener's, and authentication stays unknown. Without a
  readable port in the session record the app knows the mode alone. A connect whose handshake fails leaves no
  session record, and the end of a session clears it. A stored row moving under a live tunnel — a delete undone, a
  refresh at relaunch — moves nothing in it. The row it names stands only while its host, port and
  protocol are the ones the core names; the report is shown under the core's own name when that
  check fails, or when there is no record.
- A provider's own TLS fingerprint (`providers.fingerprint`) is passed as `connect(fingerprint:)` for
  the group the connect hands over. Null passes none, and the link's own stands. The repository
  stores the name as given; the connect validates it against `fingerprintsFor(engine)` of the engine
  that carries the group, and a name that engine does not list is not passed, since the core would
  answer `VpnStatus.error` instead of connecting.
- The user's own choice (`app_settings.tls_fingerprint`, in `AppPreferences.tlsFingerprint`) stands where a
  provider has none: `VpnService.connect` takes `fingerprint ?? preferences.tlsFingerprint` and validates it the
  same way, so a name the engine that connects does not list is not passed. A pool of providers that disagree has
  no provider fingerprint, and the user's choice then applies to the whole connect, even if some
  providers' links are left out when the pool is narrowed.
- Connect and disconnect are serialised by the core's own mutex. Add no queue of your own: the one wait
  of the app's is *A reconnect is one replace*'s, which leaves at most one start behind the mutex.
- `SessionStart` (`sessionStartProvider`) holds a requested start while the app prepares the connection.
  `connectionPhase` reads it alongside core reports, so a manual or unattended start is visible during
  preparation, including the wait for the Windows service. A disconnect clears the pending start and invalidates
  both the controller's preparation and any `VpnService.connect` still waiting to call the core.
  A start asked while another is being prepared joins it and answers what it answers; a pick or a
  start made after takes over from the older preparation, which ends with nothing started, and a
  disconnect writes its record only if no start began while the core was stopping.
- **Who ends a session.** On Android the core itself tells the plugin's service that its session is over, by the number the
  service gave the session, and the service then lets go of the tunnel and the notification: no isolate has to live for
  it, and an end told late for an older session does nothing. An isolate that comes up beside the interface, for a
  disconnect or a system start, takes no events from it: the interface shown last hears the core. The handler of a
  disconnect with no app ends only the session it was started for. An interface opened over a start still under way reads the
  running engine first, so it can read connected until the core's replay says connecting.
- **A tunnel that is lost ends its session** (Windows). The core reads the routes its tunnel put on the adapter every
  2 s; two reads in a row that miss one (the adapter disabled, `route -f`, a route deleted) end the session with the
  status `error` and the reason `[<engine>] Tunnel lost: …`. The kill switch stays as it was. `ServiceResume` makes
  one attempt to connect again at once, as after a lost service, with no administrator prompt. On every start the core
  recreates an adapter that Windows removed, disabled or gave another id. The error is shown only when the loss
  repeats within a minute of an attempt, so the app leaves a deliberately disabled adapter alone. An attempt that
  fails shows its own failure. One that has nothing to start (a stored
  proxy mode, nothing chosen) tells the loss. A start under way when the tunnel goes, or
  a pick made during the attempt, goes first: the attempt follows, on the server picked last, only where that start
  ended with no session and no reason of its own. A start or an attempt with no
  answer in 45 s keeps its connecting status until it ends. If it ends without a session or a failure of its own,
  the loss is shown. Neither a lost tunnel nor a lost service is connected
  again after a Disconnect. However late the loss is heard, it is not told and Home reads Not connected (`connectionPhase`). Nor is a session that another
  copy of the app started, which is one with no record here (`ActiveConnection.sessionIsOwn`).
  The reason is `EngineRefusalKind.tunnelLost`
  only for a session known to have been up: for a start that has not connected, and for an interface that attached
  over anything but a connected session, the same reason reads `other`. Home and the tray's menu and tooltip say it
  while the error stands (*Why there is no VPN*), and with the window out of sight the tray raises a notice. Connect
  from there is an ordinary start.
- A session whose Windows service is gone ends in the status `error` with the reason `service stopped`, and
  `ServiceResume` (`lib/data/vpn/service_resume.dart`) asks Home for a VPN-only start when the service is
  back. Home checks the stored mode after restoring the selection and uses that same mode to start the
  session. A proxy runs in the app, so the service coming back never starts one. While it waits,
  `connectionPhase` reads connecting and `linkLostProvider` true. During either recovery Home and the tray say
  «Reconnecting» with the kill switch on and «VPN is off, connecting» with it off. In the latter case a hidden
  window raises the same words in a tray notice at once and withdraws it when that status goes away. Once a second it reads
  `WindowsServicePresence`; with the service running it makes one attempt at a time, the stored selection with
  `allowElevation: false`, so no administrator prompt. A service gone again (`ServiceNotRunning`) is waited for
  further; an attempt refused over a session that is up ends it in silence, and any other failure ends it and is told
  once. After 45 seconds the phase is the error, told once, and it goes on asking every five seconds. When the
  service returns after that, Home and the tray update their status without another connecting notice. Connect,
  Disconnect, a reconnect, a quit, another VPN and a fallback to a selection nobody picked end it (`end()`); a pick
  does not, and is what the next attempt connects. `end()` also cancels an attempt still preparing: every connect
  takes the cancellation count before its first wait and checks it before `VpnService.connect`.
- An installed release copy on Windows raises the administrator prompt to connect only for a disabled service. `VpnService` holds the
  presence source only there (`_coreRunsInInstalledService` in `lib/data/data_providers.dart`: not a debug build,
  which runs the core in its own process and needs the administrator whatever the service is, and not a portable
  copy, which reads `absent`). With `allowElevation` true, `connect` asks the runner for a running
  service (`WindowsServicePresenceSource.ensureRunning`, which starts a stopped one and waits for one still starting),
  waits up to 15 seconds and asks `abandoned()` after, so a cancel while it starts leaves nothing running on. A refusal or no
  answer in time is `ServiceNotRunning`. A press on Connect, on Home, in the tray's menu or on the tray's notice after a sign-in, passes `enablesService`: for a service that
  is disabled, and for no other, `enableDisabled` then raises Windows' question once (a press made while it stands waits for the same answer), for `sc.exe config GlitchVpnCore
  start= auto`, and the service is started as any stopped one. Declined, it is `ServiceNotRunning`. Starts nobody pressed
  for, a reconnect and a pick leave the flag out and answer `ServiceNotRunning` at once (the person, 2026-12-25). The plugin is then called with
  `allowElevation: false`. `allowElevation: false` starts nothing, which is `ServiceResume`'s.
- Windows quit waits for `VpnService.stopForQuit`: it gives initialization a moment to replay a
  service-owned session, probes the active engine if replay stalls, and waits for the stop report
  within the session-end budget. It refuses connects that have not yet reached the core. Hiding to
  the tray is not a quit. A process killed outright needs the pipe-close stop in the service
  (`docs/map/platform.md`, *Windows*).
- The external IP is the core's: `connect()` takes `resolveExternalIp` (on by default), and the answer
  arrives on `onExternalIpChanged`. It asks Cloudflare's trace by address (`https://1.1.1.1/cdn-cgi/trace`,
  `https://[2606:4700:4700::1111]/cdn-cgi/trace`) and reads `ip` and `loc`, and only when that fails in a round
  asks ipify (`api.ipify.org` / `api6.ipify.org`), which names no country. The event carries the exit's country
  per family (`ipv4Country`, `ipv6Country`, two upper-case letters, null when unknown, so null on an ipify round);
  the app takes the IPv4's, else the IPv6's, for a server whose link names none (`data.md`, the emoji paragraph). The core dials the selected exit in either mode, so the echo host learns the exit
  node's address and never the user's. It asks once per family when the exit is chosen, again when the
  server changes or the link comes back, and asks IPv6 only until the exit's answer is known. Its
  answer also decides IPv6 at the TUN (*IPv6 through an exit without it*). It is not a setting. On Android
  the whole app package is excluded from the tunnel, so in-app HTTP would not traverse it — which is
  why the lookup lives in the core.
- `measurePings(links)` needs no connection, no TUN and no administrator; the ping badges use it. Each
  link's result arrives as it is measured. A link that fails carries its own error; a run the core
  refuses as a whole is the stream's error `PING_FAILED`, which `VpnService.measurePings` answers as
  `PingRunFailed`, and the badges then keep what they showed. A caller that wants every result takes
  the stream's list. Cancelling the subscription stops the run. No concurrency or timeout is sent:
  the core picks both. A ping the user pressed passes `checkCut`: a server that answered is then asked for
  some 20 KB over one connection and fails where the network cuts its connections before that, after 12 to
  20 seconds by its distance; a good one costs some 30 KB more. The core checks only through Google's two
  `generate_204` pages, the default among them. With any other ping address there is no check.
  Pings the app starts for Auto, an add, an address change or a download stay light and skip
  this check. With an engine pinned in settings the ping runs on that engine alone. Auto skips
  links it cannot carry. A pressed ping reports them as failed.
  Under Auto Home sends each server to the engine that a connect to it alone would take (`enginesCarrying`), one run an engine
  (`measurePingsOnEngines`): left to itself the core tries xray, and takes mihomo only where xray lacks something, not where it refuses a link
  as unsafe, such as one that skips the certificate check. What no engine carries fails as before, and where the core refuses the check of the links no engine is passed.
  The next point has the one exception.
- A WireGuard or AmneziaWG server answers whoever greeted it last with a pair of keys, so no ping greets one with the
  session's: its answers would leave the session for some 15 seconds. On every platform a server of the session's pool
  is measured through the tunnel the session has to it, on the session's engine whichever the request pins. Another link
  with the same keys comes back `not_measured`, and so does every WireGuard or AmneziaWG link while a session starts or changes.
  The core knows the session's own by its text, so `VpnService.measurePings` sends every stored link, whichever ping asks,
  as the session holds it: a pasted config as its `awg://` link (`poolLinkOf`).
  A connect first ends the pings that have such a tunnel, in the app's process and in the Windows service, and greets
  the server once they have closed it.
- On Windows a ping's time is of this computer's own way to the server, connected or not and with the Kill switch
  on or off, but for the session's own WireGuard or AmneziaWG server (above): the core's service measures it.
  With a tunnel up, a session starting or the switch on, its sockets are
  bound to the physical adapter, and a server's name is looked for in the `hosts` file, then asked of that adapter's
  resolvers. Otherwise nothing is bound and Windows finds the name. The app's process measures beside a session of its
  own, a proxy's, and where there is no service. A result with the error `not_measured` (`PingMeasured.wasMeasured`)
  says nothing about its server, and the row keeps the number it had: Windows let nothing out, the name was not found
  this way, the link has the keys of the session's WireGuard or AmneziaWG tunnel and is not its server, or a
  start or a change of the Kill switch ended the run. Under a Kill switch that is on with no VPN up, a session that lost
  its link among them, a pressed ping and Auto's own ping use the service only for servers whose links hold nothing but settings known to be
  harmless (`holdsOnlyHarmlessSettings`, `docs/map/data.md`, *Downloads through a server past the Windows kill switch*),
  one without encryption too, so nothing leaves but the connections to the server and the lookup of its name. The rest are left as not measured, and a
  run that has one of them ends with the VPN. A press that leaves out every server it asked for answers `KillSwitchHolding`, «Connect first», while no VPN is up;
  over a session that lost its link, and where only some are left out, nothing is said, and the rows keep their number and wait for nothing. An Xray document with WireGuard is always
  left out: the core has the ping address itself looked up by the system for it, so under the switch it gives `not_measured` too.
  A mihomo document never holds WireGuard, which is kept as an `awg://` link and is pinged. The following automatic runs do not start under the switch
  (`windowsAutomaticTrafficAllowed`), and what it began over a VPN ends with the VPN (`whenTrafficPastTunnelEnds`): the
  pings of a new server or a changed address, a diagnostics run, and a download, which gets no further route, ping or relay
  (`DownloadRoutes`). Downloads that a server carries past the switch ping up to eight for themselves, by the schedule too
  (`docs/map/data.md`, *Downloads through a server past the Windows kill switch*). A session that lost its link
  counts there as none, but for the direct try, which goes into the tunnel (`windowsTrafficPastTunnelAllowed`).
- `openRelay(link)` opens a loopback SOCKS5 listener whose connections leave through that one link, with a
  login of its own: a download through a chosen server, with a tunnel up or not. While the Windows kill switch is on and
  kept and there is no session, the core has the service open it. It is no session: no
  consent, no TUN, no status, and it runs beside a connection, a proxy-mode session or none. The answer is a
  `ServerRelay` whose `address` is `socks5://user:password@127.0.0.1:port`, login inside, so the data layer
  reads it with `ProxyAddress.parse` and never logs it. The core closes an unused relay after
  `ServerRelay.idle` and says nothing when it does: a caller that keeps one reopens after less than that and
  on a refused connection. A core without relays, or one that refuses the link, is `RelaysNotInBuild` or
  `RelayRefused`; with an engine pinned the link is carried on it alone, as for `measurePings`. The plugin's
  `proxyCredentials` and its `proxyPort` are a proxy-mode session's and have nothing to do with it.
- Every `connect()` takes `notification: VpnNotificationTexts`, built from slang's `notification.*`
  keys (`notificationTexts`, `lib/core/l10n/notification_texts.dart`) in the language slang holds
  then. A change of language while a tunnel runs goes through `updateNotification(texts:)`.
  Android normally uses the title for the notification and the VPN session. Under a launcher disguise
  the notification takes the live state as its title immediately (NM103), with `VPN` standing in
  before the first words arrive. The proxy keeps its mode and address. Android takes the session
  name when it opens a tunnel. Changing the server, engine or rules can reuse the same interface,
  which keeps its name. The next tunnel Android opens takes `VPN` under a disguise (NM105) or
  the usual title once the disguise is off. Disconnect followed by Connect always opens a new tunnel.
- `connect()` does not ask for the notification permission. The plugin only raises Android's prompt
  (`requestNotificationPermission` answers before the user has) and cannot say whether it is granted or open
  the page that changes it, so the app's own channel `io.github.glitchvpn/notifications` (`MainActivity`,
  `SystemConsents` in `lib/data/vpn/system_consents.dart`) answers `areAllowed`, `permissionIsAsked` (Android
  13 and later) and `openSettings`. The prompt follows the rationale screen's Continue
  (`docs/map/app-ui.md`, *The permission screens*).
- `GlitchVpnCore.registerSystemStartHandler(onVpnSystemStart)` runs at every launch once `initialize()`
  has answered (`lib/main.dart`). Android calls the handler when it starts the tunnel with no app
  session — always-on, a restart after the process died, boot, or a replaced package — on the running
  UI's container when the isolate has one (`adoptUiContainer`, so the home shows the connection and the
  database opens once), and on a container of its own in a fresh isolate when no UI is up. A Disconnect that
  reaches that isolate during the start runs on the same container (`withSystemStartContainer`): an isolate never
  opens the database twice, since a write that waits for its other connection blocks the thread that would let go,
  the service's with it.
  Always-on and a sticky restart connect. Boot and a replaced package connect when Connect on launch is on.
  Android normally restarts the service about a second after its process dies with a tunnel or proxy up. On Android
  13 and earlier a background process started first for the tile can cost the service its restart (`Stopping service
  due to app idle`). Android 8 to 10 have no fallback. From Android 11 the plugin asks again only in the next process,
  within a minute, with exit history confirming the session owner's death in this boot. Opening the app then can
  recover the session even with Connect on launch off. Disconnect, force stop, update and reboot end that request.
  A restart Android itself delivers later than that minute opens nothing either; below Android 11 only a reboot tells it is late.
  No process means no recovery or redraw. With Autostart off, MIUI can block the process entirely. Android 12 and
  later can refuse a background start, particularly for a proxy without VPN consent. A refusal before the handler
  runs leaves no automatic-start record. Open the app to check the connection and reconnect if needed.
  A restarted session must stay connected for 60 s before another restart is allowed.
  It never takes the VPN from another app: with any VPN network up `connect()` throws `ANOTHER_VPN_ACTIVE`.
  None of them connects with no saved server, over a tunnel
  already up, or — for boot, update and Connect on launch — after the user disconnected in this process
  (`disconnectedByHand`, process memory in `packages/hand_disconnect`; a new activity in the same process
  still sees it, and a new process starts clear). Windows' launch at sign-in also connects nothing where the VPN
  would need the administrator (`connectNeedsAdministrator`): no installed service and the app not elevated. Start
  automatically gates the plugin's receivers, not this decision; every start applies the stored switch
  again (`lib/app/start_with_system.dart`). Connect on launch runs when the interface starts (`lib/app/ui_launch.dart`),
  once per launch: a new activity starts a new engine, so `main` runs again and that is the launch.
  A process started with `--glitch-admin-elevated` (`elevatedConnectArgument`) connects on that
  same launch whatever Connect on launch says. It is the connect the person pressed, so it writes
  no automatic-start record, and a disconnect in this process does not decline it. No saved server,
  a tunnel already up, or a core that did not start still declines it.
  A process started with `--after-update` (`afterUpdateArgument`) is the app the installer brought
  back. It connects once on that launch when a session is on record from before
  (`readConnectedServerIds`), whatever Connect on launch says, and writes no automatic-start record.
  The record is read before `ActiveConnection` clears it, which it does when no tunnel is behind it.
  With no record the launch only starts: a disconnect by hand leaves none, so nothing connects,
  Connect on launch included. Connect on launch being on while a session is on record is still that
  one connect. No saved server, a tunnel already up, or a core that did not start declines it, as
  for the elevated launch.
  The quick settings tile and the launcher's shortcut connect through a system start of their own (`quickAction`),
  never declined by Connect on launch or a disconnect by hand (`docs/map/platform.md`, *The quick settings tile*);
  their record reads «tile or shortcut».
  Returning with no engine running declines the start (`lib/app/system_start.dart`).
  A start the core accepts is recorded from its first settled status: connected, cancelled, or failed
  with the refusal kind. Every system start writes one record of why it connected or declined, except a
  headless one that fails after the app was opened over it: the plugin ends its isolate with the start, and
  the start may leave no record (#885). A UI launch writes one
  when Connect on launch is on. The elevated process and the launch the installer brings back
  write none. The last 20 are kept and
  shown in Logs at every level
  (`docs/map/data.md`, schema 49). A failed connect is recorded by its failure's kind only.
  The notification's Disconnect, a revoke and another VPN taking the tunnel are
  `onNotificationDisconnect` (`lib/app/notification_disconnect.dart`), a top-level entry the plugin
  stores and runs when no isolate is up, and that the UI and a system start both register. It is told
  which (`VpnDisconnectSource`). The notification's Disconnect and a revoke are the user's own stop,
  the same as Home. Another VPN taking the tunnel ends the session without that record, and the toast
  waits until the interface is open (`docs/map/app-ui.md`, *The permission screens*).
- `connect()` refuses with a `PlatformException` code: `REPLACE_CANCELLED` (a disconnect ended a replace,
  which `VpnService` returns as `Err(StartCancelled())` with `toldByStatus` true, and Home ends
  the start's record), `BUSY`, `ENGINE_NOT_IN_BUILD`,
  `UNSUPPORTED_STRATEGY`, `UNSUPPORTED_DOMAIN_STRATEGY`, `RELATIVE_GEO_PATH`,
  `ELEVATION_REQUIRED`, `SERVICE_NOT_RUNNING`, `PREPARE_TUNNEL_FAILED`, then Android's own (`DENIED`,
  `CONSENT_CLOSED_AT_ONCE`) and the engine start codes. The service maps `DENIED`,
  `CONSENT_CLOSED_AT_ONCE`, `ELEVATION_REQUIRED`, `SERVICE_NOT_RUNNING`, `ANOTHER_VPN_ACTIVE` (a restart that
  found another VPN, `AnotherVpnActive`) and the engine start codes, and the rest read as `CoreRefusedStart`; `BUSY` alone, which sets no status, is a `TunnelSetupFailed`.
  Any code with the message `service stopped` is `ServiceNotRunning` too: the service went away during the start.
  `DENIED` is the user cancelling the consent. `CONSENT_CLOSED_AT_ONCE` is Android closing it before
  drawing it, which is another app set as always-on. Both are Home's to say after a connect
  (`docs/map/app-ui.md`, *The permission screens*). `ELEVATION_REQUIRED` is
  the administrator prompt declined. A status reason that starts with `admin rights are required`
  is the same refusal. The standing failure takes every refusal that sets a status from it, so
  `connectFailureReporter` leaves out a thrown failure whose `toldByStatus` is true
  (`AdministratorRightsNeeded`, `EngineStartFailed`, `AnotherVpnActive`, `CoreRefusedStart`) and the person reads one message,
  for a connect from the tray or at launch as well.
- `VpnService.setInspector(on:)` wraps `setConnectionInspector`, which is opt-in, drives the Routing
  Inspector alone: it is on only while a recording the person started runs (`InspectorRecording`,
  `docs/map/app-ui.md`, *connection_info*), five minutes (a timer, and the wall clock after sleep), and neither the app's hiding nor a
  disconnect turns it off, and the app quitting does. It sends nothing before `initialize()` has
  succeeded: the plugin initialises itself when asked first, registering its callbacks a second time.
- `VpnService.setLogLevel(LogLevelChoice)` wraps `setLogsVerbosity(level)`: `-1` off (the default),
  `0` errors, `1` info and warnings, `2` all — the OFF / ERRORS / INFO / DEBUG control. The level is
  held in memory and is Off at every launch: the first `initialize()` that succeeds sends verbosity `-1`
  and the inspector off, since the core keeps both as globals across an isolate restart and the Windows
  service keeps them for its next client. That first `initialize()` also sets the plugin's ring to
  `VpnService.logCapacity` (2000) lines through `configureLogging(maxLogLines:)`. The plugin's file
  logging (`configureLogging(toFile:)`) is never turned on, so a log never reaches a file.
- A status `error` with a reason, `service stopped` aside, is an engine refusal or a session the core ended: `VpnService.onEngineRefused` reads its kind from
  the reason (`engineRefusalKindOf`) and carries the reason redacted with the hosts and proxy names of
  the last connect. A
  start the core accepts and then refuses throws nothing: the reason arrives on the status stream
  alone, and Home says it by its kind (*Why there is no VPN*); the shell logs the kind only. Where the engine was
  chosen by hand and only the other one carries the server, the refusal names the engine (`pinRefusing`), and the words
  are «Not supported in Xray». A process that did not make the start
  lacks that start's servers and verdicts, though the choice itself is stored, and names none. A toast that says why there is
  no session goes once one is connected (`ConnectFailure.endsOnceConnected`, `dismissEndedConnectFailures`).
- `VpnConnEvent` carries the source address and is not scrubbed by the core. Screens draw `VpnLog` and
  `VpnConnEvent` as they are; Share and Copy JSON take only `SharedLogLine` and `SharedConnection`,
  which `RecordRedactor` (`record_redaction.dart`) makes, bar the `ReceivedLogLine` of a report a TV sent, which is that TV's own redaction read back, its constructor spelling out each unsafe character of the received text so no instance holds a raw one: the source is dropped, a stored server's
  hosts and a subscription's host are `<server>`, IP literals, URL userinfo, paths and queries, UUIDs, keys and
  tokens are removed, the account's name in a Windows path is `<user>`, share links are dropped whole, the app behind a connection is masked unless the caller passes
  `hideAppNames: false` (Share's switch; every other redaction stays whatever it is), and an
  outbound goes out as a tag of the core's own, else as a placeholder, never the name of a server or
  group. The destination host and the rule stay. mihomo names a proxy by its link's `#remark`, and
  two sets of names follow from it, never one. `mihomoPoolNames` is the last connect's own pool as the
  core's `ProxyNames` names it (a reserved name such as `DIRECT` is renamed `DIRECT (2)`, a repeat gets
  a counter): `VpnService.sessionPoolNames` is that set, `routeOutcomeOf` reads it as the pool (applied
  to mihomo's events alone), and nothing stored beyond the live pool can steer a verdict.
  `mihomoProxyNames` is every name a stored link's proxy may carry, in every spelling:
  `VpnService.recordRedactor` cuts it from text. A vmess JSON link has no `#`: its `ps` names the
  proxy, as the core reads it. A remark that does not decode is used as written, and naming never
  throws. A server's hosts are its address and what else its link names it by
  (`serverTransportNames`): the transport's Host and authority, the TLS server name, the certificate
  names to check, the name an ECH record is asked for, the hosts of an XHTTP download server, a TUIC
  link's `ip`, a Shadowsocks plugin's `host` or `obfs-host` and every endpoint in a mieru, WireGuard or
  AmneziaWG config. Each is masked in every spelling (as written, in punycode, percent-encoded).
  A transport hint with no address or name under a public suffix (`tcp`, `com`) masks nothing. The parts of a path or a gRPC service name are
  masked in a path or in xray's gRPC field alone, since as words they stand all over a log.
  A REALITY link's server name is left readable while it is a site the server borrows: a masked host is
  masked wherever it stands, so the user's own connections to that site would be hidden with it. It is
  masked where it shares its registrable domain with the server's address or another of its hosts, and
  where an XHTTP download server with REALITY has no host, since xray then writes that name as the host.
  The names in the certificate a server showed, which Go's `x509` errors quote and no link holds, are
  masked by the error's wording. What leaves the store or the session stays masked while the process
  lives, as its lines may still be in the log: the latest 10000 names of each kind
  (`DepartedServerNames`), the session's kept apart from the store's.
  The masked set and the hosts cover every stored server and the hosts of every stored
  subscription, told by `vpnStoredRecordsProvider` through `rememberStored`, and the last connect's
  servers, so a relaunch over a live tunnel hides the same. The stored side watches the hosts, names
  and links from the shared config state and the subscription hosts. The redactor keeps its patterns
  until the effective hosts or names change. `routeOutcomeOf` reads an outbound in
  xray's and mihomo's spellings and turns `rt-`/`rb-`/`rg-`/`rc-` tags back into the ids
  `resolveRoutes` made.
- `getCoreVersions()` never throws: a field of `CoreVersions` (`xrayCore`, `mihomo`) is
  null for an engine not in the build or one with no version stamped, and a failed read is all null.
  `VpnService.coreVersions()` reads it only after `initialize()` has succeeded, since a read before that
  makes the plugin initialise itself and register its callbacks again; before that it answers all null.
  `coreVersionsProvider` waits for `vpnInitializationProvider`, so the About tab draws dashes for a core
  that did not start.

### A reconnect is one replace

A session that takes a running one's place is one `VpnService.connect(replace: true)`, never a `disconnect()`
and a connect. The plugin changes the engine session under the standing tunnel when it can. If the interface must
change, it holds traffic from the old session's stop to the new one's start and reports `connecting` (its wiki,
*Replacing a session*). All of them go
through `_replaceSession` in `HomeController`: a pick of another server or Auto over a session that is up or being
started, a change of mode (`reconnect()`), and a change the running
session has not taken (`reconnectForChange()`, below). Anything new that reconnects goes the same way. Each reads the chosen connection mode as it starts, so a session replaced after the mode
changed comes up in the new one.

**The app reconnects by itself for every change a session has not taken** (the person, 2026-12-24): no notice, nothing to
press. One owner decides, `HeldRoutingChange` (`features/settings/application/held_routing_change.dart`), attached for as long as
the shell stands. It watches the store, not the screens, so a write of any screen, of a subscription's update or of an
import counts and no screen announces its own. It compares the `routingDigest` on the session's record with the one a connect
would take now, and asks `routingReconnectProvider` where they differ, or where a list the session is without has another file. What
nobody asked for never costs a geo rule in force (*The geo databases are ours, not the core's*).
- In the digest: the rule groups in force with their DNS and targets, the routing mode, Advanced, the DNS choice, FakeIp, the
  engine, the fingerprint (the provider's own before the global one), Disable IPv6, Disable UDP, the ping address, a balancer's
  strategies where the session has more than one server, a proxy's port and login, and the links of the user's own servers it
  carries or routes to. A new thing a connect reads goes in too. What the session does not use is left out: the other engine's DNS
  and strategy, process rules on Android, app rules outside an Android tunnel and those its list of apps leaves without effect, a proxy's settings in a
  tunnel. That list is taken as if every app in it were installed, which a check does not ask. Not in it either: a provider's links and the
  members of an Auto. An update moves those with nobody asking, and the session goes on with the links it has. The mode has the
  path above, since it can need the consent's question.
- When: `changesRest` (2 s) after the last write, so several changes cost one reconnect and one taken back costs none. Not
  while the hand is at work in a container over the shell (the ticks of split tunnelling, a rule's form, the proxy's panel, an
  address typed on the television) or in a choice the television opens in place: it waits for that to close, or for
  `changeHeldAtMost` (25 s) with no touch and no key, so a change is in force within half a minute of the last touch and a login
  never reads «on» for longer over a listener without one. A geo file that arrives waits the same. On a phone, a tablet or a television leaving the app or the
  screen going off takes the change up at once, since the system may stop the app's timers. On the desktop another window in front is not leaving,
  and going there and back does not lengthen the wait. The digest is on the record, so a change the app closed over is taken up when it is opened.
  While a start or a stop is under way or service recovery runs, it waits for that, and for a file of the session that is
  coming, `changeHeldAtMost` at the longest.
- Without the change in place (a proxy on either side, Disable IPv6, Android's list of apps), the plugin stops one session and
  starts the next in one call. Android keeps the old interface until the new one stands and the Windows service holds the traffic
  between them. Under a proxy, programs find the port closed for that moment.
- A new session that does not come up: refused in place, the core goes back to the old one; refused before the core, a running
  tunnel goes on. After a stop it ends as a failed connect does, with its words, and nothing is started again. A proxy ends on
  any refusal: its port or its login may be the change, and the settings must not read «login on» over a listener that asks for none.
- The person is told once. A change that left the old session running is on the record by its digest (`SessionRouting.refused`), so
  no process tries it again by itself until what is stored has been anything else, for a moment too (the person took the change back
  and made it again), or a new session starts. A failure that passes (the links could not be checked, the store not read or not
  written) is tried once more by itself, `changesRest` later, with nobody told of the first. It is not on the record, so the
  next launch tries again. With no network (`deviceOfflineProvider`) nothing is asked at all: the change waits and is taken up
  once there is one. An attempt the network went away during costs none, so each arrival brings one more and nothing else does. Where the core has not said which
  session runs, none is on record; the refusal waits with the one it may go back to (`ActiveConnection.changeRefused`), so a late
  answer brings no second try.
- `HeldRoutingChange`'s state, `ChangeStanding`, is the one answer to whether what the settings show is in force: `pending` while
  the app is about to take a change up, `refused` where it did not come up or the session runs in another mode than the chosen one.
  A screen that marks this reads it there. No screen does: the toast of a change that failed over a session that goes on says it,
  and its button leads to the rule, or to the engine's or the mode's section, and to Routing where the cause is not known. The
  core's own refusal of a change (`SwitchFailed`) names no rule.
- It asks no question: a VPN chosen without the consent is `VpnConsentMissing`, told, and the proxy goes on.

**Geo files a session went without** are first taken up in place (`reconnectForGeoFiles`, reached
through `geoFilesReconnectProvider`). A session that starts while a rule in force waits for its file keeps
`SessionRouting.awaited` on record, and `HeldRoutingChange` asks for it once nothing waits any more. What this path cannot do is left
to the whole reconnect above.
- It never costs the session. The core is asked to change the one session `VpnService.sessionMark` named when the attempt
  began (`inPlaceOf`), under its standing tunnel or not at all; a refusal or a throw before the core leaves everything as it
  was, and `_endFailedStart` is not on its way. It asks for no administrator rights. Only the core's `SWAP_FAILED` is told.
- It changes nothing but the rules. The new session must be the old one with more of the same rules
  (`AwaitedGeoFiles.isWidenedBy`): the same routing as written, the same links, strategies, probe address and route targets, the
  same engine, and every geo and `route` rule that ran. The link is looked at
  and the store read again once the record below is stored, last before the core, and read over when a write lands during that,
  so a loss or a write made meanwhile ends the attempt and puts the record back.
- It is asked of the core once. The record is stored without `awaited` (`SessionRouting.spent`) before the core hears of it, so
  no answer, a relaunch among them, brings a second attempt. An unanswered one keeps the old record, whose servers are the
  same, and a late «switched» puts the new one in its place. An attempt given up before that because the link went, a start
  or a stop took over or the store changed is made again when that is over, but one session never has more than
  `HeldRoutingChange.attemptsPerChange` of them. Every other refusal is the last: a passing reason is one that something from
  outside ends, never one the next attempt would meet again.
- A pick, a Reconnect, a change of mode or a Disconnect takes it over like any start. A status that ends the session during it
  is the session's own end (`dropped`), since this replace takes no tunnel down.
- It is for the session on record, whoever started it: the app, the tile or a system start, also after the app was opened
  again. The core's mark tells (`ActiveConnection.recordedSessionMark`), never the servers it reports, since two links can share
  an endpoint. The mark goes into the record (`connected_server_ids`, `mark`) once the core has told it, while the session waits
  for files, and again after each change this app made; a start with no interface waits for it before it ends
  (`markRecorded`). A record without the running session's mark, a proxy and a core that names no session within
  `sessionMarkWait` get the whole reconnect instead.

`HomeShell` listens to the chosen mode and decides as it changes (`modeStartsSession`): with nothing running or being
started, or with the session already in that mode and no start pending, the mode is only saved; otherwise it
reconnects. While service recovery waits, the mode is only saved and the resume reads it; once the resume's start is
under way, it reconnects as over any other start. A declined question leaves the new mode saved and the old session
running, so the next pick or change of mode asks again.

A replacement with a proxy on either side has no standing tunnel to change under: the plugin stops the running
session and starts the new one inside the same call, so there is no `SWAP_*` answer, and a start that fails after
that stop ends both. This covers another server for a running proxy as well as a change of mode. When changing from
a VPN to a proxy, Android keeps the old interface through startup and closes it once the proxy runs. It refuses
that change, with nothing stopped, if Android requires the VPN for always-on. Windows releases the service's
temporary hold before starting the in-process engine. With a proxy running, the system routes traffic that does not
use the proxy. When going the other way, the device has no tunnel until the new VPN comes up.

- The old session runs while its server changes, so `connectionPhase` reads `switching` from the pick until the
  plugin answers, including a change the plugin reports on its own (`VpnStatusUpdate.switching`) and a fallback
  the plugin makes by a stop and a start (status `connecting` while the start still replaces). Home's status line
  and the button wait `switchQuiet` (0.4s) in `SwitchChrome` before they say Switching, and keep the word that
  long after a successful change. A fallback says it at once and the look draws Connecting, because the tunnel is
  already down. A refused or cancelled change clears Switching at once. A press on Switching disconnects.
  A stop under way (`SessionStart.stop`) is `PendingStart.ending` for an established session, which reads
  Disconnecting while its tunnel can still stand, and `PendingStart.cancelled` for a start still connecting, which
  reads Not connected. A Connect pressed then is `PendingStart.afterStop`, reads Connecting, waits for the terminal
  stop report and connects once, on Home, the tray and the tile. A press more takes it back to what the stop read. A stop that failed and left the
  session up answers it, and the choice goes back to that session's. A start that waits ends when nothing is left of
  the choice it was asked for (`HomeController._endWaitingStart`): the choice falls back to Auto, the start does not.
  The disconnect by hand is remembered from the press on and only a start that reaches the core clears it, so Connect on
  launch does not undo it after a start that ended waiting.
  The tray names the session being ended until it has stopped (`endingConnectionProvider`), whatever is picked meanwhile.
- The plugin reports `SWAP_FAILED` after confirming that the previous session runs. The record and the stored choice
  return to that session, even if another pick was superseded, and `connectFailure.couldNotSwitch` names it when
  its recorded choice is available. A failed restoration (`SWAP_RESTORE_FAILED`) or an Android interface that
  changed during the switch (`SWAP_INTERFACE_CHANGED`) ends the session, clears its record and reports the reason
  through status. `ReplaceRefused` restores the
  same choice silently if the write succeeds. A refused write is reported as a choice that could
  not be saved.
- When the outcome is unconfirmed (`SWAP_UNANSWERED`), the selected choice stands. `ActiveConnection` clears the
  provisional record and guards both pools while the tunnel is up. A later report can name the current server
  without assigning it a saved row. A late result with the same request ID recovers the matching saved record
  while the app still holds the ticket, including during preparation of a newer pick. While the newer pick clears
  the stored record, that confirmation updates the running session in memory. The app writes it back if the newer
  pick cannot proceed and that session still runs. A late restoration returns the choice to the running session
  if the failed request's choice still stands and no start is pending. Picking the requested server again retries
  the switch. A superseded request follows the same record path silently.
- A successful switch invalidates the old exit address, counters and server report. When a snapshot recovers the
  outcome, the app keeps the new reports replayed before it. A confirmed restoration keeps the previous counters
  and addresses. Country learning waits for the switch to settle before applying an echo that arrives during it
  and uses the link the confirmed replacement carried, including a new config for the same saved row.
- `confirmStart` is asked right before the core. A start waits there for the one already in the core, then goes on
  only if it still stands: of the picks made while a session stops only the last starts after it, and a disconnect,
  which ends both sessions, finds no start waiting behind it.
- A session that a disconnect is ending is not one to replace, though the core still reports it up: a pick is only
  stored, and a pick or a Reconnect over a Connect that waits for the stop waits with it and starts fresh, once.
- `ActiveConnection.handedOver` names the old session until `confirmStart` has let the new one through
  (`started`); from the preparation on the new session's servers are kept from a delete too (`preparing`).
  While the core answers, `carriedBeforeStart` keeps the running session's pool and pick available to the
  connected row. Both sets of servers are kept from a delete. A fresh start stores the handed-over ids before
  asking the core. During a pending replacement the stored record is empty until the outcome is confirmed, so
  a restart cannot use the wrong saved row to identify a replayed endpoint. If that clear fails, the app leaves the
  previous session running and reports the storage failure before submitting any replacement.
- Two kinds of failed replace. `ConnectFailure.keepsRunningSession` marks those the running session outlives: the plugin's
  refusal before it begins (`ReplaceRefused`), a switch that fell back to the previous session (`SwitchFailed`), a
  record that could not be saved, Android always-on refusing a proxy (`AlwaysOnRequiresTunnel`), the Windows
  traffic block refusing one (`KillSwitchBlocksProxy`), a VPN with no consent (`VpnConsentMissing`) and a rule
  no engine takes (`RuleUnbuildable`). The running
  session's record, its kind and the stored choice stand again, whichever of them answered; every one but
  `ReplaceRefused` is told once, and that one too where the replace was for a changed setting. Any other ends a pick as a connect
  that fails, and where the app refused it before the core was asked, the controller stops the old session.
- While a tunnel and a proxy take each other's place, or a session of unknown kind is replaced,
  `ActiveConnection.heldSession` is unknown and `proxy` null, so nothing calls the device's traffic tunnelled until the
  answer names the session that runs. The words for the session keep the old one's mode (`replacedMode`) until the
  plugin reports its stop.
- `confirmStart` can wait seconds for the start before it, so the Windows traffic block is read once more after it. A
  proxy refused there gives the running session its record back.
- A proxy that Android reattached to with no session on record names no choice, so a refused pick returns to the one
  from before the picks (`_choiceBeforeReplace`).
- A refusal before the handover leaves alone the record of an earlier start still in the core, and the choice follows
  that start's answer. A replacement cancelled while it clears the stored record writes the running session's back.
- `REPLACE_CANCELLED` ends the start's record. This also covers a disconnect initiated by the plugin when the
  notification's handler runs out of time.
- With nothing running, `replace` is a plain connect. Connect, the system's starts and `ServiceResume` pass no
  replace: a session that is up after all keeps running. On Android it can be another isolate's, the interface's or a
  headless start's, over the same store, so `confirmStart` gives the start up before it writes its own record over that
  session's, and one that fails earlier clears no record. It does the same for a system start that a disconnect has
  cancelled (`systemStartStands`): the disconnect stays remembered, and the record is that of whatever runs by then. A session that comes up after that look is the plugin's `BUSY`.
- What waits for a session's end sees none here: the rows kept for the old session (`pendingRemoval`) are swept
  once the new one is connected, bar what that one carries.

### Engines are not interchangeable

`availableEngines()` reports what the loaded binary links; never assume an engine exists. A solo
build ships mihomo alone.

| Capability | xray | mihomo |
|---|---|---|
| Routing rules (`VpnRouting`) | yes | yes |
| DNS config (`VpnDns`) | yes | yes |
| `VpnDns.hosts` / `directServers` | yes | `hosts` ignores prefixed keys |
| `domainStrategy` | `domainStrategiesFor(engine)` | **no equivalent** |
| `process:` matcher | desktop only | Windows and Linux; **not Android**, where the core does not match a flow by its app |
| Proxy mode (`proxyPort`) | yes | yes |
| Balancer strategies | `balancerStrategiesFor(engine)` | the same |
| uTLS fingerprints | `fingerprintsFor(engine)` | the same |
| `mux` / `xudp` | VLESS and VMess only | no |

Each engine keeps its own strategy for its Autos: xray's (`app_settings.balancer_strategy`) and mihomo's (`mihomo_balancer_strategy`). The settings
list `balancerStrategyChoices(engine)`, one row per engine in `strategyEnginesShown(engineMode)`: both
under Auto, the pinned engine's alone. `connect()` takes both and runs the one of the engine it
starts. An Auto row shows the best ping of the servers its choice hands over.
A provider's details offer the fingerprints of the engine that can take its Auto pool
(`autoPoolEngine`).

Validate `balancerStrategy`, `fingerprint` and `domainStrategy` against the engine's list before
passing them: `connect()` emits `VpnStatus.error` instead of connecting when one does not match.
`lib/data/vpn/engine_support.dart` holds the per-engine lists the app reads.

### Choosing an engine

The core decides what each engine carries through
`GlitchVpnCore.checkLinks` (`LinkCheckResult`: per-engine `carried` for a single outbound and
`laterHop` for a hop after the first in a chain), and the app keeps no second copy of those rules.
On xray a chain's first hop counts only when both are true (`engineCarriesFirstHop`): a hop xray
would dial alone but not chain is left out. mihomo's first hop stays `carried`.
The core refuses a raw `[Interface]` config that shares a pool, so `connectPoolFor` hands a pasted one
over as an `awg://` link. A pool that xray carries runs with `leastping`; one that needs mihomo runs
with `url-test`, mihomo's least-ping, since it has no `leastping`. Only engines from
`availableEngines()` are candidates once the build reports them. The balancer
hands its pool to one `connect()`, links newline-separated. A balancing pool is at most 50 servers
(`autoPoolSize` in `lib/data/repositories/active_connection.dart`, the one place that number is written).

`LinkVerdictCache` (`lib/data/vpn/link_verdicts.dart`, held by `VpnService`) batches uncached links per
fingerprint, caches verdicts in memory by `(link, fingerprint)` for the life of the process, shares
in-flight checks across overlapping callers, and never caches a failure. `effectiveFingerprintFor`
passes a session fingerprint only to engines whose `fingerprintsFor(engine)` lists it, checking other
engines under the link's own fingerprint (`''`), matching what `connect()` sends.
`linkVerdictsProvider` (`lib/data/data_providers.dart`) supplies verdicts for stored groups and active
fingerprints to the picker, provider details and routing screens; until the core has answered for a
link, `LinkVerdicts` answers null and nothing marks the link left out or not carried. A connect waits
for the pool's verdicts under its session fingerprint and the route targets' verdicts under `''`.
Named route targets keep their own fingerprints. `HomeController` waits for all candidate links'
verdicts before narrowing any Auto pool, including on a stored start. A failed check returns `LinkCheckFailed` through the connect error
path. Diagnostics checks each relay's link under its own fingerprint and reports a failed check
as a server error.

Before connecting to an Auto that leaves servers out, even on a short list split between engines,
Home checks whether ten servers (all on a shorter list) answered in the last six hours. Only
servers an available engine can carry count, limited to the pinned engine if set. If too few
answered, Home stops an open ping, counts again and pings the choice, recent answers first and the
rest shuffled. After a Disconnect with the link down it shuffles and asks the whole choice regardless
of age on each start until a server answers. An automatic change skips this step.
Home stops at 50 answers, at two seconds if any answered, at the first answer thereafter or at six
seconds. Cancellation has its own grace. Auto shows the results only once stored. With no
answer it writes nothing. Even on error the start reads the choice, servers and rules again,
unless another start or a Disconnect took over.

While the app watches a connected Auto, ten seconds of lost link with a network start a check of
the choice's stored servers outside the recorded session, even if the list has shrunk below 50.
It yields to a running ping and waits up to 30 seconds for an answer. With a reply and the link
still down, Home asks for a replacement that keeps the running routing groups and geo rules.
The same routing digest can cover different subscription servers, so this is a pool change even
when the digest matches. A recovered link, another start, a different choice or a lost network
ends the attempt. A continuing outage, including one on the replacement, waits five minutes
before trying again. A restored network or link or a new choice resets that wait.

Every Auto, a provider's, Favourites', a group's and across providers, takes its pool from `poolHandedOver`
(`lib/data/repositories/active_connection.dart`) by one rule:

1. Take the best 50: the best last ping first, then unmeasured, then failed, ties in the store's
   order (`serversByPing`). Where the cap cuts the list, take up to ten recent answers first, fastest
   first across all providers. Recent means within six hours of the latest answer in the list. After
   link loss, the start that found a reply reserves those places for that run, since even a fast
   answer from minutes ago can belong to the silent pool. If an engine carries all 50, it is
   chosen by `sessionEngine`: the one that also carries what the rules name, xray when both do.
2. Otherwise the engine is the one that carries the most, counted over the whole list, before the 50, xray on a
   tie. When only the other engine has recent answers, it wins with ten of them, or one if this
   start just checked the list. After link loss only replies to the new check count for this choice.
   The other engine also wins with more than twice as many servers whose ping is not known to have
   failed. Then the best 50 that the chosen engine carries go to it.
3. Nothing measured decides more than that: no latency, no plain majority of the answering, which a few random
   timeouts in lists of like size would turn over at each refresh, and a session with it.

A server no engine here carries is left out before the first step. So the pool carries no engine beside it: where
the second step chose one, a server the other refuses is in the pool, and `sessionEngine` can only settle on
the same.

A pinned engine keeps the best 50 of what it carries. Before Auto has all verdicts it caps the whole list, and
unanswered links stay eligible on a pinned engine. An empty pool reports the protocols and available
engines, or names the pinned engine when another engine could carry a link. A pinned server goes to
the core for its own verdict.

The connect hands over the kept servers in that same order and records their ids in it:
after a connect and after each reset of the connections, a new connection waits for the engine's first answer about the
pool, three seconds at most from the start of the checks on mihomo and one on xray. Past that mihomo sends it to the
first server, and xray goes by the last round that found a server, to the first one where none has. A list never
measured keeps the store's order.
When the cap drops servers, it recomputes the provider list and fingerprint from the providers that
remain. The connect, routing previews and Auto summaries share this calculation. A refreshed subscription informs the next connect, and the running
session still uses the ids recorded at its own start.
A pool of several providers passes a fingerprint only when every provider names the same, and reads
only the groups that apply to every provider of the pool (*Both rule sets always reach the engine*).

The engine the user pins is stored without validation: what the binary links is a runtime answer,
so a choice that is unavailable now is shown as such rather than refused. `auto` is always offered.

### The core's probes go to the user's ping address

The core's liveness probe through the current exit, a balancer's health check (on xray the core's own rounds, once a
minute and at once after a reset; mihomo's `url-test` group, every server of a pool at once) and every ping
(`measurePings`) request one address: the user's «Ping address»
(`AppPreferences.probeAddress`, Settings › Connection, Advanced), by default Google's
`https://www.google.com/generate_204`, the first of the diagnostics' check addresses
(`defaultProbeAddress`). `VpnService.connect` passes `probeUrl` on every connect, so the core's own
`gstatic.com` default is never used; every `measurePings` caller passes it too, and the diagnostics run
keeps measuring through its own list's first address. The core takes it in `internal/core/xray.go`,
`engine_mihomo.go` (liveness and balancer) and `internal/pinger/pinger.go`; it ignores an address that is
not http or https, and the app validates with `isValidCheckAddress` first.

The liveness probe decides a lost link by the tunnel's own traffic first (core v0.2.37): bytes the main
exit answers with prove the link alive and send no probe; a flow that sent and heard nothing back for the
silence window is probed at once; an idle tunnel is probed on the idle interval; two failed probes call
the link down, which `VpnStats.linkUp` reports and `linkLostProvider` reads. The probe's own bytes, and
traffic routed direct, blocked or to another server, count for nothing. Every timing is an `EngineStart`
option with the core's default, carried by the plugin's `connect()`: `livenessProbeTimeoutSec` 8,
`livenessQuickIntervalSec` 2, `livenessIntervalSec` 30 (the idle interval), `livenessSilenceSec` 3,
`livenessStallSec` 3. The app passes none of them, so the defaults stand. The core's CLAUDE.md, «Liveness»,
holds the rates per state.

A link that reads down is the core's to bring back (core v0.2.43, B-0678): it resets the engine's server
connections at once, then after 10 s, 30 s and 60 s, then on the idle interval, and the schedule clears only
once the link has stayed up for 60 s. On xray the reset closes the sockets its managed dialer holds; on
mihomo it parses the session's config again, closes the old proxies and the flows whose outbound is a
server, and applies it without touching the TUN, so direct and LAN traffic stays up. Either way the gRPC,
HTTP/2 and QUIC transports redial on the network the device has now; a socket that died silently on a
network that went away would otherwise be noticed only by TCP, minutes later. On Android the plugin's
service also follows the network beneath the tunnel while it holds one (plugin v0.2.45): the best network
that is not a VPN, since from Android 9 the default-network callback hands a VPN app its own VPN. It names
that network as the VPN's underlying one on every change, and about 1 s after it becomes a different
network it calls the same reset through JNI; a gRPC connection left on mobile data when Wi-Fi returns
would otherwise stay silent until the liveness reset. Each reset writes one Info line to the log with its reason —
the network beneath changed, or the link read down and when the next one runs — and each settled change of that
network one naming its transport (Wi-Fi, mobile data, Ethernet), also when a server switch cancels the reset
(core v0.2.44, plugin v0.2.48, B-0682); Android's network id and a reset deferred or cancelled are Debug, and no
SSID, address or operator is named. The app adds nothing to either; Home says «Reconnecting» while the link reads
down (`linkLostProvider`).

On Windows the tunnel's own watch asks the session for the same reset, on both engines, when the default interface is
another one, is back after there was none, or has lost the address its sockets leave from, an IPv6 one only once a
server was dialed over IPv6. The first report, a new MTU, the daily change of temporary IPv6 addresses and a second
address that comes and goes reset nothing. A move during a start or a change of the session resets the session that
comes of it, once it ends; one reported as the tunnel closes resets none.

### IPv6 through an exit without it

When the session's exit has no IPv6, the TUN stack (sing-tun, and tun2socks in the core's other build) refuses an IPv6 connection
before its handshake, with a reset, so an app falls back to IPv4 at once instead of meeting a connection
that opens and closes. Through an exit that carries IPv6 nothing is refused, so IPv6-only sites work.
The exit echo decides it, per exit:
- «absent» needs the IPv6 echo to fail on the way while the same round's IPv4 echo reached its host;
- until the exit's first answer an IPv6 SYN is dropped unanswered, so Happy Eyeballs moves to IPv4 and
  a retransmit is judged again. The wait lasts one 12 s round from when the echo can first run, which is
  link-up, and any round that will ask IPv6 with the link up holds it pending again; a link that never
  comes up, or a probe that never succeeds while traffic flows, ends it 60 s after the exit is chosen;
- an echo whose host gave no address is asked again inside its round (mihomo's resolver returns an
  empty list with no error when AAAA misses its 100 ms wait), and a round that never resolves leaves
  IPv6 unknown and admitted, never «absent»;
- link-local, loopback and multicast addresses always pass, and unique local addresses pass when local
  networks go direct;
- a balancer that picks a server per connection (round-robin, random, consistent-hashing) is never
  judged, by the person's decision;
- the core's own liveness probe through a WireGuard or AmneziaWG exit, which resolves names itself,
  dials the ping host over IPv4 until the exit's IPv6 is known to carry, resolved with the session's
  resolvers through that exit, never from the device; through VLESS, Trojan or Shadowsocks the name
  goes to the server, as any flow's does.
A direct-routed IPv6 destination is refused too while the proxy exit has no IPv6 (B-0484).

### An echo request inside the tunnel is not answered

An ICMP echo request that enters the tunnel is dropped without a reply, on both engines and both TUN
TUN layers the core builds with (sing-tun, and the tun2socks bridge of its other build): no proxy protocol the app speaks carries ICMP,
and a reply from the local stack would tell an app on the device that a local tunnel captures its
traffic, which no real network does. A ping to an address behind the tunnel times out, as on a network
whose firewall drops ICMP; it is not evidence of a dead server, and the app measures latency with TCP and
`measurePings`, never with ICMP.

### What the plugin already has, and what it does not do

Already there, and not to be rebuilt: the app listing on Android (`appsListing`, `appsIcon`) and its check of which given packages are
installed (`appsInstalled`) and a package's label (`appsLabel`, one `getApplicationInfo` per package, not the listing) and on
Windows (`listInstalledApps`, `pickExecutable`, `appIcons`), `measurePings`, the inspector and the log
verbosity, `splitTunnelingType` / `splitTunnelingApps`, the `routing:` and `dns:` parameters of
`connect()`, state replay on reattach, and the Windows traffic block (`setTrafficBlock`, event 601). Nothing is needed from it for the HWID, which is made
app-side.

Not done by the plugin, by decision: any geo download, revalidation or trimming (that is
`lib/data/geo/`); a channel reporting geo tags missing from a file (the app validates tags itself);
more than one geo pair per connection; a live update of routing (a change applies on reconnect); the
app's own features in the tunnel's notification, such as a line or an action for an Inspector
recording: the notification carries the tunnel's state alone (the person, 2026-11-25).

### DNS, by engine

- **Fake-ip filter.** The app sends no `fakeIpFilter`, and an empty filter is empty: no name is left
  out of fake-ip by the engine's own defaults. The core refuses a whole start over an entry
  with a partial wildcard (`a*b`, `*foo.com`), a `+` that is not a leading `+.`, a trailing dot or an
  empty label, so an editor for it refuses those entries first.
- **Resolvers.** `servers` resolve proxied names, `directServers` direct-routed names, and `hosts` are
  static pins, mainly to bootstrap a DoH resolver by name. On xray a proxied name is asked first of a resolver that is
  itself reached through the proxy. `quic://`, the `+local` forms and `localhost` have no way through it, so there they
  answer only lookups that leave direct. With no other resolver in `servers`, the core asks `1.1.1.1` for the proxied names and
  says so in the log, and `2606:4700:4700::1111` beside it where the session's WireGuard tunnel carries IPv6 only. A lookup those leave unanswered can still go on to a direct one. `tls://` (DoT) is mihomo's alone; xray
  drops it. Never drop DoT on the app's side: the plugin takes `plain`, `tls`, `https`, `quic` and
  `tcp`, and dropping one silently downgrades DNS to plaintext.
  A provider's entries are the one edit: the assembler strips their `#…` fragment, which mihomo reads
  as the interface or proxy to dial through (`#DIRECT` bypasses the tunnel); the user's keep theirs.
  A resolver on the local networks (`10.8.0.1`) in `directServers` is asked outside the tunnel on both engines. In
  `servers` xray asks it outside the tunnel too, so it answers in the network it stands in; mihomo in proxy-all asks it
  through the server, so it answers where it stands behind that server.
- **On mihomo a datagram's name is asked by the server that carries it.** A TCP flow takes a site's name to the
  server; for a datagram the core asks the session's general `servers` through that server, and a chosen server that
  does not answer behind it leaves the name not found and the datagram unsent. A blocked name stays refused and one with
  a `hosts` address keeps it. A resolver mihomo would ask past the server, as the device's, is not asked, and the
  default one stands in only where no other is left. TCP, direct flows and flows to an address ask nothing; WireGuard
  and AmneziaWG ask inside their own tunnel.
- **A VPN server's own name is asked outside the tunnel.** xray asks the device's resolver. mihomo asks the session's
  `servers`, and those alone. With none set, on Android and Windows the core asks `1.1.1.1` and `8.8.8.8` together and the
  device's resolver too when neither has answered within a second; the first good answer wins (#965). A ping on Android outside a
  mihomo session asks the same three, whatever the user chose, since it carries no DNS settings. Private DNS governs the
  device's resolver alone. `PRIVACY.md` says who hears the name, and changes with this.
- **A resolver the engine cannot read is left out of that session's DNS.** `supportsResolver`
  (`engine_support.dart`) lists each engine's schemes: mihomo's are `parseNameServer`'s, so it refuses
  `h3://`, `https+local://`, `tcp+local://` and `quic+local://` and would fail the whole connect; xray
  reads plain, `https`, `h2c`, `tcp` and `quic` with their `+local` forms, and `h3://` and `udp://`
  never resolve there. The assembler filters the user's, a linked group's and a
  provider's lists alike. A provider list left empty by it falls to the user's own, as an empty one
  does; a list left empty at the end is sent empty, and the engine's default resolver applies. Nothing
  leaks either way: that is the state of a user who set no resolver, and the app never swaps an
  encrypted resolver for a plaintext one.
  The drop is silent: no refused entry is shown.
- **`domainStrategy` is the user's**, default AsIs, xray's alone. Under fake-ip, `ipifnonmatch` and
  `ipondemand` make the xray router look names up. Each lookup travels with its flow, as the fake-ip
  rule below says, and is routed ahead of the tiers; a resolver on the local networks is the one
  reached directly. The cost of AsIs is that xray matches a `geoip:` rule only against an
  address, so a profile whose direct list is `["geoip:ru"]` never matches a request that arrives as a
  name — which is why a provider asks for another strategy, and why it gets one only from a group the
  user left in force (`docs/map/data.md`, *What a provider may set*). Under `ipifnonmatch` a name is resolved only
  when some tier holds a `geoip:` or CIDR entry, and a per-app VPN app's names never are. In proxy-all a
  tier's `geoip:` or CIDR `direct` entry dials only an address it holds: a name it covers in part is
  refused rather than sent to an address outside it. On both engines a sniffed name decides the route
  while the dial keeps the address, so a client whose SNI or Host names another site meets that site's
  rules — a known limit, as in every client that sniffs route-only. The stored value is the xray router's own
  name, and AsIs is stored as unset. `auto` may resolve to xray, so it offers xray's list; mihomo offers none, which locks
  the control.
- **fake-ip is the user's toggle, on by default.** Off, the Routing Inspector shows addresses rather
  than names, since fake-ip is what recovers the name. mihomo is already AsIs-equivalent
  (`no-resolve` on every IP rule), so this bites xray alone. With fake-ip off and Catch All direct,
  a rule can send a chosen app through the VPN while its lookup goes direct. Advanced Routing warns
  under FakeIp when a supported app or process rule in force uses proxy or a named route
  (`docs/map/app-ui.md`). With fake-ip on, a name's query travels with its
  flow: a proxied name is asked through the proxy, a direct one of the direct resolvers, and the
  resolvers the user set answer the apps' queries on both engines. A WireGuard or AmneziaWG outbound on
  mihomo resolves names inside its own tunnel.
  On Android the interface names only the tunnel's own resolver, so Private DNS on Automatic falls back to
  it, and both engines answer Firefox's `use-application-dns.net` with NXDOMAIN. Private DNS set to a host
  name and a program with a DNS-over-HTTPS server of its own still get real addresses (#856).

### `app` rules and `process` rules take different paths

They are not synonyms, and this is the commonest place to get it wrong.

- **`app` on Android is native split tunnelling**, not the routing engine: the rule becomes
  `splitTunnelingApps` plus `splitTunnelingType`, applied by `VpnService.Builder`, so it works on both
  engines. The list type follows the routing mode:

  | Routing mode | VpnService | Rules that carry meaning |
  |---|---|---|
  | `proxy-all` (default) | blacklist, `addDisallowedApplication` | `app → direct` |
  | `direct-all` | whitelist, `addAllowedApplication` | `app → proxy` |

  The opposite rule in each mode is a no-op by definition, so a mixed list expresses correctly.
  When the tun is a whitelist that holds an app, every flow that reaches the engine belongs to a listed
  app, so the engine's catch-all is `proxy-all` whatever the setting: `direct-all` there would send
  the listed app out direct. The tiers are still read first, so the user's `direct` and `block`
  rules apply to that app. A `direct-all` session whose whitelist came out empty sends no
  split-tunnel type and keeps `direct-all` for every app.
  `reject` is never offered for `app`: VpnService cannot express it, so the design's Block card has
  no apps.
  A provider's `per-app-proxy-mode: on` (`app → proxy` rules marked `from_app_list`, `docs/map/data.md`)
  and `bypass` (`app → direct`) are rules of that provider's group like any other, in force wherever the group is and
  read in the groups' order (below). They fit themselves to the mode, which is the user's alone (the person,
  2026-12-25): in `proxy-all` `on` changes nothing and `bypass` takes its apps out; in `direct-all` `on` adds its apps
  to those that go through the tunnel and `bypass` changes nothing. In `direct-all` they give way to the user's
  own rules (`providerAppRulesGivingWay`): `on` is not read while the user sends sites or addresses through the VPN or
  blocks them and sends no installed app of their own, since a whitelist would lose those rules in every other app,
  and `bypass` never takes out an app of theirs, whatever the groups' order. What applies leaves such a rule out. The
  app's own package ids are never in either list, whichever rule names them. A whitelist names installed apps
  only: an app the device does not have is left out, and a whitelist left with no app is not sent, so every app
  enters the tun and the engine's `direct-all` decides. `VpnService.connect` asks once which of the packages those rules name are
  installed (`InstalledAppsSource.installedPackages`, over the plugin's `appsInstalled`, system apps
  included; `RoutingRulesService.packagesSentThroughTunnel` names them), and only in `direct-all`, when a rule sends an app
  through the tunnel. Where the call to the plugin itself fails, the connect is refused (`TunnelSetupFailed`) for
  the user's own rules and a provider's alike. A check that Android cannot make for even one of the names fails the
  whole call the same way.
  A proxy session has no VPN interface to apply these rules. The routing report marks them
  `requiresTunnel`, connect skips the installed-apps read, and the engine keeps the saved catch-all.
- **`app` on Windows** resolves through `listInstalledApps()` to an exe basename and becomes a
  `process:<exe>` routing rule, where `reject` is available.
- **`process`** is the desktop's raw exe name. In a Windows proxy session xray's `process` matcher
  and mihomo's process-name rule use the process that connected to the listener, when the engine can
  identify it. A lookup that cannot identify the process leaves the other rules and catch-all to decide.
  Android offers `app` instead.

`RoutingRulesService` (`lib/data/vpn/routing_rules_service.dart`) owns this split: it decides where
each rule goes and reports, per rule, a `RuleSupportState` in `ruleSupport`: `supported`,
`notCarried` (the engine or platform has no equivalent), `requiresTunnel` for Android app rules in proxy mode,
or `geoFileMissing` (a geo rule left out
of the session because its file could not be built; the rule is no longer among the groups
`assemble` reads, so `connect` passes the ids as `geoRuleIdsWithoutFile`, those of the enabled
groups only); the offer set per platform is `offerableRuleKinds`. A rule the engine ignores — a `process:` rule on Android — keeps its traffic in the tunnel: it
over-tunnels rather than leaks, and the design shows the limit on the affected row. A screen shows
what it is told and never decides support, or branches on engine or platform, itself.

### Routing reaches the engine only on connect

The FFI surface is start and stop plus the env, inspector and verbosity setters, with no update
path, so routing — split tunnelling included — reaches the engine only as `connect()` options. A change
takes effect because the app reconnects for it (*A reconnect is one replace*).

What a session took is one value, `routingDigest` in `lib/data/vpn/session_routing.dart`: the connect puts it on
record with the scope the groups were read for (`SessionRouting`), and `HeldRoutingChange` compares it with the value of what is
stored now. Whatever a connect starts to read of the groups or the
settings goes into the digest in the same change, or a change of it never takes hold. Both sides call the one function with all
the stored groups; they differ only in how they know that a geo rule runs: the connect by what its build resolved, the
comparison by the category's verdict on the rule. App rules that change nothing on the device, those of an app it does
not have and all of them off Android, are taken out by both first (`withoutIdleAppRules`). The engine and the mode are
the session's. What it leaves out on purpose: a provider's links, in the pool and behind a target. `connectionDigest`
holds those for a session that waits for geo files (*A reconnect is one replace*).

### Tiers and matchers

- `VpnRouting` carries an ordered list of `VpnRoutingTier`, each with `block`, `direct` and `proxy`.
  An entry is typed by its prefix — `geoip:` `geosite:` `domain:` `full:` `keyword:` `regexp:`
  `process:` — or is a bare IP or CIDR, or a bare host, read as a domain suffix. `domain:` and
  `full:` match on label boundaries with the dots round the zone stripped, so `domain:.ru` is
  `domain:ru`; `keyword:` is a substring and keeps its dots.
- Priority is kill-switches, then the tiers in list order (`block`, `direct`, `proxy` within each),
  then local networks, then the mode's catch-all, first match winning across the whole sequence. A
  rule set that must win goes in an earlier tier; do not reason about outcomes.
- **The device link depends on `localNetworksDirect`.** The link between the user's devices
  (`docs/map/data.md`, *The device link*) reaches a peer on the LAN while a tunnel is up; on Windows that
  holds only while `localNetworksDirect: true` keeps 10/8, 172.16/12 and 192.168/16 off the TUN, and
  `routing_rules_service_test.dart` pins it on every engine and platform. Turning it off breaks the link.
- **Local networks go direct only for a flow addressed by IP.** A name never goes direct on them,
  whatever it resolves to, and content sniffing skips local destinations, so a LAN device reached by
  name still goes direct while a name answering a local and a public address cannot leave outside the
  tunnel.
- **A `process:` rule sending an app through the VPN** beats `direct` but not `block`: that app's flows
  meet the kill-switches, then every tier's `block` in tier order, then local networks, then the
  proxy (B-0216).
- **`process:` ignores tiers.** On the desktop the core resolves a process name from one flat map,
  `block > direct > proxy`, whatever tier it sat in: xray's per-process split reads it, and mihomo's
  own TUN takes the process rules ahead of every tier in that order. Never promise a caller's
  precedence for `process:`.
- **A process-direct flow still enters the engine** and meets every tier's `block`, by name and by
  address. On mihomo the core resolves the name through the direct resolvers, refuses the flow when any
  address is blocked or the name gets no answer, and dials only the addresses it checked. Such an app's
  own DNS queries are not intercepted: it keeps its own resolver, so a name block meets it through
  sniffing and the system resolver's fake IPs.
  Across groups the process rules resolve flat, `block > direct > proxy` (B-0342 will change that).
- **`disableIPv6` and `disableUDP` sit above every tier**, and no tier overrides them.
- Geo tags are validated per matcher: `geosite:` takes `@` (`geosite:cn@ads`) and `!` inside a segment
  (`geosite:geolocation-!cn`) but not a leading `!`; `geoip:` takes a leading `!` (`geoip:!ru`) but not
  `@`. A code that fails is dropped silently, and its rule with it.

### A rule that routes to a named target

`resolveRoutes` (`lib/data/vpn/route_targets.dart`) turns the `route` rules in force into the core's
`VpnRouteTargets` for the engine the session settled on: a server is `s<servers.id>`, a provider's
group `g<providers.id>` over that provider's servers the engine carries, a name a profile gave
`n<rule id>` over the servers of that provider with that name, a chain `c<rule id>`. Rules with the same
hops, or names with the same servers, share one chain or group under the first rule's id, since the core's
caps count targets. Their matchers join one route of the tier only while no other route stands between them
(`_bucket`): between equally specific matchers the core follows the first. A name that one server alone has is that server, `s<servers.id>`, in the engine's
choice too (`_ServerLookup.settled`). A provider's group resolves only names of its own provider;
the user's group, which may hold a copy of a provider's rules, resolves any provider's, each among that
provider's servers. A chain of names takes the first server of each, and two names that stand for one server
make a chain the engine cannot carry, as do two stored servers whose links differ in the name only
(`linkWithoutName`). A target that is
gone (a deleted server, a chain that lost a hop, a provider with no servers, a name no server answers
to) or that the engine cannot carry (a link whose `carried` verdict is false, on xray a chain's first
hop unless both `carried` and `laterHop` are true, a hop after the first whose `laterHop` verdict is
false — read apart from `carried` — or the core's caps) never becomes a proxy or
direct rule and a chain is never shortened: the rule's matchers go into the same tier's `block`, and
`ruleSupport` marks the rule `targetMissing` or `notCarried`. A route rule that was never resolved
blocks too.

`connect` chooses the engine over the pool, the servers rules name one by one, and a chain's hops, and
the rules table, «What applies» and Standard's DNS settle it the same way (`sessionEngine`, in `selectionReachProvider`).
On xray the first hop counts only when `carried` and `laterHop` are both true, so a first hop that
would look up ECH or dial through the browser is left out with the rule, and the connect is never
handed a chain xray refuses. mihomo still counts the first hop by `carried` and every later hop by
`laterHop`. If no engine can build the pool and the hops, the pool decides and those rules are
marked. It checks `GlitchVpnCore.routeTargetsSupported()`
before sending a route and refuses with `RouteTargetsNotInBuild`, as it does the core's own
`ROUTE_TARGETS_NOT_IN_BUILD`. An engine of its own for AmneziaWG does not exist here, since awg and
WireGuard links run on mihomo.

### Both rule sets always reach the engine

One ordered list of groups, by `position` (`docs/map/data.md`), is read by every connect. Which of them
are in force is decided once, by `groupsInForce` in `lib/data/vpn/routing_plan.dart`, from the session's
`ServerScope`. The scope is `serverScopeOf` over the session's pool for the connect, the rule support marks
and the view of what applies alike; the last two take the pool from `sessionPoolFor`, the connect's own
`connectPoolFor` then `poolHandedOver`
(`lib/data/repositories/active_connection.dart`):

- an enabled provider's group on its own provider's servers (`ProviderServers`);
- an enabled group of the user's own — the default one and each made from a routing link — on every server
  when it applies to «All servers», else on the servers of the providers in its set, the user's own servers
  being one (`RuleGroupWithRules.serverGroupIds`, `docs/map/data.md`); a set left empty applies nowhere;
- under Auto across providers (`EveryProviderServers(providerIds)`, the providers `ConnectPool.providers`
  takes servers from, after the engine narrowed it and the pool was capped to the 50 best) a group is in force only if it applies to every one of
  those providers: «All servers», or a set holding them all, or a provider's group when the pool holds that
  provider alone, since the balancer may land on any of them;
- in Standard the set is drawn nowhere and stays in force: a user's group applies to the servers it was set to,
  an empty set applying nowhere, as in Advanced.

Each group in force is a tier of its own, in order. The group read first wins for a block too: a
provider's `direct` above a user's `block` on the same address beats it. Blocks are not lifted above
the order; the user orders the groups.

`planRouting` turns the groups in force and the settings into one `RoutingPlan` — the groups, the DNS
with the group each field came from, the rules that decide per outcome with the group each came from,
and Catch All. `VpnService.connect` takes every stored group and the scope, plans for the engine it
settles on, and hands the plan to `RoutingRulesService.assemble`; the screen that explains a session
reads the same plan.

Where two groups' rules overlap, the group read first wins for these kinds and no others:

- **Tier rules** — `domain:`, `full:`, `keyword:`, `regexp:`, `ip` (bare address or CIDR), `geoip:`
  and `geosite:` — go in the group's tier, and the first tier that matches decides. Within a tier a
  site named on its own is an exception to a broader entry: `full:`, then `domain:` (more labels
  first), then `keyword:` and `regexp:`, then `geosite:`; a bare IP or CIDR (narrower first), then
  `geoip:`. A block yields only to a more specific entry of its own kind (a name to a name, an address
  to an address); at equal rank `block` beats `direct` beats `proxy` (B-0326). A per-app VPN flow meets
  every block whatever the exceptions.
- **`app:` rules** (Android's split tunnel) are decided per app by the first rule that names it, in
  the order the groups are read: a lower group's `app → direct` never takes out of the tunnel an app a
  higher group sends through it. The decision is then kept only if its outcome is the meaningful one
  for the catch-all.
- **`process:` rules** do not honour group order. The core's per-process dialer takes one flat map
  and resolves `block` > `direct` > `proxy` whatever group or tier a rule came from, so a lower
  group's `process → block` beats a higher group's `process → direct`. B-0342 will change
  that. A process-direct app's flows still meet every tier's `block` (see the tier rules above).

DNS in Advanced is field by field — the resolvers, the direct resolvers and the domain strategy each
come from the first group in force that sets it, after that group's own cleaning, so a profile that sets
only a strategy leaves the user's resolvers; none set leaves the engine's default. The cleaning keys on
the group, not on where it applies: a provider's group (`providerId != null`) loses the `#…` fragment
of each resolver and is held to `resolverAllowed(subscriptionOrigin, …)`, those of every group of the user's own stand as typed (a
link's or a file's are judged by `importedResolvers` before they are stored), and every group's lose
what the engine cannot read (`supportsResolver`, `domainStrategiesFor`). Records come from the user's
own groups in force, the first to name a domain deciding it; in Standard from the default group only. Standard follows `standard_dns`: Automatic sets none, Provider takes
the resolvers of the provider whose servers are the whole scope, under Auto across providers too, a preset
its address (`standardDnsPresets`), Custom the default group's; the direct resolvers and the strategy come from the default group, the provider's first when
Provider is chosen. In Advanced the server chosen in Standard stands in the default group and is asked by the order of the
groups like any other (`docs/map/data.md`).
mihomo always gets an empty strategy. A group's geo address serves its own rules,
and a group naming none reads the default group's file, else a provider's, never another linked
group's.

The geo build starts from `groupsInForce`, the set the plan is made of, so routing and geo cannot
disagree about a group. Geo addresses belong to each rule group,
the user's and each provider's. Where two included groups name different files for the same half, the
geo build merges the tags each group references into one `geoip.dat` and one `geosite.dat`, since the
core takes one of each: every tag of both sets reaches the engine. A tag both files carry with
different content comes from the file of the group read first — the user's, or with «Provider's»
chosen the provider's. Nothing in the interface says which won. A group naming no file reads the one
the other group names, else the built-in.

### What the core refuses in a matcher

`VpnRouting.toOpts()` JSON-encodes every tier (`routingTiers`), so a comma in a value does not split
it. The core still fails a whole start over a comma in a `domain:`, `full:`,
`keyword:` or bare domain matcher and over a `regexp:` with a space beside a comma, and a line break
breaks a value's single line. It refuses a `domain:`, `full:`, `keyword:` or `regexp:` value whose
parentheses do not pair, counting escaped ones (`parenthesesPair` in libglitchcore's
`internal/routing/routing.go`), and it refuses a `geoip:` or `geosite:` code outside ASCII letters, digits,
`-` and `_`, and a `keyword:` value starting with a prefix xray reads as another matcher (`regexp:`,
`domain:`, `full:`, `keyword:`, `dotless:`, `geosite:`, `ext:`, `ext-domain:`, `ext-site:`).
`isWellFormedMatcher` (`lib/data/sources/rule_values.dart`) refuses those, so a user's rule is
refused as it is entered and a provider's profile carrying one has that entry left out and counted; a `{2,5}` quantifier
in a regexp is taken. A regexp must also compile in both engines (Go's `regexp` in xray, regexp2 in mihomo), which the
core does not check before a start: `isWellFormedMatcher` refuses look-around, back-references, repeats over 1000 (nested
ones multiplied) and the escapes and classes either engine lacks, and a few spellings both take (`\pL`, `\x{41}`, octal
escapes, `(?i)`, a class opening with `]`, and a `[[:alpha:]]` class, which the two read differently). The check is not
complete: the core decides. Session assembly judges a stored rule by `reachesSession`, which leaves out what this
section's first paragraph lists but hands on a regexp only an engine can judge and an address range the core reads as a
domain: a rule left out in silence lets its traffic past, while the core refuses the start over a regexp it cannot
compile. A geo code is judged there with its file's namespace in front of it (`maximumNamespacedGeoCodeLength`). A `route`
rule, and any rule of a provider's group, that still makes no matcher refuses the connect with `RuleUnbuildable`
(`unbuildableRules`); a user's rule of another outcome is
left out. A `route` rule without its file or its category is left out like every other geo rule, whoever wrote it, so under
direct-all its sites go past the VPN until a session takes it up, and its row says the file is missing even where its
target is gone too. «Own» and «provider's» here are the group's: a rule the user adds inside a provider's group is
treated as the provider's, as their `block` and `proxy` rules there are. The rule list marks every stored rule
`isWellFormedMatcher` refuses as invalid, and «What applies» lists none that cannot act.

### The geo databases are ours, not the core's

The plugin has no downloader and bundles nothing. `connect(geoAssetsDir:)` takes an absolute path to
a folder holding `geoip.dat`, `geosite.dat` or both; a relative one is refused before dispatch. Fetching,
revalidating, rotating, deduplicating and slicing to the tags a session references are this
domain's (`lib/data/geo/`). Each constraint below fails silently or confusingly when missed:

- **The app carries two files of its own**, v2fly's geoip and geosite, whole and gzipped in `assets/geo/`; a group that
  names no address reads them. `geo_defaults.dart` has the digest, size and release of each and `built_in_geo_codes.dart`
  the categories that have an entry, all written by `tool/renew_geo.py` (`docs/map/release.md`, *Renewing the geo files*).
  Their address is v2fly's `latest`, the same in every version of the app. Beside the carried release stands at most one
  fetched one (`BuiltInGeoRenewal`), whole too: `geo/<kind>-<digest>.packed` in the support folder, beside the database,
  since the system can clear the cache. Its row in `geo_sources` names it, with its categories in `geo_tags`; a row
  whose `sha256` is null has none.
  - **Which one serves is worked out at each connect** (`renewedServes`) and noted nowhere: the newer one, unless it lacks a
    category the rules ask for while the other has every one that either has. The fetched one is the newer when it was still
    the latest (`fetchedAt`) once the carried one was out. All the rules of a session read one release: a mix of two can
    say of a site what neither says. Where each has a category the other lacks, the rule that loses its category does not
    run, though its mark says it does. An attribute (`whatsapp@ads`) is not looked at: one that no entry of the serving release has
    matches nothing.
  - **A connect unpacks it** into its own staging folder, cuts it to the session and deletes it; a folder made before is
    reused. It asks no network and waits for no renewal. gzip's checksum and the unpacked length find damage: a damaged
    release gives way to the other one. A half that cannot be made is left out and the other one built. A full disk and a
    damaged asset are `GeoFileNotPrepared`, told as the cause. `Geo files prepared in … ms` (or `reused`) in the debug log
    says how long it took.
  - **A rule on them never waits**: its mark is true where either release has the category and false otherwise
    (`recordGeoTagChecks`), judged again at each start of the interface, since an update brings another carried release.
  - **A newer release is looked for** on the user groups' tick, every 7 days for the sites and every 30 for the addresses
    (`BuiltInGeoFile.renewEvery`), for a file that a rule of a group that is on reads. `geo_sources.next_try_at` is
    written a day ahead before the first request, so one that fails or is cut off is made again in a day, over a new
    start too, and set to the interval once it ends. `<file>.sha256sum` is read first: equal to either release means
    nothing to download, and a file that does not match it is not taken. The digest guards against a damaged transfer, not
    against a bad release of v2fly's. A release that lacks a category a rule reads and either release has is not taken,
    judged with the commit of its row. The file lands before the row, and the one before it goes after.
  - **Whether it may go on** (the Kill switch; without a press also Wi-Fi only and a rule that still reads the file) is
    asked for the digest and for the file alike: before each route, ahead of starting a server for it, and again once the
    route stands, right before the request (`attemptAcross`).
  - It is quiet: nothing says that it comes or failed, unless a person presses Refresh on K17, also meanwhile. Refresh
    does not wait for the day. A session keeps its folder, and since `routingDigest` holds the address and not the content,
    a renewal brings no notice and no reconnect, unless a rule marked false can run now.
  - They stand in for nothing: a typed address or a provider's own file that is not there never falls back to them. Their own
    address, typed or named by a provider, is theirs.
  - The daily background job has no geo loader. A profile it changes is served by the next connect.
  - An older version of the app reads a blank address as the July 2026 releases and downloads them. Coming back up
    judges the rules by the app's own files again.
- **Two engines of the app can prepare files at once**, a start from the tile beside the interface, and share nothing but
  the folders and the database. Each has version folders of its own (`GeoFileOwner`: `geo/` and `geo/system_start/`).
  The rest only the interface writes: the start from the tile reads the fetched files and their rows, and passes over a
  damaged one. In the interface one turn at a time (`GeoBlobStore.inTurn`) covers putting a held cut in place until its row
  is recorded, dropping a damaged one, and a sweep from its reading of the groups' addresses to its last delete. A version folder is
  never replaced: a sound one is used, and beside a damaged one the build takes another name. A file replaced
  between its row and its bytes has its row read again.
- **Android has no fallback** for an empty `geoAssetsDir`, so geo rules there need the path. A
  desktop engine looks beside the core binary.
- **The folder must already exist.** The Windows service refuses to create a path a caller hands it,
  by design. Create it on the app's side before connecting.
- **A new folder per version.** mihomo memoises geo matchers per folder and clears them only when the
  path changes, so files rewritten in place keep serving the old data until the process restarts.
  `GeoPipeline` builds a content-versioned folder before connect; `pruneStale` deletes old ones once the core
  has taken the start that is still current, since a session kept over a refusal or rolled back to runs on the old
  folder. It stops once a later start begins, which can take up any of them, and never deletes a folder
  that another start is building. The
  name holds a format number raised whenever what is written changes, and a folder is reused only
  if its records are exactly the tags asked for that the files have: beside one that is not, another
  is built.
- **The core leaves a code its file lacks out of the session**, as it does a list it cannot read (below). So that the app
  knows beforehand, the slicer cuts each file to
  the requested tags it holds and `GeoAssets.geoipTags` / `geositeTags` say what the written file
  holds; `resolveGeoRules` leaves out every `geoip:` / `geosite:` rule outside its half's set when
  the session is assembled (`HomeNotifier`), beside the keyword left out by `isWellFormedMatcher`.
  Only the rule goes, never the geo set, and the routing screen keeps marking the missing tag.
- **No geo file refuses a connect** (the person, 2026-12-24), nor a pick, a Reconnect or new proxy settings: with the Kill switch
  on the file can come only once the VPN is up, so a refusal would wait for the file and the file for the connect. A rule of any
  outcome, the user's own or a provider's, whose file or category is not there is left out of the session, and
  `geoRuleIdsWithoutFile` names it for `ruleSupport` (`geoFileMissing`). A build that fails for another reason (a slice that is
  unsound, a store or a disk that refuses) leaves every geo rule out in the same way, and is told:
  `GeoPipeline.buildAssets` never throws, since a throw there would end the session a change of server replaces.
- **A list the engine cannot read is left out by the core, inside the one start**, so a provider's broken file costs its rules
  and never the VPN, with the app closed too. Each engine judges with its own loader, and they differ: mihomo refuses a list for
  one bad expression, name or address, Xray passes over the entry and refuses only what does not decode or a name with a zero
  byte. Neither takes a list that matches every site or address, as one with an empty entry does. The app never judges for them: a list broken inside its record is
  kept as it came, and the core names it.
  - The core names the lists with every session (`VpnService.onUnreadGeoListsChanged`; an empty set for none, null from a core
    that does not say), and again when the app opens over one. The session's record says which rules read them
    (`SessionRouting.geoLists`): what each rule reads (`geoReadOf`: its group, its kind and its tag with the attribute) and the
    name of the list the session was given, which holds the namespace of the file. It is the only witness of what a session
    runs, after a relaunch too; the addresses and the files held now say what a new one would be given.
  - `SessionGeoLists` puts the two together into `GeoDownloads.unread`: `mix@ads` can run where `mix` does not, and of two
    addresses with the same contents only the one a rule in force reads is marked. `GeoFileWaits`
    counts their rules among those that wait, with `geoListUnread`, so Home, the provider's group, both routing modes, «What
    applies» and the television say it from one place.
  - A mark stays until a session runs with that list, another file comes or the app is closed. A file no engine has read yet is not
    called broken: its rule says nothing, though it is in force only from the next session. One the core refused in place
    (`RulesWouldBeLost.unreadLists`) is marked like the one before it, and so is a list the carried release stands in for.
  - `routingDigest` holds addresses and stays equal over a mended file. `SessionGeoLists` names the other files a new
    session would be given for the lists the running one lacks (`GeoPipeline.namespaceServed`), after a relaunch too:
    `HeldRoutingChange` then reconnects by itself, once for those files. A file no rule in force lacks a list of is not among them.
  - **A change nobody asked for never costs a geo rule in force** (`SessionGeo.against`). `HeldRoutingChange` knows one by what
    the person sets themselves, their own rules, the settings and which providers' groups are off, being as it was when the session
    took it. Where a rule in force would read another file than the record says, or mended files are all there is to reconnect for,
    it is made in place or not at all (`inPlaceOf`), with `mayLack`, the lists not in force now: the core reads the new files
    before it touches the running session and throws `SWAP_LOSES_RULES` where another would be out. A file that is as bad as the
    one before it therefore costs no reconnect; one that mends a list and leaves another of the session's broken waits as well.
    Where the held file has a list in force no more, and where an ordinary reconnect would move the session's geo rules to the other
    engine, which may refuse what this one reads, it is not made. The answer is `RulesWouldBeLost`: nothing is told, and the
    change waits for another file or the next connect. So does one of a proxy session, which cannot be changed in place.
  - While a change is made in place the running session stays on the stored record, for an app that is closed meanwhile.
  - One the person made goes through, and the rules it is without say so.
  - Of the app's own files the carried release serves in the place of a newer one with such a list
    (`GeoDownloads.passOver`), until another release comes or the app is started anew, and only where it has every category the
    newer one has that a rule reads. Refresh beside such a rule looks for a newer release; a Connect does not.
- **A press asks for the files its session lacks** (`HomeController._bringingGeoFiles`: Connect, a pick, a Reconnect, new proxy
  settings), once the core has the session up: also a file whose download failed within the hour, and also where
  background downloads wait for Wi-Fi. A session gets one attempt; what fails again is the scheduler's. Before each file it is
  checked that this very session still runs and that a rule still waits for the file (`GeoGroupFetcher.refreshAwaited`). The tile and
  the shortcut are a press while the app is open. A start nobody pressed (`connectStoredSelection`), theirs with the app closed among
  them, asks for nothing beyond what the scheduler does. On Android the app's own downloads
  leave outside the tunnel all the same (`docs/map/data.md`), so there the attempt repeats the direct route and its fallback
  through a server.
- **What a person is told of missing geo rules** hangs on the session, never on what stands on a screen
  (`SessionGeo.warningUnder`), and is at most one toast, raised once the core has taken the start and never for a
  connect that was refused. What no download mends comes first: `connectFailure.notEnoughStorage` for a full disk and
  `geo.filesDamaged` for a damaged installation, also where the other files could be prepared, and `geo.prepFailed` for
  any other build that failed for more than files that are not there. Otherwise, where the session sends the traffic no rule takes direct, as assembled
  (`AssembledRouting.catchAll`, so not where an Android whitelist holds the chosen apps), and a `proxy` or
  `route` rule is left out without its file: `geo.sitesBypassVpn`, or
  `geo.sitesBypassProxy` for a proxy session. Rules that only wait for a download, a `block` rule of the user's own among them,
  raise nothing: Home's line and the rules' own rows say it. The lists the engine could not read are told of by the same rule once
  the core has named them (`SessionGeo.warningWithoutLists`). A session found running raises no toast: its rows and Home say it.
- **A group's geo rules resolve against its own file only.** The core reads one pair per session, so
  each file's records are renamed into a namespace of their own, `g<32 hex>_<TAG>`: the first 32 hex
  digits of the source's SHA-256 (`geoNamespaceOf`), written upper-case in the file. The name comes
  from the content, not from the file's place in a list, because xray keeps the matcher of a code for
  the life of the process, keyed by the code alone: a position would name another file's list in the
  next session. `resolveGeoRules` writes the rule in the same namespace (`geoip:g1a2b3c4d5e6f_ru`,
  `geoip:!g1a2b3c4d5e6f_ru`, `geosite:g1a2b3c4d5e6f_cn@ads`), from the namespace `GeoAssets` reports
  per file asked for. Two files both carrying `ru` keep two lists, and a tag only another group's file
  holds is not found by a group that names a file without it: the rule is dropped, as is that of a
  group whose file was skipped. xray upper-cases a code and seeks its bytes exactly, so a code is
  written upper-case. Only records whose raw tag is ASCII letters, digits, `_`, `!` and `-`, up to
  93 characters, are sliced and counted (`isGeoCodeTag`), so a tag xray could not seek (a Kelvin
  sign that lower-cases to `k`) is never taken and every code stays under 128 bytes. Two sources of
  different content sharing one namespace fail the build. A group naming no geo file reads the
  enabled default group's address even when its rules exclude the session's servers. Where the
  default group is off or names no file, the built-in file is used. No group inherits another
  provider's address. A rule is read by `geoRuleTag` (`!` and `@attribute` off) in the slice, the set and the routing
  screen alike. Both engines were run on a file written this way (the core's router
  built and routed on xray, the rules parsed and matched on mihomo), with `!`, `@attribute` and an
  interior `!`.
- **A skipped geo file leaves its group's rules out.** A file that is not fetched or whose bytes are
  gone is skipped, its slice marked so in `GeoAssets`, and the rules of the groups naming it
  go, since a rule never resolves against another group's file.
- **On Windows the service reads the folder as LocalSystem, and only reads it.** It copies
  `geoip.dat` and `geosite.dat`, whichever are there, into a folder of each start's own under
  `%ProgramData%\GlitchVpnCore`. One that another program holds, that sits off a local drive, or is reached through a junction
  or a symlink anywhere on its path is not taken, and its lists are left out — so a profile relocated through a junction gets no
  geo rule under the service. An installed copy's cache is in LocalAppData. A portable copy
  uses `userdata\cache` beside the executable and its core reads the files in-process.
  `getApplicationSupportDirectory()` is RoamingAppData and can be redirected to a share the service
  cannot reach. A machine-wide folder every user can write is not the fix: the service builds routes
  from these files, so any local account could steer another user's traffic.
- **A tag means something only against the file it is read from.** Sources do not share a vocabulary:
  one popular `geoip.dat` has no `RU` tag and calls the same 25,166 CIDRs `WHITELIST`; `category-tr`
  exists in neither v2fly's `dlc.dat` nor Loyalsoldier's `geosite.dat`; `ru` is no geosite tag
  anywhere, where `category-ru` is. So a provider's tags are resolved against the source that provider
  named, never a global file. A tag the file lacks is the provider's mistake: the app checks a rule
  against that source's tag inventory when the rule arrives and again whenever the inventory is
  recorded, keeps the verdict on the rule (`Rules.geoTagPresent`, null while the file is unfetched,
  which reads as unverified), draws a missing tag invalid, and the engine ignores the tag.
- **What the app itself writes for a country is in `country_rules.dart` alone**: `geoip:<code>` beside `geosite:category-ru`,
  `category-ir`, `category-tm` or `cn`, and for each other country the wizard offers its top-level domains (`domain:tr`;
  `domain:by` and `domain:xn--90ais`, in punycode, since that is how a site's name reaches the engines). Any other two-letter
  code has no names there: `geosite:sb` and `geosite:st` of v2fly's file are not countries. `built_in_geo_file_test.dart` holds
  every category the app writes against the carried files.
- **Tags are never expanded into explicit rules app-side.** The plugin passes the tiers as one JSON
  option and the engine's own matcher resolves each tag; expanded, the whole v2fly geoip is 22.39 MB
  on every connect, with that matcher thrown away.
- **A download is bounded, streamed and cut to what the rules read.** 150 MB at most (exactly 150 MB is
  kept, a byte more is refused loudly), with 15 s of silence and 30 minutes in all. The body is
  streamed into a scratch file in the blob folder and hashed as it arrives, never held in memory;
  `reduceGeoFile` then streams it through a fixed window on a worker isolate and writes the *held
  file*: only the records whose tag a rule reads, verbatim, in source order (`geoTagsWantedByUrl`, the
  union per address over the groups that are on, so a category only a switched-off group reads is cut
  out, and switching the group on fetches it again). The original is dropped. `GeoSources.sha256` and `bytes` name the held file,
  and only it; `upstreamSha256` and `upstreamBytes` name what the address served (a refusal records
  the size that refused it there; the settings card shows that size), and the `.sha256` sidecar is compared with that digest. `GeoTags` lists *every*
  record the upstream had, `held` marking those the file carries, so a rule is checked against the
  whole list. Revalidation is `.sha256`, then `ETag` or `Last-Modified`, deduplicated by address and
  content, and skipped when a code a rule reads is listed upstream but not held (the download is the
  only way to get it) or the held blob is gone. A download that will not parse leaves the held file
  and the row as they were (`GeoUnparseable`), and records the attempt (`fetchedAt`, which the
  settings card also shows as the last check) so the address is due again after the usual interval. The cut is put in place as a blob first, then the record and the tags are
  written in one transaction, both in one turn that no sweep comes between, then the download is dropped; a failure leaves the file held before. Jobs on one address, a manual refresh
  included, run one at a time in `GeoPipeline`, and a local shrink applies only while the row still
  names the file it cut.
- **What is coming down, what failed and why has one owner, by address**: `GeoPipeline.downloads` (`GeoDownloads`), written by
  every `refreshSource` and by `GeoGroupFetcher`, which shows an address as coming from the moment its download is decided.
  `geoFileWaitsProvider` (`GeoFileWaits`) reads it for the rules: which wait for a file (`waitsForGeoFile`, the verdict
  `geoTagPresent` still null), and what one, several or a whole group say. A screen watches that and starts no watcher of its own.
- **The held file follows the rules.** `GeoGroupFetcher.watchRules` (held by the refresh scheduler while it runs) settles
  every group's addresses at start and settles an address again when its wanted categories, kind, owner or dial permission change or a rule starts to wait for it (a failed download is retried on the scheduler's tick or a provider refresh, not on the next write; the
  tick takes a held file that lacks a category a rule reads without waiting for the twelve hours). A rule the user
  adds, changes or switches on goes at once, including when they switch a provider's group back on.
  Each queued file is checked again against the groups still on before its download starts.
  Downloads at startup and for new rules from a provider wait for the network the user allows.
  After a failed transfer, or one that filled the disk, the schedule leaves the address alone for an hour
  (`geoUnreachableInterval`). Both are asked before each file of a batch. `GeoPipeline.settleHeld`
  cuts a code no rule reads any more out of the held file in place, with no network, and reports
  `needsDownload` when a code a rule reads is not held, the address was never fetched, or a file
  refused for size is under the ceiling now; an address a rule reads is then downloaded (a provider's address
  under the rule of its stored subscription address (`storedGeoAddressAllowed`), one of the user's own groups as stored). The start-up pass is
  what cuts a file held whole and fetches a row refused below the ceiling. `validateGeoRules` reads a listed code the held file lacks as `GeoRuleStatus.notHeld`,
  recorded on the rule like an unfetched file (unverified), not as a missing tag.
  A group naming no address reads the default group's while that one is on, else the built-in one, which is not settled or downloaded here.
  A source whose bytes are gone from the cache is forgotten where it is met (`GeoPipeline.heldSource`: a settle, a tick, a
  connect), so its rules wait for the file and it is fetched again. One that does not parse is forgotten the same way
  where a settle or a connect reads it, as is one of another length than its row records. Its bytes are deleted unless they
  match their digest by then: a download can have repaired them.
  A code still waiting at connect counts as a file without the tag: the rule on it, whoever wrote it, is left out and named in
  `ruleSupport` (`GeoFileSlice.waiting`).
- **A disk that fills during a download is told as that**, wherever it was met: the transfer and the cut throw the
  `FileSystemException` (`isDiskFull`), and a row SQLite has no room for is `StoreFull`.
- **A failure names its source, never its address**: `GeoPipelineFailure` carries the source id, since
  a provider's geo address may carry a token.

### Diagnostics for a provider's support

- The user starts a run (Settings › About › Support, «Collect diagnostics») and picks one provider,
  My own included; nothing starts it on its own.
- The run's servers are all of the provider's up to `autoPoolSize` (50); above that, exactly 50: the selected
  server when it is this provider's, then the provider's Auto pool using the verdicts in hand,
  then the provider's other servers in their order to fill the sample (`diagnosticsServersOf`, chosen once
  by the controller and handed to `startDiagnostics`; the step's caption is arithmetic). The report says the provider's whole count (`serversTotal`) and how many the run
  checked (`serversChecked`); servers outside the run are not listed.
- It pings every server of the run together, each on the engine that carries it (`measurePingsOnEngines`), with no connection; each answer stands in its
  server's state as it comes. The run passes `checkCut`, as a ping the user pressed does, since the check pages are
  too small to meet a cut: a server whose connections the network cuts fails with «Connection closed» and code `cut`
  in the report, though its pages answer. The Windows service says only `unreachable`, so there such a server stands as
  one that answered with a failed ping: a slow network looks the same, and the report guesses nothing. Where the first
  check address is not one the core can look for a cut over, the check stays off. Then it takes the servers one at a time: a relay on the engine that carries the
  server, and, through it, every check address at once (each waits at most `CheckClient.defaultTimeout`, 10 s,
  so a silent server costs about that, a living one about a second). By default these are the no-content pages of
  Google, Cloudflare, Microsoft and Apple and the echo of the exit's IPv4 and IPv6. The list is shown
  and can be changed, as the geo addresses can. A check never goes out directly: through the server
  under test or not at all, so no check address sees the user's own address.
- No redirect is followed, whatever a site answers. For an address the user added, a redirect that names one public
  http or https address passes, over plain HTTP or to the site itself too: the site answered through the server
  (`https://example.com` sending on to `www`). One the relay could not be asked for (a port out of range, a name too
  long) does not. For one of the default addresses, however it is spelled (`isDefaultCheck`), no redirect passes: those
  answer 200 or 204, and a redirect there is a captive portal or a rewrite. The report holds both the status and
  `passed`, so a provider sees a `301` that passed for what it is.
- `DiagnosticsProgress.timeLeft` is the run's estimate (`DiagnosticsTimeLeft`): nothing before the pings end,
  then the servers still to come at what their kind takes (a silent one the check's timeout, a living one the
  average of the living ones finished, a second before there is one). It takes a shorter estimate at once,
  never rises, holds where the run falls behind and never reads less than 0:01 while the run goes on; the run
  emits it each second and clears it when the run ends. The widget is `TimeLeft`, shared with the Inspector.
- The run never touches the user's connection: no tunnel, no TUN, no elevation, no traffic of other
  apps through the server under test, nothing to restore. What only a tunnel shows (its own start, the
  kill switch) is the pre-release checks'. Stop, ×, Esc, a swipe or back end it at once and keep what
  it collected for the report; a relay dies with the process, so quitting needs no hold.
- The report is one JSON file:
  - the app's, the core's and the engine's versions, the OS, the routing mode, the provider's name;
  - for each server its name, protocol and host, the ping, the connect time (the first check's, from
    its request to the relay's SOCKS5 reply through the server; a server none of whose checks got an
    HTTP status has the first check's failure instead), each check's status and time, and the exit
    address;
  - the core's log for the run at Debug, redacted by construction (`docs/map/app-ui.md`, *Connection
    info, logs and the inspector*) and in the report form, `RecordRedactor.reportLog`: the session is a
    full-device tunnel, so every host name is masked (`<host>`) except the check addresses' hosts and the
    server under test's.

  It holds no key, UUID, password or subscription address, no other provider, and no HWID.
- Nothing leaves the device until the user saves or shares the file. When the provider set a
  `support-url`, the last step offers «Open provider support», a browser link on a tap.

### The Windows kill switch

The block is the service's, applied at once and kept across disconnect, quit and reboot. `VpnService.setTrafficBlock`
is the only call, and event 601 is the state of the switch while the service runs: `WindowsKillSwitch`
(`lib/data/vpn/windows_kill_switch.dart`) holds on, the keep it is waiting for (the trial and the seconds
left) and whether the service is there.
The row and the dialog read that. `windowsKillSwitchHoldsProvider` combines the reported switch with the
connection phase and mode. When it is on, a connected proxy is still subject to the block. Update checks, geo-file
refreshes and diagnostics raise the connect-first warning in that state, geo files only where no chosen server carries
them (`windowsDownloadsHeld`); a ping goes through, but for the servers named under `measurePings`. Diagnostics raise it
wherever the switch would stop a run under way, so also while a session starts, changes or has lost its link, and a run
asked for before the switch is known waits for that. A subscription's download
asks to be let past the block once, with the person's leave (`docs/map/app-ui.md`, and `docs/map/data.md`, *One download
past the Windows kill switch*). A download that goes through a server needs no leave: the service opens its relay
(`TrafficBlockReport.linkRelay` in event 601 says that this one can, `windowsServiceCarriesRelays` that it does now), and ends
it with a start and with every change of the switch. Automatic traffic waits for event 601, for the service manager to report the service
absent or stopped and Windows to say whether its block still holds, or for startup to finish, after that read, with the
plugin holding no report, which means the switch is not holding. A stopped or absent service whose block still holds is
a switch that is on. When the switch is on,
automatic traffic waits for the core to report Connected, but for downloads through a chosen server
(`windowsDownloadsAllowed`).
A switch that falls back to stopping and starting waits for the new tunnel. The foreground refresh
lifecycle restarts due subscription and geo work and the daily update check when traffic can pass again, and a
resume runs the daily check again while traffic can pass.
A turn-on asks to be kept within 15 seconds; Keep sends that trial back;
Turn off sends `on: false`. Launch at sign-in is turned on with a turn-on the
service accepts, from the settings screen (`kill_switch_launch.dart`), and a
write that does not save is reported there; the switch stays as event 601
reports it. `needsRestart` and `notAutomatic` install nothing. Where the service is not
installed and no block is left the row is absent (`docs/map/platform.md`, the `vpn_service` channel). A portable copy treats the
service as absent even when it is running. The plugin does not report the service stopping. While Connection
is on screen and the window is in front, the row reads that channel every few seconds, and again when the
window comes back in front, so a stopped service disables the row and a service that has started enables it.

The filters outlive the service. Where the service reads as not running, the app asks Windows itself
(`blockHolds`, `windows/runner/kill_switch_block.cpp`): the block holds when the core's sublayer is installed and a
TCP connect to an outside address is refused. The sublayer is looked up first, so nothing is connected on a machine
without it, nor where the filtering engine does not say (the answer is then not known), and the addresses are the documentation's (`192.0.2.1`, `2001:db8::1`), nobody's. A UDP connect is not
refused under the block. The sublayer's key, `outsideTunnelSublayer`, is the core's; the runner holds the second copy.
A refusal without the sublayer is another firewall's and is not said to be ours. With the sublayer there and no network to refuse, the answer is not known and
the switch stays as the service last reported it, or off where it reported nothing. The one wrong answer left: our
filters are installed but disabled by Windows, since the service does not start by itself, while another firewall
refuses the same. While the switch is on, or nothing shows whether the block holds, the service is read every
five seconds, with the window hidden too, and on every return of the window. Windows is asked only while the service
does not run and no VPN is up, since a connect that goes into a tunnel says nothing of the block. A service that runs
again reports to every client that attaches, and until then the switch stays as it was. So «Turn off Glitch kill
switch» in the Start menu clears Home, the tray and the row.

### The Windows hotspot

Windows only; Android and the other platforms see no hotspot. `HotspotService`
(`lib/data/vpn/hotspot_service.dart`) is the only code that touches the plugin's `VpnHotspotChannel`, and
the screens read its `HotspotSnapshot` through `reportedHotspotProvider` (status, devices, capability as app
types). What the user stored is `HotspotRepository` (`app_settings` and `hotspot_blocked_devices`).

- The hotspot's clients never go outside the tunnel while the VPN is up; while it is down they are blocked
  or go out directly by the stored «block while the VPN is off» (on by default). The core applies that on
  its own tunnel events, so the app sends only the wanted state through the channel
  (`setBlockWhileTunnelDown`, `blockClient`); it never signals a tunnel event itself.
- The hotspot is the Windows Mobile hotspot through WinRT, started unelevated; sharing and the block are
  the core's, elevated. A hotspot the core cannot block is stopped by the plugin and reported
  `sharingFailed`, never left running. Hotspot clients are IPv4 only.
- The order at start is `reconcile()` (adopt a hotspot a previous process left, or put the user's own
  Mobile hotspot settings back), `configure()`, `start()`. `configure()` while the hotspot runs restarts the
  access point, so a saved network applies at once. Stopping puts the user's own settings back.
- The switch is stored, so quitting stops the hotspot and the next start brings it back; the switch off
  stops it and the stored network stays. A name and a passphrase are minted on the first switch-on
  (`Glitch 7F3A`, twelve lower-case letters and digits); the passphrase is stored in the encrypted
  database. At most eight devices are blocked (`HotspotService.maxBlockedDevices`); Windows cannot
  disconnect a device, so a block is the core dropping every frame the device sends on the hotspot's
  adapter, by its MAC (Android then leaves the network after a while), and a blocked device stays listed
  while away by the name and address it last had.
- The plugin's failure reasons are mapped once, in `HotspotService`, to `HotspotReason` (named as the `hotspot.reason.*` keys); a start,
  configure or stop failure, or one nothing names, is a failed status with no reason. The capability's
  codes map to `HotspotUnavailableReason`. Screens give both their words.
- The plugin's native stop ends whatever hotspot runs, whoever started it, so the app stops only when
  the channel's state is not `off`: that state leaves `off` only through our own start or `reconcile()`
  adopting ours. A quit or a switch-off with the user's own Mobile hotspot running leaves it running.
- What the app calls on the channel: `refreshCapability`, `reconcile`, `configure`, `start`, `stop`,
  `refreshClients`, `setBlockWhileTunnelDown`, `blockClient` and `unblockClient`. The state resent on a
  reattach and the retry of a state the core did not take are the plugin's.
- A device is blocked in the store and on the channel, or in neither: `block()` reads, refuses a ninth
  (`BlockLimitReached`), writes, then tells the channel. A store that cannot be read is a failure
  `Result` from `start`, `retry`, `setEnabled` and `block`, never an exception.

### Its tests

Routing assembly and split-tunnel derivation decide what leaves the device outside the tunnel, so
neither is done untested: assert where each rule lands per platform, the list type for both routing
modes including a mixed list, an unsupported rule reported as unsupported, and the tier order above.

## Map

Areas: `docs/map/areas/vpn.yaml`.

### Where it is

- `lib/data/vpn/traffic_block.dart` — `TrafficBlockReport` and `TrafficBlockAnswer`, event 601 and
  `setTrafficBlock`'s answer as the app holds them. `lib/data/vpn/windows_service_presence.dart` reads
  whether `GlitchVpnCore` is installed and running, and `lib/data/vpn/service_resume.dart` connects again
  when it is back.
- `lib/data/vpn/vpn_service.dart` — `VpnService`: `initialize`, `connect`, `disconnect`,
  `availableEngines`, `checkLinks`, `ensureLinkVerdicts`, `measurePings`, `updateNotificationTexts`,
  `registerSystemStartHandler`; the one class that holds `GlitchVpnCore`. It registers no
  disconnect-pressed handler: the plugin's default stands.
- `lib/data/vpn/system_proxy_session.dart` — `SystemProxySession`, when Windows points at a System proxy session;
  `lib/data/vpn/system_proxy.dart` is the call to the runner.
- `lib/data/vpn/diagnostics.dart` — the types of a diagnostics run (`DiagnosticsProgress`,
  `ServerCheck`, `DiagnosticFailure`, `DiagnosticsRun`, `DiagnosticsStarter`).
- `lib/data/vpn/diagnostics_report.dart` — `DiagnosticsReport.of`: a run as the JSON file the user saves,
  format `glitch-diagnostics`, `version: 1`. Servers are name, protocol, host and port only, every
  check address is `scheme://host:port`, log lines are `SharedLogLine`s.
- `lib/data/vpn/diagnostics_run.dart` — `startDiagnostics`, the run itself: per server the ping, the engine
  (`sessionEngine` over the server alone; none is `notCarried`), `openRelay` on it (`RelaysNotInBuild` is
  `notCarried`, `RelayRefused` `engineRefused`) and each check address through `CheckClient.get`, the relay
  closed after the server. A server none of whose checks got a status is `ServerFailed` with the first check's
  failure. It keeps each server's last 300 log lines that name the server's host or a check address's host, in
  the report form. The core reports at Debug during the run and returns to the selected level at the end.
  Lines above the selected level go only to the report. A server cut off by a stop stays `ServerChecking`
  in the final progress.
- `lib/data/net/check_client.dart` — `CheckClient.get`: one check address through a server's relay, timed
  to its response headers (`CheckOutcome.connectMilliseconds`: the first connection through the server, its
  handshake included), no redirect followed, its `Location` only judged (`CheckResult.isSentOn`), the body kept
  only as an IP literal of 64 bytes or less, an address on the user's own network refused unrequested.
- `lib/app/system_start.dart` — `onVpnSystemStart`, the connect Android's system start asks for.
  `lib/app/ui_launch.dart` connects when the interface starts. `lib/app/start_with_system.dart` applies
  the stored Start automatically switch. `lib/app/system_start_readiness.dart` is what the update window
  reads about those switches and the permissions they need.
- `lib/data/vpn/routing_rules_service.dart` — `RoutingRulesService.assemble`,
  `ruleSupport`, the offer set per platform (`offerableRuleKinds`).
- `lib/data/vpn/route_targets.dart` — `resolveRoutes`, `routeTargetLinks`, `ResolvedRoutes`: the
  targets a session's `route` rules send to the core, and the rules sent as a block instead.
- `lib/data/vpn/routing_plan.dart` — `groupsInForce`, `planRouting`, `RoutingPlan`, `ServerScope`,
  `RoutingDepth`: what a session reads and where each DNS field comes from.
- `lib/data/vpn/session_routing.dart` — `routingDigest`, `SessionRouting`: what a session took of the routing.
- `lib/data/vpn/link_verdicts.dart` — `LinkVerdicts`, `LinkVerdictCache`, `effectiveFingerprintFor`,
  `verdictBatchesForConnect`: cached per-engine verdicts from `GlitchVpnCore.checkLinks`.
- `lib/data/vpn/engine_support.dart` — the per-engine lists and verdict-driven engine selection.
- `lib/data/vpn/hotspot_service.dart` — `HotspotService`, `HotspotSnapshot`, `HotspotReason`: the hotspot
  (above). `lib/app/hotspot_lifecycle.dart` starts it with the app and stops it on quit.
- `lib/data/vpn/installed_apps_source.dart` — `listInstalledApps()` for the app and process pickers.
- `lib/data/vpn/running_processes.dart` — what runs on Windows now, for the process picker's Running tab:
  `dart:ffi` over `psapi` `EnumProcesses`, `OpenProcess` with `PROCESS_QUERY_LIMITED_INFORMATION`,
  `QueryFullProcessImageNameW` and `version.dll` for the file description, on a short-lived isolate (about
  30 ms warm for 90 executables, seconds on a cold file cache). A process whose path is refused is left
  out; each exe is listed once. Icons come from the plugin's `appIcons` by path.
- `lib/data/geo/` — `geo_transport` (streamed fetch, revalidation, the cap), `geo_fetcher`,
  `geo_reduction` (`reduceGeoFile`, the streaming cut), `geo_wanted_tags` (`geoTagsWantedByUrl`),
  `geo_file_owner`, `geo_blob_store` (held files, scratch files), `chunked_sha256`, `built_in_geo_renewal`,
  `renewed_geo_file` (which release serves), `geo_packing`,
  `geo_reduction` (reads a `.dat` in pieces: the cut, the merge of a half, the `cn` entry), `geo_pipeline` (`buildAssets`,
  `settleHeld`, `pruneStale`), `geo_downloads`, `geo_file_waits`, `geo_group_fetcher`, `geo_rule_validation`, `geo_defaults`.
- The plugin: `pubspec.yaml`'s `glitch_vpn_core` ref; its source in the pub cache.

### Talks to

- data — the rule groups, preferences and geo sources it assembles from (`lib/data/repositories/`);
  `ActiveConnection` (`docs/map/data.md`).
- app-ui — `home_notifier.dart` builds geo and calls `VpnService.connect`; the settings read
  `ruleSupport` and `availableEngines` (`docs/map/README.md`, *Routing reaches the engine*).
- platform — the Android `VpnService` and the Windows service, both inside the plugin.

### Tests

- `test/data/vpn/` — `vpn_service_test`, `routing_rules_service_test`, `engine_support_test`,
  `installed_apps_source_test`, `hotspot_service_test`.
- `test/data/geo/` — one file per `lib/data/geo` source.
- `test/support/fake_vpn_service.dart`, `link_verdicts.dart`, `routing_fixtures.dart`, `geo_dat_fixtures.dart`.

```sh
flutter test test/data/vpn
flutter test test/data/geo
# Over the pinned core, with the core's folder on LD_LIBRARY_PATH (PATH on Windows) and XRAY at an Xray program:
# ci.yml's Engines job fetches both. On Windows xray sends nothing direct to loopback, so those tests fail there.
flutter test test/engines
```
