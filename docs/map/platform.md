<!-- ABOUT: The platform domain: what the app has of its machine — the Android manifest and activity, the Windows
runner and window, elevation, the pickers, and the behaviour still to be ported from history. Its rules and traps,
then its map. -->

# platform

The platforms the app runs on, and that no shared layer assumes one: the opening of AGENTS.md.
Platform branching sits behind `lib/data/vpn/` or a callback a widget is handed
(`docs/map/README.md`, *A capability, not an OS*). The VPN's own platform glue — `VpnService` and
the TUN on Android, the service and UAC on Windows — is the plugin's (`docs/map/vpn.md`).

## Rules and traps

### Android

- **A build through a link to the checkout stops.** `android/settings.gradle.kts` compares the
  project directory with its real path and fails before any task, naming the directory to build
  from. Flutter records outputs by the path text it was given, so a build through a junction or a
  symlink ships an APK without its fonts and native libraries (`windows-host`, *One path to the
  checkout*). The comparison is the path text, because the link and its target are one directory. The
  Windows build has no copy of this check: CMake's real-path lookup does not resolve a Windows junction.
- **The app draws edge-to-edge**: `drawUnderSystemBars()` (`lib/app/system_bars.dart`) asks for
  `SystemUiMode.edgeToEdge` at start, since below Android 15 the window otherwise ends above the
  navigation bar and the system paints it its own colour. `GlitchNavigationBar` makes that bar
  transparent, with no contrast scrim, and sets its icons from the surface's brightness; the status bar
  stays with `GlitchPushedScreen`. Content keeps above the bar through `MediaQuery` padding
  (`SafeArea`, a sheet's own bottom pad), not by the window ending early.
- **Backup and the phone-to-phone transfer are off**: `allowBackup="false"`, which Android 12 and later
  do not apply to a transfer, plus `res/xml/data_extraction_rules.xml`, which names every domain, since
  Android copies each apart. The database key is wrapped by the AndroidKeyStore and cannot travel, so a
  copied database is one nothing can decrypt. `test/app/android_backup_rules_test.dart` holds the list.
- **A copied link, subscription address, hotspot password or proxy login is marked as a secret**: `copySecret`
  (`lib/core/utils/secret_clipboard.dart`) goes through `io.github.glitchvpn/secret_clipboard`.
  `SecretClipboard.kt` sets `EXTRA_IS_SENSITIVE`, which hides the text in the preview from Android 13;
  the Windows runner adds the format `ExcludeClipboardContentFromMonitorProcessing`, which keeps it out of
  Win+V and of the sync between devices. Anything else that is copied goes through Flutter's `Clipboard`.
- **`QUERY_ALL_PACKAGES` stays.** The manifest declares it, with `tools:ignore`, for the app picker.
  A review flagged it as a permission Play polices, where the plugin's narrower `<queries>` for
  MAIN/LAUNCHER would do; it stays because the listing already carries it and was accepted with it,
  and the list it reads never leaves the device. Accepted; do not reopen it.
- The manifest registers `glitch://` as BROWSABLE, so any app can launch the scheme. `MainActivity`
  hands the link of the launch intent and of each new one to Dart over the channel `io.github.glitchvpn/links`; the
  listener (`lib/app/os_link_listener.dart`) is the one way a link from outside gets in: it keeps
  `glitch://` only, reads the link (`readIncomingLink`, `docs/map/data.md`, *A link from outside*)
  and opens the add stepper on its confirmation, or the routing import for a routing profile, or
  toasts a link that carries nothing importable. It never adds anything by itself. The channel is
  our own rather than `app_links`: no dependency, no licence to check, and the Windows runner needs
  the same channel anyway.
- **The app starts the same whoever opens it.** `MainActivity`, the one activity behind every exported door, puts
  `answeredIntent` (`LaunchIntent.kt`) in the intent's place before anything reads it: the action, the link, the flags,
  the notice tapped and the wish to see Home. An extra the app's own parts add is named there, or it does not arrive. Only
  a release does so, since `flutter run` and the profile build take their switches as extras. `LaunchIntentTest` holds which
  parts of an intent the embedding reads, `integration_test/outlives` the start itself. `main` heeds its arguments on Windows alone.
- **A link is handed over once** (`PressHandover.kt`), and so is a notice tapped in the shade. Android starts an activity it makes anew — after it ended the
  process, or closed the activity — with the intent of its first start, and an app opened from the recent apps
  with the task's. So the launch intent's link counts only without a saved state and without
  `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`. Until Dart asks with `takeInitialLink` a link waits in the activity, and
  in its saved state, unless it is longer than the app reads: the engine drops what is sent to it before Dart runs, and the link pressed after Android ended
  the app arrives just then, as a new intent. Of several links pressed before that the last one is taken, and the first
  goes to Dart right after it as a link that arrives while the app runs, so it opens or its toast asks whether to
  (`WaitingLink` does the same on Windows). Nothing more is held, however many come.
- **The camera is the one permission the QR scanner adds.** The camera plugin's own manifest also
  declares `RECORD_AUDIO`, `WRITE_EXTERNAL_STORAGE` and a required camera feature, and the merger adds
  `READ_EXTERNAL_STORAGE` for a library that asks to write and names no target SDK. The app manifest
  removes all three permissions (`tools:node="remove"`) and makes the feature optional, so the merged
  manifest asks for the camera alone and the store still lists a phone without one; `release.yml` fails a
  build that asks for storage. A file the person picks comes through the system's document picker, which
  needs no permission. After a refusal the system
  stops showing its dialog, which the camera plugin cannot tell from a first refusal:
  `MainActivity`'s channel `io.github.glitchvpn/camera` answers `canAskAgain` and opens the app's settings
  page (the QR bullet of `docs/map/app-ui.md`).
- **Two copies of the Windows app** run side by side only where Open under «App already running» asks for it: the installed copy, found beside the
  `GlitchVpnCore` service (`installedCopyPath`), is started with `--beside-another-copy`, which passes over the instance mutex another copy holds. Where
  that copy runs already, its window comes to the front. Whether it connects as it opens is its own Connect on launch.
- **A phone holds the app upright.** `MainActivity` asks for portrait where the display's smallest width is under
  480 dp (`orientationFor`, `PhoneUpright.kt`) and the device is no television, when it is created and again when a
  foldable is opened or closed; a tablet and a television are asked nothing. The request is made in code, by the size of the
  screen at hand. So the window Android draws before the activity runs, the splash,
  takes the way the screen already stands, and on a phone started sideways it turns once. Android ignores the request
  in split screen and in a freeform window, and, for an app that targets API 36, on any display of 600 dp and more.
- **Whether the network carries a limit** is `DeviceNetwork.kt`'s channel `io.github.glitchvpn/network`:
  `isOffline` answers whether the device has no network but a VPN's: one without internet is a network, and one Android
  would not describe counts as one; `io.github.glitchvpn/network_changes` tells, while the app listens, when the last one goes and when the first
  one comes; and `isMetered` answers `ConnectivityManager.isActiveNetworkMetered`, under `ACCESS_NETWORK_STATE`, which the
  manifest already declares. The data layer asks `isMetered` only when the user turned «Background downloads on
  Wi-Fi only» on (`docs/map/data.md`). While a tunnel is up the plugin's service names the network beneath
  it as the VPN's underlying network on every change (B-0678), so the VPN is metered exactly when that
  network is; before that, the VPN lacked `NOT_METERED` even over Wi-Fi (measured on a Redmi Note 10 Pro,
  MIUI) and the answer read metered while connected.
- **Android TV lists and launches the same APK.** Each launcher alias carries `LEANBACK_LAUNCHER` beside
  `LAUNCHER`, so a disguised launcher shows on a television too, and its own `android:banner`
  (`drawable/tv_banner_glitch.xml`, `tv_banner_weather.xml`, `tv_banner_camera.xml`): a layer list of that
  icon's background colour from `res/values/launcher_disguise.xml` and a `_pictogram` VectorDrawable of
  the alias's mimic SVG, centred with the SVG's 32 canvas at the banner's height and no text. A vector,
  so the launcher draws it at its tile's size on any density, where a raster shrunk by the launcher went
  jagged; the SVG's drop shadow is a copy of the pictogram offset beneath it.
  `python -I tool/android/tv_banners.py` writes them from `design/assets/images/mimic/`.
  `touchscreen` and `leanback` are `uses-feature` with `required="false"`.
  `MainActivity`'s channel `io.github.glitchvpn/television` answers `isTelevision`
  (`UiModeManager.currentModeType == UI_MODE_TYPE_TELEVISION` or the leanback feature); Dart reads it once as
  `isTelevisionProvider` (`lib/app/television.dart`), false off Android.
- **Why the process that held the tunnel ended is the `process_end` plugin's channel `io.github.glitchvpn/process`.**
  Every engine registers it, including a headless one. `rememberBoot` stores `Settings.Global.BOOT_COUNT`
  and the process id while a tunnel is up, and the connect does not wait on that write. `read` returns
  those, the current boot count and process id, and the recent `ApplicationExitInfo` records from
  Android 11 (`getHistoricalProcessExitReasons`). The toast matches the stored process id: the same
  process has not ended, and a later process's exit is not the tunnel's. A takeover another VPN
  left is kept until a tunnel starts or the interface shows it. A release before Android 11
  answers that the reasons are unavailable
  (`docs/map/app-ui.md`, *The permission screens*).
- **The battery exemption dialog is the plugin's permission.** The app manifest does not declare
  `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`; the plugin's does. `canRequestBatteryExemption` on
  `io.github.glitchvpn/system_settings` is true only when that permission is held and
  `PowerManager.isIgnoringBatteryOptimizations` is false. Otherwise the app opens its battery page:
  the request intent starts without the permission and shows nothing.
- **The device's name for the device link is `MainActivity`'s channel `io.github.glitchvpn/device`**:
  `deviceName` answers `Settings.Global` `device_name` (what the user set in Settings), or `Build.MODEL` when
  there is none; `platformDeviceName` (`lib/data/net/device_link/link_name.dart`) reads it, and the computer's
  name on Windows with no native code.
- **`memory` on the same `device` channel is the verdict behind Reduce motion**: `ActivityManager.isLowRamDevice`
  and `MemoryInfo.totalMem`. `isWeakDeviceProvider` (`lib/app/reduce_motion.dart`) reads it once per process: on when the
  flag is set or memory is under 1.5 GiB, off on any other platform and on a failed call. A 32-bit userspace alone
  does not turn it on. `reduceMotionProvider` is the stored choice (`app_settings.reduce_motion`, null until the person
  touches the toggle), else that verdict or `systemAnimationsDisabledProvider` (the system has animations off:
  Flutter's `disableAnimations` followed live through a `WidgetsBindingObserver`; on Windows, whose embedder
  ignores the «Animation effects» switch, the runner's `device` channel answers `systemAnimationsDisabled`
  (`SPI_GETCLIENTAREAANIMATION`) and pushes `systemAnimationsDisabledChanged` on `WM_SETTINGCHANGE`, and a
  failed call reads as not disabled); nothing else decides it. While
  the preferences load there is no choice, so the verdict decides, and a stored choice takes over when they
  arrive; `main` awaits the verdict, and the system setting's first answer (`firstAnswer` on
  `SystemAnimationsDisabled`), before the first frame, so both are known by then. On Windows
  `WindowShell` supplies the runner's answer and changes to `MediaQuery.disableAnimations` for every
  route, independently of the stored Reduce motion choice.
- **`canOpenDocument` is on the `documents` channel** (`documentsChannel`, `lib/core/utils/platform_channels.dart`):
  whether an activity resolves `ACTION_OPEN_DOCUMENT` (`MATCH_DEFAULT_ONLY`; `QUERY_ALL_PACKAGES` makes the answer
  visible), a stub (`com.google.android.tv.frameworkpackagestubs`, which Android TV answers with) counting as none, so
  TV18 hides Import from file (`ConfigFilePicker.canPick`).
- **`showKeyboardForced` is on the `television` channel**, called through `keyboardForcerProvider` by a television's
  text field (`TvTypingField`). Android TV's keyboard takes the remote's arrows and OK only when shown forced
  (`SHOW_FORCED`), and Flutter shows it unforced. The call uses the deprecated `SHOW_FORCED` on purpose: do not
  replace it with an unforced show. A forced show can leave the keyboard up after the app is left on API 29, so
  `MainActivity.onPause` hides it, and only after a forced show (a flag the show sets and the hide clears): any other
  keyboard stays up across a consent, permission or file dialog.
- **The television's first keyboard Back is taken before the IME.** `MainActivity` wraps the Flutter view in
  `KeyboardBackWatcher`, and `dispatchKeyEventPreIme` sees the key before the keyboard does. While Dart is watching
  and the keyboard is up, that first Back is taken there: the keyboard is hidden and Dart is told `keyboardHidden`.
  Dart starts the watch with `watchKeyboard` and ends it with `stopWatchingKeyboard` (`KeyboardWatcher`,
  `lib/core/ui/keyboard_forcer.dart`); `keyboardHandled` says the keyboard is no longer one the host should take
  Back for, which is when Cancel and Save are showing or a route covers the overlay. `onPause` clears that too,
  since leaving the app hides a forced keyboard. The host calls Dart on this channel only with `keyboardHidden`,
  and only while that watch is on. The channel has one handler on the Dart side, set before `watchKeyboard` and
  cleared when the last listener stops, so the host's call is not sent with no one to answer it; nothing else sets
  a handler on `televisionChannel`.
- **A diagnostics report is saved through `MainActivity`'s channel `io.github.glitchvpn/documents`**:
  `createDocument` (`name`, `mimeType`, `bytes`) opens `ACTION_CREATE_DOCUMENT`, writes the bytes to the
  file the user picks and answers true, or false when the dialog is closed; a second call while one is
  open answers `BUSY`, a failed write `WRITE_FAILED`, and a phone with no documents UI `NO_PICKER` (the
  pending call is cleared, so the next Save is not `BUSY`); Dart treats every error as the
  save-failed toast. Nothing is written before the user picks (`lib/features/diagnostics/application/report_files.dart`).
  A log or a route list goes to the share sheet the same way, through `lib/core/utils/share_cache.dart`, which
  both use: UTF-8 bytes in `<cache>/records/`, `text/plain`, that folder cleared before the share and, with the
  diagnostics folder and `share_plus`'s own copies (`<cache>/share_plus/`), at launch.
- **The kill switch row's value is the plugin's `GlitchVpnCore.alwaysOn()`**, read in
  `lib/data/vpn/system_kill_switch.dart`: On is always-on with «Block connections without VPN». Android
  tells an app only through `VpnService.isAlwaysOn()` and `isLockdownEnabled()`, which answer while the
  app's tunnel is up and from Android 10, so with no tunnel (or on Android 9) the row has no value. The
  `always_on_vpn_app` and `always_on_vpn_lockdown` secure settings are not an alternative: from Android 12
  they throw `SecurityException` for an app (measured on Android 13, MIUI). `MainActivity`'s channel
  `io.github.glitchvpn/system_settings` opens `Settings.ACTION_VPN_SETTINGS` on the row's tap.
  The same channel's `osRelease` answers `Build.VERSION.RELEASE`: a diagnostics report's `os` is `Android <release>`,
  not `Platform.operatingSystemVersion`, which on Android is the kernel's string and names the firmware build
  (`lib/features/diagnostics/application/os_description.dart`).
- On Android 13 and later `MainActivity` turns off screenshots for Recents on each creation,
  including a launch under a disguise. The user's own screenshots still work.
- Launcher identities are the three aliases under `${applicationId}.launcher.*`, targeting the enabled
  `MainActivity`; the activity keeps the deep-link filter and has no launcher filter. The native
  `LauncherDisguise` channel (`io.github.glitchvpn/launcher`) answers `getIdentity` and `setIdentity` with
  `glitch`, `weather` or `camera`. It enables the replacement before disabling other aliases, persists
  the choice in private preferences, and reconciles an interrupted switch on read. The read-only
  `isDisguised` lets Save and Share omit the `glitch-` prefix from diagnostics, logs and routes,
  including the share sheet's title. The Dart bridge is `lib/app/launcher_disguise.dart`;
  unsupported platforms never invoke the channel.
  At process start, before even a headless service can post, and after an alias change,
  `LauncherDisguise.refresh` sets the plugin's neutral session name and clears tagged notices
  (including failed connects) under a disguise. The ongoing service has no tag. Recents takes
  the alias label in place of Flutter's title. Android still owns the installed app label above
  notifications and in its lists of apps and VPNs (NM103–NM105). Each alias
  carries the `io.flutter.embedding.android.NormalTheme` `<meta-data>` of `MainActivity`:
  `FlutterActivity` leaves `LaunchTheme` for it by reading the component the activity was started as,
  and an alias has none of its own. Without it the activity stays on `LaunchTheme`, whose
  `launch_background` insets the logo 24 dp on every side and the window's padding follows, so the app
  draws 24 dp inside the screen on every edge. Launcher artwork
  comes from `design/assets/images/mimic/`: five legacy densities and adaptive foregrounds on matching
  solid backgrounds, with the source's 32 canvas centred in 72 of the 108 dp adaptive canvas. Glitch's own
  foreground is a VectorDrawable (the pink and blue copies of the mask whole, the cream mask laid over them, so
  the edges are the shapes' own and no seam shows) and its five `mipmap-*/ic_launcher.png` and the picture
  Settings shows among the disguises are drawn from the same outline: `python -I tool/android/launcher_icon.py` writes
  them all. The weather and camera foregrounds are PNGs.
- **The quick settings tile and the launcher's shortcut are `QuickTileService` and `QuickActionActivity`, decided in
  `QuickActionsPolicy.kt` (plain Kotlin, `android/app/src/test`) and glued in `QuickActions.kt`.** Both connect and
  disconnect with no interface. A connect starts the plugin's `GlitchVpnService` with `ACTION_QUICK_START`, a
  system start of its own, so the plugin runs the stored selection in a headless engine (`docs/map/vpn.md`) and
  neither *Connect on launch* nor a disconnect by hand declines it, since the press is the user's. A disconnect calls
  `GlitchVpnService.disconnectFromQuickAction` on the main thread. It cancels even a queued restart before the service
  exists and uses the notification's stop path once the service is up. Thus a second press while
  connecting cancels, from the tile and the shortcut alike. A press while the session is being ended goes to the
  running app over the channel (`stopUnderWay`), which holds the Connect until the stop is done and takes it back at a
  press more, whatever the plugin reports by then. With no app running a press on a tile that offers a connect goes to the
  plugin's service, which keeps it until the core says the session is over and then connects, once however many presses
  came. The tile reads Disconnecting until that start begins, then Connecting. A press on Disconnecting takes nothing
  back, and the notification has no Disconnect until that start begins. The session's state is the plugin's own
  `GlitchVpnService.phase`, read from any thread; a lost link (`LinkLost`) draws as Connecting does and a press then
  disconnects. The plugin announces each change, and the stop of the service whatever ended it (the tile, the shortcut,
  the notification, the app, another VPN's takeover), with the explicit broadcast `com.glitch_vpn.core.SESSION_PHASE`,
  which `QuickActionsReceiver` (declared in the manifest, so it runs with no interface alive) answers by drawing the
  shortcut and the tile again; a restart of the device and an update do the same. The tile is an *active* tile
  (`ACTIVE_TILE` in the manifest): Android binds it for a press and when `TileService.requestListeningState` asks, which
  it ignores for any other tile, so it is drawn right with the shade closed. It holds a reference to itself only while
  Android listens (`QuickTileService.refresh` draws a listening one at once, since Android does not say `onStartListening`
  twice). After a force stop nothing of ours runs and the shade and the launcher keep the last drawing: a press on a tile
  or a shortcut that offers what the state no longer allows only draws it again (`QuickActionsPolicy.pressOn`, `requested`),
  and touches no VPN: a press on Connected is a Disconnect or nothing, never a Connect, though the tunnel is stopping by then. Android starts the process for that press and says `onStartListening` first, where the tile is drawn right, so
  a press within a second of a change of what the tile offers is judged by the drawing before that change (`TileOffer`), including a lit tile
  or a known subtitle from an earlier process (`drawingAtStart`), however often the tile is drawn meanwhile. What the person's own press
  changes is pressed as drawn, so a second press cancels a connect at once. Where that drawing cannot be told, dim with no second line, the press connects only if
  nothing runs, and ends what runs (`pressUntold`). Android listens anew for each press on an active tile, so this is the usual way a press meets
  a stop begun elsewhere.
  `GlitchApplication` draws both as each process starts: a process that died announced no phase, and Android, restarting a
  bound tile after a crash, does not tell it to listen, so the shade would keep saying on and the first press would only
  correct it. Where Android restarts nothing, the drawing stands until a press starts a process, as after a force stop.
  **A press asks for the consent only once it is a connect.** `VpnService.prepare` takes the VPN over from another app
  when the consent is on record, so `QuickActionsPolicy.press` and `requested` return what the press wants and
  `PressRunner` calls `prepare` for `Press.Connect` alone, and only where the selected mode is the VPN (a proxy needs no
  consent and goes straight to the service); no other code in the tile or the shortcut calls it. Without the
  consent the press opens the app with `startActivityAndCollapse` and a `PendingIntent` from Android 14 (the shortcut
  with `startActivity`), on a plain launch intent. `MainActivity` is exported, so nothing outside may ask it to
  connect: the request is a time in the process (`QuickActions.connectRequestedAt`, the monotonic clock), which
  `MainActivity` takes once, as it starts or gets a new intent, if it is not older than 30 s
  (`connectRequestStands`). It hands it to Dart over the channel (`takeLaunchConnect` at start, `connect` on a new
  intent), so an intent Android relaunches from Recents carries none. `HomeShell` runs Home's Connect
  (`connectSelection`: the disclosure, then Android's question) unless a session is live or no server is chosen, after
  the stored selection has been read (`selectionRestored`), since a cold start asks before it is.
  What only the interface knows is sent over `io.github.glitchvpn/quick_actions` `publish`
  (`lib/app/quick_actions.dart`, started in `GlitchApp`): whether a server is chosen, its name (Auto for a pool),
  whether the selected mode needs the VPN consent and the words in the app's language (`home.status.*`,
  `notification.*`, `tray.*`), kept in preferences for a start with no interface. The tile receives Switching from
  Home's shared status and offers Connect while the app finishes cancelling. Both states live only with the Flutter
  engine. Detaching it clears the channel and redraws from the tunnel's own phase.
  Delete data asks Android to clear the publication in memory and in preferences, refresh the tile and shortcut
  and cancel the shade's tagged notices and summary, leaving the VPN status alone. A failure here or deleting an
  alias does not prevent removal of the sealed file and store. The database key plugin
  lists only UUID aliases under this package's database prefix. Deletion takes that explicit list so even a late
  call cannot remove a new store's key (`docs/map/data.md`, *The encrypted database*).
  With no saved server, an idle tile is unavailable and a live tunnel can still be stopped from the tile or shortcut.
  The direction is decided in `onClick`, on what the person
  saw, and a locked phone runs it in `unlockAndRun` through `requested`, so a disconnect with nothing to end does nothing
  and a connect over a live session does nothing. Before the interface has published anything a live phase still draws
  (lit or connecting, no name) and a press ends it; a stored publication with a word missing is read with that word
  empty, never refused whole.
  A long press opens the app through `MainActivity`'s `QS_TILE_PREFERENCES` filter. The shortcut is one dynamic shortcut,
  set on the launcher's alias (`getLaunchIntentForPackage`), that starts the unexported `QuickActionActivity`, which acts
  and finishes; it carries what it said (`connect`) and does nothing if the tunnel has since changed, or while the launcher is
  disguised.
  **While the launcher is disguised** there is neither tile nor shortcut, since both carry the real name and mask. The
  shade keeps the last drawing of a tile whose component is disabled, with Glitch's name and mask, until a reboot. So
  `QuickActions.refresh` removes the shortcut and disables it (`disableShortcuts`, with the system's own message), which
  also reaches a pin the user made, since an app cannot remove a pin; it is enabled again with the real launcher. It draws
  the tile unavailable with the launcher's own label (read off the
  alias) and a plain ring, and disables the component 1.5 s later. Android
  guarantees that a disabled component cannot be bound, so nothing of ours can draw on it; it does not say when the shade
  has shown a drawing, nor that it removes the entry, and `TileService` has no call to unbind (the app only lets go of
  its own reference), so the delay is the app's and what the shade then lists stays the shade's. After the switch back the
  component is put back to its default; MIUI's shade lists the tile again by itself, and where a shade does not, the
  person adds it again from the shade's editor.
  The installer resolves a manifest's `enabled` without a UI mode, so a resource folder for the television never
  matches: `QuickActions.refresh` switches the tile's component off in code on a television (`tileComponent`). A
  shortcut state that is not known (the start of a process) is applied, not skipped, so one left by an earlier process
  goes.
  The tile's icons and the shortcut's are vector drawables written by `python -I tool/android/quick_action_icons.py` from
  `assets/icons_src`. The tile shows the filled mask while it disconnects, as the tray does.
- **Notices are posted by `Notices.kt`, over `MainActivity`'s channel `io.github.glitchvpn/notices`.** Dart decides
  what is posted and in which words (`PlatformNoticePusher`, `lib/data/notices/`, with the texts a
  `NoticePushTexts` supplies); Kotlin draws it. `createChannels` makes the two channels of the app's own
  (`announcements`, which also carries a refused update, at low importance, so silent until the user raises it in
  Android, and `app_updates` at default importance) and deletes `subscription_ending` where it exists, at launch and
  again after a language change, which renames them; the VPN status channel is the plugin's
  (`glitch_vpn_core`, named once in `Notices.STATUS_CHANNEL`, a copy until the plugin exports it). A notice
  is posted with tag `notice` and id `notices.id`, so a second post replaces the first (the plugin's foreground
  notification is id 1 with no tag), under a group summary with id 0. It is `VISIBILITY_PRIVATE` with a neutral
  public version. `post` answers `declined` and posts nothing while the launcher is disguised
  (`LauncherDisguise.isDisguised`, since a notification carries the app's real name) and while the system shows
  none, and Dart records the notice as pushed; `noChannel` leaves it undecided for the next push, which makes
  the channels first. Pushes run one at a time. The headless engine registers `Notices` too, since the push
  posts through it once the interface is gone. An update's sound is the channel's and only a security
  update uses it; any other update posts silent, and the announcements channel leaves the sound to what the user set
  in Android. Reading, dismissing or withdrawing a notice cancels its push: the
  interface calls `NoticePusher.cancel`, and every `push` takes down what is posted but no longer unread and
  standing. A tap opens `MainActivity` with the extra `noticeId`; Dart reads it from `takeLaunchNotice` once Home is up and
  the host calls `opened` after that, each tap once (`PressHandover`). The centre's navigation is the interface's. Text in the shade is plain:
  links as their text, emphasis without its marks (`plainNoticeText`). Settings reads the channels through the same
  channel: `channelStates` answers `sound`, `silent` or `off` for each of the three that exists (the plugin makes
  `glitch_vpn_core` only on its first start, so it may be missing, and below Android 8 none exists), and
  `openChannel` opens Android's page for one (a ROM without it gets the app's notification settings, then its
  details page); `SystemConsents` falls back to the app's notification settings when
  the notifications are blocked as a whole or the channel is missing.
- **The background refresh is `BackgroundRefreshWorker` on androidx.work** (Apache-2.0, as the rest of androidx
  in the app; the library adds `RECEIVE_BOOT_COMPLETED` to the merged manifest, and its jobs survive a reboot):
  a periodic job, every hour within a 15-minute flex, that needs a network, scheduled while a subscription exists
  and cancelled when none does (`refreshAndPushHost`, over `io.github.glitchvpn/background` `schedule` and
  `cancel`). Scheduling preserves the existing cadence with UPDATE. If WorkManager reports an enqueued next run
  more than one period plus its flex ahead of the current time, scheduling replaces the work to recover from a
  clock rollback. Schedule and cancel requests finish in order. A run asks the activity's engine, while `MainActivity`
  has one attached (`BackgroundRefresh.attachedEngine`), to `runDue` on its own database connection; with none,
  or when its Dart has no handler yet, it starts a headless `FlutterEngine` at `package:glitch/app/background_refresh.dart`
  `onBackgroundRefresh`, waits for `done` (nine minutes at most) and destroys it, then tells an attached interface
  `refreshed`, which marks every table updated since another connection's write reaches no stream. The headless
  container never touches the core: `initialize()` would reset the inspector, register the status port again and
  clear the record of the connected servers. `vpnServiceProvider` is overridden to throw, the tunnel's servers come
  from the stored record (`StoredCarriedServers`, read-only, read again at each ask so a session the interface
  starts mid-run is seen), a fetch goes the way the stored choice says (`BackgroundUpdateRoutes`: directly with
  no fallback, through the user's proxy, and through a server not at all: that subscription waits for the
  foreground, since an explicit choice never falls back to direct), and the geo files and the server fallback wait.
  A fetch that reaches no server is not written to the subscription (`recordsNoAnswer`). The run sets the stored language before it pushes. `onBackgroundRefresh` is kept in the build only by
  `main.dart` importing its library. The database opens with
  `PRAGMA busy_timeout = 5000`, since two connections share the file.
  The debug build alone has a receiver guarded by `android.permission.DUMP`. It enqueues the same
  worker as separate one-time work with the same network constraint, leaving the periodic schedule
  alone (`docs/qa/fake-provider.md`, *Walking automatic refresh*).
- An exported component, the disconnect action and the headless entry point are never triggerable
  by another app, and the foreground notification never shows a config.
- **A disconnect the user asked for is process memory** (`packages/hand_disconnect`, channel
  `io.github.glitchvpn/hand_disconnect`). Every engine registers the plugin, including a headless one,
  and a new process starts clear.
- **Whether the device is a television is the `packages/television` plugin's channel `io.github.glitchvpn/device_kind`**
  (`isTelevisionProvider`), which every engine registers: a start with no interface asks it before it reads the settings.
- **Autostart is read on MIUI and HyperOS only**, told by `ro.miui.ui.version.name` or
  `ro.mi.os.version.name`. Anywhere else the read answers `absent`.
- **Whether notifications are allowed** is the one channel `io.github.glitchvpn/notifications`
  (`notificationsChannel` in `lib/data/vpn/system_consents.dart`). Autostart reads it through that
  declaration.
- **Self-update lives in the `github` flavour only** (`android/app/src/github/AndroidManifest.xml`,
  `android/app/src/github/kotlin/io/github/glitchvpn/glitch/SelfUpdate.kt`, with a no-op stub in
  `android/app/src/play/`). The `github` flavour alone declares `REQUEST_INSTALL_PACKAGES`; the `play`
  flavour does not (Google Play's policy). Over `io.github.glitchvpn/self_update` (`selfUpdateChannel`),
  Kotlin answers `supportedAbis`, `canRequestPackageInstalls`, opens `ACTION_MANAGE_UNKNOWN_APP_SOURCES`
  (falling back to app details) and streams the verified APK into `PackageInstaller` with a non-exported
  result receiver. A replaced package reconnects through the plugin's system start (`VpnSystemStart.update`,
  `docs/map/vpn.md`), not through a receiver of this app's. WorkManager stays for the background refresh.

### Windows

- **A portable copy has a file named `portable` beside `glitch.exe`.** Dart and the runner read
  the marker at startup. The copy keeps its data in `userdata` beside the executable and uses
  its in-process core even when the machine's service is running. Minimize to tray on close and
  the first-close notice live in `userdata\tray.ini`. Launch at sign-in uses the copy's own path.
- **The `vpn_service` channel reports the service available to this copy.** The runner
  (`windows/runner/flutter_window.cpp`) answers `presence` on `io.github.glitchvpn/vpn_service` from the service
  manager: `absent` for a portable copy or when `GlitchVpnCore` is not installed, `stopped` when it is installed and not running
  (and when the manager cannot be asked), `running` while it is running or starting. Dart is
  `lib/data/vpn/windows_service_presence.dart`. A test has no runner, so the channel is missing and the
  service reads as absent. `blockHolds` answers whether the Kill switch's filters hold the internet without the
  service (`docs/map/vpn.md`, *The Windows kill switch*): true, false, or null where nothing shows it. `enableDisabled` sets a
  disabled service to start automatically, with administrator rights, and asks for none where it is not disabled or
  is marked for deletion.
- **The `device` channel serves the system's animation setting.** The runner (`windows/runner/flutter_window.cpp`)
  answers `systemAnimationsDisabled` from `SPI_GETCLIENTAREAANIMATION` and, on each `WM_SETTINGCHANGE`,
  pushes `systemAnimationsDisabledChanged` when the value differs from the last one. Flutter's embedder does not
  report this switch. `SystemAnimationsDisabled` (`lib/app/reduce_motion.dart`) holds the channel's single
  Dart method-call handler, and nothing else sets one on it. A channel that carries pushes has exactly one
  Dart owner, since a second `setMethodCallHandler` silently replaces the first.
- **A window nobody sees draws nothing.** The Windows embedder reports no `hidden` lifecycle for
  `windowManager.hide()` (nothing at all) and only `inactive` for a minimise, so a hidden or minimised window kept
  asking for frames, about 240 a second on a debug run. `windowSeenProvider` (`lib/app/window_seen.dart`) is false
  from a start on Windows until its window is about to be shown (`startShown`; for a start into the tray, until the
  `show` event), between `window_manager`'s `hide` and `show` events, between `minimize` and `restore`, and, on every platform,
  while the lifecycle says `hidden`, `paused` or `detached` — on a phone `inactive` too, while a desktop window
  reports `inactive` whenever it is visible and unfocused. A `Timer` does not stop with the app as a `Ticker` does,
  and a running VPN keeps an Android app's process alive behind the lock screen. `WindowSeenTickers`, at the root of `GlitchApp`, wraps the app in a
  `TickerMode` of it, which a debug run measured at no frames and no CPU while hidden or minimised. An animation
  or a clock that ticks on a `Timer` reads `TickerMode.valuesOf(context)` (the comet's orbit timer, the
  recording's countdown) rather than the provider, so nothing below the root asks whether the window is seen.
  The VPN, the tray and the core do not read it.
- The Windows runner's version resource supplies the company and product names for the folder of
  the database and its key (`docs/map/data.md`, *The encrypted database*).
- **`ensureAdmin()` returning false is not an error**: UAC launched an elevated process and this one
  is about to exit. Code that carries on unelevated is the bug. A declined prompt is
  `ELEVATION_REQUIRED` from `connect()`, and the status reason starts with `admin rights are
  required` (`docs/map/vpn.md`, *The plugin is the only way in*). An installed copy never asks: it starts its
  service itself for a VPN connection. Proxy sessions use the app process in both installed and portable copies
  and never start the service. An installed copy asks whether it runs, to learn of a traffic block first.
- The runner answers `presence` and `ensureRunning` on `io.github.glitchvpn/vpn_service`
  (`lib/data/vpn/windows_service_presence.dart`). `ensureRunning` starts a stopped service and waits on a worker
  thread until it reads `SERVICE_RUNNING`, which it reports once its pipes are open; the answer is posted back to the
  window's thread (`kGlitchVpnServiceAnsweredMessage`). `presence` calls a pending start running too. An installed copy
  connects through it, so `ensureAdmin()` is not reached there; the prompt stays for a debug build and a portable copy.
- The installer installs the `GlitchVpnCore` service, which runs as LocalSystem and admits only
  LocalSystem, the Administrators and the user at the console to pipes it publishes under fresh names
  in `HKLM\SOFTWARE\glitch_vpn_core`. A plugin and a service from either side of plugin v0.2.20 refuse
  each other, so the installer ships the service of the same release as the plugin the app pins. The
  service runs the engines out of `%ProgramData%\GlitchVpnCore`, which the installer creates for
  LocalSystem and the Administrators alone; what that means for the geo folder is in `docs/map/vpn.md`.
- The window can be resized, with its shell's frame, or as much of it as its screen holds, as both its default size
  and its minimum. What a
  free resize between and beyond the two desktop frames does is undecided: ask before wiring any
  resize behaviour (B-0033).
- The window is never larger than the work area the runner reports (`windowWorkArea` on `io.github.glitchvpn/device`):
  `_applyFrame`, at the start and at each change of the shell, cuts the frame and the minimum to it and moves the window
  only as far as it overflows, by one `setBounds` call. Full HD at 150 % leaves 672 of the 730. Only the invisible resize
  border passes the sides and the bottom. A maximised or minimised window is not moved. A size set on a minimised window
  is lost: Windows restores the one it had. The interface scale does not change the window's size, and a window dragged to
  a smaller screen keeps its size and its minimum until the shell changes.
- `window_manager` drives one window for the whole process, so two resizes in flight can land out of
  order and leave the window below its new minimum: chain them, so that one failing is reported
  and the next still runs.
- The frame is the client area, and the plugin truncates on the way to physical pixels — the size
  as logical × ratio, the minimum to whole logical pixels first. `windowBounds` rounds both up, so
  the client is never smaller than the frame; where the minimum cannot land on the exact height (an
  odd physical height at 2.0, 1103 at 1.5), the window is one physical pixel taller.
- A window without the system title bar moves only where the app gives it a drag area: the header but
  its four buttons, the wordmark included. A double click there does nothing, since maximising is a
  resize (B-0033). `test/app/shell/glitch_shell_test.dart` and `window_header_test.dart` beside it hold
  where the area lies; that the window moves, only a live run shows.
- A `glitch://` link reaches the app as its first non-switch argument. The first instance answers
  it to Dart (`takeInitialLink`, same channel as Android); a second instance sends it to the running
  window as `WM_COPYDATA` before it exits (`link_forwarding.cpp`). It tries for 5 s, until the window has
  answered: a first instance that is still starting has no window yet, or one busy with the engine, and a link
  that comes before Dart asks is held for it. A request to show the window waits for the first frame
  (`WaitingRestore`): the window is black before it, and after a start into the tray Dart takes the window for
  hidden until it hears `show`, and hears nothing sent before it runs. The start's own show waits for that frame too
  (`revealDrawnWindow`), and the frame for the stored settings and the window's resize to their shell
  (`sizeWindowForFirstPage`), so the window comes once, at its size, with a page on it. Until then a slow computer shows
  nothing: its taskbar button comes with the window. Settings that take longer than `firstPagePatience`, as where
  Windows is slow to unseal the database's key, are not waited for: the window comes with the loader under its header,
  and grows if the stored shell turns out to be the Advanced one. When the first instance quits instead,
  the second gets the mutex and starts itself, with the link. A process started with
  `--glitch-admin-elevated` repeats the arguments of the one it replaces, so its link is left out.
  The window lets that message through UIPI so an elevated window hears an unelevated shell.
  The installers register the scheme under `HKA` / `HKMU`
  because the app installs for everyone. A window's class starts with `GlitchVpnDesktopWindow`
  and includes the executable's file identity. A second instance can find it without opening the
  first process, which may be elevated. A debug build and an installed copy have different file
  identities. A second launch restores the running copy's window and forwards links only to
  a window with the same executable identity. The single-instance mutex is
  `Local\GlitchDesktopInstance`, per session: a `Global\` name could be taken first by another
  user and stop the app from starting.
- The Windows tray is native (`windows/runner/windows_tray.cpp`): Windows draws the menu and the
  first-close notification. The icon follows the connection and `SystemUsesLightTheme`; Explorer's
  `TaskbarCreated` message restores it after a taskbar restart. Run
  `python -I tool/windows/render_tray_icons.py` to regenerate the eight resources from
  `assets/icons_src/glitch_icon.svg` and K49, each size drawn for itself. Their fills are the brand's
  bright colours on both taskbars, not the light theme's tokens, which are darkened for text. The Flutter window and Settings use neither a second
  tray surface nor the icon resources.
- The app's icon on Windows, `windows/runner/resources/app_icon.ico`, is the Android launcher's (#779): the
  executable, its window and shortcuts, Settings › Apps and the installer all take it from that one file. Run
  `python -I tool/windows/render_app_icon.py` to regenerate it from `assets/icons_src/glitch_icon.svg`, each size
  drawn for itself. The icon scripts of both systems share `tool/icons/` (the mask's outline from the vector, and the plate it stands on).
- Closing hides the window with Minimize to tray on close enabled (the default), without stopping
  the VPN, proxy or hotspot. The first such close asks Windows for a notification and records the
  success per Windows user. The runner routes `WM_CLOSE` to the tray before Flutter can treat it as
  an exit request; both Dart entrypoints start this handler through `lib/main.dart`. Tray Quit,
  closing with the switch off, and a Flutter exit request share one VPN stop
  (`lib/app/windows_tray.dart`). After that stop, Tray Quit and closing with the switch off let
  Flutter handle the final `WM_CLOSE`. The runner agrees to `WM_QUERYENDSESSION` without
  stopping anything; on a committed `WM_ENDSESSION` it gives Flutter's exit hooks up to four seconds
  to finish. The VPN gets up to three seconds for startup replay and the stop report together.
  A dead process is a separate case: the service's pipe-close handler must stop the session owned
  by that pipe.
- Launch at sign-in is off by default. Its value is the current user's Windows Run entry: the
  executable path and `--tray`. Each portable copy uses an entry named from its executable path.
  Windows limits the entire command to 260 characters, so a path
  that does not fit is shortened if the filesystem supplies a short name. The runner loads Flutter
  data relative to the executable, independent of Explorer's working directory. A sign-in launch
  opens no window and connects only with Connect on launch on; any elevation is deferred to an explicit connection, so
  where the VPN would need the administrator (no installed service, the app not elevated) it connects nothing and the
  log says `no administrator rights` and the tray raises one notice saying so, unless the window is on screen. A click
  on any of the tray's notices opens the window, on Home where the notice is about the connection, except on
  one sent with `connects`: a sign-in launch with Connect on launch off that finds the Kill switch blocking the
  internet raises «Kill switch is blocking the internet» once, unless the window is on screen, and a click on it
  connects, or opens the window where no server is chosen. An
  elevated relaunch waits for the launching process to release the instance mutex, opens a
  visible window even if the first launch began at sign-in, and connects the stored selection
  whatever Connect on launch says (`lib/app/ui_launch.dart`). An update that found this install's
  app running starts it again with `--after-update` (`afterUpdateArgument`). The window opens as
  it does on a normal launch, and that launch connects once when a session is on record from
  before the update. A later normal launch or deep link
  can reveal the window even across elevation.
- The Wi-Fi hotspot follows the app's life (`lib/app/hotspot_lifecycle.dart`, rules in `docs/map/vpn.md`,
  *The Windows hotspot*). At start, once the core has loaded and with the switch on, it adopts a hotspot a
  previous run left and starts it; with the switch off it stops an adopted one, and never one it did not
  start (the user's own Mobile hotspot). A quit stops it through
  `AppLifecycleListener.onExitRequested` once the runner lets Flutter handle the final `WM_CLOSE`,
  waiting at most ten seconds (`hotspotQuitGrace`). With the hotspot not off, the window is hidden first
  (`hideWindow`, through `quitWindowHiderProvider`), so the stop runs with no window on screen; it is one
  place for the close button, Alt+F4 and the taskbar alike. The switch stays on so the next start brings it
  back. A process killed outright leaves the hotspot running: the next start adopts it, and until then the
  core's block holds only while the core lives. The uninstaller stops it with `glitch.exe --stop-hotspot`
  (`windows/runner/hotspot_switch.cpp`), whether the app runs or not: an engine with no window runs
  `stopHotspotForUninstall` in `lib/main.dart`, which asks the plugin for the stop a quit makes. While a copy at
  another path runs in the session, or one with no window yet, the hotspot is taken for that copy's and stays.

### The system proxy

In System proxy the runner points Windows' per-user proxy at the app's port and puts back what stood there. A miss
leaves a person without internet after the app is gone, so the decisions are plain code over interfaces
(`windows/runner/system_proxy.cpp`), tested with the app dying after every single change, and Windows itself
(WinINET, the registry, processes) is in `system_proxy_windows.cpp`. Dart is `lib/data/vpn/system_proxy.dart` over
`io.github.glitchvpn/system_proxy`: `point(port)`, `restore()` and the runner's own `taken`. When each is called is
`docs/map/vpn.md`, *System proxy follows the session*.

- **The order of a point**: refuse, touching nothing, where the app runs as another account than the desktop's or a policy
  forbids the change, a policy that cannot be read included; start the watcher, before the lock, since Explorer can take
  seconds; refuse where another process holds the lock, or the policy has changed by then; put back what an earlier point left; save what stands there and write the one-time sign-in entry, both
  flushed to the disk; only then write `127.0.0.1:<port>` to the default connection, read it back, and write it to every
  dial-up and VPN one. Each is read again right before its write, and one changed since it was saved is left: the
  default one then fails the point. The policy and the end of the Windows session are looked at right before each write
  too, and undo it whichever connection it had come to. A step that fails puts back what stood there and answers
  `failed`; an error of a dial-up or VPN connection fails nothing. A new port is a leave and an enter. At the port it
  already points at, a point writes nothing: `done` while the setting stands, `notOurs` once another program or the
  person has changed it.
- **One thread for every call**, in order (`ProxyThread`): the window never waits for the lock, Explorer or WinINET. Only
  a start, before its window, and an end, after it, hold the main thread, three seconds each.
- **What is saved** is whole, per connection: the manual proxy and its exceptions, the script's address, automatic
  detection. It is one value, `Saved`, under `HKCU\Software\Glitch\SystemProxy`, written at once or not at all, with
  the port and the process that pointed, and never a login. Every copy and build shares the key, Debug too, so each
  finds what another left. A record that cannot be read is a failure, never «no record»: it is kept, and no point is
  made over it. A damaged one takes the dead address away and leaves no manual proxy, and goes once every connection could
  be listed. One that lost its port too is told by the port this process pointed at, else by an address of this computer
  with our exceptions at a port nobody answers at: another client can write the same exceptions, and its proxy is served.
  A listener answers there from `127.0.0.1` or from every address, not from a single other one. A table of listeners
  that cannot be read counts as served.
- **A setting is ours only when every proxy in it is our address and port**, `http`, `https` and `socks` alike. One that
  names another beside ours is another program's: a point calls it `notOurs`, and it is neither restored over nor cleared,
  though the entry at our port is dead once the app is gone.
- **Our own address is never saved as the person's**: a point first puts back what this copy or another saved. An address
  at the app's own port, with no other beside it, that is still there is another program's that died, or one this app now
  serves itself: it is saved as no proxy.
- **What is excepted** is `localhost`, the exact `127.0.0.1` and `<local>`, the names without a dot: they belong to this
  computer and this network, and the server's end cannot resolve them. `127.0.0.1` is there for programs that do not skip
  it by themselves, since xray dials direct from the network's interface and does not reach it. No pattern of addresses
  is excepted. Windows compares text and cannot tell an address from a name, while the core can: it sends this network's
  addresses direct itself (`localNetworksDirect`, tried on both engines through a router's page, 2026-12-22). A setting
  or a record with the longer list of builds of before 2026-12-23 is still ours to put back.
- **The setting is watched while it is ours** (`proxy_thread.h`, `registry_changes.h`): Windows tells the proxy's thread
  of a change under the account's `Internet Settings` key, the thread reads the setting, and where it is no longer ours
  the runner calls `taken`, once. Our own writes come from the same thread and still point at us when it looks. Windows
  keeps the notice through a sleep, so nothing asks again on resume. While the setting is held, a watch that could not
  be set and a read that failed are tried again every three seconds, so a change is told late rather than never.
- **A restore** touches a connection only while it points at our port. A script, automatic detection or an exceptions list
  changed since is kept; the exceptions are compared as a set, since Windows' own dialogs move `<local>` to the end. A
  connection that cannot be listed is never taken for a deleted one: its record stays. It does nothing while the process
  that pointed still runs, unless that process asks. Only Windows' own word that the process ended, or that its id is
  another's, counts as an end. Where Windows does not say, for an elevated one above all, the volatile key `ThisSignIn`
  decides: it is made before the record and goes when the account's registry unloads at a sign-out or Windows stops, so
  without it the owner is of an earlier sign-in and gone, and with it the restore waits. No time is compared. It tries
  three times, a quarter of a second apart. Then the record and the sign-in entry go; after three failures both stay, and
  it answers `failed`. While a policy keeps Windows on per-machine settings, looked at before and after each read, it
  touches nothing, keeps the record and answers `policyForbids`. Nothing tries again by itself while the app lives.
- **The lock** is a mutex of the account, `GlitchSystemProxy`, in every session and open to it elevated or not, as the
  record is. It is in a private namespace whose boundary is the account's SID and medium integrity
  (`windows/runner/account_mutex.cpp`), which Windows opens to that account's ordinary and elevated processes only. Each
  process keeps it open from its first turn to its end, since the namespace goes with the last that does; one that could
  not open it tries again at the next turn. After five seconds a point refuses, and a restore goes on without it: a person at a dead port
  is the worse harm. Such a restore looks at the record again right before each write, stops if it is another's by
  then, and deletes neither the record nor the sign-in entry.
- **The watcher** is the same executable started through Explorer (the desktop shell's `ShellExecute`), one per app
  process. Task Manager's End task ends an app with its own children of the same executable, and End process tree
  with every child; a process whose parent is Explorer lives through both (walked on Windows 11 build 26300,
  2026-12-22). It waits for the app to end, restores only what that app saved, and exits. Explorer that does not answer
  in five seconds, or a session without it, fails the point; it is asked once, and a late answer counts for the next
  point. Explorer starts it unelevated. Where Windows does not let it wait for an elevated app, it exits and leaves the
  setting alone; for an administrator's own account it did wait (walked, 2026-12-22).
  The app does not open itself to it, since whoever may do that may read its command line, which can hold a subscription
  link.
- **The sign-in entry** is `RunOnce`'s `!GlitchSystemProxy`. Windows deletes it within a second of running it, whatever
  comes of the command (the same walk), so a restore at sign-in that leaves a record starts
  `glitch.exe --keep-system-proxy-sign-in=<process>`, which waits for it to end and for Windows to delete the entry, and
  writes it again: the plain restore, once, where the owner is gone, or the owner's own entry where the app had connected
  before Windows came to it. Windows forbids a `RunOnce` command to write its own entry again without end, so the second failure is the last.

| What ends | Who restores |
|---|---|
| The session (disconnect, an error's end, a point that failed, a change of the port or the mode, quit) | Dart, through `restore()`; the window's end once more |
| The app's process, killed or crashed | The watcher, `glitch.exe --watch-system-proxy=<process>`, with no window and no engine |
| The app and the watcher together, or an elevated app the watcher may not wait for | The next start of any copy, before its window; else the next sign-in |
| The Windows session | The runner at `WM_ENDSESSION`, while it asks Dart, four seconds for both; a point under way stops waiting and writes nothing more, and a later one is refused. What does not make it is the watcher's and the sign-in entry's. `WM_QUERYENDSESSION` changes nothing, since another program may still stop the sign-out. The watcher is set to end after the app |
| Power | The sign-in entry, `glitch.exe --restore-system-proxy-at-sign-in`, and at the sign-in after it `--restore-system-proxy` |
| An update or an uninstall | Each signed-in account's own watcher, in the five seconds it has while Setup ends the app; then Setup, once its files are in place, or the uninstaller, once, with `glitch.exe --restore-system-proxy` for the account it runs as (`docs/map/release.md`, *The installer*). It never opens another account's registry |

Left uncovered:

- **The executable is gone before anything restored**: a portable folder deleted or moved, or an uninstall that
  runs as another account (another person's, or an administrator whose password a standard user was asked for), after a
  crash or a power cut that no watcher outlived. The sign-in entry names a missing file, and Windows
  drops it. Another copy puts the setting back at its start; without one the person turns the proxy off by hand, in
  Settings › Network & internet › Proxy › Manual proxy setup › Edit, «Use a proxy server» off. The app keeps nothing
  outside its folder to cover this (the person, 2026-12-22).
- **An elevated app that crashes or is killed, where the watcher may not wait for it**: its setting is put back at the
  next start of the app or the next sign-in. Its own orderly end, and a sign-out, restore as ever.
- An id that a process we may not open took again within one sign-in, after an owner that ended without restoring: the
  setting waits for a start after that process ends, for the next sign-in, or for the next connect in System proxy. A
  second session of the account, or a program that holds its registry, keeps the key past a sign-out, and the wait goes on
  with it, at the latest until Windows restarts.
- The watcher that did not start, or died: Explorer's answer does not show that it runs, and nobody watches it. A crash
  after that waits for the next start or sign-in.
- A second restore at sign-in that fails, a power cut before the entry is written again, or an entry that could not be
  written within three seconds: the next start of the app. An entry of the second try that Windows runs while the app is
  connected is not written again, and a power cut in that session waits for the next start too.
- An update that stops halfway after it closed an app whose watcher had died: the next start or sign-in.
- A setting the person or another program changes in the instant between our last look and our write, in a point or a
  restore: Windows has no write on condition.
- An app that points in the instant between the last look and the write of a restore that goes on without the lock.
- A service of this computer asked for by another loopback address (`127.0.0.2`, `[::1]`), from a program that hands even
  that to the proxy: xray does not reach it, mihomo does.
- An app that hangs without ending, until it is ended.
- Programs that do not read this setting, which go past the proxy: services and others on WinHTTP's own
  (`netsh winhttp`), Firefox with its own proxy or none, a browser whose policy or extension sets one, and command-line
  tools that read `HTTP_PROXY`.
- Programs of another account running during an uninstall may hold the old setting until they start again.
- A dial-up or VPN connection made in Windows while connected, or that refuses the change, is not pointed.

### Pickers and plugins

- A widget takes a platform action as a callback and never imports a plugin; the root wires the
  plugin in.
- A `process:` rule carries the exe's basename alone, because the dialer matches names, not paths.
  `listInstalledApps()` reads what the registry knows and misses portable binaries, which is why the
  process picker offers a browse for the file.
- A text file read through the system dialog goes through `pickTextFile` (`core/utils/picked_text_file.dart`),
  which refuses a file over the caller's cap before it is read. Windows offers text extensions and checks the
  picked path's length first. Android does not use the plugin's picker, which reads a whole file into memory
  before Dart sees it: `openDocument` on the `documents` channel raises `ACTION_OPEN_DOCUMENT` for every file
  (a MIME filter hides a WireGuard or AmneziaWG `.conf` the system gives no type). It takes only a `content` URI
  whose provider resolves, after any `userId@` prefix, to another app's package, refuses a file whose
  `OpenableColumns.SIZE` is over the cap, and reads at most the cap plus one byte where the provider reports no
  size or a wrong one, giving up on a provider silent for 15 s, on one that takes over 60 s in all, and on an
  out-of-memory. It answers `{bytes}`, null for a closed dialog, or the error `TOO_LARGE`, `READ_FAILED`,
  `NO_PICKER` or `BUSY`; the first two are an unreadable file and the others pick nothing. A file over the cap or
  not UTF-8 is unreadable, and the television and Routing's New group say so like a paste. On Windows the picked
  path is opened once and read, across short reads, to the cap plus one byte. No copy of the file is left in the
  cache.

### Battery

Battery usage is asked after the system ends a
tunnel the app did not, and from Settings › Connection. The exemption dialog needs
`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, declared for both flavours; a start that fails opens the
app's battery page (`openAppBattery` on `io.github.glitchvpn/system_settings`). Xiaomi's Autostart
opens MIUI's autostart list, and the app's info page when that list cannot be opened.

### Live runs

Which changes have to be seen on a real system: AGENTS.md, *Finishing the work*; that this kind of machine builds and
runs the Windows app: AGENTS.md, *Environment*. Running the
app is the `windows-host` and `android-device` skills.

## Map

Areas: `docs/map/areas/platform.yaml`.

### Where it is

- `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/**/MainActivity.kt`, `LaunchIntent.kt` beside it,
  `android/app/src/main/kotlin/**/PhoneUpright.kt`,
  `android/app/src/main/res/`, `android/app/build.gradle.kts`, `android/*.gradle.kts`.
- `packages/database_key/` — the Android keystore side of the database's key (`docs/map/data.md`, *The encrypted database*).
- `packages/hand_disconnect/` — process memory of a disconnect the user asked for, and the notification of a failed connect.
- `packages/process_end/` — the boot count, the process id and a takeover flag stored while a tunnel is up.
- `packages/television/` — whether the device is a television.
- `android/app/src/main/kotlin/**/Quick*.kt`, `lib/app/quick_actions.dart` and `android/app/src/test/` — the tile and the
  shortcut.
- `android/app/src/main/kotlin/**/Notices.kt`, `BackgroundRefreshWorker.kt`, `lib/data/notices/` and
  `lib/app/background_refresh*.dart` — the shade and the background job.
- `lib/app/launcher_disguise.dart` and `android/app/src/main/kotlin/**/LauncherDisguise.kt` ? launcher identities.
- `windows/runner/` — `main.cpp`, `flutter_window.cpp`, `win32_window.cpp`, `account_mutex.cpp`, `kill_switch_block.cpp`,
  `link_forwarding.cpp`, `system_proxy.cpp`, `system_proxy_windows.cpp`, `Runner.rc`; `windows/CMakeLists.txt`; `windows/tests/`.
- `lib/app/desktop_window.dart` — the window's frames, minimums and controls.
- `ios/` — the future target, kept building.

### Talks to

- vpn — the plugin carries `VpnService` and the Windows service.
- release — the installer registers `glitch://` and installs the service; the manifest's
  `applicationId` `io.github.glitchvpn.glitch` is the store's.
- app-ui — the window's frames come from the shell mode.

### Tests

What only a device in the hand shows is held by `tool/devices/`: a phone maker's own rules for an app off the screen, its
sleep and its restart, a Wi-Fi that goes, the television by its remote, a subscription sent from one to the other.
`dart run tool/devices/run.dart` builds the app under an id of its own, runs every check on the phone and the television
attached over adb and on one Wi-Fi with this computer, gives them back without the app and prints a table; nobody presses
anything. It takes no provider's address: the server is the test's own. The phone's sleep and restart need its PIN in
`GLITCH_PHONE_PIN`, and read `not run` without it. The PIN is typed only while Android says that the phone is locked and
the lock's own field has the focus. On MIUI the app is switched on in Autostart, on the page a person would use: without it
MIUI starts nothing by itself after a crash or a restart. Its name there is «Glitch under test», so no other Glitch is
touched. The set is started before a release, never by CI: a runner of a public repository would run anybody's code on that
computer. A Windows that sleeps is `tool/devices/windows/windows_sleep.ps1`: it takes a virtual machine to hibernation and
back, on each engine, with Kill switch on and off, and reads its packets; for the seconds after a wake, which `pktmon` does
not see, a program that insists on the PC's own adapter has to be refused. Windows tells its programs of that sleep, stops
them with its adapters, and its clock jumps, as with a closed lid. It does not show Modern Standby, where a laptop's network
can stay up while programs are held, nor Wi-Fi that has to find its access point again. The tile's and the
shortcut's decisions are `android/app/src/test/kotlin/**/QuickActionsPolicyTest.kt` and the one handover of a link or a notice
`PressHandoverTest.kt` beside it, run with
`android/gradlew :app:testGithubDebugUnitTest` (stop the daemon after), and `test/app/quick_actions_test.dart`.
The system proxy's decisions are `windows/tests/system_proxy_test.cpp`, its lock `account_mutex_test.cpp`, the Kill switch's block without its service
`kill_switch_block_test.cpp`, which only reads the filtering engine, and the way of a link from a second instance to the
first `link_forwarding_test.cpp` beside it, in a CMake project of its own that the app's build does not include: `powershell -NoProfile -File windows/tests/run.ps1`. It changes no setting of the machine. CI runs it
on its Windows job (`docs/map/release.md`, *What CI runs*).
