<!-- ABOUT: The app-ui domain: lib/app, the features, the shared kit in lib/core/ui, the theme and the icon font,
with the widget tests and the goldens. Its rules and traps, then its map. -->

# app-ui

The design every screen is held against: `docs/map/design.md` and the `glitch-design-system` skill.
Load the skill before building or reviewing any screen; it holds the geometry, the type scale, the
components and the containers, and this file does not repeat them.

## Rules and traps

### The window grows before the larger shell is drawn

- The tree draws `drawnShellModeProvider`, not `shellModeProvider`: growing, the larger shell waits
  for the window's resize to land, since drawing it in the smaller window overflows its columns;
  shrinking, the smaller shell is drawn at once. A phone and a television have no window to wait for.

### The desktop's content panel

- `ContentPanel` (`app/shell/content_panel.dart`) is K2's `bg` panel on the shell's `surface`: no line between it
  and the header, the rail or the status bar, and a clip of 16 where two of them meet. A screen draws no edge of its
  own against them.
- Its fades are drawn there for every page, by the panel's scroll behaviour, over each vertical scroll view that is
  not inside another: under the header once one that reaches the panel's top has moved, over the status bar while one
  that reaches its foot has more below. They are painted from the position, so they stand from the first frame, and give
  way to a keyboard's focus ring under them. A page adds none of its own.

### Names that came from outside

- A server's name, a provider's name and a host that came from a link or a subscription are drawn
  through `serverDisplayName` (`data/server_display_name.dart`) or `displayedText`
  (`core/utils/untrusted_input.dart`, one cut, `maximumDisplayedText`). They drop format characters
  (category Cf, the zero-width and bidi ones) and controls, and a server's name that is nothing then
  falls back to its address (`hostAndPort`, an IPv6 host bracketed). The stored value is never
  rewritten: the share link reads it, search reads it and the drawn name both, and a rename starts
  from what was drawn. A new place that draws such a value goes through them.

### A server's protocol

- A server's protocol is drawn through `ProtocolLine` (`core/ui/badges/protocol_line.dart`), given the
  server's `rawLink`: a selected TLS layer (`reality` or `tls`) follows the protocol in its colour,
  before the muted transport. Plain socks and http proxies and VLESS links without either encryption
  layer carry `UnencryptedMark`. An HTTPS proxy reads `https` without the mark. The advanced table's
  Protocol column passes `compact` for the glyph with the word in its tooltip. A line from the core's
  report alone has no link and reads `http` with the mark.
- K8 shows `hysteria` with the declared protocol or `udp`, and `hysteria2` alone, both in QUIC green.
  It shows `mieru` with the first binding's protocol and `ssr` for ShadowsocksR in the colour of `ss`.
- A link that turns the certificate check off carries `TlsUnverifiedMark` in the same slot, only where the
  caller passes `marksUnverifiedTls`: the confirmations before a server is added and the server's details, never
  a server list, Share or Send to TV. `skipsCertificateCheck` (`data/sources/share_link_server.dart`) reads the
  link as the core's converters do. TUIC's `disable_sni` turns the check off too. A link that pins or names
  the certificate is still checked.
- K11 and K33 put the ping at the end of the name line so K8 can use the full text block on the second
  line. In a combined line the name or provider yields to K8.

A document in Share uses the Glitch import link for the QR code. Copy and system Share give
one Clash proxy or one Xray outbound with the current name. A chain travels as a single Glitch
import link so a recipient cannot accidentally use its first server without its dependencies.
When the code is too large, the text is still available up to the receiving app's limit. A document with
no room for the name the user gave is shared under the provider's.

Entries of an answer that did not read are told by the toast of Update, of one subscription or of all
(`toastRefusals`), and under the facts of step 4 (`AddedSubscription.refused`). An update the schedule runs says nothing.

### Where code lives

- A feature folder holds `application/` (Riverpod notifiers and their state) and `presentation/`
  (screens and widgets), and `data/` for a repository only that feature uses; a repository two features
  use lives in `lib/data/repositories/`. `application/` never imports `presentation/`.
- A widget used by more than one feature lives in `lib/core/ui/`. A feature never imports another
  feature: shared code moves down into `lib/core/` or `lib/data/`.
- Every table with resizable columns draws through one widget (`core/ui/`). `ResizableTable` takes the table's `StoredTable`
  key, its `TableColumn`s in drawing order (one `TableColumn.rest`; `TableColumn.fixed` for a column that holds its
  content's width) and the width its padding, gaps and end cell take, and mounts a `TableColumnLayout` through
  `TableColumnLayoutScope`: it resolves the widths, keeps the live drag in state and writes on release. The head is
  `GlitchTableHead` (captions by column id, K5's `ColumnHandle` on the edge of each resizable column, centred on its
  gap with a 24 hit zone), and a line puts each cell through `layout.cell(id, child)`. An edge belongs to the
  resizable column lying away from the rest column, so dragging it narrows the rest column. A feature added to the
  table (hiding a column) goes into these three files, not into a table. The Routing Inspector is the second
  table (`InspectorTable`, `InspectorColumns.of`, ids `host`, `source`, `inbound`, `outbound`, `rule`, one stored
  set for both windows): in the simple window it is `compact` (no Source or Inbound, Host 168 by default) and the
  strip is two lines under `ConnectionStrip.oneLineWidth`, three under `twoLinesWidth`.
- Providers are generated — `@riverpod`, never written by hand. Dependencies arrive through
  `ref.watch`: no global singletons, no `get_it`.
- One immutable state class per notifier, with a named case for everything the screen draws. "Not
  loaded yet" and "loaded and empty" are different states: the design draws them differently.
- Subscriptions to core streams live in notifiers and are cancelled in `ref.onDispose`; the core is
  reached through `VpnService` alone (`docs/map/vpn.md`, *The plugin is the only way in*). Nothing
  platform- or engine-specific sits in `application/`: a notifier asks `lib/data/vpn/` for a
  capability, never which OS it is on.
- `ref.read(provider.future)` on an autoDispose provider gives it no listener, so it can be disposed
  before the future completes. Hold a listener for as long as the future is awaited, and reproduce a
  failure of this kind before fixing it.
- Files are `snake_case` after their primary class; providers are `<thing>Provider`, notifiers
  `<Thing>Notifier`, states `<Thing>State`.
- The app's version comes from the bundle (`package_info_plus`), read in `main()` and handed to the
  graph as a root override, never a constant kept by hand.

### A provider's notice text and its links

- A provider's text is read by `parseNoticeMarkup` (`core/format/notice_markup.dart`) for italic (`*` or `_`), bold
  (`**` or `__`) and `[text](address)`, and for nothing else; an unclosed mark is text, a bare address is text, and
  a link whose scheme is not http or https is its text alone. `plainNoticeText` and `styledPlainNoticeText` are the
  forms without marks: nothing else strips markup.
- `NoticeText` (`core/ui/notice_text.dart`) draws the spans (Fira Sans Italic and Medium Italic are bundled) and is
  the only place a link in a provider's text opens from: the centre's card (`NoticeCard`) hands each to
  `showLinkWarning` (`core/ui/link_warning.dart`), never straight to `openExternalUrl`, and an address written bare is text.
  Its bubble of the whole address shows on a long press (touch), after the pointer's
  500 ms rest or while Tab holds a link (desktop), and while the D-pad holds one (television); a link is a stop of
  the focus order on the desktop and the television only.
- The warning is F13's dialog in `GlitchDialogTone.leaving` (both buttons ordinary) over `LinkAddressScope`: the host
  on a line of its own, the address wrapped and scrolling past 2.5 lines. The television opens `TvLinkWarning`, a
  screen with the address's QR code and Close, which opens nothing.
- The in-app toast is `GlitchToast.pushed` (raised through the messenger's `showPushed`) over `showNoticeToast` and
  `showSeveralNoticesToast` (`features/notifications/presentation/notice_toast.dart`): the title, the kind's glyph
  where the notice is the app's own, the text with its bold and italic and a link as its text, the timer standing
  under the pointer, and on the desktop its place under the bell. The frame is `info` for an announcement and for several notices at once, `error` for a refused update. `NoticeToastListener` (wrapped round `HomeShell`)
  raises it for what `PlatformNoticePusher` hands over through `noticeArrivals`: a notice a refresh recorded while
  the app is on screen, on every platform (a desktop has no system shade, so `postsToSystem` is false there and the
  pusher only hands over); a new version carries no action
  (its own window tells of it). While the centre is on screen the notice stands at the top of the history.
  The drawer reports this through `noticeCentreOpenProvider` and the TV centre reports through
  `tvNoticeHistoryPresenceProvider` while its history is on screen (neither a sub-level nor a pushed screen over it).
- Android's shade takes the same text as plain text with `styledPlainNoticeText`'s ranges, which `Notices.kt` makes
  `StyleSpan`s of; no markup crosses the channel.

### Launcher disguise

- K14's Interface page ends in `SettingsMimic`, a block of its own whose tiles stand on the row (NM59), the confirming dialog over the page (NM60). `HomeShell` supplies Android's
  read/select actions through `SettingsScreen` and `PhoneSettings`; the feature imports only the shared
  `LauncherIdentity` value. Without those actions the row is absent. A tap on a tile other than the one in use first asks in a neutral F13
  dialog (NM35: the app closes and, only while a session is up, followed as the question stands, the VPN or the proxy stays on — walked on the phone with the tunnel up, the process and the tunnel
  survive the switch). NM99 names the Home screen. Before either disguise, even from the other one,
  NM100–NM102 say Android still shows Glitch in notifications and the app list. Returning to Glitch
  needs no such warning. Cancel leaves the disguise. No platform channel is called on
  Windows. Identity tiles wait for native confirmation, block overlapping switches, and reread the
  identity after a failure; errors show localized copy, never native exception details.
- The tile artwork in `assets/images/mimic/` copies the design SVGs. The adjacent PNG previews preserve
  the SVG filter effects; Android's launcher resources derive from the same approved artwork
  (`docs/map/platform.md`, *Android*).

### The Wi-Fi hotspot

- Windows only, on the desktop shells (K37, flow H); the phone, the tablet and the television draw nothing, and
  `HotspotService.isSupportedPlatform` is the one test for it. The switch is the last row of the connection-mode
  block (`HotspotSwitchRow`, K15), in every mode. Simple's Connection tab holds that block, and the kill
  switch's block under it where the service is installed; advanced keeps the connection rows under the mode
  block, the kill switch the first of those rows. In a proxy mode the kill switch's row stands only while the
  switch is on (*Settings in two depths*).
- While the switch is on and the system can host a hotspot, `hotspotShownProvider` adds `ShellDestination.hotspot`
  to the desktop rail before Settings (`ShellDestination.of(mode, hotspotShown:)`); a failed start keeps the item,
  since the screen says why, and the phone's and the television's bars never take it.
- The screen (`features/hotspot/`) reads `hotspotScreenStateProvider`: `HotspotLook` is the plugin's phase told by
  the tunnel and the block switch. Name, password and band change only in the «Wi-Fi network» drawer, which holds
  them as a draft and writes them together on Save (a running hotspot restarts on every write); Save is enabled for a
  changed, valid name and password, the band offers only what the adapter reports, and the password stays masked
  until its eye is pressed or it fails to read.
- Block is disabled once `canBlockMore` is false; the pages draw no words for the limit, so `hotspot.blockLimit`
  is the disabled button's tooltip. The panel's limits are `HotspotService`'s constants, held to the plugin's checks by a test.
- While the kill switch is on, «Block connections without VPN» is held on and disabled, with
  `hotspot.blockLockedByKillSwitch` as its line. The stored block is not written; it shows again when the
  kill switch is off. The screen reads `windowsKillSwitchProvider` from `lib/data/vpn/windows_kill_switch.dart`.
- A screen test gives `pumpScreen` a `FakeHotspotService.supported(...)` as `hotspot:`; without one every screen
  sees an unsupported service, whatever machine the test runs on.

### Receive from TV

- Settings › About has a row of its own under Support on the phone and both desktop shells (`ReceiveFromTvGroup`),
  opened through `onReceiveFromTv`, which the app shell supplies as it does the wizard (`lib/app/receive_from_tv/`),
  since it joins three features and a feature never imports another. The television has none: it sends.
- One container, the F6 sheet or the F12 drawer, holds the address and code form (`core/ui/link_form.dart`, the
  form Send to TV uses too), the wait, and what arrived. A
  report is the diagnostics result with «From <TV>» over its summary (`diagnosticsResultContent(receivedFrom:)`);
  logs and routes are K31's preview without its Hide app names row (`receivedRecordsContent`).
- The container opens on empty Address and Code with the focus in Address and Connect disabled (DM6; Send to TV the
  same, AM24). On the phone `LinkForm` carries the «Scan QR code» link (`scanner.title`) at the right end of
  `deviceLink.codeSource`, dropping under it at the left where both do not fit whole; the link opens the one scanner a
  step deeper with ← back to the fields (AM34), as K7's QR does. `DeviceLinkInput` holds that scanner for both steps
  (`offerScanner`, `openScanner`, `leaveScanner`, a `QrScanFlow` as in the top bar's sheet), so what it reads goes
  where a scan from the top bar goes and the destination replaces the form: a TV's code of either direction hands over
  to Send to TV's choice or Receive from TV's wait, an expired code or a TV not reached stands in the scanner's camera
  place, anything else is `scanner.notGlitchCode`. A stepper whose Send to TV step is untouched, at its
  scanner or its empty fields, is idle for `AddConfigFlow`. Typed fields make it busy for a link from outside only: whatever
  its scanner reads replaces the step with the typed address and code.
  The camera exists where Add
  configuration's QR has one (`hasCamera`, the one `qrScannerProvider`); the desktop shells get no link and no scanner.
  There is one `QrCamera` (`features/home/application/qr_camera.dart`), drawn by one `QrCameraView`
  (`presentation/qr_camera_view.dart`): it makes one opening at a time and hands a text on only while it reads.
- A TV's address stands under its name wherever the name is drawn (To, Receiving from, From; K38): `LinkPeerLine`
  and `LinkPeerHost`, the host without its port in `codeS` `mutedFg`, never cut. The name and the host travel as one
  `LinkPeer` from `LinkedTv` through the flows, so no screen draws a name without its host. A TV that sent no name
  keeps an empty `LinkPeer.name`, and `linkPeerName` draws it as `deviceLink.tvName` («TV»: AM31, DM11), so the host
  reads once, under it.
- A device link from outside (`IncomingDeviceLink`, `glitch://link/<direction>/<address>/<code>`) fills a step
  and connects nothing: `to-listener` opens Send to TV and `from-listener` opens Receive from TV, with the address
  and code in the fields and the scanner closed (`LinkFormController.fill`), until the person taps Connect. The television ignores it: it is always the listener and has no Send to TV.
  An untouched step of the link's own direction (its scanner or empty fields, no link) takes it and closes its
  scanner; otherwise the link opens its own step (`openIncomingLink`).
- A link from outside never closes, replaces or stops what the person has begun, wherever it stands
  (`openIncomingLink`). It is left out, and one toast of `OsLinkListener` asks whether to open it, with what is lost:
  `configImport.openLosesInput` over something typed or chosen, `configImport.openStopsDiagnostics` over a running diagnostics,
  `openLosesReport` over a report not saved or shared, `openLosesReceived` over a config that arrived on a television,
  `openEndsTvLink` over a link to a TV, `openDropsPrevious` over another link's confirmation, a routing import or a first
  fetch, and `linkWarning.title` alone where none is true, such as over a question (`openLinkQuestion`).
  Open gives up what was begun with no further question (`giveUpWorkBegun`: a first fetch is stopped as by «Stop adding?»)
  and opens the link as over nothing. The toast holds the last link alone and forgets it when it goes; there is no queue.
  Open takes no press for `GlitchContainerMotion.externalInputGuard` after the toast comes, and a further link with the same words
  changes what the button opens and starts the time over, with the toast in its place (`GlitchToastMessenger.show`'s
  `fromOutside`). On the television the toast takes the D-pad, as every one with an action; on the desktop the keyboard
  reaches no toast, and closing the panel is the way.
- «Begun» is known in two places, which a tapped notice asks too: `isTransferInUse` for the add stepper, the
  device-link steps, the top bar's scanner while it connects and the television's typing, receiving and file picking, also where the step on screen
  does not show it; and `holdsInput` of the open containers (`workBegun`), which is a panel's `holdsChoice`, else its close
  guard, ← or a field edited since it opened (`EditedField`). A dialog that asks counts, news does not; a television's
  screen counts by its guard and its fields. A panel with a pick or a stored value to change gives its own `holdsChoice`.
- Over anything else a link opens as a panel does. Over a finished add stepper (step 4, TV84, and Send to TV's sent state), as with the desktop's +, the stepper
  closes and the link opens in a new container, which holds input so a press begun on Done never becomes an Add
  (`AddConfigFlow.canCloseSummary`, `OpenAddConfig.closeSummary`). While the Stop chosen over the summary is deleting
  the subscription, the stepper holds what was begun.
- The Kill switch's «Keep kill switch on?» on Windows is never closed by a link, since that would turn it off: the last link
  that came waits until it is answered (`killSwitchQuestionProvider`), and then opens or asks as any other.
- The link whose confirmation is on screen says nothing when pressed again, and the television ignores a device link.
  `OsLinkListener` reads one link at a time, and of those that come meanwhile only the last after it.
- What a link opens on the television stands over the screen that was there and returns to it (`_runTvAddFlow`).
- A step opened or filled from outside takes no pointer or key input until its transition has ended and
  `GlitchContainerMotion.externalInputGuard` after it (`ExternalInputHold`, which the container's route releases
  through `GlitchPanelContent.onInputTransitionEnded`, and `GlitchPanelContent.inputHeld`). The transition is the
  route's and the body's own swap in a sheet (`GlitchBodySwaps`, reported by the body's switcher), whichever ends last;
  a drawer swaps at once, and stands from 99 % of its way (`GlitchContainerMotion.drawerStands`), before its spring has
  run out. A tap meant for what stood there, Add, is not taken by what arrived, Connect. A key held past the end of
  the hold does nothing until it is pressed again (`InputHoldKeyFilter`; the television's `TvKeyMap` swallows every
  repeat of OK), or its repeats would show and hide the address of the subscription that arrived. The
  add stepper holds for a Send to TV step, a confirmation and a field filled by a link (`holdInput`, from
  `showAddConfig`), and the routing import for a link's profile (`RoutingImportFlow.holdInput`); each step holds for
  its own fill (`DeviceLinkInput`).
  The guard's timer fires late when the UI thread is busy, and an OK pressed before the screen was shown is then still
  queued, so the hold does not end with the timer: it sends one message on a channel nobody handles and ends when the
  platform's answer arrives (`GlitchContainerMotion.externalInputBarrierTimeout` at the latest). Input the platform
  delivered before that round trip is queued on the UI thread ahead of the answer and reaches the held screen, which
  ignores it. Never compare a key's `timeStamp` with a clock, a frame's or another event's: on Android it is
  milliseconds read as microseconds (`KeyEmbedderResponder.java` sets `event.getEventTime()`, `platform_dispatcher.dart`
  reads `Duration(microseconds: …)`), so a comparison holds the D-pad and Back dead app-wide.
- Send to TV from a config's own options (B-0559; SM23–SM26, SS16–SS18, SP13): an own server's menu reads Rename,
  Edit config, Share, Send to TV, Delete and a subscription's Account, Support, Details, Send to TV, Delete (`serverMenu`,
  `providerMenu`; the `onSendToTv` callback is what offers it, so the television and a provider's server pass none, and
  the group of own configs has no address to send). The item opens `SendToTvFlow` with a `presetChoice`: the config is
  chosen from the start and stands at the top of the body, drawn from the store by `_PresetConfig` (name, then the server
  count or the protocol, no radio), through the form and «To <TV>»; no list is drawn and Send is enabled after Connect. The
  phone's and the simple desktop's picker hold the step in place of the list (`_OpenSendToTv` in
  `server_selection_panel.dart`, ← returns); the advanced table opens it in a drawer of its own without ← (`showSendToTv`).
  `SendToTvFromOptions` holds the step that is current and is published in `OpenAddConfig.sendToTvFromOptions` until it
  leaves, so the one router sees it: `_openDeviceLink` counts its step among the open ones (an untouched step takes a link
  from outside and keeps its config, a typed or linked one makes the link ignored and nothing closes), the app's scanner
  host `newStep` makes a preset step for a to-listener code (`SendToTvFromOptions.newStep`), and `handOver` gives it to
  the container (`adopt`) instead of opening Add configuration. A from-listener code goes to Receive from TV as from
  anywhere. A preset config is dropped (`retain`) only once the store has answered and no longer holds it. Closing the
  picker ends the link at once (`_OpenSendToTv.close`) without notifying, so the step fading out does not swap back to the
  list; ← ends it and shows the list.
- What arrived is the TV's, so it is read strictly before anything is drawn (`docs/map/data.md`), nothing of it is
  written before Save, Copy or Share, a report not yet handed over asks «Discard the report?» on every way out,
  and leaving closes the link. Whatever fails after the link opened, or arrives unreadable, returns to the form
  with the typed values and an expired code on Code, since the TV's code is spent with its one transfer.

### The shells

| Shell | Frame | Navigation | Selection and add flows |
|---|---|---|---|
| Mobile | 390×844 | the 120 bottom `app-bar` | a sheet |
| Desktop, simple | 744×730 | the 56 left rail | a drawer |
| Desktop, advanced | 1180×730 | the 56 left rail | the same drawer, beside inline tables and detail panels |
| Television | 960×540 | the compact F5 pill in the lead column | Home itself: the shelf of providers and the open tile's servers |
| Tablet | 1280×800 | the F5 pill in the band over the main column | Home itself, as on the television; a drawer for every container |

- **A desktop window can be lower than its frame**: a short screen cuts it (`docs/map/platform.md`). A page scrolls what
  does not fit, and Connect and the header stay in view. At an interface scale of 1.25 or 1.5 the frame's width holds less
  too: Advanced routing stacks the groups over the content as on the phone (`AdvancedRouting.contentMinimum`), and the
  status bar's traffic bar gives way to its words. `test/app/short_window_test.dart` holds the pages at those sizes and
  `simple_window_width_test.dart` the drawers. The Advanced window at 1.5 is not held: its Home
  has no room for the details column.
- **The desktop's header is the window's own** (`GlitchTopBar`, K1): all of it but its four buttons drags the
  window, the wordmark too. The wordmark stands over the middle of the page (`hasRail` is false on the first
  run, which has none), and its right edge stops 24 short of add. Add and the bell are
  `GlitchButton.windowHeader`; minimise and close are `GlitchSurface` cells whose signs are painted on whole
  physical pixels, not app icons. While the window is not in front (`windowInFrontProvider`) the header's
  content is at 0.5, a button under the pointer whole. The phone's header is another layout in the same
  widget.
- **Two questions, never «desktop»** (`ShellMode`). `isWide`: the layout has room for a column beside the page, so a container
  is a drawer (`showGlitchPanel`, the stepper's `fillSheet`, the panels' slivers) and Settings keeps its detail beside its list.
  True for the desktop shells, the television and the tablet. `isDesktopScope`: the tokens are the pointer's or the remote's
  (`density != touch`): rows of 40, small controls, hover, the desktop's forms and dialogs. True for the desktop shells and the
  television, false for the phone and the tablet, which draw the phone's forms at touch size. A new check asks one of the two,
  never «not the phone».
- **The tablet's window chooses it** (`ShellMode.forWindow`, K36): a touch device's window of at least
  `ShellMode.tabletMinimum` (840×480) is `tablet`, otherwise `mobile`, so a phone on its side, a tablet in portrait and a split
  screen keep the phone's shell and an unfolded foldable gets the tablet's. A desktop window and a television never change shell
  with their size.
- **The tablet's Home** (K36, `lib/features/home/presentation/tablet/`) is the television's page at touch density, built from the
  same parts where they have no focus in them, which are named for Home and live beside it, not in `tv/`: `HomeHero` (its focus
  and key relay are optional, and it takes the slot and the width), `PoolPaneHead`, `CountryServerList` (`room` 0, no ring to
  leave space for, and `physics` that keep it pullable) with `CountryListLayout`, `CountryServers` and `CountryHead`, and from
  `shelf_tiles.dart` the shelf's `ShelfTile`, its content (`ShelfTileContent`, `touch` for the tablet's padding), `ShelfFade`
  and `ShelfThumb`, and the choice's tile. What a finger changes is new: `TabletShelf` swipes, `TabletCountryColumn` scrolls the
  list on a tap, and the row is the phone's `ServerChoiceRow` with `onPing` (the pulse button beside the star), `onPage` (a
  row on `bg`: `surface2` and `surface3` under a pointer and a press) and `connected`. The open tile is
  `openProviderTileProvider`, not the page's state, so a window that turns to the phone's shell and back finds it open. What a
  tap on the list's parts does, the model of the open tile, its head, its Auto row and its server rows are
  `provider_servers.dart`'s (`ProviderServersState`, `ProviderServersModel`, `ProviderPaneHead`, `ProviderAutoRow`,
  `ProviderServerRows`), which Home with Play draws from as well (*Home with Play*). The
  pane's facts, its Update and Ping all running, and its empty pool are `pool_pane.dart`'s, which `TvHome` draws from too;
  the numbers the two grids share (the band, a tile's height and gap, the fade, the thumb, the gutter, the column gap) are
  `TvLayout`'s, which `TabletLayout` reads.
  Its pane has the search, which the television has not (`OpenTileSearchField`, under the head): inside the open provider
  (`serversMatchingIn`, `ProviderListArea.found`), and on Auto's tile across every server (`EveryServerResults`, which the
  desktop's Home with Play draws too). The shell keeps the page's size under the keyboard, so while the field is typed in
  over it the shelf and the head are offstage and the lists end above the keyboard. The lead and the main column are
  separate traversal groups, or Connect takes turns with the rows by height.
  `TabletShell` is the band (the logo over the lead, the F5 pill inline, Add, QR and `HeaderBell`) above a `TabletPage`, and
  seats the right drawer between the status bar and the keyboard (`ContainerRegionInset`, TB15). The shelf's row bleeds to the
  screen's edge over the page's padding, and its thumb floats under the tiles, taking no room (`TabletShelf`).
- **`WindowShell`** (`lib/app/window_shell.dart`) stands above `MaterialApp` and hands its builder the shell the window holds. It
  watches the view's size only for a touch device, where `ShellMode.forWindow` can change the shell, and runs the builder again
  only when the shell changes, so a resize that leaves it alone rebuilds nothing: a desktop's or a television's window is not
  watched at all. A test that needs the shell to follow its window passes `windowDevice` to `pumpScreen`, which stands one above
  its app as `GlitchApp` does.
- **The tablet's Settings and Info** (`tablet_settings.dart`, `tablet_info.dart`) are a `TabletPage`: a lead and a main column.
  Settings lists the sections in the lead (`TabletSettingsSections`, over `SettingsSection`,
  `settingsSectionsProvider`, `requestedSettingsSectionProvider` and the `shownSettingsSectionProvider` drawn from it, with `SettingsSectionRow` for each row in the same
  order as the television) and draws the shown one's blocks as the phone does, from `settings_blocks.dart`
  (`InterfaceBlock`, `ConnectionBlock`, and `AboutTab`, which the phone's About section draws too); Routing is a section, with no screen
  pushed. Info keeps K22's card in the lead and, in the main column, the Logs and Routing Inspector tabs with the stream's
  actions (`LogsStreamActions`, `InspectorStreamActions`), the one-line `TabletLogsToolbar` or `TabletInspectorToolbar` (the Inspector's recording stands on the tab line, with its
  actions) and the phone's rows (`LogsView`, `TouchInspectorBody`). The tablet and desktop share `info_tabs.dart`'s tabs.
  A log or connection opens in the F12 drawer. `RecordDetailsOpener` (`record_details.dart`) holds the selected
  record; the desktop and phone Info states and `TabletInfoMain`'s state mix it in. The phone's shell in a window
  wider than the sheet holds its content in a centred column of `GlitchSheet.maxWidth`, with the header and the
  navigation across the screen.

- **The television** (`ShellMode.television`, chosen when `isTelevisionProvider` is true and read before the
  first frame in `main()`) is the desktop's scope of the tokens at a fixed `ShellMode.televisionScale` 1.25,
  whatever «Interface scale» says (`ShellMode.scaleFor`), with `GlitchDensity.television`, whose
  `focusWidth` is the others' 2 (2.5 dp at the scale) and whose `focusOffset` is 0, the ring flush on the element where the others' is 2
  (`GlitchMetrics.focusWidth`, `focusOffset`). `GlitchFocusRing` is the one ring: it, its `reach` (offset plus width), its inner
  ring and the visor's ring read them, so a sheet, drawer, field or menu reserves the ring's room; the round elements keep 2
  (`focusOffsetRound`: the Reduce motion power button through `GlitchFocusRing.around(round: true)`, and the visor's `clear`). Only the
  shelf's tiles, the Add tile with them, grow on focus, to `TvLayout.tileFocusScale` over `GlitchMotion.stateDuration` (one `AnimatedScale` round each tile's `TvFocusFrame`, so the
  ring follows the grown tile), and not under `reduceMotionProvider`; rows, buttons and the navigation do not scale, and
  `TvLayout.focusRoom` (6) holds the ring and the tile's growth whole at a column's or a scroll view's edge (TV104 and TV105
  draw the first and the last tile focused there). `TvFocusFrame` wraps a node and draws its ring with `GlitchFocusRing.above`, so the next row of a
  list never covers it (the ring is laid out a frame after its element, so an element that changes its size with
  the focus, as the navigation pill's item names itself, draws `GlitchFocusRing.around` instead); the overlay cuts that ring to its scroll view's viewport, widened at the sides by the ring's reach so
  a row as wide as its list keeps its whole ring, and Logs' and the Inspector's lists end in the fade's height of room
  (`TvFocusBox.clearBelow` keeps a reached row above `TvMoreBelow`). A list in a focus room has its fade inside
  `TvFocusRoom`, at the foot of the box that clips the content, through `TvFocusRoom.fading`, never beside it; a card that
  clips its own content carries the fade inside the card (the licence text's `TvMoreBelow` over `surface2`), and Home has one
  fade over the page. The fade stands only while its `scroll` is short of the end and fades out at the end (a list
  that fits has none); a server row on Home ends in the ★ and ping-button slots, and the
  ping-button slot opens and shuts with the list's hold of the D-pad on the countries column's fold (`TvServerRow.listHeld`),
  moving the aligned pings with the text block. It stays open while a row's options or a dialog from it are up; a server row draws its ring
  with `GlitchFocusRing.above`, over a country's pinned head. `isWide` and `isDesktopScope` are both true for it, so a container (a drawer, a
  dialog) takes the desktop's form; `isTelevision` tells it apart. The grid, the shelf's and the rows' numbers are K32's and K33's own
  pixels in `lib/core/layout/tv_layout.dart`, each multiplied by the scale where it is drawn.
- Its pages are `lib/app/shell/tv_shell.dart` (the title-safe area, 48 and 27) and, on Home,
  `lib/features/home/presentation/tv/`: `TvHome` holds the order of the D-pad and Back, `TvFocusHub` one
  `FocusNode` per `TvSpot`, `TvShelf`, `PoolPaneHead`, `CountryServerList` the pieces. **The D-pad moves by spot,
  never by position** (`_move`; K32 and K33 write the order); an arrow with nowhere to go is still
  consumed, or Flutter's traversal wanders to the nearest widget. A node whose widget is not built cannot take
  the focus, so `_go` first unfolds the shelf (folded into its strip while the focus is in the list) or
  scrolls the lazy list to the row (`CountryListLayout` knows every offset). That is why a held arrow does not lose
  the focus on Home's list, which is not a `TvLazyWalk` list: the rows are of one height, the nodes belong to the
  hub and not to the rows, and `tv_home_held_arrow_test.dart` holds it with key repeats faster than frames. A
  step among the rows and the countries rebuilds only the two rows it moves between and, across a country's border,
  the two country items whose «in view» flips: each row listens to its three nodes and each item to its node and to
  `_countryInView`, and `_onFocusMoved` rebuilds the page only when the focus changes place (`_placeOf`: the rows
  count as one, the countries as one), so a step costs the same in a list of 300 servers as in one of 3
  (`tv_home_rebuild_test.dart` counts the rebuilt `TvServerRow`s and `TvFocusFrame`s). A widget that reads the hub in
  its own `build` is rebuilt by the page only on such a change: give it a listener on its own nodes, or it goes stale. Back is the root route's `PopScope`
  (the system's pop reaches it however the key arrives): list → shelf → mascot → the exit dialog, and the
  navigation is not a level of Home. Focus is never lost: `_keepFocus` returns it to the mascot, or to the
  empty state's button.
- **The shelf's tiles are groups** (`serverGroupsProvider`): Auto across every provider,
  Favourites when listed and the providers by last use (see [group visibility](data.md)). An open list
  keeps unstarred rows with their outline until the user leaves. Each tile's id is its `GroupKey` (Auto's is `'auto'`). Only data-derived names can run on
  focus. The shelf's Auto can wrap its scope caption to a second line. One list serves any group: a pinned
  Auto under the head when it has more than one server, chosen by `selectGroupAuto(key)`, and the rows by ping,
  each picking with `pickedFromOf(key)`. A group
  whose pool spans providers (`poolsAcrossProviders`) is one flat list with no countries column and names each
  row's owner (`namesOwnerOnRows`). The Auto control and its refresh and ping actions share a line (TV81–TV83).
  Each action takes focus independently on the right. A group with no subscription offers ping alone.
  The tile's check and a row's selection are asked of `HomeState.choiceIsIn` and `choosesServerIn`, so a server
  picked from Favourites checks Favourites alone.
- The F4 mascot's focus, from a remote or a keyboard, is `VisorFocusRing` (`core/ui/visor_focus_ring.dart`): the
  band between the visor's silhouette grown by the hairline and the ring's clear and grown by the ring's width, cut
  into an image once per size like `BakedSvg`. It stands in a `bg` halo: the gap inside the ring and
  `VisorFocusRing.defaultHalo` outside it are painted `bg` up to the hairline, so the ring reads on the connected
  dog's fg art; F1's ring elsewhere has none. `ConnectButton.remoteFocus` lets `MascotLook` keep it mounted and only its visibility
  follows the focus; a keyboard mounts it while it stands.
  F4's hover is the frame's colour cycle while it lasts and the label's glitch once as it begins, never while
  connecting. A pointer's hover plays it on every shell; on the television (`GlitchDensity.television`, not a
  tablet) the remote's focus on the mascot plays it too, since a remote has no hover. `GlitchFocusVisibility.showAlways`
  draws every ring from the first frame, since a remote has no pointer to turn them off.
- `TvKeyMap` (`lib/app/shell/tv_key_map.dart`) stands above the navigator in `MaterialApp.builder`, so every
  route (drawer, sheet, dialog, pushed screen) has the arrows as `DirectionalFocusIntent` and OK, Enter and the
  D-pad centre as `ActivateIntent`. A node's own handler runs first, so Home's order wins. A text field that
  types stands outside this layer (`TvTypingField`), and on the television none is typed in its row: a
  field is a stop whose OK opens the typing overlay. A screen with an order of its own (Home) keeps
  it in node handlers (`TvKeyRelay`, `TvFocusHub`); every other screen takes this layer and adds no key code.
  The layer swallows the key repeats of OK (Android sends them from 500 ms on) on every screen, so a press held
  past the one that moved the focus never activates what it landed on.
- **Settings on the television** (K35) stands on `TvShell`'s two slots: `lead`, the sections
  (`TvSettingsSections`: Interface, Connection, Routing, Notifications, About), and
  `body`, the section's rows (`TvSettingsMain` inside `TvSettingsScreen`, which `HomeShell` chooses on the television).
  Notifications holds the centre and its levels. Other sections use a plain `TvList` of `TvSettingsRow`s. The shown
  section asked for is `requestedSettingsSectionProvider` (`shownSettingsSectionProvider` is the one drawn), set by a section's focus arriving, so ↑↓ in the lead turn the
  rows at once. A page and its shell talk through `TvPageScope`: the lead registers `leadEntry`, the node ↓ and OK
  in the navigation enter and Back from the body returns to, and the body's first control is read when → is
  pressed, since a section may draw its rows a frame late. Back climbs body → lead → navigation → Home
  (`_TvPageState._back`). A row with a value and › opens its choice in place of the list (`TvChoiceLevel`: the section's
  name, the title, K16's radio rows; Language, App theme, TLS fingerprint, Routing mode, DNS server are the
  `TvSettingsChoice`s), and → on a row of that list acts as OK (`TvSettingsRow`, for the rows inside a `TvList` only: TV18's
  rows open on OK alone). `TvSettingsMain` holds the open choice and
  the node of the row that opened it (`TvChoiceHost`); while one is open it sets `TvPageScope.bodyBack`, which
  `_back` runs in place of climbing, and ← and Back return to that row; ↑ from the first option goes nowhere. A pick
  closes the level, waits for the row to hold the focus, and only then raises K16's toast (the routing levels hand their write to `TvChoiceController.close(routingWrite:)`, and the main column, which outlives the level, reports it), so the toast's
  fall-back lands on the row. A list longer than the column fades and keeps a reached row above the fade. Split
  tunnelling, the licences and the diagnostics stay screens. Connection's HWID is `TvHwidRows`, the switch and
  Change HWID with the number as its value, always drawn since the television has no Advanced depth. The rows are `TvSettingsRow`/`TvFocusBox` in
  `lib/core/ui/tv_settings_rows.dart`: one focus node a row, a row inside a `TvList` filled only under the D-pad, the ring outside
  and flush, the controls inside drawn for the eye and excluded from focus. A text field in a list is a stop the D-pad passes without raising the
  keyboard, and a field a remote types is never typed in its row: OK opens K34's overlay
  (`showTvTypingOverlay`, `lib/core/ui/tv_typing_overlay.dart`), a route over the screen with the scrim, a panel
  holding the field's label and the field, and the system keyboard under it. The caller keeps its own value and rules
  and hands the overlay a `commit` that answers a `RemoteTypingOutcome` (`lib/core/ui/remote_controls.dart`): written closes it, left alone closes it as
  Cancel does (an empty link or Custom; an empty check address removes its row and is written), and refused keeps
  it open with the message the field shows and brings the keyboard back. The first Back hides the keyboard. On
  Android the host's `KeyboardBackWatcher` takes that Back before the IME, hides the keyboard and tells the overlay
  (`keyboardHidden`, `docs/map/platform.md`); where a keyboard reports an inset, the overlay also learns the hide
  from the inset falling to zero. Either way it shows Cancel and Save with the focus on Save and tells the host the
  keyboard is handled, so the next Back is not taken for it. While a route covers the overlay the host is told the
  same, and a hide it reports is ignored until the overlay's route is current again. A second Back or Cancel closes
  without writing. The field in the panel is a `TvTypingField` (`lib/core/ui/tv_typing_field.dart`): while the
  keyboard is up it is shown forced each time the field gains the focus and when OK reaches the app while it holds
  it (`keyboardForcerProvider`, `lib/core/ui/keyboard_forcer.dart`), which is the only way Android TV's keyboard
  takes the remote's arrows and OK, and the app's own D-pad order stands aside for the field (↑ ↓ ← → and OK are
  answered not handled), so a key the keyboard leaves, the end of a row, moves the caret through the embedding and
  no arrow leaves the field. While the overlay's keyboard is hidden, by the host's Back or the inset alike, the
  field gaining the focus does not show it (`onKeyboardRequest`, the overlay's gate, and the field read-only, since
  a focused editable asks the system for the keyboard itself, unforced), the arrows are the app's again
  (↑ from the buttons reaches the field, ↓ from it goes to Save), and OK on the field brings the keyboard back. The
  field is F2's config editor, so a link longer than the panel scrolls inside it under the thin thumb, and its
  message line is reserved. A check address is a single-line field with the
  keyboard's Done, and a row the user just added opens the overlay at once; a row that stays takes the focus back, even
  one just added. A row that the save drops (empty, or a
  duplicate) passes the focus to the next row, or to the add button after the last, and one added and not kept goes
  again. Routing's DNS server screen (TV39) lists Custom last, with the address saved as its second line; OK on it
  types in the overlay with the formats line, a reading address is stored and chosen together and returns to the
  row, and an emptied field saved clears the stored address, as the phone's field does, and leaves the choice. The order inside main is by position (`traversalDescendants`), never
  by geometry, because the lead stands beside it. What a row opens is a screen, `pushTvScreen` with `TvScreen`
  (the band: the way back, the title, actions; → and ← walk it), with no transition; popping returns the focus to
  the row that opened it. A screen under another takes no focus, whatever arrives on it: a stop's `autofocus` and
  `TvScreen`'s own first focus wait until its route is on top. Inside a `TvScreen` ↑ and ↓ step by the element tree's order for the fixed stops; a lazy
  list (`lib/core/ui/tv_lazy_list.dart`: split tunnelling's apps, Logs, the Routing Inspector, Licences, the diagnostics result's servers) is one
  stop of that order and walks its own rows, since a row ahead of the focus may not be built. The screen makes a
  `TvLazyWalk`, calls `update` with the rows' identities (the item's own, never its index; `tvIdentityKeys` for
  entries with none) on every build, wraps the list in a `TvLazyAnchor` and builds each row as a `TvLazyRow`
  (not a `TvFocusBox`, whose own reveal would race the walk's). A press moves a heading, and the focus follows
  once that row is laid out, the list scrolling toward it a frame at a time; while it does, the ring is on the row
  the focus left, or on none (the focus waits at the anchor) and OK does nothing. ↑ from the first row is the one
  press the walk does not take, so it goes to what the screen puts above; `enter()` puts the focus on the row last
  stood on if it is in view, else the first in view (→ from a neighbouring column, ↓ from the stop above). A move lands only while the focus is on the anchor, on one of the walk's rows or on no one: a press that went to the lead, a dialog or a toast drops it. A
  listing that changes keeps the focus on its item. A lazy sliver builds its first row even when out of view, so
  built rows are not a run: never read "built" from a `FocusNode`, whose `context` outlives its row. A focused stop that is not a `TvFocusBox` (a button) is wrapped in
  `TvRevealOnFocus`, or the column does not scroll it into view (its `revealWith` brings the control's block, title and top edge, in with it). On the television `GlitchSurface` changes its fill at once: a remote steps
  faster than the 200 ms fade. A pop that follows a write checks `ModalRoute.isCurrent`, since a second OK can
  arrive before the write returns.
- **Info on the television** (K35, TV31) stands on the same two slots: `TvInfoLinks` in the lead (the Logs and
  Routing Inspector rows, entry Logs; ↑ from the first goes to the navigation) and `TvInfoMain` in main, which
  `HomeShell` chooses on the television instead of `ConnectionInfoPage` (K22's card, no focus). `info_toolbar.dart` is not
  used there: it overflows at 1280x720. The Logs row opens `pushTvLogs` (TV32): the level (one stop, ← and →
  step it) over K23's rows, each row a stop that does nothing, since a record's details and Share are not on
  the television; the rows are the desktop's `LogRow`, `LogsTableHead` and `FollowingList`. Both screens pass
  `TvScreen(main: false)`, so their table spans the safe area as the band does and the lead column's indent is
  not taken; `TvFocusRoom` gives the ring its room without narrowing the table. Logs leaves the Component
  column out (`withComponent: false` on the head and the rows). The Inspector row opens `pushTvInspector`
  (TV36): `InspectorOutcomeTabs` in one focus stop that ← and → step through `InspectorFilter`, over
  `InspectorTableHead` and `InspectorRow` (`lifted` is the remote's focus, no `onTap`), with the Rule column
  only while `InspectorState.reportsRule`. The screen watches `inspectorControllerProvider`, a view over
  the session's `InspectorRecording`, so leaving TV36 by Back or the way back, or the app being hidden, stops
  no recording. The recording's `RecordingStatus` and `RecordingButton` end the tabs' line, each its own stop
  (`TvFocusBox` over a button drawn for the eye): → from the last tab reaches the button, ← returns, ↑ from it
  goes to Send (the way back while Send is off), ↓ from either enters the list, and ↑ from the list's first row
  returns to the stop ↓ left. The button's node is one for Start recording and Stop, so the focus stays on it
  through a start, a stop and a recording that runs out; it opens on it before the first recording, when the
  tabs and Send are off, and on the tabs otherwise. The rows are `InspectorTable`'s `FollowingList` inside
  `TvLazyAnchor`: it holds still while a row has the D-pad, and when the tabs go off under the D-pad it goes to
  Start recording. It opens at the end, so `TvLazyWalk.enter` lands on the first row in view, not the first
  row; a test that walks from the first row scrolls to the start first (`scrollListToStart`). Info's
  Routing Inspector row (`TvSettingsRow.detail`) carries `RecordingClock` while a recording runs (TV80).
- **A subscription with no servers on the television's Home** (TV191 to TV193): its pane is `TvNoServersBody`
  (`features/home/presentation/tv/tv_no_servers_body.dart`) under a head with the last and the next try: the reason, what the provider
  said with its support address as text, Delete and Update. With no server stored anywhere Home is that page (`_onlyEmptySubscriptions`),
  opened on the subscription added last, the focus on Update and ← leading to the navigation, since the mascot rests, or to the mascot
  while a session runs (`_connectTakesFocus`), which leaves for Update once it is over; «Add configuration»
  stands only where no subscription is stored either. The pane does not scroll, so the provider's words are cut to the
  lines the support address and the buttons leave them. A try takes Delete away and leaves the focus on Update; when the servers come it goes
  to Connect (`_afterLeaving`). Beside a provider with servers Home is the usual one, and the empty one's tile says the reason.
- **Adding a config on the television** (K34, TV18 to TV22): the shelf's add tile and the empty Home's
  button call `pushTvAddConfig` (`features/home/presentation/tv/tv_add_config.dart`), not `showAddConfig`. It
  owns one `AddConfigFlow` for the whole walk, built as the phone's is (the routing handler, the reader
  `pastedLinkReaderProvider`), and registers it in `openAddConfigProvider`. TV18 lists Receive from phone or computer, Import from file and Type a
  link. Receive from phone or computer is TV19, `TvLinkScreen`
  (`core/ui/tv_link_screen.dart`, which the sending screens reuse): the listener opens on entry and closes on every
  way out, the strip and Back and the app going to the background included (TV22 is what the person finds on return).
  An arrival leaves the code at once and is classified by `readReceivedConfig` without filling the editor (blank
  or unreadable text closes the code with `configImport.malformedLink`, a crypt link with
  `addConfig.cryptUnsupported`). Only while TV19 still stands does it open the confirmation (TV152–TV156) or,
  for a routing link, return to TV18 and hand off to the routing import. A closed code
  offers New code, in focus, and a new code opens a new listener. A TV that cannot listen (`LinkCannotListen`) shows the same card with the
  `wifi_off` glyph and `deviceLink.noNetworkHint` under the reason (TV69, TV70; every sending screen too). While a proven
  peer is served (`peerNames`) a card with the loader and `deviceLink.receivingFrom` or `sendingTo` stands in the QR's
  square, through the reading of what arrived too; the line under it, the address and the code dim to 0.4 and leave
  the semantics tree, a sending screen's «Hide app names» dims and cannot be reached or flipped (the payload is written
  once, when the peer asks; the ring waits on the way back and returns with the code), the time's line keeps its height
  empty, and the code returns if the peer goes without a transfer (TV71, TV72); a peer with no name shows the loader alone. A picked file goes through `ConfigFilePicker` (`pickTextFile`, which offers text types, reads UTF-8 and
  deletes the copy Android's picker leaves in the cache) and into the flow by `AddConfigFlow.load`, which answers
  once the text is read, so a routing link or text the flow does not act on never leaves it waiting: a text that
  reads goes to TV21, one that does not (or a file over the cap or not UTF-8, `rejectUnreadable`) stays on TV18
  with the D-pad on Import from file and `addConfig.tvFileUnreadable` as its second line until the focus leaves the
  row (TV49), and a routing link goes to the routing import with TV18 as it was. Type a link is TV20, the overlay over
  TV18 (`typeIntoAddConfig`, `add_config_typing.dart`, through the `RemoteControls` it is given, wide, taking what is saved as a paste is taken: one that
  reads goes on to TV21, one that does not keeps the overlay open, and any text that does not read leaves the flow
  with the text it had). A close on text the flow already holds leaves it: `AddConfigFlow.load` drops the
  read it has before it puts the text back. TV21's config text is `AddConfigField` given a
  `RemoteControls`: one stop whose OK opens the same overlay. TV21 is K7's `AddConfigStepperBody` (`showPaste:
  false`, `fillSheet` so Add stands at the foot of K7's height) and `AddConfigStepperActions`, whose buttons the
  screen gives the same `TvRemoteControls`, which draws each as a `TvFocusBox`: the fetching button stays a stop. Step 3.1 (TV189, TV190) starts
  on Try again, its one step for every reason, since a television has neither a browser nor a clipboard: the provider's support address stands
  as text under its words (`supportAddressFor`), and a link in those words opens as K48's code. The link is masked in the field from the moment it is asked for
  (`AddConfigFlow.masksAddress`), and `AddConfigTriesFollower` shows what the app's own tries come to, as on the phone. A pair side by side
  (`TvSideways`) is one stop for ↑ and ↓, which land on its main answer. Two steps are their own `TvScreen` with their one action in the band, holding the opening
  focus (`_bandAction`). Step 4 (TV84), titled K7's «Subscription added», is `TvAddedSubscriptionDetails`: two columns like TV63, `lead` K7's `AddedSummary` and
  the masked address, `main` TV63's blocks (Update, Interval and the two reading stops), Done at the band's right end and
  ↓ from it walking the blocks. The details are read on their own and may arrive after the step is drawn, a loader
  in `main` until then. The confirmation for an outside link or a device transfer (TV85, TV86, TV152–TV156)
  is `LinkConfirmBody` given the television's parameters: a
  subscription's masked address with no show or copy (`showAddressControls`), a server's Server block alone (`serverBlock`, no
  `showFingerprint`: the TLS fingerprint is a general setting on the TV) as one reading stop that scrolls inside itself on ↑ and ↓, and
  Add in the band. With several servers (TV155–TV157), a pinned count stands over one lazy F19 group; each
  row shows only its name, K8 protocol and endpoint, and is a reading stop with no OK action. ↑ from the first row
  returns to Add; ← goes to Home. The fade clears at the end of the list. Add submits the whole batch as received,
  as it does a received server file. Leaving a transfer or a batch via Home or Back asks «Stop adding?» through
  `confirmAddConfigExit`, the same guard that asks before dropping a typed subscription from TV21.
  Every close (`AddConfigActions.close`) returns to the page that opened the flow. While TV18 to TV21 are
  open the flow is in `openAddConfigProvider`. A subscription, a server or several servers from outside open confirmation on
  the television, never the phone's panel: `openIncomingLink` calls `pushTvIncomingConfig`, which registers a new
  flow built from the link and holds its input like the panel does (`_TvInputHold`; Add takes the focus when the guard
  has passed). A flow already open uses `confirmIncoming` then `holdInput`, and TV18 goes on to confirmation when the
  hold rises (`_onFlowChanged`), but only while
  TV18 is the screen shown with no file being picked (`OpenAddConfig.takesLinkFromOutside`, set by TV18): over TV19, the typing overlay or TV21 the
  person is handing the flow something of their own, and the link is left out; the summary gives way. `confirmIncoming` itself refuses a field that holds text, as `fillIncomingServers` does, for the phone's stepper
  too, unless it takes `replacing`: a scan the person started replaces what the field held, a link from outside never
  does, since any app or web page can send one (B-0517).
- **An own server's options on the television** (TV50 to TV54, TV58, TV162 to TV164): a long OK, or the remote's Menu key
  (`tvMenuKey`: Android's `KEYCODE_MENU` arrives as `LogicalKeyboardKey.contextMenu`, by Flutter's
  `kAndroidToLogicalKey`), on a row whose owner is the user's own provider opens F18 at the row, with no ⋮.
  OK chooses on the release on every row of the server list, as Android's views take the D-pad centre:
  `TvLongPress` (`core/ui/tv_focus.dart`, beside the arrow table) is the one reading of a held OK, shared by the
  own rows, a provider's rows and Auto. A row with a long action fires it once OK has been held for
  `kLongPressTimeout` and the release that ends it chooses nothing; a row with none (a provider's server, Auto)
  chooses on the release however long OK was held. The page cancels the press when the focus moves, so a held OK
  never chooses the row the arrow took it to. `TvKeyMap` swallows the key repeats of OK (`HeldKeyFilter`), so a
  long OK that moved the focus into the menu does not press Rename. The menu is `GlitchRowMenu`
  opened by `GlitchMenuController.open(focusFirst: true)`, since a remote's hold is no key the anchor reads as the
  keyboard, anchored on the row inside its right padding (`TvLongOkMenu`, with items on own rows only), with `ownServerMenu`,
  which has no favourite or ping item, the row carrying both. `safeInset` (`TvLayout.safeArea`) keeps the panel
  inside the title-safe area, which is no `MediaQuery` padding. `OverlayBackHost` closes the
  open menu on Back before Home's own `PopScope` hears of it, and the focus returns to the row (`_landing`, consumed by `_keepFocus`, which
  waits while a menu is open; the row stays lifted while its menu is open or the focus is about to return to it).
  `TvLongOkMenu` is the one wiring of the long OK for a row and a tile: the controller, the check that the focus is still on the element, `TvLongPress.handle` and the open and close report. An element that leaves under its open menu reports the close from its `dispose`. The list ranks through
  `HeldServerOrder` as every other does and holds its order while a menu or the delete dialog is open (`RowOrderHold`). When a new
  order comes with the ring on a server, the ring goes with it and the list after it, by as little as shows it whole; with the ring
  elsewhere the list goes with the country its column marks (`_followOrder`, before the layout, so the row with the ring is built).
  Rename types through `RemoteControls.type` and writes through the repository; Share is `pushTvShareServer`
  (`tv_share_server.dart`), `serverShareLinkOrNull` of `sharedLinkOf` in `GlitchQrCode`, with the rows of the phone's
  K29 (`ShareServerRows`, no Copy or Share), and no code, no line under it, where `serverShareLinkOrNull` says the link
  is not one server or `GlitchQrCode.fits` says it is too long; a link longer than the screen makes the block a
  reading stop (`tvScrollOnArrows`, as TV41); Delete is `deleteServer(...,
  undoable: false)`, which leaves out the toast, and lands the ring on the row that took the deleted one's place in
  the list's flat order, the row above after the last, and where nothing is left on what `_keepFocus` falls back to.
  Edit config stands between Rename and Share. It opens `pushTvEditConfig` (`tv_edit_config.dart`): the screen is
  `TvLinkScreen`, the listener an add uses, naming the server it replaces. One server opens a confirmation with the
  user's name and the new address and none of the text (TV163). Save calls `replaceServerConfig` with the blob and
  file name an add would store. Replaced returns to the row. A text that cannot replace
  the server closes that listener and opens a new code with a full two minutes,
  the editor's line under the steps (TV164). Back from the code returns; Back
  from the confirmation asks to discard.

- **A subscription's tile on the television** (TV55 to TV57, TV63 to TV65): a long OK or the Menu key on the tile
  of a provider whose kind is a subscription opens F18 under the tile with its left edge on it
  (`GlitchMenuController.open(endAligned: false)`), over the head; the user's own tile, Auto and the add tile
  carry none (`ShelfTile.menuItems` is null), and OK on them chooses on the release as everywhere. The items are
  `providerMenu`'s Details and Delete: Rename is the user's own group's, Account and Support need the
  `subscription` the television does not pass (no browser), and an item with no callback is left out. The press is
  the page's one `TvLongPress` and `_menuChanged(spot, close)` serves rows and tiles alike, so `_openMenu`,
  `_landing` and `RowOrderHold` hold for both; the tile stays raised with no ring while its menu is open or the
  focus is about to return to it (`TvShelf.liftedId`). Delete is `deleteProvider`, which answers whether the
  provider went. The ring and the open tile return to Auto, or to Add when no servers remain.
  In every shell `deleteProvider` and `deleteServer` end the session first where it runs through what they delete,
  and the dialog says so.
  What is in use is read again at the press. The dialog's words differ for a proxy session and for a VPN that
  the Windows Kill switch outlives (`SessionEnd`).
  Details is `pushTvSubscriptionDetails` (`tv_subscription_details.dart`), a screen under Home on
  `subscriptionDetailsProvider`: the lead holds the masked address and the server count with no show or copy and
  no stop, the main column Update (`refreshProvider(toastsFetchFailure: false)`; a failed one shows
  `GlitchContentWarning` under Updates and the D-pad stays on the button), Interval (`tvStepThrough`, picking at
  once) and the routing profile and the DNS as one reading stop each (`TvFocusBox`, `GlitchSettingsGroup.unclipped(fill:)`
  for the hover fill, OK does nothing). The routing profile is read by a provider of its own, so the screen can
  open before the details exist and moves the D-pad to Update when they arrive. The provider's own TLS
  fingerprint is not here: on the television it is the general setting alone.

- The advanced window never goes below its frame and may go above it: the extra width goes to the
  advanced home's servers table, whose server column takes it while ping, protocol and updated keep
  their widths: the design's, or the ones the user dragged in the head (`ResizableTable`; a handle at the
  left edge of each, a double click restores the default, `SettingsRepository` keeps them). A column holds its
  minimum and the server column keeps `TableColumns.serverMinimum`, so a width too wide for the table gives way
  from the right and the table never scrolls sideways. At the design frame the details column is
  `AdvancedHome.detailsWidth` wide. At larger interface scales it gives way for the table's preferred
  width down to the Connect slot and its padding, then the table's columns give way. The subscriptions
  footer's heading can wrap within the width left by its count and action. The simple
  shell stays one centred column.
- Three destinations — home, info, settings — on every shell; the desktop rail adds the
  Wi-Fi hotspot's while its switch is on (*The Wi-Fi hotspot*). Info is the desktop's in both shells.
  Support also goes through Settings › About › Support (`docs/map/vpn.md`, *Diagnostics for a provider's
  support*). The rail is icons with tooltips.
- **Home style, never the usage mode or the window's width, chooses the desktop's shell.** Table is the
  Advanced shell (`ShellMode.desktopAdvanced`: the servers table, 1180×730), Button and List the Standard
  one (`desktopSimple`: 744×730), through `shellModeProvider` over `homeStyleProvider`, so the window opens
  at the frame of the style and the empty Home (`EmptyState`) follows it. Home with Play holds under either usage mode.
  The usage mode (`desktopAdvanced` in the preferences) changes no layout: it reveals the advanced settings
  and sets the depth of Routing and DNS (`routingDepthOf`). Connection is a tab in both depths. A shell
  mode's name is the shell's, not the mode's.
- Simple keeps a one-line `bottom-status-bar`, and none is drawn without a subscription; advanced
  replaces it with inline tables and panels. Logs and the Routing Inspector are on the Info destination
  on every shell.
- A link from outside (`glitch://`, through `OsLinkListener`; a device link is *Receive from TV*'s) opens the add stepper on its
  confirmation (`AddConfigStep.linkConfirm`; AM10, AS8, AM16, AS14, `link_confirm.dart`): a
  subscription as its address masked past the host with show and copy, one server as Server and
  Connection blocks. It stores and fetches nothing before Add; Add on a subscription continues into
  step 3 with the masked address in the field (AM17, AS15), never the link. Add on a server
  confirmation submits the original config, so the result can count refused entries around the server.
  Picking a fingerprint applies that choice to the displayed server link and submits that link.
  A subscription over http or at an address on the user's network is accepted and gets step 2.3's
  warning, the same whether it comes from outside or is pasted: the `accent-yellow` ring over its block
  and, under it, «insecure http link» for any http address or «link to a local address» for a local
  one over https (AS17, AM20; `SubscriptionAddressWarning` decides); Add still goes on. Closing it asks nothing. A link carrying several servers opens the stepper with its decoded text in the field, as a
  paste of that text; Add reads it as a paste does, and the field takes it only when it is empty, since
  any app or web page can send a link; a scan of the same servers replaces the field, as a paste does
  (`fillIncomingServers`' `replacing`, set by the scanner's `connectNow`). The same flag lets a scan's confirmation
  show over text in the field (`confirmIncoming`): a link from outside over a field holding text is left alone, and a
  scan the person started replaces it. Only an idle stepper takes either
  (confirming, sending to a TV or fetching leaves it as it is; the summary closes for a link from outside), or step 3.1 over a stored
  subscription, its later tries included (`_standsOverStored`): the person may have just pressed «open in the app» on
  the provider's page. A subscription link at the same host does there what Paste link does; anything else opens as over an
  empty stepper, and the subscription with no servers stays on Home. A routing
  link, from outside or pasted into the stepper, opens
  `openRoutingLink` instead: the stepper reaches it through `routingLinkHandlerProvider`, which the
  listener fills, since a feature never imports another. Its drawer lists every rule of the profile
  under the summary (K16's rule row at 32; AS9, AP8, AM11): a rule that goes direct, names an app or a
  process, or covers the whole address space (`RuleSpec.bypassesVpn`) has an `accent-yellow` ring and a
  `warning`, and a `GlitchContentWarning` above the list counts them. The group lands switched on, so
  the user reading that list is the check.
- QR exists on the phone alone, and it is one scanner: F20's «Scan QR code» sheet (AM8, AM32, AM33, AM27, AM28,
  AM9, AM19). The top bar's scan control opens it (`showQrScanner`, `lib/app/qr_scanner_panel.dart`), and so does K7's
  QR beside Paste, as a step deeper than step 1 with ← (`AddConfigStep.scanner`, `AddConfigFlow.openScanner`, AM34).
  `QrScanFlow` (`features/home/application/qr_scan_flow.dart`) holds the camera (`QrCamera`, `QrCameraView`), the
  one reserved line under it and what stands in the camera's place; `QrScanner` (`qr_scanner.dart`,
  `qrScannerProvider`) is the seam tests override. The camera is `camera` with ZXing's pure-Dart port `zxing2`
  decoding each frame's luminance on a worker isolate (`camera_qr_scanner.dart`); no ML Kit, no Firebase, and nothing
  leaves the device. «Allow access» asks again, or opens the system's settings once the system has stopped asking
  (`MainActivity`, channel `io.github.glitchvpn/camera`); no camera, or one another app holds, has no such button.
  The desktop has no scanner: `showAddConfig` hands none to the flow there, and the top bar draws no scan control.
- A scan is a link from inside. What the sheet reads goes through the reader of a link from outside
  (`OsLinkListener.readLink`; text that is not in the own scheme through `readScannedImport`, which reads it as the add
  stepper reads a paste) and then through the one dispatch both call, `openIncomingLink`
  (`lib/app/incoming_link_router.dart`); the app shell hands the sheet both through `QrScanHost`
  (`qrScanHostProvider`, a hand-written holder like `RoutingLinkHandler`), since the destinations live in more than
  one feature. The one difference is `connectNow`: from outside a device link only fills Send to TV or Receive from TV
  and waits for Connect, from a scan it connects at once. A scan never fills Add configuration's field: a server link
  or a subscription address opens the confirmation (AM16, AM10) and a routing profile its import; only a link
  carrying several servers puts their text in the field, replacing what it held where a link from outside would fill it only when empty. Anything that reads as
  none of these is `scanner.notGlitchCode` under the camera, which keeps reading; an encrypted link is the toast a
  link from outside shows. If the scanner stays open after a refusal or Cancel, the camera reads again:
  another code at once, the same one only after «Scan again» or once the scanner is opened anew. Receive from TV need not finish waiting for a document first.
- A TV's code connects in the scanner: `QrScanFlow` makes the step of its direction (`DeviceLinkStep`: Send to TV for
  `to-listener`, Receive from TV for `from-listener`), fills it from the invitation, and shows the loader, the host and
  `scanner.connecting` in the camera's place (AM33). When the step has a link (`isLinked`) the scanner hands it over
  (`QrScanHost.handOver`): Send to TV opens at the choice (`showAddConfig(connectedSendToTv:)`, which an open
  stepper adopts as `adoptSendToTv`), Receive from TV at the wait (`showReceiveFromTv(flow:)`). The destination's sheet
  replaces the scanner (`_pushPanel`), so the scanner is not in the ← stack. An expired code or a TV not reached stays
  in the camera's place with «Scan again» (AM27, AM28), and the step the scanner made is disposed. Leaving the scanner
  (← from K7's, the top bar's sheet closing, a link from outside taking the stepper) calls `QrScanFlow.cancel`, which
  closes the camera and ends a TV link still opening, so it can neither hand itself over nor stay open with no
  screen; a step already handed over belongs to its container. `adoptSendToTv` refuses a stepper that is not idle and
  then ends the step it was offered. The sheet's flow is disposed after its route has left.
- The design's numbers are logical pixels, taken as drawn. Nothing zooms with the window, and the type
  never scales with a frame. Two things scale the whole interface: the system's text scale, and the
  user's «Interface scale» setting (1.0 by default), which every token is multiplied by.
- Free resize of the desktop window: `docs/map/platform.md`, *Windows*.
- An app-wide `InheritedWidget` — the shell mode, anything the whole tree reads — sits above
  `MaterialApp`. A pushed route renders in the Navigator's overlay and does not inherit from `home:`.
- `shellModeProvider` (`lib/app/shell/shell_mode_provider.dart`) answers from the platform and the
  stored setting, and `ShellModeScope` hands it to the tree as `context.shellMode`. Screens and
  features read the scope; a `core/ui` widget never does, and takes the variant it draws as a
  parameter.

### Fields

- A field the user types a value into or checks by eye (`GlitchField`) is multi-line and grows a line
  at a time; it never scrolls or ellipsises its value (F2, *Width and wrap*). Every such field has its message line, and a message longer than the
  line wraps and grows it rather than being cut. A resolver or a record that does not read is flagged
  and not stored. A value that is one line of text wrapped (a rule's value) sets `singleValue`: typed and pasted
  line breaks are filtered out and Enter calls `onSubmitted`, where the field has one, instead of starting a line.
- The one field that scrolls is the config editor (`GlitchField.configEditor`, K7): it numbers its lines once there is a second (a wrapped line takes no number;
  `config_editor_body.dart` measures the gutter with the editor's own text style and width) and scrolls
  vertically inside once its parent bounds its height. The bound comes from the container:
  `GlitchSheet` and `GlitchDrawer` hand their body's room down as `GlitchPanelBodyBudget`, and a body
  lays the editor out under a `BudgetedColumn`, which gives the editor what is left of the budget after
  what stands under it, and never less than three lines. Colours come from the controller, not the
  field: `ConfigEditingController` draws the `--syntax-*` tokens through `highlightConfig`
  (`config_syntax.dart`: INI, YAML and JSON as the design's `ConfigEditor` reads them; a link and
  unknown text are plain; none above 2000 lines or 64 KB, in bytes). Highlighting costs the engine a
  style run per token on every edit, so those two limits are the cost's ceiling.
  A value that replaces the whole text (Paste, a file, a QR code) shows from its first line, and an edit within
  it scrolls to the caret; the television's typing overlay shows the end of whatever comes in,
  where the caret stands (`followsCaret`, K34). The field keeps its state throughout, since a new one loses the keyboard.
- The config editor folds highlighted JSON and YAML (`config_folds.dart`: the ranges as the design's
  `foldRanges` reads them; nothing above the highlighting limits). A `TextField` cannot hide lines, so a
  folded value is a view of its own, `FoldedConfigText`, drawn from the controller's text and never written
  back: `ConfigEditorBody` shows it in place of the field while a fold is set and the field is not focused,
  and focusing the field (a tap on the folded text puts the caret at the line tapped) drops every fold, since
  a fold is a line number and typing moves the lines. A change of the text from outside drops them too. A read-only
  editor never swaps: it stays a selectable view. The gutter's chevron is drawn over the numbers
  and takes the tap; a tap in the field's own gutter first unfocuses it. The fold has no label for a screen
  reader yet: it needs a string.
- K31's preview (`GlitchRecordPreview`, `lib/core/ui/glitch_record_preview.dart`) is not the editor: it is the
  read-only field's look drawn as a `ListView.builder` of one numbered `Text` per line, since laying out one
  paragraph over a whole document grows with the square of its text-direction changes (text alternating `a` and
  `א` froze the panel for minutes within the document caps). Only the lines in view are laid out; a selection
  stays inside one line; a wrapped line takes no number; there is no colour, as the design draws logs and
  connections plain. Share writes every line to a file and Copy takes the newest lines that fit the
  clipboard, not only what is drawn.

### Sheets, drawers and dialogs

- The input decides where a short choice of tiles, swatches or scales is drawn (`ShellMode.isDesktopScope`): the
  desktop stands Home style, Connect button and App theme inline and takes Interface scale as a select; a touch
  shell shows a value row that opens a sheet, except on the Interface page, which stands Home style, Connect button,
  App theme and the disguise as the desktop does and keeps only Interface scale in a sheet. Interface scale reaches its setting only once the container has
  gone (`showScalePanel`'s `onGone`, `GlitchSelect.applyAfterClose`), so nothing reflows under the finger or the
  pointer.
- A screen opens a container through `lib/core/ui/glitch_container_route.dart`, never `showDialog`,
  `showModalBottomSheet` or its own scrim. `showGlitchPanel(context, mode: context.shellMode, builder:)`
  takes one `GlitchPanelContent` and shows it as the phone's F6 sheet or the desktop's F12 drawer, so a
  caller never branches on the shell; a long list is a `GlitchPanelContent.slivers`, which scrolls as the
  panel's one scroll and builds only the rows in view; `showGlitchDialog` is F13, destructive by default and `GlitchDialogTone.neutral` for a confirmation
  that destroys nothing (the disguise switch: `fg` on `surface2`, the verb a primary), and resolves
  true only when the verb was chosen. The panel widgets (`GlitchSheet`, `GlitchDrawer`, `GlitchDialog`)
  hold the anatomy; the route holds the scrim, the size limits and F14's motion. The drawer's surface
  fills its region, and its content ends above the system's bottom inset, as the sheet's does.
- Both containers keep their answers in reach on a small phone at large text: `GlitchDialog` scrolls what it says
  above its two answers, its route keeps the card clear of the bars and the keyboard, and `GlitchSheet` divides the
  room its route gives it in `PinnedEdgesLayout`, where a footer past `GlitchSheet.footerHeightShare` scrolls. Neither
  scroll is the route's primary one: a dialog over a sheet would attach both to one controller.
  `test/core/ui/small_phone_containers_test.dart` opens them at 320×480, text 2.0, with the bars and the keyboard; a
  new container with actions gets a case there.
- Large text: a `block` button's label takes the lines it needs, 4 clear of the edge above and below, and the button
  grows from its own height; a label in a button that hugs it stays on one line. `secondaryIcon` is a square of the
  height a one-line button has at that text size.
- Large text: two answers side by side are a `GlitchButtonPair`, never a `Row` of halves. As soon as one label does not
  fit its half on one line it stands them one above the other, the right one (the verb) on top. Tab and a remote follow
  the screen; a dialog opens on Cancel either way.
- Large text: `ThumbnailTiles` measures its names and, where one does not fit its tile on one line, stands the whole set
  as a column, one choice a row; a picker never lays its tiles out itself. A captioned set does the same for a word of a caption
  wider than its tile, and a word the picture leaves no room for takes the row under it
  (`LeadingTextsLine`, which a settings row shares).
- Large text: an F18 menu row takes a second line for its label.
- Large text: a line of facts (the List home's status and time, a geo file's download, a routing value and its tag)
  measures its parts with `measureLineWidth` and puts what does not fit under the line, at its left edge, whole. The
  List home's traffic leaves first, since Info has it. A proxy's mode and address count in that line on both phone
  homes, and wrap between themselves (`ProxyStatusWords`). `measureLineWidth` keeps the widths it measured last, so a line
  that a statistics tick rebuilds unchanged is not shaped again.
- Short screens: a header over a scroll is a `PinnedEdgesLayout`. Where the pinned header would leave the body under
  `PinnedEdgesLayout.minimumBody` (144), it tells the body to scroll the header instead: a sheet keeps the handle alone
  and brings the field with the caret up to it. A part that is only measured takes no focus and still follows its providers, since its
  height decides when it is pinned again. The body keeps the
  header's place in its scroll while it is pinned, or a field would lose its focus, and the keyboard with it, as the
  keyboard rises. `GlitchPanelContent.footerWhenShort` lets the footer go down with the body (K7's Add).
- Share (K29) is the F18 menu item of a server of the user's own, and of none a provider gave. The picker
  swaps its content to `ShareServerBody` with ← (`showServerSelection`); a table row opens the same body
  in a container of its own without ← (`showShareServer`). The link is the server's `rawLink` and holds
  its key: it is drawn as text and as the QR code (`GlitchQrCode`, `qr-paper`/`qr-ink`, pure Dart
  `qr_flutter`) only there, goes out only through copy or `textSharerProvider` (`share_plus`, the seam a
  test overrides), and is never logged.
- Every close gesture — ×, Esc, a tap on the scrim, the swipe, the system back — goes through
  `Navigator.maybePop`, so a caller that must ask first (unfinished work, the exit dialog) wraps its
  content in a `PopScope`; a swipe the guard refused springs back. The system back alone returns to the step
  before where the panel has one: a content's `onBack` is ← and Back in one, held by the route
  (`_PanelRoute`), which asks no guard for it and keeps each step's scroll; the other gestures go through
  `askOwnRouteToClose` (`SteppedRoute.askToClose`) and close the whole. A dialog is answered, not dismissed:
  its scrim ignores a tap. In a rule's Route step, Back asks before dropping a changed sequence of
  servers. Closing the whole panel skips that question.
- A drawer and a dialog leave the desktop window's chrome outside their scrim. The shell says how far
  each region sits inside the window with `ContainerRegionInset` (the top bar's height and the rail's
  drawn edge, its own numbers rather than measured boxes), and a container lays itself out in what is
  left with `ContainerRegionFrame`, so a resized window and the container change in one frame. The host
  is `ContainerRegions`, above `MaterialApp`; without it (the phone, a test with no shell) a container
  covers the whole window. A bar the shell adds later, such as the bottom status bar, goes into its
  region's insets. While a dialog is open the top bar holds its actions, because it stays live under
  the scrim. `ContainerOpenBuilder` says whether a dialog or a drawer is up, for the top bar and the
  body alike. With a drawer up, the simple desktop's home body (only the home: every other page stays whole,
  the drawer lying over it) keeps its width and slides left (`_DrawerStrip`) along the drawer's own
  progress (`drawerProgress`, the farthest in of the drawers that are drawn, each of which reports its own), and under
  reduced motion jumps at the press as the panel fades. It slides by what centres its content, the select button's 361, in the strip the drawer leaves,
  at most half the panel and never closer than the page padding to the body's edge; what does not fit lies
  under the drawer, and nothing in the body is laid out narrower. Home as List fills its place and has nothing to
  centre, so it does not slide (`GlitchShell.homeFillsItsPlace`): the drawer lies over it, as over every other page. The advanced desktop's tables stay whole
  under the scrim.
- The drawer's panel and its dimming run on springs of their own (F14, `GlitchContainerMotion`), started from the place
  and speed the controller has, so a press midway turns them. The route's own animation is the dimming's, which
  outlives the panel. A drawer opened from another closes it at once (`onClosed`) and comes over it: the first stays
  drawn, and dims the page for both, until it is covered (`onGone`). The same holds where the caller closes it first,
  as the bell and a tapped notice do: a closed drawer that has not moved yet stands under the next
  (`_openOverClosed`). One opened while another is on its way out starts from where that one is.
- A closing container ignores pointers and its barrier is empty, so the route raises a tap shield when it
  pops (`_ContainerRoute.didPop`): an overlay entry over the region its scrim covered (the drawer's and the
  dialog's own, the window for a sheet) that takes every pointer for a double tap's time
  (`kDoubleTapTimeout`, also with reduced motion) from the pop. The second tap of a quick pair on a server
  row so never reaches the Connect button the pick uncovered; the chrome outside the region stays live. The
  shield stands down while another container is open, so a pick that opens a confirmation is not held off.
- A panel whose title, body or footer follow state of the caller's own — a stepper — passes a
  `Listenable` as `rebuildOn`, and its builder runs again on each notification. The add stepper is
  `AddConfigFlow` (`features/home/application/add_config_flow.dart`) shown through `showAddConfigPanel`:
  `onOpened` registers the flow for incoming links once the panel opens, so a request still waiting for
  Discard leaves the next link free to open. `onClosed` clears it. The footer owns it across the body's
  crossfades, and `onGone` disposes it if the footer never mounted. Closing over a recognised subscription link
  goes through `AddConfigExitGuard` to the F13 exit dialog, even with the scanner over the field.
- A panel body's `bodyKey` crossfades the whole body to a new one, so it changes only on a step that
  leaves the body's editor behind: a key that follows what is typed replaces the field under the
  user's fingers and drops the keyboard. The add stepper keys only its summary step.
- One sheet or drawer at a time: opening one while another is up asks the first to close through its own
  guard and goes ahead only when it does. Add configuration, Edit config and unsaved diagnostics reports use
  `GlitchPanelExitGuard` so the replacement waits for the answer to the close dialog. When several panels
  wait for one answer, only the last requested can open. A dialog opens over either, and a sheet opened with
  `showGlitchSheet(overDrawer: true)` opens over a drawer (the notification centre's Provider filter, UM18);
  no other panel stacks. A panel's own work, such as a
  fetch, can outlast a close, so it closes itself with `closeOwnRoute` (`lib/core/ui/own_route.dart`), which leaves a panel that is
  already leaving alone. So does everything that closes the page, the panel or the dialog it stands in, or
  `askOwnRouteToClose` where a `PopScope` may hold it, and never a plain `Navigator.pop`: a press on what is
  leaving would take the page below, Home among them. Android's dialog can hold a leaving page whole. A window whose
  work ends by itself, a save or a countdown, goes with `endOwnRoute`: from under whatever opened over it too,
  where it would otherwise stay dead. A choice made from inside a panel, such as the rule form's Route to, is a step of
  that panel (`RouteToFlow`), never a second one: the first would close and take its draft with it.
- A panel's content reads providers through its own `ref` (a `ConsumerWidget`), never the `WidgetRef` of the
  screen that opened it: a watch through the caller's ref rebuilds the caller, so a value that arrives later
  (an app's label) never reaches the panel.
- A panel, a sheet or a dialog outlives the page that opened it: the desktop's rail changes the page under it, and
  a turned tablet rebuilds one. So what an answer writes with, and what tells its failure, is taken before it opens
  (`repositoryFailureReporter`, the repository) or read in the panel, never through the page's `context` or `ref`
  at the press, and never dropped on the page's `mounted`.
- Focus starts on the first field of the body, else its first button, then the footer, and the header's
  buttons last (`GlitchInitialFocus`); a dialog starts on Cancel. Content that asks for focus keeps it.
  A body that wants another node first, as `LinkForm` does for Address, names it with `GlitchInitialFocusTarget`.
  A panel whose frames draw its search at rest — the server picker, K10 and K11 — sets
  `GlitchPanelContent.focusesField` false: focus rests on the container's own node and the search takes it
  only when tapped, so the keyboard stays down.
  A body swapped in while the container stays up takes its focus the same way, but only on a node of the body
  (`GlitchContainerBody`), never on the footer's actions: a key still held on Connect would press the Send that
  replaced it. Where the body has nothing to focus the focus stays on the container's own node. A container held by a
  link from outside cannot take focus, so it places it the same way when the hold ends (`GlitchInputHeldScope`).
- Every code role of the type (`code`, `codeS`, `connectLabel`) draws with JetBrains Mono's contextual
  alternates off (`calt`), which shift a `>` that a `:` or `]` follows and gap a mark such as `<ip>`.
- The phone shell's floating bar is not built while the keyboard is up (`viewInsets.bottom > 0`): it would ride on
  the keyboard's edge over the field being typed into.
- A sheet rises and falls with the keyboard, so `KeyboardSettleGuard` absorbs touches on it while the inset
  moves and for `settleDuration` after: a tap that hides the keyboard must not land on what the layout
  carried under the finger (the summary's Support button in K11).
- The keyboard's climb is a `MediaQuery` change on every frame. A widget reads the narrowest aspect it
  needs (`viewPaddingOf`, not `paddingOf`, for the status bar: `padding.bottom` shrinks as the keyboard
  rises), and a sheet's `_InsetAvoider` is the only reader of the inset, handed the panel already built, so a
  frame of the climb rebuilds neither the page under the sheet nor the sheet's content.
- `GlitchStatusBar` (`core/ui/glitch_status_bar.dart`) owns the status bar's style: the shell's top bar and a pushed
  screen's header sit in it, and no screen sets its own `SystemUiOverlayStyle`.
- `disableAnimations` turns every shift and scale into a 150 ms fade.

### Settings in two depths

- On the desktop K13 has a `GlitchTabStrip` over one column with General, Connection, Routing and About.
  When the labels do not fit, as with a drawer open on the simple desktop, the strip shows only icons
  and keeps each name as a tooltip and semantic label. DNS belongs to Routing. The notification centre's
  «Notification settings» asks for Notifications through `requestedSettingsSectionProvider`: General opens scrolled
  to the section, and the page takes the request.
- On the phone `PhoneSettings` shows General (Language and Advanced settings), one F19 group of links to
  Interface, Notifications, Connection and Routing, then About (NM1, NM69). Each link opens a `GlitchPushedScreen`
  with the same bottom bar and Play. The header and system Back restore the list's scroll position and
  focus the section link. Routing's More rules link brings Advanced settings into view and focuses it.
  Each section scrolls separately. A sheet leaves its section mounted.
  `requestedSettingsSectionProvider` holds the selection across width changes. With no request the phone
  shows the list and the tablet shows Interface. About stays on the phone list. The notification centre asks
  for Notifications and the update window asks for Connection before revealing Start automatically.
  Entering Settings from another bottom bar tab opens the list.
- Advanced settings (`AdvancedSettingsRow`, K43) switches the usage mode in General (`GeneralBlock`)
  on the phone and tablet. The desktop shows the switch and the rows it reveals in General's first block. Home style and Connect button are
  one block (`HomeStyleBlock`, `home_style_rows.dart`) over `homeStyleProvider` and `connectLookChoiceProvider`, their
  thumbnails (`core/ui/thumbnails/`) on the row on every shell (NM52, NS17), and a pick applies at once. Table is offered on the desktop
  shells alone (`homeStylesFor`), and Connect button's row is hidden under List, where Play is the Connect. A switch writes
  `desktopAdvanced`, the usage mode, which sets the depth of Routing and DNS and opens the advanced settings and moves no shell: a pinned engine
  stays pinned in Standard, which has no engine control. The engine control writes `engineMode`
  unvalidated, in Advanced only: on the desktop a segmented row (`EngineControl`), on the phone an Engine row of the
  CONNECTION group, under Disable UDP, whose second line is the engine and which opens `showEnginePanel` (NM36), an
  F6 sheet of three `StandardChoiceRow`s. Both write through `setEngineMode`, and the strategy rows under them follow
  it (`strategyEnginesShown`). The engines' names come from `engineName` (`rule_labels.dart`), the one place About, the
  rule notes and both controls take them from; the row's «Auto» is `serverSelection.auto.title`.
  Each strategy row (Advanced only, under Engine) shows the strategy in force and ›, and opens
  `showBalancerStrategyPanel` (NP30, NM40): the F12 drawer or the F6 sheet without ×, titled «Xray balancer» or
  «Mihomo balancer», the engine's strategies as `StandardChoiceRow`s. A pick writes and closes, with no Save.
- Windows General has a separate F19 block after the appearance rows and before Notifications
  in both desktop shells (K49, K51, NS22). Minimize to tray on close and Launch at sign-in read
  from Windows (`windowsTrayPreferencesProvider`). Directly below, `ConnectOnLaunchRow` shares
  the phone and tablet's `connectOnLaunch` preference, off by default. A portable copy keeps it
  in its own database. Launch at sign-in alone opens Glitch in the tray without connecting.
- Connection mode (K15, NS12, NS13, NS30, NS31, NS35, NP35, NP43, NP44, NM48–NM50, NM63–NM65, NS36, TB19, TB40) is the first block of Connection on the
  desktop, both depths, and on the phone and the tablet (`ConnectionModeBlock`), whose segments stand under the label on
  the phone and end the row elsewhere. The television offers the VPN alone and does not draw it. The segments are VPN and
  Proxy, and on the desktop System proxy. A choice writes `setConnectionMode`.
  While a session is up, a new mode reconnects at once through the shell's listener on `connectionMode`
  (`home_shell.dart`), one replace. In a proxy mode the Proxy row opens `showProxyPanel`, a drawer on the
  desktop and the tablet and a sheet on the phone. The port is written when the field loses focus: an empty one returns to
  the number in force, one outside 1024–65535 is not stored and the row says the range, and one another
  program holds is stored and the row says so. System proxy's panel is the port alone. Otherwise the login
  switch is on by default; turning it off asks first. A running proxy takes the panel up as any other change, and one that
  cannot ends as a failed connect does (`docs/map/vpn.md`, *A reconnect is one replace*). Login and password are written on blur, and the
  password is shown whole. A field that left out a character it cannot hold warns with what it takes
  (`proxy.characters`), and one cut at 255 with the limit (`hotspot.passwordLong`), until it is entered again, a new
  password comes or the panel closes: the value left is good and is saved. Nothing is left out while an input method is
  composing. A field is compared with what it last wrote, not with `preferencesProvider`, which tells of a write later than
  the next edit can come. Closing saves any focused edit. The port probe
  provides feedback while the panel is open. The rail stays live beside the desktop's drawer, so the panel
  can close over another page. The mode change owns the VPN disclosure and its own reconnect.
- In a proxy mode (K15, #34) the mode's row says what stands in the proxy's way: Windows' kill switch on, or
  Android's «Block connections without VPN» (`androidProxyBlockProvider`: the default network is blocked, or
  the last tunnel had lockdown on and the block has not lifted since). With neither, Standard says that apps
  outside the proxy connect directly (`proxy.scope`) and Advanced says nothing. The kill switch's row stands on
  the same condition as the warning, since a proxy mode does not offer the switch. `GlitchLeavingRow` closes it
  in 200 ms, at once with Reduce motion, and a focus that was in it goes to the chosen mode's segment
  (`connectionModeFocusProvider`). Disable IPv6 has no line in a proxy mode: the programs outside the proxy keep
  their IPv6.
- A setting Advanced alone shows (HWID, IPv6, UDP, the balancer strategies, the TLS fingerprint, Download
  updates) keeps its value and stays in force in Standard, where it is neither drawn nor marked (the person,
  2026-11-11).
- The HWID (K15, `hwid_rows.dart`) is one row on the desktop and the phone: the switch, and in the row's `footer` the
  number with change and copy, outside the switch's tap and its semantics. The number is `AppPreferences.hwid`, one for
  every place that shows it; while the store has none, `firstHwidProvider` makes it, so it stands there before any
  request. It starts level with the row's text where it fits so on one line beside the buttons, else at the icon's edge
  (a phone of 390). Changing it and switching the sharing off ask first; neither fetches anything, and the next update
  sends what stands.
- Start automatically and Connect on launch (K51, GM1–GM3, GB1, TV158, TV159) are an F19
  block of their own above the connection block on the phone and the tablet, and the first rows of the
  television's Connection list. Connect on launch has no description. While Start automatically is on, the
  phone and tablet list VPN access, and the television indents it to the switch's label. Battery usage and
  Xiaomi Autostart lead Connection. The phone keeps VPN status in Notifications. While Start automatically
  is on and the notification permission is denied or unreadable, the phone also shows VPN status in warning
  directly under the switch (GM8). The tablet keeps it at the head of Connection. Each opens its system page.
  The update window's install line (`autostart_update_line.dart`) follows whether a system start connects.
  Both switches must be on and the permissions granted. An up tunnel then reconnects, and otherwise stops during the
  install with the way to the setting. A down tunnel says it connects after the install when a system start
  connects, and says nothing otherwise. The phone's and the tablet's name is a link that opens
  Settings on Connection and highlights the switch (GM6). Leaving the screen ends the highlight.
  The television prints the path without focusing it. While a proxy runs or is chosen the window omits
  the line because the next start brings up the proxy.
  The desktop window says the tunnel pauses and reconnects while it is up, and says
  nothing while it is down.
- The TLS fingerprint (K15, NP19, NM28; Advanced only, on the Connection tab and the phone's CONNECTION group) writes
  `app_settings.tls_fingerprint` unvalidated; «From the server» is null. The select offers the pinned engine's names,
  and under Auto only those both engines list (`tlsFingerprintChoices`), so a stored name the current engine mode does
  not list reads as «From the server». The phone opens the names in a sheet, the desktop in the select's panel.
- «Download updates» (K15, NP15, NM17, NM18; Advanced only) is the last row of the Connection tab and of the phone's
  CONNECTION group, its value the route in force and › at the end. A tap opens `updates_panel.dart`: a sheet on the
  phone (with the description line) and a drawer on the desktop (the row carries the description). Three choices —
  Directly, Through my proxy and Through a server (NM17–NM19, NP15, NP16) — apply at once; the proxy's F2 field holds one address
  (`scheme://user:pass@host:port`) with the schemes as its message line, writes only an address that reads
  (`ProxyAddress.parse`), and names one that does not after blur or submit. Choosing Directly keeps the address for
  the next time. Under Through a server stands `SelectionServerButton` (the home's F5 form, `core/ui`, on a
  `surface2` plate): its tap swaps the panel's content to the settings picker (`ProviderPickBody`,
  `ServerPickBody` in `server_pick_body.dart`, the bodies What applies and Route to use) under ← (NM20, NP17), and a
  pick, a server, a provider's Auto or Auto across every provider, is `SettingsRepository.setUpdateServer` and returns
  to the choices. The choice is stored only with a server, so a row picked in the panel and not yet given one is
  the panel's own state (`picked`, held by `showUpdatesPanel` so it survives the picker); a selection the store
  does not hold, which a stream can show for a moment after a deletion, reads as «Choose a server» and never
  throws. When the server goes — a provider's refresh no longer lists it, or a server or provider of the user's own was
  deleted — the data layer moves the choice on and says so through `updateRouteResetsProvider`;
  `UpdateRouteResetListener` (`lib/app/`, mounted over the home in `glitch_app.dart`, so it listens from launch)
  answers with the F8 warning toast «Updates now go through $provider Auto» or «Updates now go directly» (NM21, NM22), and holds it
  while a container is open, Download updates' own sheet included. The
  provider's name is drawn through `displayedText`. The phone also has «Background downloads on Wi-Fi only» in
  both depths, off by default, after the strategy rows; the desktop has none. `docs/map/data.md` says what each
  does.
- One data model under both depths: ordered rule groups and a catch-all. Standard is a projection of
  it and never rewrites what it cannot show; it says how many rules are edited in Advanced instead.
- Standard Routing (`standard_routing_body.dart`, K16) asks what goes through the VPN — everything except,
  or only what the user chooses — and each answer keeps its own list: Bypass VPN lists the default group's
  `direct` rules and Through VPN its `proxy` rules, Block its `reject` rules and the «Ads and trackers»
  preset (`geosite:category-ads-all`). An entry is a projection of one or more rules (a site is `domain:`, a
  country is its `geoip:` and what names its sites, `countrySiteRules` in `lib/data/geo/country_rules.dart`, an app is `app` or, on the desktop, `process`, an address is
  `ip`); `StandardProjection` reads them and counts every other rule as «N more rules in Advanced mode», a provider's `route` rules among them, and
  `StandardRoutingEditor` writes only the rules an entry names, so Standard never rewrites what it cannot
  show. The Add rule wizard (`add_rule_wizard.dart`, `AddRuleFlow`) writes through the same editor and moves
  a rule another list holds rather than doubling it. A country's rules read as its row whoever wrote them: `domain:tr` or
  `geosite:category-ru` typed in Advanced joins the row once `geoip:` of that country is in the same list, and moves and
  goes with it; alone, the first is a site and the second is counted. So does `geosite:ru`, which a file of the user's own
  can have; the wizard itself writes only the names of `countrySiteRules`. The wizard says «Moves from …» when any rule of
  what is added is in another list, and an addition takes rules out of that one list alone, the one that would beat it
  where several hold it. «IP only» means that no rule by name can match, «Country not found in the geoip file» that none by address can either. Provider groups are blocks of their own, read-only,
  with a switch; the toolbar's mode segments wrap under Add rule when both do not fit whole; Priority is `reorderGroups` with the default group first or last. The DNS server choice is
  the section's last list (`standard_dns_section.dart`), `setStandardDns` and the default group's resolvers
  for Custom. Country presets list the device's region first, then RU CN IR TR BY KZ UZ TM AE SA PK EG VN
  MM, named neutrally.
- Advanced Routing is `advanced_routing.dart`: one ordered list of groups (drag the handle; on the phone a long
  press), each saying where it applies, with Catch All and FakeIp over it and the selected group's content beside
  it (desktop: two columns that scroll apart) or under it (phone). With FakeIp off and Catch All direct,
  a DNS leak warning stands under the description when a supported app or process rule in force sends the
  app through the VPN. The checkbox reads both lines. The rules come from the same plan as «See what applies
  to a server», for the current servers or, before a choice, `UnknownServers`.
  `routing_settings_body.dart` is where the depth is chosen. A group's content is rows, each with its value, then its Rules: «Applies to» (`applies_to.dart`: a provider's group shows its provider in a `LockedField` and opens nothing; a group of the user's own, the default one included, opens the choice of «All servers» or «Selected servers» with a checkbox per server group from `serverGroupChoicesProvider`, and a set left empty says «Applies to no servers» in the head), Split tunneling, Geo files (the older fetch date, `geoFilesSummary`) and DNS (the servers through the VPN; `group_dns_section.dart`, records in
  the default group only). Applies to, Geo files and DNS open in a sheet on the phone and a drawer on the desktop (`group_setting_panels.dart`), one panel at a time, the body following the group as `routingControllerProvider` holds it; a tap writes at once, and a field commits when it loses focus, which closing the panel does. Rules are a table whose «Add rule» and a row's pencil open the rule form
  (`rule_form_sheet.dart`) in the F12 drawer on the desktop and the F6 sheet on the phone, whose rows select after a long press, and the bar over
  selected rows offers no Block while an app's rule is among them; a rule the engine does not carry
  is marked from `ruleSupportProvider`, which asks `RoutingRulesService.assemble`, never from the screen.
  Type in the rule form uses `RuleTypeChoices`: wrapping F1 secondaries for all
  `offerableKindsProvider` values, the chosen one `picked` (`GlitchPicked`, the one place of the picked green that
  the filter chip, the Automatic chip and the segments share). The form retains
  text between matcher types and clears an entity when its kind changes; selecting the current kind
  preserves its value. A removal offers Undo (`RemovedRuleToast`,
  `routing_changes.dart`). A change takes hold by itself through `routingReconnectProvider`, wired to Home in
  `lib/app/app_container.dart`, so settings never import the home feature. «See what applies to a server»
  (`what_applies_panel.dart`) reads `planRouting`, the plan a connection uses, and picks its server with the home's rows (`core/ui/choice_rows.dart`) and its Auto, providers and servers lists, on a `surface2` plate. A group's ⋮ has Export (the
  profile document through `profileFilesProvider`: a save dialog on the desktop, the share sheet on the phone,
  `file_selector` and `share_plus`; a question first where rules to a server stay out of the file, a toast and no file where the
  group holds nothing else) and New group can read a file back in, its contents drawn whole under its row before Create
  (`RoutingFileContents`), or copy another group's rules once (`createGroupCopyingRules`).
- A group switched on and not in force (`GroupReach.leavesOut`) says so in place of where it applies, in both depths and
  under Groups in What applies: `GroupOutOfForce`; a group of the user's own keeps the servers it is set to above it in
  Advanced. A provider's group has the link to that provider's own Auto, only while an engine carries that Auto's servers
  (`GroupReach.engine`): picked over a session, an Auto that cannot connect ends it. The link is `serverPickProvider`,
  wired to Home's `pickThroughDisclosure` as Reconnect is. `currentReachProvider` reads the connected session's stored scope,
  so a source added over it changes the row only at the next connect, and with no session the stored choice's pool. The
  television's Routing draws no groups and says nothing of them.
- Standard's DNS on Provider, where the session takes no provider's (`watchProviderDns`, which reads the session's plan and
  engine), says «Instead of the provider» at the end of Automatic's row, whose servers are asked, and the cause at the end of
  Provider's: the servers chosen, a list the subscription's origin does not allow, or DoT on xray. A group switched off or
  another scheme the engine cannot read has no words, so Provider's row says nothing. While no engine is named or
  pinned, neither row says anything an engine still to be named could change. The television's closed row reads Automatic.
- Standard DNS is one list of choices — Automatic, Provider, four resolvers, Custom; custom records exist in
  Advanced only.
- Where an engine's limits show, and who decides them: `docs/map/vpn.md`, *`app` rules and `process`
  rules take different paths*.
- The engine control dims an engine the binary does not link and makes it inert; `auto` is always
  offered. While `availableEngines()` is in flight nothing is dimmed: missing then appearing reads
  worse.
- Split tunnelling (K18, `split_tunneling_panel.dart`) is one lazy list (`GlitchPanelContent.slivers`)
  under the rule type and the search: a row is checked when the group's rule of that kind has the chosen
  outcome. A tap is `SplitTunnelingController.toggle` — add where there is none, remove where the
  outcomes match, move (`updateRule`) where they differ, the row drawing the conflict line — never
  decided in the sheet. Rule values the listing lacks are folded in (`splitTunnelingRows`), or they
  become invisible and cannot be removed. While a search re-queries, the rows stay rather than blanking
  to a spinner. Installed apps are listed by label through `byLabel` (`installed_apps_source.dart`), by code point and
  case aside, so Latin comes before Cyrillic. A drawer on the desktop, a sheet on the phone. `AppChoiceRow` is the row, shared with
  the Add rule wizard's App step. The rule form's `app` picker is `AppPickerBody`, a fixed box of rows.
  Split tunnelling opens on the list that acts in the routing mode (`openingOutcome`), on the television too: Bypass
  VPN in All through VPN, Through VPN in Selected only.
  On the television it is a screen of its own under Settings (`tv_split_tunneling_screen.dart`, TV60):
  Hide system apps and the rule type in the lead, the apps in one block in main, and no search. ↑↓ walk the rule type without choosing, OK
  picks, and a tick leaves its row where it stands. The ticks take hold together once the screen is left.
- **The Windows process picker** (a `process` rule: split tunnelling, the wizard's App step, the rule
  form's `ProcessPickerSlivers`: lazy rows filling the drawer above a pinned «Browse…») adds to the installed list a second source and two ways to name an exe, all in
  `process_picker_controller.dart` and `process_picker_parts.dart`. «Installed | Running» shares the
  search line; the Running list is read again each time the tab opens (`RunningProcessesSource`,
  `docs/map/vpn.md`). A typed name with no row is offered last as «Use $name» (`typedProcessOffer`: a bare
  name gets `.exe`; next to matches only an `.exe` name no row has); «Browse…» takes the name of a file
  from `ExecutableFile`; a held name the open list lacks stands first. No build of this app is listed on either tab
  (`withoutOwnBuilds`, `installed_apps_source.dart`); a rule held for one still shows. Only the exe name is stored, never
  a path. The tabs and the extras key on the rule kind, so Android is as it was.

### Tokens, never literals

- No hardcoded colour, radius, spacing or font size in a widget. `Color(0xFF…)` outside the token
  files in `lib/core/theme/` is a review failure. Where tokens come from and how a widget reads them:
  AGENTS.md, *One number lives in one place*. A value with no token is a named constant on the widget
  that owns it (`docs/code-style.md` §2.3–§2.5).
- Themes are an enum of four — DarkTheme, Light Neutral, Light Rose, Light Cyan — and the picker
  offers all four. The three light ones are one structure with three palettes. The shell's quick theme
  control switches between dark and the light palette chosen in Settings, Light Neutral by default.
- **Brand or accent is the design's call.** `brand-*` is theme-invariant and carries identity;
  `accent-*` carries legibility. They coincide in DarkTheme, so a value that looks right there proves
  nothing. Read the binding off the component; where it looks wrong, ask — never substitute. Agents
  chose `accent-*` three times because brand washes out on light palettes; that is exactly the swap
  this rule forbids. The connect button's loader binds `brand-*`, the standalone loader `accent-*`.
- The chromatic aberration is three zero-blur shadows in the brand colours: `BoxShadow` lists on
  containers, `TextStyle.shadows` on text, never a blur. The design's `lg` glass has no Flutter
  equivalent: approximate it with `BackdropFilter` and flag it in review. Scrims never blur.
- No tracking the design does not give. Tektur sets `letterSpacing: 0` explicitly, because an omitted
  value is not zero: `ThemeData` merges the app's text theme onto Material 3's and `TextStyle.merge`
  fills every null slot from it. `test/core/theme/tokens_test.dart` holds the role scale: swapping two
  weights once moved 22 goldens silently.

### Icons

- No stock icon set: Material Symbols and Fluent fill one em box by wildly different amounts —
  measured, from 1.12 for `vpn_lock` to 3.69 for `keyboard_arrow_up` — so one size draws visibly
  different icons. The design sizes every icon by its longest side, which a font can carry; the
  GlitchIcons font is built from the Material Symbols vectors in `assets/icons_src/`, each cropped to
  its artwork (the `icons-sync` skill).
- A widget never names a glyph. `AppIcons` (`lib/core/ui/app_icons.dart`) maps a role to a glyph and
  is read as `context.tokens.icons.*`. A new meaning gets a new role, never a lookalike glyph.
- An icon-only `GlitchButton` (`.icon`, `.secondaryIcon`) takes a required `semanticLabel`, a string from
  `accessibility.*`; `test/core/ui/icon_button_semantics_test.dart` holds the screens that carry them.
- Every icon size goes through `tokens.metrics.icon(design)`: the design's number is the artwork, and
  the font is sized by its em box. The ratio is `GlitchMetrics.iconEmScale`, measured, and
  `test/core/ui/icon_ink_test.dart` rasterises every glyph and fails when one stops agreeing.

### Widgets

- A scrollable that brings its own child into view inside a scrolling page (a strip pinned in a page, a row of
  chips) calls its own `ScrollPosition.ensureVisible`: `Scrollable.ensureVisible` scrolls every ancestor too,
  and Home with Play's country strip took the page back to the top on each scroll that moved its mark. Focus
  and the keyboard's reveal want every ancestor, and keep `Scrollable.ensureVisible`.
- **Every `core/ui` widget supplies its own `Material`** ancestor — `Material` for a surface,
  `MaterialType.transparency` where only the ancestor is needed. One that leans on the caller's
  `Scaffold` draws its text with a yellow debug underline the moment it sits in a golden, a sheet or a
  stack. An ink ripple lands on the nearest `Material`'s ink layer: a control on an opaque bar gives
  itself one, or its ripple draws under the bar.
- **A button is `GlitchButton`, F1** (`glitch_button.dart`): primary, secondary, secondary-icon, danger,
  icon and link are its named constructors. Each type's fills and shadows are in
  `glitch_button_look.dart`, the loader is `glitch_button_loader.dart`, and the 200 ms ease is
  `GlitchMotion`. A loading button stays focusable and drops the tap, so pass `loading`, never a null
  `onPressed`, while work runs. `forcedState` draws one state regardless of the pointer, for the gallery
  and the goldens; `confirmsCopy` owns the one-second «copied» flash, and `confirmed` shows the same check for an action
  that ends after the tap, held by the caller. A widget that draws its own button
  instead is a review failure. The exceptions are the window's minimise and close, which are Windows' own
  shape over a `GlitchSurface`, and the rail's theme toggle, which is not an F1 type, stays private to its
  bar and is to be replaced.
- **A settings row never cuts its text** (`GlitchSettingsRow`, F19). The label, the chosen `value` and the description wrap
  and grow the row. The value is the second line under the label. The row measures its control during layout
  and puts it below the texts, aligned to the end, if the longest word of the label, value or description needs more
  width. Where the glyph and the chevron alone leave less than that word, the texts stand under them across the row.
  A word wider than the row still breaks: the type is never made smaller. A name of a
  server, provider, device or app in a list row keeps its one line (F7); that is not settings text.
- `GlitchSurface` owns hover and press for any control that paints its own fills, and `GlyphSlot`
  places any icon in a flow (`docs/code-style.md` §1.6, §2.1). Writing either by hand is a review
  failure: every hand-rolled copy drifted from the others.
- **Fade to the real ground, never to `Colors.transparent`.** `Color.lerp` towards a translucent
  colour walks the alpha down while the channels go to black, so on the light palettes the fill
  flashes grey on the way in and out. Name the ground — `bg`, or the parent's fill.
- **Design heights are minimums.** A Figma text frame has no leading and a Flutter line box needs
  about 1.3 em, so a fixed height from the design clips. Box a label to the design's line height so a
  busy and a calm state keep one height.
- A row that paints a fixed number of lines keeps one extent, `textRowExtent`: the design height
  at text ×1.0, plus what those lines grow by under the context's `TextScaler`. The line height is
  what the text engine paints (`lineHeightOf`), a whole logical pixel at any device pixel ratio. A
  list stays lazy and takes the row's own `RowText` (its lines and its style). At ×1.0 the extent
  is the design height. A table head grows the same way, so an overline is not clipped.
- A row that can sit in a narrow column keeps its trailing content `Expanded`, so grids and two-column
  layouts do not overflow.
- **A `Border` in a `BoxDecoration` insets its child**: a 42 minimum lays out at 44, and a border on a
  table row shifts its columns off the header's. Draw the ring with `GlitchSurface.ring`, a 1 px
  stroke inside the box painted over its child, so it takes no width and nothing a neighbour or a
  scroll view paints reaches it. Where the box is no `GlitchSurface`, a foreground decoration from
  `surfaceRing` does the same.
  `DecoratedBox` paints an edge without adding height, where `Container` adds it.
- A knob as tall as a bordered track is stacked over the track; as its child it is held to the content
  box and turns into an oval.
- A field paints its own box — `bg`, a hairline, the radius — with the `TextField` inside stripped to
  `InputBorder.none`. `OutlineInputBorder` reserves room for a label and fights a minimum height, and
  `InputDecorator` honours `isCollapsed` in layout but not in its intrinsic height, which floors at 48
  (`isDense` is honoured by both). The vertical padding is the box: without it a field collapses to a
  hairline in a row that gives it no intrinsic height.
- A `ConstrainedBox` cannot narrow a tight incoming width; wrap it in `Align` first.
- A `ClipRRect` over a decoration that carries the border cuts the stroke's outer half at the corners:
  clip inside the border, or round the decoration itself.
- Two cards side by side in a `Row` share a height only through `IntrinsicHeight`; a `Row` in a
  `Column` does not give them one.
- `buildTextSpan` is the only hook for colouring a `TextField`'s text, and rebuilding the span drops
  the IME's composing underline mid-word: keep the base span while composing.
- F1's focus ring is a keyboard affordance, as `:focus-visible`: a control draws it through
  `GlitchKeyboardFocus`, which reads `GlitchFocusVisibility` — on after Tab, an arrow, Enter or Space,
  off at the next pointer or touch down — and never through `FocusManager.highlightMode`, which stays
  `traditional` after a mouse click. A click, a tap, a container's opening or focus a dialog moved by
  itself shows no ring, and `GlitchField` reads the same signal for its accent border and its ring:
  focus starts in the add stepper's field (`GlitchInitialFocus`) and the caret shows it, the ring waits
  for Tab.
- Every control a user can Tab to goes through `GlitchKeyboardFocus`, so the keyboard reaches it and the
  ring shows. `GlitchSurface` and `GlitchSurfaceTarget` carry it themselves (`GlitchSurfaceFocus.inside`,
  F19's offset of −2, by default; `outside` for a control with room round it, such as the rail's theme
  toggle and the bottom bar; `none` where the caller draws a ring of its own); a bare tap target takes
  `GlitchTapTarget`, never a `GestureDetector`, which Tab does not reach. A control that holds another
  focusable (a row with a ⋮ in it) is read with `ownFocusOnly`, so the row rings only while it is the
  one in focus. `GlitchToggle` and `GlitchCheckbox` draw a value and no gesture: the row that owns the tap
  carries the ring and publishes its hover and press (`GlitchInteraction`) for the toggle to read. A
  settings row leaves that toggle unfocused, so the row's ring is the only one. The tests find a ring
  through `test/support/focus_ring.dart`.
- Each settings page except Advanced Routing uses one `SingleChildScrollView`, built whole: a lazy list leaves the controls past its cache
  edge unbuilt, so Tab skips them or lands on stops that draw nothing. Flutter's traversal scrolls a
  stop only when it lies past the viewport's end, so `GlitchRevealKeyboardFocus` (`keyboard_focus.dart`) scrolls the stop Tab brings
  in from outside the list (or wraps to) into view. A long screen that must stay lazy scrolls to the
  focused control the same way.
  The advanced routing page scrolls its rules in a `CustomScrollView` on every shell (`advanced_routing.dart`):
  the phone and the tablet stack the groups and the selected group's rules in one scroll, and the desktop
  scrolls the groups column whole beside the rules. Those rules are a `GlitchLazySliver`. A rule's value keeps
  wrapping onto as many lines as it needs, so the sliver supplies `itemExtentAt` from `RuleRow.measureHeight`
  (measured with `TextPainter` using the row's styles, column widths and left-out reason line) so a far jump
  lays out only the rows around where it lands. The list forces each row to that measured height, so a change
  to `RuleRow` that `measureHeight` does not copy overflows the row; `rule_row_height_test` holds the two
  together. A failed geo download gives the row its specific reason in place of the generic missing-file
  note. Both measurement and layout use the file card's words, including the route recorded with the failure.
  Those extents stay while the rules, their labels, the width, the scales, whether the checkbox
  shows, the reasons and the route names are unchanged. A rule is a stop
  whether or not the list has built it: the sliver scrolls an unbuilt row into view for Tab and Shift+Tab.
  What applies lists its planned rules in the same sliver, and a planned rule is not a stop.
- A long list of servers is a `GlitchLazySliver` (`glitch_lazy_sliver.dart`): Home's choice and provider
  sheet, the settings pickers, Send to TV's choice and the advanced home's servers table. A row that is not
  built has no focus node, so the sliver takes Tab, Shift+Tab and the arrows itself and scrolls to the row
  through `GlitchLazyRowReveal`, the first row and the last included. Shift+Tab lands on a row's last stop,
  an arrow on the row, and a text field keeps the arrows. Every such list takes its keys from the sliver:
  none keeps a copy. A key ends the move before it, and a wrap onto the first or last row scrolls it in.
  A row that holds the focus is kept built (`AutomaticKeepAliveClientMixin`) while it scrolls out of the cache, so a drag
  of the list does not drop the focus back to the control before it.
  Given `itemExtent` or `itemExtentAt` the list lays out only the rows in view when it jumps, finds a
  row at an offset by search over the offsets it holds (`SliverPrefixExtentList`), not by adding up the extents
  before it, reports its exact end from the first layout, and scrolls straight to the start of a row it
  reveals (`GlitchLazyRowReveal`'s `offsetOf`); without extents it steps from the nearest row built.
  A key from a stop before or after the list enters it when the rows between them are not built: the list places
  itself between the two stops by their scroll offsets in its own scroll, by their traversal orders, or by where
  the scroll view stands on screen. Left and Right end a move under way as Down and Tab do. The table's body
  still wraps `GlitchRevealKeyboardFocus`, so a stop that is already built and sits above the viewport is
  brought into view, and its `wrapsBeforeRows` is off so Shift+Tab from the search leaves toward the page's
  order. The tablet's and the desktop's provider list and their search results (`CountryServerList.keysReachEveryRow`)
  are such lists too, and their rows are found by server, so the focus goes with its server when the order changes; the television's takes its D-pad from
  the page and is not.
- A provider's row of K12's table holds under the columns' names while its servers scroll: the table gives its lazy list the
  rows that are `heads`, and the list draws them over the blank room it leaves for them (`SliverHeldHeads`,
  `core/ui/sliver_held_heads.dart`). A head is one widget wherever it stands, so there is one stop for the keyboard and one
  node for a screen reader, and its focus and a rename in it go on. Built are the heads near the view, the one that holds and
  the one with the focus, so a scroll costs the same with one subscription as with fifty.
  A held head is painted and pressed over the rows, and the rows behind it are hidden from a screen reader.
  `SliverHeldHeadRoom`, before the list in the scroll view, makes every row asked into view stop below the head. By
  position a held head stands among the rows behind it, so in such a list a row's own controls decide where Tab leaves it.
- Tab finishes a group before it leaves it. Flutter orders a screen's controls by position alone, so
  beside each other two columns interleave. Every card, section, table, list and row that holds
  controls is a `GlitchFocusGroup` (`glitch_focus_group.dart`); `GlitchSection`, `GlitchSettingsGroup`,
  `GlitchExpandableCard` and `GlitchInboxCard` are groups themselves, and a new container of controls
  is one too. The shell is an `OrderedTraversalPolicy` over `GlitchShellFocusOrder`: top bar, rail,
  page, status bar, and the phone's bottom bar after the page. A screen that lays out two columns
  wraps each. The tests walk a round with `tabRound` (`test/support/tab_order.dart`).
- Controls inside a field that commits on focus loss — a rename's ✓ and ✕ — take
  `canRequestFocus: false`, or the commit runs before the cancel tap. The phone's rename draws them
  outside the field (`RenameTouchActions`), so they sit in a `TextFieldTapRegion` of their own: a tap
  outside the field's region unfocuses it, and that commits before the cancel.
- **An icon-btn's 48 hit area** is `GlitchHitArea`, which lets a pointer reach the child without the
  layout growing. It reaches only as far as every parent's own bounds do, since a parent drops a pointer
  outside its size before the child sees it: a row that holds an icon-btn is as tall as the area, and the
  8 a hit area adds on a side lie inside the row's bounds. Where the row cannot grow, `GlitchTapReach` wraps the row
  with its margins and `GlitchTapReachTarget` the control. The reach stays inside the wrapper's bounds, moving inwards at an
  edge so that it keeps its size.
- **A `Tooltip`, a menu or any other `OverlayPortal` stands where its semantics are kept.** The portal's overlay child
  always has a semantics node, and only the anchor's own node names it. Under `ExcludeSemantics` or `excludeSemantics: true`
  there is no such node, and of two portals that merge into one node one loses its name (flutter/flutter#197102). Windows'
  accessibility bridge then refuses the update («Failed to update ui::AXTree»), a screen reader keeps reading the old screen
  and the process ends some clicks later. So a tooltip goes outside the semantics that drop its child's
  (`SelectableButtonSemantics`), with `excludeFromSemantics` where the child already has the name; a row with a
  tooltip inside it leaves its parts unread one by one (`AppChoiceRow`). An anchored menu or a portal
  inside another's anchor gets `Semantics(container: true)` so its overlay stays attached during route
  transitions. An overlay with nothing to read, such as the ring of `GlitchFocusRing.above`, is an
  `OverlayEntry`, which adds no node.
  `test/app/screen_reader_tree_test.dart` walks the shells, the television's among them, and holds each
  update to the bridge's rules. A new screen with an overlay joins that walk.
- **One node carries a control's name, role, state, action and focus**, and the walk fails on a control whose
  press or focus is on another node than its name. `excludeSemantics: true` or `ExcludeSemantics` over an
  `InkWell` drops the focus and the press with the texts, and `explicitChildNodes: true` leaves them on a
  nameless child. So a control read as one name is a `ControlSemantics` (`GlitchTapTarget`,
  `SelectableButtonSemantics` and a switch row are built on it), and a surface that holds other controls takes
  `GlitchSurface.semanticLabel`, whose texts join the name. A scrim is a `container` of its own, or its
  Close becomes the route's name. A row that draws a tick or a radio says it: `ControlSemantics.checked`,
  `TvLazyRow.checked` on the television, and a `Semantics(container: true, checked:)` round a row that
  holds other controls.
- Material's tooltip enforces a minimum height (24 on a desktop, 32 on Android) that stretches a
  custom box: set `constraints: BoxConstraints()`. It places a tooltip above or below its target,
  which for a rail item lands on the rail or the top bar; place it beside the item.
- A widget that consumes the status inset still leaves it in the `MediaQuery` its siblings read: tell
  them. The top bar paints behind the inset rather than sitting in a `SafeArea`, which would leave the
  Scaffold's ground showing.
- `OverlayEntry` fights `Dismissible`.
- **Toasts are one layer above the app's `Navigator`**, not an overlay entry: `GlitchToastLayer` wraps what
  `MaterialApp.builder` hands over, so a sheet, drawer or dialog pushed after a toast never covers it
  (F9). A toast is one of four kinds — success, info, warning, error — and a copy is no toast: the button
  that copied says so (`confirmsCopy`, F1). On the desktop a toast hugs its text from `GlitchToast.minWidth`
  (328) to `desktopMaxWidth` (512) and past that wraps by words up to `maxLines` (6), never cut on one line:
  40 for one line, 20 more for each further one (58, 78), with the F1 secondary compact action and
  `GlitchButton.dismiss` after it on the text block's centre line, adding no height. On the desktop and the
  television a toast stays `GlitchToast.lineDuration` (2 s) longer for every laid-out line after the first
  (`GlitchToast.timeout`; `_ToastCard` counts the lines of the first frame's paragraph and restarts the
  countdown), and the phone keeps 3 s and 5 s. The time counts only while the
  window is in front (`windowInFrontProvider`, handed to the layer by
  `WindowInFrontScope`): behind another window, minimised or in the tray it
  waits with the timer still, a gap with no frame does not count, and a toast
  that goes behind a newer one keeps the time it has already spent. On a phone
  the window is in front while the app is resumed. On the desktop a toast stands
  `spacingMd` under the window header; on a phone, `spacingMd` under the status
  bar. On the phone it fills the
  column, its text wraps up to `GlitchToast.maxLines` (6) and ends in «…», the × on the first line and the
  action under the text: 48 tall for a short message, 86 with an action. A `message` takes the text before
  a `title`. The toasts behind the newest are `GlitchToastBehind` shapes cut to its height. `GlitchToastMessenger.maybeOf` is null
  where a harness builds its own `MaterialApp` without the layer.
  **On the television** every toast is F8's `remote` (`GlitchToast.remote`): the desktop's toast up to
  `televisionMaxWidth` (420) with padding 0 12 and no ×, drawn at the foot of the title-safe area on the main
  column's start edge (`TvLayout`), one at a time. Actions take priority. Update reports and
  refusal notices each get a turn in arrival order, including those interrupted by an action. Other timed
  toasts keep only the newest while they wait for the D-pad or an update report. Only a toast without an
  action runs the timer. An action takes the D-pad one frame after it is drawn (`_RemoteToastCard`, an explicit
  `requestFocus`, since `autofocus` yields to a scope that already holds focus), the arrows are consumed inside
  it, and OK runs the action and removes it. Back is answered by `GlitchToastHost`, which stands above
  `MaterialApp` as a `WidgetsBindingObserver` so it is asked before the app's navigator: a route's `PopScope`
  never sees that Back.
  Only a toast with an action takes Back; one without leaves by itself and Back pops the
  route. The toast's node goes with it, and the focus falls back through the scope's history to the
  row that raised it, also when a pushed screen closed in between (the DNS server). `GlitchToastLayer` needs a `GlitchToastHost` above it, in `glitch_app.dart`, the gallery
  and `pumpScreen`.
- **A selected row is `surface3` with no ring** (`GlitchSurface.selected`), unchanged under the pointer;
  green stays on controls. A card or a settings group is a fill or a ring, never both, and a row, a
  menu item and a toast read their height from `metrics.control`.
- **Every paste field** sets `enableIMEPersonalizedLearning: false`, `autocorrect: false` and
  `enableSuggestions: false`: it receives UUIDs and WireGuard private keys.
- A screen handles every state the design draws and every one it implies: empty, loading and
  refreshing, an error that says what to do, the four connection states (disconnected, connecting,
  connected, error), and a rule the engine cannot honour looking unsupported.
- A number fitted rather than measured says so where it is declared, so the next design pass knows to
  measure it. Where a line cannot hold its parts at the narrowest frame, which part gives way is the
  design's call: ask.

### Home with Play

K42, flow L: another Home, the stored `HomeStyle.list` (default `button`), chosen by the Home style row
(`HomeStyleRow`, over `homeStyleProvider`, `lib/app/home_style.dart`). `PlayHomeLayout.of(context)` says which of three layouts a window takes, once, in
`HomeShell`; a null answer means the window draws no Home with Play: the phone's shell on a window whose shortest side is under the tablet's
minimum height (`phone`), the same shell on a window that holds it (a tablet held upright, `portrait`, LB1: the shell's body is
`GlitchShell.fullWidthBody` instead of the sheet's 500 column), and the desktop's Standard window (`desktop`, LS1). Advanced, the
television and the tablet's own shell (a window of 840 × 480 and over, which lists the servers on Home already, K36) never draw it.

- **No Home feature lives in one Home only.** What Home shows of a provider's servers (the head and its actions, Auto, the
  countries, the server rows, the star, the long-press menu, the update and ping runs, the search, the empty pool) is built once,
  in `provider_servers.dart` (`ProviderServersState`) and
  the parts it draws from (`PoolPaneHead`, `ProviderListArea` with `CountryServerList` and the countries column, `ShelfTile`,
  `ServerChoiceRow`, `pool_pane.dart`), and every Home
  that lists servers draws from them: the television's, the tablet's, Home with Play's. A fact of the head that does not fit its
  column is left out whole (the traffic bar with its figures), never cut; the phone's and the portrait tablet's head (the name a picker) runs
  its facts under the buttons, the whole width, and the expiry gives way before the traffic. A feature
  added to one Home is added there. While Home is open, `HomeShell` holds `ProviderListPlace` (`provider_list_place.dart`).
  A tablet's turn keeps the search, server first in sight and ranking history. The warning on the
  open provider and in TV Details reads the stored subscription through the same `line` as K4 and K11, and only
  after an update that failed: a 402 is an answer, and the head's figures tell it. On the desktop's List K4's bar
  keeps its figures while the open head has the warning, and says the line itself under another head or a search.
  While the device is offline Home says so once. When it returns the stored failure still stands until an
  update succeeds.
  The movement clock belongs to the page. Another provider drops the search and the place.
  A layout differs only in how it places the parts (a countries column or a strip). The
  status at the top of a Home with Play is `PlayStatusHead`; the television's and the mascot Home's are `HomeHero`'s and
  `ConnectionStatus`.
- **The button** is `PlayButton` (`core/ui/play_button.dart`), K42's Lens look, drawn from the phase and `linkLostProvider`. Its glyph is painted, not an icon: a triangle and a square of four points that morph over `GlitchMotion.stateDuration` on `stateCurve`, the colours following and the error's break fading in; `still` (Reduce motion) or the system's animations switch draws a change at once.
  `HomePlayButton` wires it: a tap disconnects a connected tunnel, **ends an attempt that is still connecting**
  (`HomeController.disconnect`), and otherwise connects, which settles Auto across every provider where nothing is chosen
  (`HomeController.connect`); while disconnecting the tap
  is a Connect that waits for the stop. `pressConnect` ends a connect too, for the Homes that call it.
  A held key is one press on it and on `ConnectButton` (`HeldKeyFilter`, `core/ui/held_key_filter.dart`). Its label is the action
  (`accessibility.*`); the state is told by the status word, a polite live region of its own: the time and the traffic beside it
  change every second and are not announced.
- **Reconnecting** is derived, not reported: `linkLostProvider` is true while the session is connected and `VpnStats.linkUp` reads
  false, whether or not it was ever up (B-0615, B-0642); null, before the core's first conclusive probe, reads Connected. Stats that arrived before the session was connected do not count.
  It is also true while Windows restores a session (`docs/map/vpn.md`, *Reattach, and what the core owns*).
  With the kill switch off, Home and the tray then say «VPN is off, connecting» (`tunnelGoneProvider`).
- **The bar.** `GlitchShell.play` puts the button beside the pill on every tab (`PlayBar`, 12 apart, centred together against the widest pill, so
  the button stays where it is while the open tab changes the pill's width), and over
  the bar's right end, 16 above the pill, where `PlayBar.fits` says the row does not fit between the 16 sides. The fit is measured
  from the pill's width (`GlitchBottomBar.geometryOf`: the language; the labels are measured at the unscaled type, so the system
  font scale does not move it), taken at the widest tab so it does not change between tabs. A page leaves room for the floating
  button through `BottomBarPlayScope.clearanceOf(context)` (`play_bar.dart`); none reads `GlitchBottomBar.clearance` directly.
  A control that floats over the pill takes the pill's top from `BottomBarPlayScope.pillTopOf(context)`, none while the keyboard has the bar away.
  Where no phone shell stands above a page the scope is missing and nothing floats.
- **The phone's page** (`PlayHome`, layout `phone`) is one scroll: the status with the chosen server, a band on `surface`; the
  provider's head (its name with an arrow opens `showProviderPick`, K10's rows over a search across every server) with the search
  inside the provider; Auto; the countries strip (`CountryStrip`); and the servers. The rows show
  the ping and the star, with no pulse (`ProviderServerRows.pingButton` false); the one-server ping is behind the long press.
  While the link is down and the tunnel reconnects (`linkLostProvider`) no row reads «Connected» (LM24).
  In a phone's window wider than the sheet's 500 the head's grounds run to both sides and the content keeps to the column.
- **What stays over the phone's servers** is `HeldPageHead` (`held_page_head.dart`), the first sliver of that scroll: the status, the
  provider's block, Auto and the strip are its children, and it draws at the top those that stay over the servers. It chooses from the parts as laid
  out (the status and the block over four servers, the block alone over three, or nothing) at the list's top, and away
  from it only for another room, text, interface size, language or provider; the room is the page's with the keyboard's inset added
  back, read off the view, since the scaffold hides it. Nothing is chosen or put right after a frame: whatever changes the
  head or the servers corrects the offset in the layout that changes them, so the server first in sight stays where it was
  (`CountryListLayout.offsetFrom`), and the search keeps its caret. A new order, a ping's or a sort's, is seen in place
  (`keepsOrder`): the window stands at the same place of the provider's whole list, though another country may be there now, and
  no server or country takes it along, servers that came or went with the same update or not. A country that takes another rank
  because its best server came or went is no new order. A list that stands short of its first
  server, Auto still in sight, does not follow a server.
  A list whose head is outside its scroll keeps its place by the same sliver with nothing drawn, `HeldPageHead.outside`: the
  desktop's List and its search, the tablet's lists (`ProviderListArea`, `EveryServerResults`) and K12's table. The server
  the keyboard's focus is on stays in place of the first one where the change would take it out of the window, at the list's top
  too, so that no change leaves Tab and Enter working on one out of sight; one that a new order takes out of it is followed by as
  little as shows it whole. A row behind the
  held head of its country or provider is not in sight there. The table's lines are placed by `ServersTableLayout`: a provider in
  sight that was folded or opened keeps its own row in place, at the top where it held, and otherwise the first server in sight
  stays, or its place in a new order. Another provider or search starts from the top, and a list at its top stays there. `listLeadingExtent` is what scrolls away
  before a country's heading is under what stays, so a tap and the strip's mark agree.
  A list with heads that hold scrolls by `stillAtListEnds`, with no indicator: Android's stretch at a list's end would move them
  with the rows, and one refused by its notification still stretches as a finger is lifted at speed.
  The traffic leaves the status line under 340.
- **Back to top** (`BackToTop`, `back_to_top.dart`; K42) stands over the foot of every long list of servers on Home: the phone's
  page, `ProviderListArea` and `EveryServerResults` (the upright tablet, the tablet's own shell, the desktop's Standard window) and K12's
  table; the television has Back for it. It wraps the scroll view and reads its place from the scroll's own notifications; the
  caller says how far over the foot it stands and, on the phone, how much `HeldPageHead` holds over the list. It is there only
  where all that takes its press, 48 high on a touch shell, is under what is held and under a toast of six lines with its action
  (`GlitchToast.lowestFoot`), and it goes at once where that room does. It hands the wheel and
  a drag over it to the list, whose scroll view is under it and not above. The list ends in a
  `BackToTopRoom`, which takes the room for its last row only where the list is long enough to show the button;
  `HeldPageHead.foot` asks the same `extentAfter`, so that the end it corrects the offset to is the end drawn. The keyboard
  takes the parts in `ServerListFocusOrder`, the button before the rows, under an `OrderedTraversalPolicy` the page sets. A part of
  the phone's head that has gone out of sight comes after the button, since the focus on it takes the list back to its top.
- **The tablet held upright** (`PlayHomePortrait`, LB1): the status and, in the tablet's 24 side insets at touch density, the
  provider's head with the sheet, every fact and Update and Ping all as labelled buttons (`PaneActions.labelled`), the search
  inside the provider, Auto across the width and under it `ProviderListArea` with the countries as a 200 column
  (`TabletLayout.countriesRegular`) beside the servers, each scrolling on its own under the bar with Play.
- **The desktop's Standard window** (`PlayHomeDesktop`, LS1–LS4, LS8–LS11): `PlayStatusHead(play:)` heads the page with Play at its
  left, and the session's time stays with the window's status bar. At the left, 176 wide, the search across every server and the
  providers as a tree, the open one's countries nested under it (`CountryColumnItem` at the desktop's control height); at the
  right the provider's head with ⋮ (`PaneActions.aside`), Auto with Update and Ping all beside it as icon buttons, and
  `ProviderListArea` with the servers at the pointer's density (`ServerRowEnd.pointer`, read off
  `isDesktopScope`: the ★ and the pulse that pings this server come up under the cursor; no ⋮,
  the options are on a right click). A search
  (`_allQuery`, held by `PlayHome`, apart from the phone's search inside a provider) replaces the right side with its results by
  country, a row naming its provider; a click on a result picks the server, opens its provider and clears the search, and so does a
  click on a provider in the tree. Ctrl+F (Cmd+F) puts the caret in the search (`GlitchSearchController.focus`) and Esc clears it: `CallbackShortcuts`
  over a `FocusScope`, which keeps focus that leaves the field inside the page.

### Home and connect

- `home_notifier.dart` loads the preferences and rule groups, builds the geo folder through
  `GeoPipeline.buildAssets` and calls `VpnService.connect` (`docs/map/README.md`, *Routing reaches the
  engine*). A geo build that fails still connects, with an empty folder. The warning, where there is one, is a
  `GeoWarning` on a signal of its own that the shell listens to (`sessionGeoWarningProvider`), because
  `connectFailureReporter` toasts on `Err` only and ignores the value of an `Ok`.
- **A change takes hold by itself**: `HeldRoutingChange` reconnects for whatever the running session has not taken
  (`docs/map/vpn.md`, *A reconnect is one replace*). `HeldRoutingListener` in `HomeShell` keeps it going, tells it when a container
  over the shell closes or has not been touched for a while, or the app is left, and shows why a change did not take hold. A screen says only that a write failed
  (`repositoryFailureReporter`), never that a change waits.
  Only the row (`GeoFileWaitLine`) reports a failed download on its own.
- **Why there is no VPN** (K9, «The cause under the state») is `CauseWords`: a title and at most one
  button. `watchHomeCause` makes it of `connectCauseProvider` (`docs/map/vpn.md`, *Why there is no VPN*), and leaves the button out where the
  page or the platform cannot take the step. `CauseNotice` (`core/ui/cause_notice.dart`) draws it centred under the state;
  List, the table and K3's notice place `CauseTitle` and `CauseButton` themselves. `CauseAnnouncement` has a
  screen reader hear the state and the title as one node. The TV has no button there: its servers are on the page, and it has the VPN alone.
  On phone, tablet and Windows, a refused sole server leads to Update for its subscription or Add configuration
  when no download is available. Update shows progress and gives way to Add configuration if the fetch succeeds and
  the refused server remains the only one. Change server opens the picker where another saved server exists and the page has no list.
  On a phone too short for all of it the mascot narrows from 217 to 152, and then scrolls away above the state.
- **The steps out of Home** are `ConnectSteps` (`features/home/application/connect_steps.dart`), wired in `lib/app/connect_steps.dart`: the proxy's
  panel at its port, the rule's form (a provider's rule opens Settings › Routing), and the installed copy beside a portable
  one. A step that could not be taken is a toast. One it does not hold this device cannot take, and there is no button then. The tray's menu asks for the same step through
  `connectStepRequestsProvider`, and the shell takes it with Home in view.
- **K9** (`core/ui/connection_status.dart`) is the line under the mascot: the status word
  (`connectionInfo.state.*`, and `home.status.notConnected` for disconnected; `danger` on an error), and
  under it the live node's name. The app holds no place text, only a server's name and country code, so the
  name stands where the design draws the location. The name slot keeps its height while disconnected.
  On Windows the held kill-switch line uses that slot (SS36), or sits under the name after an error (SS37).
  While Home is collecting information, the status stands alone.
  In advanced details it follows the status and wraps onto the next row when necessary (SP28).
  Home with Play's `PlayStatusHead` puts it after the status too, while no session runs (LS17, LS18), and
  with no servers, or with a store it cannot read, the desktop draws the status and the line alone over what stands
  there (LS19). Every Home
  takes the condition from `watchHomeKillSwitchHolds` (`home_status_line.dart`).
  The phone adds the session's timer beside the status and the traffic line under the location;
  the desktop leaves both to the status bar. The home draws no connection-info panel: the simple desktop's
  Details is the status bar's, and the phone's detail is the Info destination.
  **The start** (`coreCollectingProvider`, SM9; the status line, the TV hero and the details read it
  through `homeCollectingProvider`, and the words through `connectionStatusWord`): from launch until `initialize()` has returned — the core
  says nothing at launch when it has no tunnel, so its first event is no signal — or the first status event,
  the mascot rests dimmed and unpressable and the line reads `home.status.collecting` with three dots that
  `ConnectionStatus` draws itself (still with reduced motion). On the phone the saved servers set the
  layout, so until `serverGroupsProvider` has answered nothing is drawn: no loader, and a mascot that
  appears where it stays. `reportedStatusProvider` (`lib/data/live_session.dart`) does not rely on hearing the replay: the plugin's status
  stream keeps no last value, and a home that first listens after `initialize()` replayed a live session
  (Back and reopen, a disguise switch: the process outlives the activity) would read disconnected over a
  running tunnel, so once `initialize()` has returned with no event heard it emits the service's `status`.
  When subscriptions join, Home follows the chosen server or provider Auto, and a page that lists
  the removed copy's servers turns to the one that stays. Open details, the server picker
  and Add follow the surviving subscription through `openSubscriptionProvider`, including on TV.
  The fetch can still be running under the original id until the scheduler publishes its result.
  A waiting Connect or Windows resume still has the same choice. A start that
  already read the servers rebuilds its pool and routing if the join committed during preparation.
  Stop in the add stepper only deletes the group it created. A join that already removed it counts as success.
  If the saved servers are visible before the saved selection is restored, Connect waits for that
  selection. From the press, Home and the tray read Connecting through `connectionPhaseProvider`,
  and a press made on Connecting cancels the attempt, where a press made before it joins the start under way.
  A server change under a session that is up is `ConnectionPhase.switching`. The status line reads it through
  `statusPhaseProvider` and the button through `connectControlPhaseProvider`: both stay Connected for
  `switchQuiet` and then say Switching, and the word stays that long after a successful change. Connection Info
  reads the same status as Home and names the running node during the quiet window. A failure or
  cancel clears Switching immediately. The new server's
  name is shown from the pick. The row the session was on keeps Connected (`carriedServerProvider`); the row
  it is moving to shows `SwitchingMark` once the word is up. A press cancels by disconnecting. While a stop
  runs the press connects once it is done; the status says Disconnecting, or Not connected after a cancel of a
  start still connecting.
- **A proxy session** (`proxyStatusLine`). Nothing in a proxy mode reads as protected, so its mode's word stands
  wherever the VPN says Connected (the person, 2026-12-18). `statusModeProvider` says which mode the words take: the
  session's own until it has stopped, and the chosen one with none up or while Android has not said what runs. Every
  Home reads its line through `watchHomeStatusLine`: `proxy.notRunning` or `proxy.systemNotRunning` as the whole
  status; the mode before Connecting, Switching, Reconnecting, Disconnecting and an error; and while the proxy runs the
  mode and the address, or the mode alone while the port is not known. The address is an F1 link · code
  (`ProxyAddressLink`), whose 48 is higher than the 16 line it stands on, so `GlitchTapReach` around the line and its
  margins brings a touch to it. At touch density `HomeHero`'s status under a running proxy is at least that 48, since
  the reach ends with it and takes nothing from Connect. Home with Play drops its traffic in a proxy mode. The
  television reads every mode as the VPN, so none of this is drawn there. Info's strip and card say `proxy.notRunning`
  too, and while the server changes the strip says Switching, with no address.
- The address opens one panel (`showProxyAccess`), a drawer on a wide shell and a sheet on the phone, with the running
  address and the login that listener asks for; the panel stays through a server change and removes its
  rows and copy controls when the session ends.
  Copy as URL requires known authentication and names `http://`: under `socks5://` a program may resolve names itself,
  past the proxy. The login and the password are drawn in that panel and copied from it, and are never a tooltip, a
  notification, in the semantics tree or a log line: a screen reader has the row's label and a copy button that names it. The advanced column ends in the mode chip (`ConnectionModeLine`), which
  names the mode of the status and checks it in its menu; in a column too narrow for both the address stands under it. A pick stores the mode, and the shell that watches the stored
  mode asks to replace the session. If that is refused, Home still names the session that is up, and picking the
  stored mode again asks once more (`applyChosenMode`).
- The live server's row says the mode's word by its green dot in every list (`ConnectedMark`). The tray leads with the
  mode and the address (`tray.proxy`, `tray.systemProxy`) and gives the server's bare name under it, in the menu and in
  the tooltip, where the name is what is shortened (`maximumTrayTooltip`). The Android notification takes the same line as
  its title from the session being started, so it stands with no UI (`notification.proxy`; a system proxy uses
  `tray.systemProxy`), and its `connected` text is empty; a tunnel keeps the app name and Connected. Locale changes
  refresh both from the live session.
- **The still mascot** is F4's dog in its state's fill (`accent-bg-blue` idle, `accent-bg-yellow` connecting,
  `accent-bg-pink` error), with no outline; the phone's navigation pill
  stands alone, with no connect button beside it (SM1), because the mascot is the one connect control; Home with Play (below)
  puts its Play button beside it instead of the mascot.
- **Connect and its looks.** Connect on Home is one control, `ConnectButton` (`core/ui/connect_button.dart`), wearing
  a `ConnectLook` (`core/ui/connect_look.dart`). Behaviour lives only in the control: what a tap does in each phase
  (while connecting it ends the attempt, B-0610; while disconnecting it is a Connect that waits for the stop), hover and press (handed to the look
  except while disconnecting), a keyboard's and a remote's focus, the screen-reader words (`accessibility.*`), the dimmed opacity, the repaint boundary
  round the look's art, and F1's round ring for a look whose layout gives a `focusRingRadius`. A look draws: `layout`
  says the art's size, its vertical padding and that radius (null where the look draws its own focus mark, as the
  mascot's visor does), `hitShape` the ink area (null is the padded box), and `build` returns the picture from a
  `ConnectLookState`, owning its animation in a stateful widget. The look type is open: nothing switches over it, and
  a look takes no parameter only a test would use. Power Comet keeps its own two boundaries inside it.
  `HomeConnect` (`features/home/presentation/home_connect.dart`), which every Home and the TV hero draw, takes the
  look from `connectLookProvider` (`app/connect_look_provider.dart`), the one place that chooses: the look
  `connectLookChoiceProvider` names, the stored choice or else the platform's default (K43). Reduce motion never
  chooses: `HomeConnect` hands `reduceMotionProvider` to `ConnectButton` as `still`, which every look receives in its
  `ConnectLookState` and draws standing still, holding no ticker at rest (K40). `slotWidth` (F4's D) is `ConnectButton`'s,
  passed through `HomeConnect` and named by each shell's own constant (`AdvancedHome.connectSlotWidth`,
  `TvLayout.connectSlotWidth`). The look's randomness is pinned by `connectSeedProvider`, which `homeOverrides` sets for
  every Home a test draws; no Home takes a seed.
  A connected session whose link is lost (`linkLostProvider`, B-0630) reaches the look as `ConnectLookState.reconnecting`: `HomeConnect`
  watches the provider and the look draws `drawnPhase`, connecting, while the control's phase stays connected, so a tap still
  disconnects and a screen reader still hears Disconnect, while connecting it hears Cancel connection. Hover and press read as in any state. K9's line, K4's
  timer, K5's details and the TV's and tablet's lead read the same provider: the word «Reconnecting», the timer in `muted-fg`, no traffic.
  To add a look, write a `ConnectLook` in `core/ui/connect_looks/<name>_look.dart` holding its drawing, numbers and assets together,
  draw its `still` variant, and return it from `connectLookProvider` for its `ConnectLookChoice`. Nothing else changes:
  `test/core/ui/connect_button_test.dart` runs a test-only look (`test/support/recording_connect_look.dart`) through
  each phase, hover, press and focus, and `home_connect_test.dart` on Home.
  `MascotLook` (`connect_looks/mascot_look.dart`) draws F4's dog, visor and glitch label; its still variant is the
  connected dog on `MascotLook.stillFrame` (F4's `MASCOT_STILL`), the loader's bars at full height, and a pointer's or
  the television's hover holding the label's glitch shadow with the frame in its state's colour. `PowerCometLook`
  (`connect_looks/power_comet_look.dart`) draws K40's Power Comet: large where the slot's width is
  `PowerCometSize.largeFrom` (200) or more, medium below, so the
  TV and the advanced desktop get the medium one. It is a flat contour and sign in the state's colour. Outside Reduce motion it
  moves (B-0620, K40): a comet laps the track while connecting and reconnecting; on Connected the comet closes its lap to twelve
  and Импульс plays (the contour comes in, one ring moves out), and connected at rest a slow green comet orbits with the brand's
  glitch over the whole face every 6 to 9 s; an error or a disconnect fades the comet where it stands. Under `still`, and where
  `animate` is off, every state stands still and nothing is scheduled. The numbers are `GlitchMotion`'s (`comet*`, `arrival*`,
  `orbit*`, `glitch*`), the timeline is pure functions in `power_comet_motion.dart`, and the look's state holds one `Ticker` for
  a lap, the arrival and the fade (a frame per vsync, at most 700 ms after Connected) and a 30 Hz `Timer` for the orbit and the
  glitch's start, which asks for a frame only when it ticks and stops under a muted `TickerMode`. The face is one painter in the
  button's own repaint boundary: the comet is one arc under a sweep gradient, never stacked copies, and the glitch repaints
  the face as the design's three steps (`GlitchMotion.glitchBurst`) rather than through `GlitchAnimator`, whose raster is of an
  SVG. Hover and press ease the track and the contour. The simple
  desktop's Home stands the stack in the middle of the body with Power Comet instead of at the top.
- **The wordmark and the connected mascot share `GlitchAnimator`.** Each rasterises its SVG for the theme, interface
  scale, size and pixel ratio. One step clock paints every visible glitch's image bands and colour channels, at 20
  steps per second however many are showing, taking three reference steps per paint so the effect's timing carries
  across. Reduce motion holds the designed frames (K40 and F4), and a muted `TickerMode` also stops scheduling frames.
- **The mascot's silhouettes are baked, not drawn live.** `BakedSvg`
  (`core/ui/baked_svg.dart`) draws the dog and the visor's parts, with no stroke outside the silhouettes, from an image cut once
  per size, colour and pixel ratio, with the vector standing in until it exists. A silhouette that stays
  on a home screen goes through it, never through a bare `SvgPicture` with a `colorFilter` or an
  `ImageFiltered`. A cost of a home's idle frame is measured on the phone in a profile build with the
  scene stacked until the frame runs past its budget, because the GPU's clock follows the load and a
  single idle frame's raster time does not compare between runs.
- **A turning picture is one shaded stroke or a baked image.** Impeller keeps no raster cache, so a
  layer that only turns is drawn again every frame. On the TV stick (Impeller GLES, Mali-450) a turning
  arc made of stacked translucent copies breaks 60 fps from about eight on Home, where one arc with a
  sweep-gradient shader, or a pre-rendered image turned, holds 60 fps at sixteen (B-0578).
- **The connected mascot** is drawn by the theme (F4): the dark theme draws the live glitch layer alone, in
  `fg`; the three light themes put a dog in `accent-bg-green` under a live
  layer of the same fill, with no outline. The pages derive these from tokens, and the widget does the same.
- **Choosing a server** is `showServerSelection` (`features/home/presentation/server_selection_panel.dart`):
  K10's provider list, and K11's servers swapped into the same container with ←. The home screen opens it
  and lists nothing itself. Providers are sorted by last use, servers by ping, an unmeasured one last
  (`data/server_choice.dart`). A pick stamps its group (`ConfigRepository.markSelectionUsed`), and
  `serverGroupsProvider(byLastUse: true)` holds the order the picker and the television shelf read (the advanced table
  reads the store's order, see below); a stamp the store
  refuses is logged by the store-failure path and the pick goes on.   The search of K10 runs across every
  provider's servers and shows the matches as K11 rows; K11's runs inside the provider.
  K10's search, K11's servers and K42's search build their rows through the panel's
  slivers, only those in view; Tab and the arrows scroll a row that is not built into
  view before it takes the focus.
  `CountryServerList` keys its slivers, so a leading one that comes or goes does not hand the countries' state
  to a neighbour.
  A ping is measured by the pulse: K11's summary for a subscription, `ServerListHead` (the count and the
  pulse) for My own servers, and the header of every group of K12's table. `HomeController.addConfigs`
  starts a run for the group a new server landed in, unawaited, so a server shows a ping without a tap; a
  run that fails leaves the badges as they were.
  **One body for every group** (B-0471, `server_selection_panel.dart`, `core/ui/choice_rows.dart`): K11's
  `ServerChoiceBody(group: GroupKey)` serves a provider's group and Favourites alike, reading
  `serverGroupsProvider` (`data/repositories/server_group.dart`); what differs is the group's kind, never
  a second body. A kind without a subscription draws `ServerListHead` (the count and the pulse, «Ping all»
  for Favourites) in the summary's place, and `namesOwnerOnRows` puts each member's provider in the protocol
  line's place. A group offers Auto with two or more pool members (`ServerGroup.offersAuto`).
  Auto's ping comes from the pool a connect would hand to the core, including on the television
  (`autoChoicePoolProvider`).
  Outlined rows remain available to star again and contribute neither membership nor ping to Auto.
  A pick calls `HomeController.selectGroupAuto(key)`. Ping all is `measureGroupPings` (a provider's run
  stays keyed by its provider, a group of several providers' servers is one run over its links). K10's
  `FavouritesChoiceRow` stands after Auto when listed, only in Home's choice. The choice remembers where it was made (`SelectedServer.pickedFrom`):
  a row is marked by `HomeState.choiceIsIn(group)` and a server row by `choosesServerIn(group, id)`, so a
  server picked from Favourites marks the Favourites row and its row in that list, and not its provider's;
  `ServerChoiceTile` passes `pickedFromOf(group)` on a pick. Home under Favourites' Auto names the pool
  (`_SelectServer.balancerGroup`), and the status bar is the live node's provider's. An unstarred row is
  kept, outlined, until the body is left (`_unmarkedIds`). Once the last star goes, Ping all leaves the head.
  Stop stays until the running ping ends. Every server there, in a group's list and in the
  search, is a `ServerChoiceTile`: `ServerChoiceRow` with the
  star (`GlitchButton.toggle`) and no ⋮, own servers included; its options (`serverMenu`) open by a long
  press or a right click through `GlitchRowMenu`, F18's panel anchored on the row, which stays on its pressed
  rung while the panel is open (`GlitchSurface.held`). Edit config (K7, `edit_config_panel.dart`) stands after
  Rename for a server the user added and opens the add flow's editor filled with the server's config: the phone's
  sheet and the simple desktop's drawer hold it in place of the list, with ←, and the advanced table and the tablet
  open a drawer of their own. Save is off until the text changes. A save the repository accepts closes the container
  with no toast. A text it refuses stays open with the reason under the field. Closing with a change not saved asks
  whether to discard it. «Check ping» puts the loader in the row's ping slot and
  the list keeps its order. **The servers move to their places** (K8) when a ping of all ends. `HeldServerOrder` is the one owner of
  when an order is a new one: it keeps what each list was ranked by last, holds the order drawn while only servers checked one by one
  have another ping, or while a finger is down on a row, a list scrolls, an options menu is open or a name is edited (`RowOrderHold`),
  and otherwise begins its `RowOrderClock`: 300 ms from the frame that shows the order. A search ranks as for the first time
  (`rankAnew`). When a pick replaces the results with a provider's list, the same clock guards
  the new rows and Auto without animating them. The phone's provider sheet starts the guard on
  the page it uncovers. Favourites and search results across providers keep one order until Ping all ends and its last write reaches the list.
  An unanswered ping changes the rank even where the delay stays null. Settings' server pickers use the same press
  guard with an immediate reorder. Every list of servers is one `GlitchLazySliver`, the countries' too (`CountryServerSlivers`), and it and the countries'
  tabs and column (`CountryOnItsWay`) find that clock above them (`RowOrderOwner`), so no list has to be told; one that does not say
  which row is chosen (`isChosen`) fails an assertion. The rows are laid out at their new places in the first frame, so a scroll, the
  focus and a screen reader have them, and `RenderPrefixExtentList` paints them on their way, which `rowsOnTheirWay` alone knows (no stretch
  of the window is empty for more than a server's step over what it is at rest): no layout runs
  in a frame of it, the rows that leave the window, which were built already, are kept until it ends, and those about the window are
  built after it. Over 30 servers, or with Reduce motion (the system's or
  `reduceMotionProvider`), nothing is painted on a way, but a press in the 300 ms chooses nothing all the same and ends them. The row
  with the keyboard's focus stays in sight: `HeldPageHead` sees to it where a page has one (`RowPlaceKeeper`), the list itself in the
  sheet, the drawer and the searches. Every ping-ranked list of the bodies (a provider's servers, Favourites, the search across all) ranks through `HeldServerOrder.rankedByPing`, which holds the order it drew over one server's ping until a whole group is measured or the search changes. The simple desktop's drawer draws the same bodies with the desktop's row:
  `ServerChoiceTile` hands `ServerChoiceRow` the shell's `desktop`, which ends the row in `ServerRowActions`
  (`core/ui/server_row_actions.dart`, also the K12 table's actions cell, there dense), the star and ⋮ shown
  while the row is lit, a favourite's star at rest, the options by the ⋮ or a right click; Auto's empty
  trailing slot takes the same width (`AutoChoiceRow.trailingWidth`). A choice that is not Home's (Route to)
  passes no star and no options. In a chain's list the server of another place is dimmed under «Already in the chain»
  (`ServerChoiceRow.unavailable`) and takes no press; the place's own server is the selected row.
  A subscription is refreshed by the reset beside it: in K11's summary and in the header of its K12 group
  (`refreshProvider`; an own group has none). Update and Update all name the providers whose downloads
  failed. Offline they say «No internet» once. A definitive refusal opens its item in the notification
  centre. Repeat refusals share one toast that opens the newest of those items, without another push.
  A dismissed item stays hidden and the update names its provider in the error toast. The item and each toast of one refusal
  say the device limit, the spent traffic or the past end where the answer gave it (`refusedUpdateText`).
  A successful refresh, manual or scheduled, clears that provider's warning and its part of any toast,
  including one behind another toast or waiting on TV. `showReport` removes that provider in place.
  The names, counts and tap follow the providers left. The position and countdown stay the same.
  Updates already in progress contribute no result to a second press.
  `EveryProviderActions` is the pair over every provider —
  K5's toolbar beside the search, and the provider choice's header (`GlitchPanelContent.actions`, drawn by
  `GlitchContainerHeader` between the title and the close button, in the sheet and the drawer alike) — reset runs `refreshEverySubscription` (the subscriptions
  together, with any entries that did not read in the same toast). The providers with unreadable entries
  precede the count of those entries. It includes unnamed entries, whose placeholder and reason stay out of the toast.
  A 402 without servers reports the plan's status alone. The pulse runs
  `measureEveryProviderPings` (the providers one after another, so the core never gets two runs at once).
  Update shows the loader while its refresh runs. Ping all, while a run is open, is the stop face:
  `PingAllButton` draws `PingGauge` (F1), a 16 ring whose arc is the share of links measured, and a press
  stops the run. A refresh already open is not started again
  (`HomeState.refreshing`). At most one ping run is open in `HomeController`, of any kind, and only `_driveRuns` opens one.
  Ping all on the group whose run is open ends it; Ping all on another group, or the pulse while a
  group's run is open, stops the open run, waits for its arrived results to be written and then starts
  its own, and presses that arrive during the stop join it and start one run between them. The
  pulse measures one provider after another, and a second press on it ends the run before the
  providers not yet reached. A stop waits for the core's cancel for a short grace and ends the run
  anyway, storing what arrived. «Check ping» of a server the open run still waits on starts nothing,
  and any other server waits for the open run to end, which it never stops, then runs alone. The
  pulse's stop face reads `pingingEveryProvider` alone, a group's reads `HomeState.pinging`.
  How far the run is, and which servers are still waiting, live in `PingRuns` (`pingRunsProvider`):
  the gauge watches its target's progress and a row watches `awaits` for its own server, so a window
  rebuilds those and nothing else. `HomeState` records only which target has a run open.
  A run keeps its results in memory
  (`UnstoredPings`; the groups stay the store's, and a server's ping badge reads that server's result over the stored number) and publishes them at most
  every `pingShowWindow`, never once per result; the store is written once when the run ends,
  however it ends, and a run that delivered nothing writes nothing. Auto shows only stored results
  and discards an entirely failed batch. Ping all stops it and starts its own run. Each shown result is tied to that
  write and leaves once the store has emitted after it, including when a later write cleared the ping,
  and a controller that is disposed or rebuilt while the run goes still drops or keeps them.
  A row in an open run shows the loader
  until its result arrives, a result that is not
  alive clears it too, and stopping the run clears the rows still waiting. The choice row, the table row,
  the provider list and the television each watch that waiting set for their own server. In the sheet (`GlitchPanelContent.onRefresh` on `GlitchSheet`) and
  on Home as List, a pull follows Update. K10 and Auto update every subscription. Inside a provider (K11, K36,
  K42) it updates that subscription alone, even with no servers. My own servers and Favourites have no pull to refresh.
- **An app's icon** is `AppIcon` (`core/ui/app_icon.dart`): the installed app's artwork clipped to a circle
  of 32 (the picker), 24 (Standard's rows) or 16 (before the value of an Advanced rule, in `RuleRow` on both
  shells). Without artwork it is a `surface3` disc with a `border` ring and the grid glyph, none at 16.
- **The select-server button** (`core/ui/select_server_button.dart`, F5) is the home's way into that
  panel. On a live balanced tunnel it names the node the core reports, with `vpn_lock` before the
  provider; before a session a balancer is named «Auto» with the best ping in its eligible pool.
  Provider shelf tiles use that pool's ping too. There is no
  selection only while no server exists, and the button then says so and draws no ping: once any server
  exists `HomeController` selects Auto across every provider, and again when the chosen server or
  provider goes. A balancer has no flag: `vpn_lock` stands in the flag's slot, sized as K10's Auto row.
  The desktop ends in F1 «Change» and the card is still; the phone's whole card is the target and ends
  in the `expand` chevron.
- **The app's own geo files are always there** (`docs/map/vpn.md`, *The geo databases are ours, not the core's*): a rule's
  row and Home never say they are coming or not downloaded; one that could not be prepared is told by a toast at the
  connect. K17 gives them a day and no time (`GeoSourceView.dateText`): of the release the app carries, read in UTC, or, once a
  newer one is fetched, the day it was last known to be the latest. A look nobody asked for never shows there.
- **Geo files on Home** (K4, *Geo files of the provider*) are one widget, `GeoFilesNote`
  (`core/ui/geo_files_note.dart`), in every place, and it reads no state of its own. All of it speaks of the files that
  a connect on the choice would lack, for the user's own rules and a provider's in one line (`geoFilesInUseProvider` in
  `features/home/application/provider_geo_files.dart`, over the groups in force for `choiceScopeProvider`): a
  provider's rules count for its server or its Auto, and under a pool across
  providers only where the pool holds its servers alone. An open
  head (`watchHeadGeoFiles`) says it for its own subscription while the choice is that one's, and a head without one (Auto,
  Favourites, My own servers) for the choice. Such a head leads with the provider's name where every file is that provider's, and
  with none otherwise. Favourites and My own servers have no Update, nor has Auto with no subscription, so there the note
  offers Refresh, but never on the television, nor anywhere while `windowsKillSwitchHoldsProvider` is true, when it could only
  answer «connect first». A table header says it for the choice's provider (`providerGeoFilesProvider`);
  K4's line and the note over the phone's button (`PhoneHomeLayout.note`) read `geoFilesInUseProvider`. It stands in
  the dates' place and its words are never cut: what is beside it gives way, the bar first, and in a head the server
  count first. On the desktop's List the head says it, and the bar only while another subscription's head is open or a
  search across every server (`everyServerSearchProvider`) has taken the head's place. K4's line leaves the note out
  while it names another provider than the one some of the files are of. The desktop's Button has no bar for a server of My own
  servers or, before the core names a node, for Auto over several providers, and the table no header for the latter: nothing
  says it there. What a connect says of these files hangs on the session and
  never on what stands on a screen (`docs/map/vpn.md`, *What a person is told of missing geo rules*). A provider's refresh
  asked for (`HomeController.refreshSubscription`), and Update all, fetch the files that its rules and the user's own wait for at
  once, so Update and Refresh are one thing. Where no file is a provider's, Refresh fetches the files alone (`refreshOwnGeoFiles`).
- **The status bar** (`core/ui/subscription_status_bar.dart`, K4) speaks for one subscription, the one of the
  selection's provider (`statusBarSubscription`): a server's, or the provider whose Auto is selected; under
  Auto across every provider, the provider of the live node while a session runs, and before the core
  names one, on the desktop only, the provider whose servers are the whole pool (`choiceScopeProvider`). A provider with no subscription, such as the user's own servers, draws no bar. The simple shell draws it as the 48 bar across the window (`GlitchShell.statusBar`,
  which the drawer's bottom inset leaves clear) on home and settings, with the live session first and
  Details floating above it; the phone draws one line under the button, and only when the status has something to say
  (`SubscriptionStatus.hasPhoneLine`: metered traffic, a deadline or a state line). The phone home is
  `PhoneHomeLayout` (`phone_home_layout.dart`): the select column hangs from the bottom of the body, 10
  above the navigation's 120, so the button's bottom stands at y 714 in the 844 frame; the bar, when
  there is one, takes its own height and the 8 gap under the button, and an absent bar reserves
  nothing. The mascot and K9 centre in what is above (SM1, SM2, SM6, SM7). Both take the deadline in their
  own slot's form and the subscription's status line in place of the figures when the subscription did not answer well.
  With earlier servers still selectable, K4, K10 and K11 show a stated device limit ahead of the refresh state.
  K11 keeps the provider's Account and Support buttons.
  K11, the phone's Home and the television's Details show the provider's refusal in
  `ProviderWordsCard` (see `data.md`, `recordUpdateRefused`). On the tablet, simple desktop and
  television the words take the space left on the warning's last line. On the tablet and simple
  desktop a chevron stays visible even when no words fit. Pressing the warning opens the whole
  answer in a drawer.
  The television marks a cut answer with an ellipsis and keeps the warning in view while the shelf
  folds. K12 quotes the refusal under the expanded group. Both desktop views show the full text
  on hover. The previews and tooltips show the provider's link labels without markup.
  A document without a subscription gives the same explanation here as in the add stepper.
  A refusal that reports spent traffic says so even when the earlier plan had traffic left.
  One clock tells the minute to every place that says a time: `currentMomentProvider` (`lib/core/time/clock.dart`)
  reads the wall clock again every minute, so a device's clock or zone that changed is right within one, and stops
  while the window is not seen. A widget reads it through `watchDated`, which draws it again only when its words
  change and runs no clock where there is no date: a minute that changes none asks for no frame (#751). Details gives each address an F1 icon button (`copy`,
  `confirmsCopy`), disabled until the core has reported one; it is an overlay entry anchored above the bar,
  because a `Stack` does not hit-test a child outside its own box and the controls would be dead.
- With servers, the add summary (`AddedSummary`, including TV84) keeps Done and the facts. Its warning follows
  `providerFact` in order of an expired plan, a `410`, traffic used up, then payment required. The live details
  supply the same facts as the first fetch. In TV84 the provider name gives its second line to the warning
  so the masked address stays in view.
- **A subscription's details** (`subscription_details_body.dart`, B-0200's AS12, AP10, AM14, and under step 4 of
  the add stepper AS10, AM12 without the Servers row) are five F19 blocks under their overlines, behind
  «Details» in a subscription's menu: the picker swaps its content to them with ←, the advanced table's ⋮
  opens them in a drawer of their own (`showSubscriptionDetails`). The subscription's address is a
  credential: the body shows its host and a fixed mask, reads the address from the store only when it is
  revealed or copied and never logs it. While revealed, it follows the stored address even when only
  the path changes. Updated carries the refresh-now
  button, which is not on K11's summary or in a menu; Interval is `setRefreshInterval`; the routing
  address, the geo files and the resolvers are the last response's, for showing only; the TLS fingerprint
  select lists what the provider's engine lists (`fingerprintNames`) and stores the provider's own choice
  (`ConfigRepository.setFingerprint`), which the connect passes (`docs/map/vpn.md`). What the body reads is
  `subscriptionDetailsProvider`.
- A row's Delete opens F13 and deletes nothing itself; a group deleted from K10 or a server from K11 is
  refused while the tunnel is on it, by the repository.
- While servers remain, K10's `providerFact` (`core/format/deadline.dart`) puts a past end first,
  followed by spent traffic and payment required, in one line of `danger-fg`. Next come an end under a week away,
  metered traffic (`formatBytesAgainst` chooses the unit), then the server count. Later dates stay in K11.
  The provider radios in Play and diagnostics give the same fact to a screen reader as their value.
  A shelf tile's meta takes one line while it fits beside the ping and, for a counted end and Auto's caption, else two, broken at its last ordinary space: the strings hold a number to its unit with a no-break space. The tile grows with the system's text (`TvLayout.tileSize`), its insets as they are. K11's summary draws a plan with no cap (`trafficTotal` null: the refresher stores
  a reported `total=0` as none) with no bar, only its end.
- No panel keeps the moment it was opened at: K10's rows, a shelf tile (`ShelfTile.factAt`) and K11's summary each
  watch their own fact through `watchDated`, so a list or a search that hides them does not follow it. In a place too
  narrow for a counted end it takes a second line, never an ellipsis over its number: K10's row, K11's summary, and
  the Table's footer, whose row then puts the provider's name over its facts (`SubscriptionsFooter.minimumNameWidth`).
- **The advanced home** is `AdvancedHome` (`advanced_home.dart`): the servers table of K5 and K12 on the
  left (`servers_table.dart`), the mascot and K5's details on the right (`advanced_details.dart`). The
  table is the picker, so advanced opens none of its own. Its groups stand in the order they were added
  (the store's order, `serverGroupsProvider()`): a pick, the Automatic chip and a connection move nothing, and
  the user's own group, the store's first row, stays on top (B-0395). A group's header folds it, and the fold is
  `providers.folded`, the user's own state on the group's row, so it outlasts a restart and goes with
  the group (B-0050). The group the selection sits in is told by its selected «Automatic» chip alone, with no panel;
  «Automatic» is K11's Auto for that one provider and exists only on a group of several servers. K10's Auto row and K12's Auto line pick every
  provider at once (`SelectedAllProviders`) and appear once there are two servers or more, never in a search;
  they and a provider's own Auto have no menu. K39 draws their single-line selection. The strategy for each
  engine is set in Advanced settings. The menus are the picker's own (`server_actions.dart`). A group of own
  configs with no servers draws no header. The details read
  the live node (`liveNode`, `data/live_session.dart`, the one reader of it for the select-server
  button, the info panel and these details), and an address's copy is an F1 icon button that confirms
  itself. At 1180×730 every value stands above a full footer and the mode line in every mode and state (K5): the
  column has no gap under Connect, the dense copy button takes its extra 8 from the gaps around the label, and a long
  IPv6 wraps (`breakableAddress`). `proxy_session_golden_test.dart` measures it at the column's tallest (SP31–SP33).
  Where a larger interface scale leaves no room for two values side by side they stand in one column.
  **Favourites and a server's options** (B-0471, `servers_table.dart`): every server line ends in an actions
  cell (`TableColumns.actionsWidth`, 64: the star, 8, the ⋮) that Auto's line leaves empty. The star is
  `GlitchButton.toggle`, F1's two-position icon-btn, and the ⋮ the F18 `serverMenu` (`server_actions.dart`:
  the favourite in words, «Check ping», and for an own server Rename, Edit config, Share, Delete). Both stay mounted and
  focusable while hidden, so Tab reaches them; they show while the line is lit (the pointer, keyboard focus
  read by `GlitchKeyboardFocus`, the menu open) and a favourite's filled star stays. The ⋮ and a right click (through
  `GlitchMenuController`) open the same menu with the panel's right edge on the ⋮ (`GlitchOptionsMenu.endAligned`), and select nothing. «Check
  ping» puts the loader in that line's ping slot (`HomeState.pingingServers`) and the table keeps the order it
  drew (`HeldServerOrder`, shared with the choice bodies below) until a whole group is measured or the search changes. The table walks
  `serverGroupsProvider` and draws every group, a provider's and Favourites, with one `_GroupTable`: what differs is asked of the
  group's kind (`hasSubscription` gives the refresh, `labelsPingAll` the pulse's name, `namesOwnerOnRows` the provider after each name, a
  group with a provider's row the ⋮ and the stored fold). Favourites is the group after Auto: the starred servers of every group by
  ping; its head has no refresh or ⋮, its pulse pings them in one run (`HomeController.measureGroupPings`), and it carries the Automatic
  chip, lit while `selectedGroupAuto` is Favourites, like a provider's (two members or more).
  The first star adds a folded header so the current line moves by one place. A chip
  chooses by `selectGroupAuto(group.key)`, a line by `selectServer(id, pickedFrom: pickedFromOf(group.key))`, and a line is selected
  only in the list it was picked from (`HomeState.choosesServerIn`). A server unmarked in a group of references keeps its line with
  the outline star until the group is folded, Home is left or the server is deleted
  (`_unmarkedIds`, `membersKeepingUnmarked`). Favourites has no row, so its fold is
  `app_settings.favourites_folded`; a fold among a search's results stores nothing.
  K10 and K12 return focus to Auto when the focused group disappears. If Auto has no row, only
  the desktop shells focus search. After a successful Undo, My servers stays until
  `configGroupsProvider` shows the restored server (`ServerUndo.untilListed`). A failed restore releases
  the group immediately. Dismissing or displacing the toast releases it through `onDiscard`.
  Under the details column stands K4's subscriptions footer (`core/ui/subscriptions_footer.dart`, fed
  by `advanced_home.dart`): three rows at most, the ones running low first (`SubscriptionStatus.runningLow`:
  a state line, a nearly spent or spent allowance, a warning or danger deadline), each in the note's
  form of the deadline. The state line of a subscription with no servers is its page's reason (`EmptySubscriptionStatus.inSummary`),
  but for a list that is only empty and for no internet, which Home says once. «$n more» counts the rest, and Manage all opens the provider choice. The mascot is drawn at the design's 151.9
  (`AdvancedHome.connectSlotWidth`, F4's D, handed to `ConnectButton.slotWidth`): the visor, label and
  padding scale from the width. A subscription's servers are dated by the provider's last successful fetch, the user's own by
  when they were added.
- **A subscription with no servers stands on Home** (K3, SM79 to SM86, LM44 to LM46, LS22, LS35, SS57, SS59, SS67, SP37, SP56,
  TB52), and «No servers, add your subscription» only where there is none. While no provider has a server Home speaks for
  the one added last (`emptySubscriptionOfHome`, `application/empty_subscription.dart`); with a server anywhere Home is
  as usual, and the empty one says why where its list would stand. `NoServersNotice` (`no_servers_notice.dart`) is the
  one drawing of why and of the step, in every Home, the choice's sheet and the table; `watchEmptySubscription` is its
  state, the last and the next try among it, and reads the scheduler's fetches, so the app's own try looks like Update.
  - A try that fails toasts nothing: the page says why. A refusal while step 3.1 of the add steps stands over that
    subscription raises no toast over them (`NoticeToastListener.refusalTold`); its notice is recorded and unread as any
    other, and with the steps closed before the answer it is toasted. Servers that came are toasted once by `ArrivedServersListener`,
    from the shell, for each subscription, unless the add stepper open over that one says it: a stepper that fetches
    is asked once its fetch has ended (`AddConfigFlow.fetchEnded`).
  - A Home that lists providers turns to a subscription with no servers from whatever was open when the last server
    went, and to one just added from another empty one (`emptySubscriptionInPlaceOf`; the television too). A search
    inside a provider ends when its servers go, since its field goes with them. With no servers anywhere, the provider
    picker keeps its subscription rows and menus, clears the search and leaves out Ping all. Connect is not pressable there unless
    a session is live (`watchConnectPressable`).
  - A live session can be ended from every Home with no server left, with nothing added too: Connect and Play ask
    `watchSessionLive` beside the servers. `EmptySubscriptionLayout.connectStays` keeps the button in a short window,
    the bar keeps Play under 340, and the desktop's List, which has no bar, gets the status with Play over its page.
  - «Fetching server configs…» is a fetch in `fetchingSubscriptionsProvider` and nothing else. With no reason known, before the first
    try since the app started or after the person deleted the last server, the page says «No servers» with Update.
  - Paste link replaces a refused link or one that led to a page instead of a subscription (`pasteSubscriptionLink`).
    An address the add steps warn of opens the stepper on
    that warning, and Add there replaces it all the same (`AddConfigFlow.replacedProviderId`). Anything but a new
    subscription link opens the add stepper instead: another saved subscription is never written over.
  - The kill switch (Windows) goes before any reason but that of a download the person let past it (`NoServers.letThrough`),
    and says nothing while the server chosen for downloads carries them (`windowsDownloadsHeld`),
    over Update alone: `heldDownload` (`held_download.dart`) gives the words and the button for every place.
  - Every Update tries first what needs no question (`refreshWithoutAsking`, `docs/map/data.md`, *Downloads through a server
    past the Windows kill switch*), only the button showing it, then asks (SP54, SP55, LS33, LS34): `refreshProvider` and `refreshEverySubscription` through
    `BypassKillSwitch` (`bypass_question.dart`), which asks where `letThroughOffered` stands and the address has an origin, and
    makes the leave from the answer. It is the store's address, read at the press. Cancel says nothing, and a return
    from the provider's page, which nobody pressed for, neither asks nor updates. A connected session that lost its link
    asks at once too. The question names Connect only where a press of it would start the VPN, and one question stands at a
    time (`BypassQuestionOpen`). A connect begun under the question is waited for before the answer is acted on.
  - A let-through update that its leave ended says so in a toast, and so does one nothing can let past, whose button is Kill switch.
    That button closes what stands over the page, from any of its steps, down to a container that asks before it closes (`openKillSwitchSetting`,
    `SteppedRoute.asksBeforeClosing`).
  - When the browser cannot open a provider's page, Home leaves the address readable and selectable. The next action
    uses the provider's other page or Update. A return from a successfully opened page updates that subscription.
  - «No internet» is said once: where the page says it of the open subscription, which Update answers, the connection's
    own is left out (`watchHomeCause`, `offlineSaidOnPage`). A folded group or a fetching headline leaves the
    connection's line visible. The status of a live session still says «Waiting for network».
  - The words stand whole first (`EmptySubscriptionLayout`): the picture gives way, then the row goes under the button
    on a scroll. Under 340 the List's head leaves the last try out and, with no session, Play leaves the bar.
  - Where a provider's servers are counted (a tile, a row of the choice, the table, the first run) none is the count,
    «0 servers» (`noServersInCountPlace`); «No servers» is the headline's.
  - In the table with servers elsewhere the reason is one line under the group, unless its head has said that count already, with Paste link where it is the step; the
    provider's pages are in the group's ⋮. A folded group shows no reason.
- An add that brings no servers ends on step 3.1 (K7, `AddConfigStep.noServers`; AM37 to AM41, AS28 to AS36, AP17):
  the fact and one step from there. «Subscription added» stands only over servers. The words are `noServersWords`
  (`core/l10n/no_servers_text.dart`), the step `noServersStepFor` (`application/no_servers_step.dart`): a provider's
  address that no browser opens, or that one failed to open while the stepper stands, is no step. Try again asks for the
  same subscription; a changed text turns the step back into 2.1 to 2.3. Whether its Add is about the subscription that
  waits is asked in one place, `AddConfigFlow._isLinkOf`: only a subscription this stepper stored itself, and only a link
  of the same host, takes the place of its address (`replaceSubscriptionLink`), by a scan too. An emptied field, a link of
  another host, one that was saved before or one whose old address has brought servers meanwhile make the Add a new
  one, and what waits stays as it is. An add changes and deletes nothing it did not make; the summary of one
  saved before reads «Subscription details», not «Subscription added» (`AddConfigFlow.addedIsNew`). Add takes the text
  that stood in the field at the press, and the field, Paste and QR are locked until it is answered. An answer is about the address asked:
  servers an older address or fetch left in the group make no success of a failed one. Any close keeps the subscription
  and asks nothing. `AddConfigExitGuard` follows it meanwhile: the app's own
  tries show there, servers they bring open step 4, and the return from the provider's page starts a try, since the
  scheduler's own try on a return waits out a minute. The drawer draws the words and the buttons under the field, the
  sheet at its foot.
- Add asks before it goes past the kill switch, unless the server chosen for downloads carries it (AS37, AS38): `AddConfigFlow.askToBypass`, which the drawer sets to
  `BypassKillSwitch.askToAdd`. A press during a connect waits behind the loader and is asked about once that has failed
  (`_fetchAllowed`). Cancel leaves the flow at the step the press found it on, a confirmation of a link from
  outside included. A redirect over plain `http` ends the fetch, and the flow asks again, with the origins allowed on the
  way to it kept in the next leave; cancelled, step 3.1 says that the kill switch blocks the download, over Try again.
- Where nothing can be asked the kill switch refuses the fetch before anything is stored: the drawer and the link stay, and
  closing asks «Stop adding?», since the link would go. What step 3.1 says then is `heldDownload` (`held_download.dart`), read
  before the subscription's own reason. Where the leave ended the
  download (AS33, AS34) Try again asks anew.
  Where no service was there to let it through (AS36), nothing was sent, and Try again goes on with what was allowed. The
  leave is cancelled when the stepper has closed. Once nothing holds the download the button is Try again, an ordinary
  one. Where it cannot be let through, and the switch holds, the button Kill switch opens the switch's row
  (`openKillSwitchSetting`, `lib/app/open_kill_switch_setting.dart`, which ends the first run) and closes the drawer
  without a question: `OpenAddConfig.keptLink` holds the link for the next stepper opened with nothing of its own (AS35).
- Closing over the first fetch's loader asks «Stop adding?»: Stop ends the retries (`AddConfigFlow.stopFetching`) and
  deletes the group, Cancel returns to the loader. Over a later try nothing is asked.
  `HomeController.addSubscription` answers `FirstFetchLanded` or `FirstFetchFailed`; what the wait
  under the loader is, is in `docs/map/data.md`, *A subscription's first fetch*.

### The permission screens

- K45 (`lib/core/ui/permission_screen.dart`): one component for the VPN disclosure (OM6, OB3, TV129) and the
  notifications' rationale (OM10, OM12), a screen of its own whose route fades in over 200 ms and whose Back is
  its way out. Continue is the one consent; Not now and Back are not. The tablet holds it in a 480 column and the
  television opens it as a `TvScreen` with the focus on Continue.
- **The disclosure** (`lib/core/ui/vpn_consent.dart`; the presses that wait for it are `permission_flow.dart`'s)
  stands before Android's consent while
  `vpnConsentProvider` does not report it granted (`GlitchVpnCore.vpnPermissionGranted`; a read that did not answer
  counts as not granted), on every platform whose `SystemConsents.asksVpnConsent` is true. Home's Connect (every
  look, Play, the TV's OK) reaches it through `pressConnect` and `HomePlayButton`; the server picks that start a
  session through `pickThroughDisclosure`; a change of mode over a session (the listener in
  `HomeShell`) through `reconnectThroughDisclosure`. A press that needs no question runs in its own tap: `HomeShell`
  keeps the provider read for it. One that does (`_consentDue`: VPN chosen, no grant, and no running VPN to replace)
  does nothing before the answer, so the running proxy, the choice and the picker stand behind the question. One
  question stands at a time and a press made meanwhile is dropped (`VpnConsentQuestion`). Any Disconnect or other
  start before the answer ends the press, and Android's dialog is then not raised, since its OK takes the tunnel from
  another app. A pick is looked at again after the answer: with no server left behind it, it changes nothing and says
  so (`HomeController.pickRefusal`). `askVpnConsent` is the question with no press behind it, which the phone's and the
  tablet's Kill switch row asks through `askVpnConsentFromSettings` when the consent is missing or unreadable, in
  OM21's words; both read the grant afresh at the press and after Continue, so one held by then asks Android nothing.
  Granted, the row opens Android's VPN page, whose list holds only the apps that have the consent;
  refused, it opens nothing. VPN access
  under Start automatically asks in Connect's words and reads Allowed after, and its television's band leads back to
  Settings (`VpnConsentAsker`). Not now and Back return null
  without connecting; Continue raises Android's dialog through `SystemConsents.requestVpnConsent`. A grant is that
  read turning true, so a connect that fails later does not bring the disclosure back, and a declined dialog returns
  null too, so nothing connects and the next Connect shows it again. A revoke, a takeover or another VPN's consent
  makes the read false, and the disclosure stands again. A system start with no screen (always-on) never shows it;
  a Connect on launch that lacked the grant does, once.
  With a proxy mode chosen, as `preferencesProvider` has it at the press, nothing is asked and the grant is not read.
- **The rationale** is offered by `HomeShell` at each transition to Connected, and `NotificationRationaleAsk.due`
  decides (`permission_schedule.dart`): the first Connected, one more in a later process with Don't ask again as its way
  out, then never; none on the television, before Android 13, once the notifications are allowed, or after Don't ask
  again. Every answer counts the ask; Continue raises Android's prompt through `SystemConsents`.
- A consent Android closes before drawing it (another app is always-on) and one the person refuses are, after a connect, Home's to say
  (*Why there is no VPN*). A row of Settings shows the first as a warning toast with VPN settings (OM14, `showAlwaysOnElsewhere`) and says
  nothing of a refusal; the television, which has no VPN settings page, shows neither there. Another VPN
  taking the tunnel (OM15, TV166) is one warning toast with no action; while the app is in the
  background it waits for the next open, and a tunnel that starts before that open drops it. The
  note is stored before the disconnect. A revoke and the notification's Disconnect are the user's
  own stop and show nothing.
- The next open after a tunnel the system killed, with no Disconnect in the process that held it, is a
  warning toast with Battery usage (OM16). The kill is Android's exit reason for the process that held the tunnel
  (`ActivityManager.getHistoricalProcessExitReasons`, Android 11 and later): low memory, the freezer,
  or `REASON_OTHER`, which is the system's own unnamed kill. A reboot is a record from an earlier
  boot (`Settings.Global.BOOT_COUNT`, stored while the tunnel was up), and an update, a force-stop
  and a crash are not this. Before Android 11 nothing is shown. Optimized opens the exemption dialog
  when `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` is held and the app is not already exempt; otherwise,
  and for Restricted, the app's battery page. A Xiaomi already unrestricted opens the app's info page.
  Unrestricted on stock Android shows no toast. The television is not asked.
- Settings › Connection leads with Battery usage and, on Xiaomi, Autostart (OM18, OM19).
  The tablet also shows VPN status there (OB5). Each opens its system page. The value turns warning
  while Start automatically needs that permission. For the phone's warning under the switch see GM8 above.
- Settings › Notifications (K46: UM9, UM14, US9, US10, TV131, TV132) is `NotificationsBlock`: App updates, a
  stored switch (`appUpdateChecks`, on by default, which also governs B-0149's daily check),
  Test versions, a switch beside it (`offersTestVersions`, on by default in a pre-release),
  and Announcements, a row valued «13 of 15 on» (Off while All providers is) that opens `AnnouncementSwitches` in a
  sheet, a drawer or, on the television, a level (`TvAnnouncementsLevel`). All providers is the stored
  `announcementsEnabled`: off, the notice repository hides and never pushes every announcement and the rows stand at
  0.4, while each provider's own `announce_enabled` stays as it was. The phone and the tablet add System notifications
  under it (`SystemNotificationsBlock`): a row for each of the three Android channels with the system's Sound, Silent or
  Off from `SystemConsents.channelSounds`, read again on resume, whose tap opens that channel's page
  (`openChannelSettings`). On the phone the VPN status row also reflects the app permission (OM13).
  It reads Off if the app or channel is blocked, On before the channel exists if allowed, and otherwise
  shows the channel sound. An unreadable permission keeps its own warning. The tablet keeps its channel rows.

### Dates and deadlines

- A widget never reads the wall clock: it takes words, a moment or a flag, or watches a dated fact through
  `watchDated`, whose clock a test overrides (`clockProvider`), so goldens do not expire
  (`docs/code-style.md` §3.4).
- A plan's end is a moment, and one rule says it everywhere (`expiryDeadline`, `lib/core/format/deadline.dart`):
  «Expired» from that moment, under seven days of it whole days, under 24 hours whole hours, under an hour minutes
  rounded up, and a date with no time further off. The difference is between instants, so no time zone or
  daylight-saving night moves it.
- A refill is always dated, never counted. K5's desktop bar dates it in full with the time, the phone's bar, the
  advanced rows and K11 short. An end that is counted or past goes before the refill in both bars.
- K11's summary keeps a counted end muted: K10 carries the urgency.

### The notification centre

The centre (K46) is opened by the header's bell (`showNotificationCentre`): under the top bar on the phone,
where the shell insets the drawer region by the bar and the drawer takes the full width (`showGlitchDrawer(fullWidth:)`),
and in the F12 right drawer on the tablet and the desktop. The bell stays live and closes the centre
(`noticeCentreOpenProvider`). A notice tapped in Android's shade opens it scrolled to that notice (`TappedNoticeListener` under
`HomeShell`, `requestedNoticeProvider`), and so does one tapped on a toast; an open centre goes to it and drops a filter that hides it.
Such a tap answers, stops and discards nothing (`waitForFirstPage`): a panel closes for it only where nothing of the
person's is in it, by `_PanelRoute.holdsInput` and by `isTransferInUse`. A link from
outside asks the same two (`openIncomingLink`), and is left out rather than waited for.
A step under ← says itself whether it holds an answer or a choice (`GlitchPanelContent.holdsChoice`): the new rule's second
step does, one provider's servers do not, and one that does not say counts as holding one.
Where a panel says nothing, its close guard and a field edited since it opened decide. A page,
a dialog or a panel in use is waited for, a minute at most, and the tap is dropped where something else opens in its
place: the bell keeps its mark, and nothing is marked read until the centre is on screen. On a television the notice opens
in Settings › Notifications.
`noticesProvider` lists every notice kind the repository holds
(`noticeItemsProvider`, `docs/map/data.md`, *Notices*) as `NoticeEntry`, newest first; an announcement's text is
kept whole, markup and all, and the card draws it through `NoticeText` (*A provider's notice text and its links*, above).
The centre takes its moment from `noticeMomentProvider`, which it holds while open and
which reads `clockProvider` afresh at each opening (a test overrides either); the date heads and ages count
calendar days between UTC dates. The list is lazy (`NoticeList`, inside `GlitchRevealKeyboardFocus`: a sliver
group per date head, `groupNotices`: Today, the six days before it as This week, then a month); the head
(`CentreHead`) stays above it and holds the filter (`noticeFilterProvider`, reset on every opening; a select on
the wide shells, the Provider sheet of `RadioChoiceItem` rows over the centre on the phone), Mark all as read
(with its tooltip) and the ⋮ menu. A card (`NoticeCard`, `GlitchInboxCard`) carries a glyph only for the app's
own notices; a dot pulses as its card first appears, not each time scrolling builds it. Update is the `onUpdate` the caller gives (disabled without one). Clear all
dismisses exactly the shown ids in one transaction (`NoticeRepository.dismiss(ids)`) and its toast's Undo puts
those ids back (`restore`). Closing the centre reads what it showed and nothing else. The bell's dot
(`hasUnreadNoticeProvider`) goes out then; × dismisses. A Settings switch per provider with a subscription is in
Settings › Notifications › Announcements on the phone and desktop, and in the Announcements level under
Notification settings on the TV. It writes `announceEnabled`. Month heads read
`intl`'s date symbols, which the app's localisation delegates load; a widget test that draws them loads
`GlobalMaterialLocalizations.delegate`.

On the television, Settings › Notifications shows `TvNotificationCentre` in the main column (TV130).
Unread notices light Settings in the navigation and Notifications in the lead. The three controls in the head
scroll away with the cards under the pinned dates (`TvNoticeHistory`, TV134). The D-pad walks one card at
a time, including the links of each card in reading order. OK on a link opens the QR screen (TV136–TV138).
CH+/CH− moves among dates and Back from the history returns to Provider before returning to the lead.
The provider choices open in place (TV135) and a pick returns to the start of the filtered history.
Only the history entered with the D-pad accumulates seen notices, and leaving the section marks the unread ids
from that set together. OK on a version notice opens the update destination.
Notification settings (TV131) opens the switches and Clear all in place. Clear all dismisses the visible history
across providers, and its Undo takes the D-pad and restores those ids. Announcements opens the switches for
each provider one level deeper (TV132). A foreground arrival outside the centre raises F8's push toast at the
bottom of the safe area and leaves the D-pad where it is (TV133).

### App updates

- K47. `AppUpdate` (`data/updates/app_update.dart`, kept alive) holds the check's state for the two places that read it.
  About's first block is `AppUpdateGroup` (read through `appUpdateViewProvider`, which tests override with
  `pumpScreen(appUpdate:)`): Up to date, Checking…, «<version> is available» or «fixes a security issue» with What's new,
  Couldn't reach GitHub, Automatic checks off. About reads the newest release notice, dismissed or not
  (`watchNewestVersion`), so the centre hiding a notice does not hide that a newer version is out.
- The window is F13's news kind (`GlitchDialogTone.news` and `newsWarning`, `content:`; a tap on the scrim is Later,
  `showGlitchDialog(scrimCancels:)`). `refreshLifecycleProvider` runs the daily check with the foreground scheduler.
  `AppUpdateListener` offers the
  window for the newest version the store holds, whoever found it, when it is newer than the running one and its window
  was not shown (`appUpdateShownVersion`); the notice keeps the release's notes (`NoticeItem.releaseNotes`), so a
  version the background job found opens with them. Check now and What's new open it at once. Update opens the Play
  page or the release page (`AppUpdateTarget`). A foreground check records its notice already read, since the window
  follows; the job's does not, so it is pushed. Showing a window marks its notice read
  (`NoticeRepository.readNewVersion`).
- A release description is not trusted: a version is only a short semantic one (`isReleaseVersion`), the notes are cut
  to 400 characters and 8 paragraphs, and the dialog has no scroll of its own. The release address is built from a clean
  version, path-encoded.
- On the television the window is a screen over Home (`showTvAppUpdate`, TV140, TV142, Back is Later) and About's first
  row is `TvAppUpdateRow` (TV143). Both background paths ask the daily check after their refresh and before the push
  (`runBackgroundRefresh`, `runDueRefresh`). A screen under test gets a quiet `AppUpdate` and an `AppUpdateView` from
  `pumpScreen`.
- A dialog is 358 wide on the tablet, 400 on the desktop, the column elsewhere.

### Open-source licences

K20's About ends in one block: the Telegram group over the row that opens the licences (`showLicencesPanel`, `features/licences/presentation`): the
F12 drawer on the desktop, the F6 sheet on the phone, and a row replaces the list with its text under ←. The
list is `licenceCatalogueProvider` over Flutter's `LicenseRegistry`, which `main.dart` fills before the first
frame with the texts the registry lacks (`registerComponentLicences`; `data/component_licences.dart` names each
component, its licence, its files and whether only Windows carries it; the Go modules the core links are one
entry, read from the plugin's `coreGoModuleNoticesAsset`, and its row names no licence; its row's name is the one translated name, `TranslatedComponentName`, every other name is literal; `SQLite3 Multiple Ciphers`, the database library the `sqlite3` build hook fetches, sits in the Flutter packages group with the notices of the code it carries). A package that is not in that manifest
is a Flutter package, named by `identifyLicence` from its text and sorted by name; a text it cannot name leaves
the row without a licence. A component or an engine added to a build goes into the manifest, `assets/licenses/`
and `pubspec.yaml`'s assets in the same change; `component_licences_test.dart` holds the list of what each
platform ships. «Source code» opens the repository at the running version's tag (`licencesSourceUrlProvider`)
on a tap and nowhere else. The group's row hands `DocumentationAddresses.communityGroupUrl` to the system through `openExternalUrl`, the same call. A television writes the group's host and path after the versions (`communityGroupShown`, TV165, TV27) and that row is not a focus stop. On the television (`pushTvLicences`, TV40, TV41) the list and a licence's text are
screens under Settings over the same catalogue; a television has no browser, so the note writes the source's
address out (host and the first two segments of that URL) in place of the link.

### Connection info, logs and the inspector

The Routing Inspector switches the core's inspector on only while a recording the person started runs
(`InspectorRecording`, *connection_info* below; `docs/map/vpn.md`, `setInspector`), whatever screen is open. A route is appended to a ring, the newest 2000, and published at most once a frame. Its detail panel says when the matched rule is not supported by the current
engine. Logs can be shared and the inspector shows visited hosts — both send user data off the device,
so they redact by construction, before the string is built.

Logs (K23): `LogsController` (`connection_info/application`) holds the newest 2000 lines (`VpnService.logCapacity`, also the plugin's ring) of `VpnService.onLog`. A line is appended to a ring and the list is published at most once a frame. The lines are
merged by time with the automatic starts the database keeps (`AutomaticStartRepository`, schema 49). A start is an Info line with no component — the time, `info` and the text — and it shows at every level, Off included. The level, the search and the pause are unchanged.
Pause freezes the list while lines keep arriving; Resume shows them.
Clear empties it, and `LogsClearedMark` (kept alive for the session) remembers the newest line it
emptied, so reopening Logs seeds only what came after. A core line is cut from the ring by identity.
A start at or before that line stays hidden; when the cleared line is itself a start, which is not in
the ring, lines from that moment and earlier stay hidden by time. The level is not stored: `VpnService.setLogLevel` takes it and Off is the launch state.
Share opens K31 (`showRecordShare`: a drawer on the desktop, a sheet on the phone) over `LogsController.shareLines` and `InspectorController.shareLines`, which pass «Hide app names» (off at every opening, not kept) to `RecordRedactor` and format each line as `shareText` does, never a `VpnLog`. Both lists are built when the sheet opens and kept for that opening. The preview holds those lines and lays out only the ones in view. Share writes every line, UTF-8, into `<application cache directory>/records/` and hands that file to the sheet (`shareCachedFile` in `lib/core/utils/share_cache.dart`, `text/plain`, named `glitch-logs-` or `glitch-routes-` with a UTC timestamp, omitting `glitch-` under a launcher disguise); Glitch tries to clear only the records folder before sharing. A second Share while that file is still being handed over does not start another write. Copy puts on the clipboard the newest whole lines that fit `clipboardCopyByteLimit` (64 KB of UTF-8), oldest first inside what is kept. Copy is off when the newest non-empty line does not fit, and a suffix of only empty lines is not written; Share stays on for the file. Share joins every line off the UI thread (`runOffUiThread`). Copy trims there too unless a bound of three bytes per code unit already fits the limit, and trims that shorter list on the caller, so the clipboard is set in that turn. `textSharerProvider` stays the seam for a server link. `LogsView` is the lazy list (and, on the phone, its toolbar; the desktop's is `LogsToolbar`, over the Info body) and takes `onSelected` for K25; `LogsScreen` is the
phone's pushed screen (every `GlitchPushedScreen` registers with the shell's `PushedScreenPresence`, and the
phone shell hides its top bar and its status-bar padding while one stands: the pushed header is the top of the frame and
pays the inset itself, its `surface` running up behind the status bar, whose icons it sets for that fill), whose pause, Clear and Share sit in the header (`GlitchPushedScreen.actions`). Under
muted tickers a golden that toggles or types needs `tickersEnabled`, since the provider rebuild runs on one.

### The diagnostics wizard

`showDiagnosticsPanel` (`features/diagnostics/presentation`) is the wizard in one container, the F12 drawer or
the F6 sheet without ×, with `GlitchStepBars(step, 3)` over each step: the provider step (K26), the run step
(K27) and the result (K28). Settings never imports it: `HomeShell` hands `SettingsScreen` the call as
`onCollectDiagnostics`, which About draws as the Support row on the desktop and as `PhoneSupportGroup` on
the phone, disabled while no provider has servers. `DiagnosticsController` (auto-disposed, kept alive by the
panel's listener) holds steps, running or finished and builds the report once when the run's stream ends; it
never touches the user's connection: a run checks through relays. Closing the panel or disposing the controller
stops a running run; a relay dies with the process, so no window-close hold exists.
Every way out of the panel reaches one `PopScope` in the footer through `maybePop`: while running it stops the
run and lets the panel move to the result, on a result not yet saved or shared it asks «Discard the report?»,
after a hand-over it closes. The server list scrolls by itself, so it absorbs its scroll notifications: the
sheet's «more below» fade must not hear them. `diagnosticsStarterProvider` is the seam a test replaces with a
fake run (`test/support/fake_diagnostics_run.dart`).
On the television (TV37, TV38, TV28) `pushTvDiagnostics` lays the same three steps in a `TvScreen` under
Settings, one screen per controller state. The shared steps stay blind to the shell: the TV screen hands them its `TvRemoteControls` (provider rows, the check addresses' head, fields and buttons, Run)
and a `rowBuilder` (the result's rows), Stop sits in the band and holds the D-pad,
and a pop during the run stops it and shows the result. The result's Send (primary, in focus, in the band) sends the
report's own file to a phone or computer: see *Sending from the television*.
Share writes the report into the app's own `<application cache directory>/diagnostics/` and shares the path.
Glitch tries to clear that folder before sharing another report. At startup `main` calls `clearSharedCache` in
`lib/core/utils/share_cache.dart` to try all three folders, including `records` and the Android plugin's copies
in `share_plus`. A file still in use after the sheet closes can remain until a later cleanup.

### Sending from the television

Send on the diagnostics result (TV28), Logs (TV32) and the Routing Inspector (TV36) calls `pushTvLinkSend`
(`core/ui/tv_link_send.dart`), which opens `TvLinkScreen` in the sending direction (TV29, TV33): the same
screen as TV19, given an `OutgoingItem` card and an `extra` row; it answers `Delivered(headline:)` once a peer took it. The listener comes from
`sendingListenerOpenerProvider` (`core/ui/sending_listener_opener.dart`; a test overrides it with `FakeSendingListener`), which
hands `LinkListener.send` an `outgoing` callback. That callback runs only when a peer that proved the code
asks writes what the phone's own Save or Share writes, in the link's envelope (`docs/map/data.md`, *The
device link*): the report's `bytes`, or `shareSnapshot()` of the logs and of the Inspector, which holds the
rows and the redactor from when Send was pressed, so the card's count is what goes, with «Hide app names» as the row has it at
that moment (off each time the screen opens; OK on the row toggles it and the code stays). Send is off while
no row is shown. A peer that took it ends the screen in TV30 (`Delivered`:
«Sent to» the isolated name, the ring on the way back); the way back, Back and the app going to the
background close the listener, and Back from TV29 returns to the result with no dialog. A report that no
peer has taken is not handed over: Back or «Settings» from the result asks «Discard the report?» (TV28),
and a delivered send marks the report handed over (`DiagnosticsController.markHandedOver`), so the result
closes without asking after it.

### The first run

`FirstRunGate` shows `FirstRunStepper` (K44, OM1 to OM5, OS1 to OS3, OB1, OB2, TV128) until the stored
`firstRunDoneProvider` is true. While loading it shows the page's `bg` or the desktop header and loader.
A key error precedes Home (OM27–OM29, OS5–OS7). Try again reopens. A missing or refused key offers Start over.
Damaged saved data, or sealed bytes that are there and refused, offers Try again first and Start over beside it.
When only the servers are damaged, a running session keeps Home and its Disconnect.
For NTE_BAD_KEY_STATE Windows adds the password hint and focuses Try again beside Start over. The question
focuses Cancel. Only Delete data resets. Both actions wait for the new read. A failed reset shows an error toast.
A reset with a running session or a Windows Kill switch holding traffic goes straight to Home for its controls.
Other read failures show `HomeShell`, whose Home draws `StoreFailureCard` with its retry. An automatic start
(`connectNotedLaunch`, `onVpnSystemStart`) connects nothing while the store is closed.
`firstRunStepsFor` is the steps' one list: Add servers, Home style and Settings mode, the television
only the first, a launch through an import link without the first (`FirstRunImportLaunch`, which `OsLinkListener`
marks when a provider's import or several servers arrive from outside; a link the person scans does not).
- A step opens at its top, whatever the step before it was scrolled to. The system's back returns to the step before, as ← does.
- Add servers reaches the top bar's own entry points (`showAddConfig`, `showQrScanner`), so what it adds is stored as
  anywhere else, and the block above its rows lists subscriptions and My servers once it has a server. A subscription with no servers says why in its row, with Update (OM26, OS4), and counts as added. Skip stands while nothing is stored and goes on to Home style, like Next, and the television's one step ends the
  first run; once something is stored the action is Next, the television apart. Home style writes each new choice
  through `AskedChoice` as in Settings, even before the previous choice is drawn. Settings mode waits for Done,
  which calls `markFirstRunDone`.
- The Home style tiles are `ThumbnailTile(grow:, caption:)` over `HomeStyleThumbnail(magnification:)`: twice on a touch
  shell, 1.75 times on the desktop, whose window thumbnails also offer Table.
- The television's one step is `TvFirstRunAdd` (`features/home/presentation/tv/tv_add_config.dart`): TV19's
  `TvLinkScreen` with `lead` (the logo) and Skip in its band and «Other ways» as its `extra`. It makes a flow of its
  own that the open-flow registry never sees. Under another screen it holds nothing the D-pad can reach and its
  listener is closed, so two never wait at once; it is built afresh on its return.
- The television's first run ends with the first server (TV177, TV178): `TvFirstRunAdd` marks it done once a server is
  in and its own route is the one shown, so TV84 stays up until Done, whichever screen brought the server, and a launch
  with a server in shows no step. It announces the arrival (`firstServerArrivalProvider`), which Home takes once to
  open that server's group. A subscription with no servers stands as the screen's `head` with its reason, Delete and Update (TV194), the focus on
  Update; a try of the app's own looks as Update does, and the servers it brings end the first run at once. After Delete the focus is on
  the next row's Update, or on «Other ways». While no
  server is in, the adding screens' way back reads Add servers (`firstRunAwaitsServerProvider`).

### Its tests

UI work ships with goldens: the `goldens` skill. Widget tests pump through `test/support/pump_screen.dart`
(`pumpScreen`) and the home screen through `test/support/home_harness.dart`. `pumpScreen` awaits
`pendingRasterLoads` (`lib/core/ui/svg_raster.dart`) after it pumps, so a golden draws the wordmark's and
the mascot's raster; a golden of the vector that stands in until then passes `raster: false`. The step
clock schedules a frame for as long as a glitch is stepping, so the harness settles the tree before that
raster arrives and pumps once after it.

- A drift query stream outlives the widget tree and trips the pending-timer check: hand the widget a
  plain stream even where a real database backs the test. Open one database per file, or drift warns
  that it was created several times.
- A broadcast stream drops events added before anyone listens.
- A test that exists because a golden cannot see the property says so in a comment
  (`docs/code-style.md` §5.5).

```sh
flutter test test/core/ui/glitch_surface_test.dart
flutter test test/features/settings
flutter test test/golden/settings_golden_test.dart
```

## Map

Areas: `docs/map/areas/app-ui.yaml`.

### Where it is

- `lib/main.dart` — the root: database, overrides, `runApp`. `lib/app/glitch_app.dart` — `MaterialApp`,
  theme and locale.
- `lib/app/home_shell.dart`, `lib/app/shell/` — the shell: `glitch_shell`, `glitch_top_bar`,
  `side_rail`, `bottom_bar` (F17: one indicator drawn by the bar, the tabs' `bg` copy clipped to it, so an
  icon inverts exactly under it; a tap's motion is `bottom_bar_motion`, a pure function of the seconds
  since the tap that a new tap restarts from the frame the old one had reached), `shell_controller`,
  `shell_destination`, `shell_mode_provider`. `lib/app/window_sizer.dart` — holds the window to the shell's frame and gives the tree the shell it draws
  (`drawnShellModeProvider`): a larger shell only once the window has grown to it, a smaller one at once.
  `lib/app/refresh_lifecycle.dart` — foreground subscription and geo refreshes and the daily app update check.
- `lib/features/home/` — the main screen, the provider and server choice and the add-config flow;
  `application/home_notifier.dart` holds the connect wiring.
- `lib/app/receive_from_tv/` — Receive from TV (K38): the flow, the panel and the opener provider; see *Receive from TV*.
- `lib/app/incoming_link_router.dart` — the one dispatch of a link, from outside or from a scan; `lib/app/qr_scanner_panel.dart` — the top bar's «Scan QR code» sheet; see *The shells*, QR.
- `lib/features/licences/` — the open-source licences: the registry of the texts Flutter lacks, the catalogue and the panel.
- `lib/features/notifications/` — the notification centre; `lib/core/ui/glitch_inbox_card.dart` is F8's inbox card.
- `lib/features/connection_info/` — K22: `ConnectionStrip` (the desktop's; the server's name takes the width the other slots leave, the slots beside it are held to the strip's width and the two address slots shrink in proportion to their text) and `ConnectionSummaryCard` (phone) over `connectionInfoProvider`, which reads `lib/data/live_session.dart`. The provider takes the home's selection as an argument, since a feature never imports the home. While a proxy runs the strip's status slot is «Proxy» in both proxy modes, with the address link when known. The card's header is the mode's word in Connected's green, or the not-running phrase, and its first row is Address: that link, or a dash. The same card is what the tablet and the television show on Info. K24, the Routing Inspector: `InspectorView` (the desktop Info tab's table, under `InspectorToolbar`) and `PhoneInspectorScreen` (the pushed screen) over `InspectorController` over `InspectorRecording`. `InspectorRecording` is kept alive for the session and is the Inspector's rule: the person starts a recording (`start()`, which switches the core's inspector on once `vpnInitializationProvider` is Ok), and it runs until `endsAt`, five minutes by the app's clock (`clockProvider`, `lib/core/time/clock.dart`, which `currentMoment` reads and a test overrides alone) from the start (a timer of that length ends it, which a change of the clock does not move; so does the app's return or the next route once the clock has passed `endsAt`, since the timer stands still while the device sleeps), or `stop()`; both switch the core's inspector off, and what was caught stays. Leaving the screen, the app's hiding and a disconnect stop nothing. The buffer holds the newest `inspectorCapacity` (2000) routes, a later recording appends to it, and `clear()` empties it and leaves a running recording running; it does not seed from `recentConnections`, so Clear stays cleared. The controller is the screen's view over it — the query, the tab, `visible`, `reportsRule`, the share snapshot — and has no pause. Quitting the app switches the core's inspector off, since the VPN service shares the process: `InspectorRecording` hears `onExitRequested`, and the TV Home's Exit goes through `appExitProvider` (`lib/app/app_exit.dart`), which stops the recording before `SystemNavigator.pop()`. A recording ends with the app's process: the routes reach it through the interface's isolate. A row draws the `VpnConnEvent` as it is. The toolbar's outcome tabs (`InspectorFilter`: All, direct, proxy, reject; the words the engine writes, only All translated, through the rules filter's key) and the search narrow `InspectorState.visible` together, and Share hands over exactly that; the tab is not kept, so a reopened screen starts at All. A reject is `BlockOutcome`, a proxy is the pool or any named server, group or chain, and the core's own plumbing (`InternalOutcome`) shows under All only. An empty buffer (no recording yet, or a list just cleared) reads `inspector.nothingRecorded`, and a tab or a search nothing falls under keeps the table's head over `inspector.noRoutes`. While no recording runs and the buffer is empty (`InspectorState.isIdle`) the tabs, the search, Clear and Share are disabled. The list is oldest first. It is `FollowingList` (shared with Logs), through `InspectorTable` on the desktop and the television and on its own on the phone: it opens at the end, follows new rows while the view is at the end and holds the rows a scrolled-up view shows, also when the buffer's oldest drop off the top, by correcting the scroll offset in the layout so a drag or a fling carries on. While the focus is on one of its rows it holds the same way, so the D-pad's row is not built away under it, and it follows again once the focus leaves. K24's recording widgets are in `recording_status.dart` for every shell: `RecordingDot`, `RecordingClock(endsAt)` (ticks once a second while mounted), `RecordingCount`, `RecordingStatus(recording)` and `RecordingButton`; the phone's line over the tabs is `PhoneInspectorScreen`'s, the desktop's control (K24's `RecordingControl`: status, then button) stands in `InspectorToolbar`, which `ConnectionInfoPage` puts across the whole Info body over the table and the details column (`InfoTabBody`; Logs' `LogsToolbar` stands the same way), between the search, which gives up the width, and Clear and Share. Where the search would get less than 248 (an interface scale of 1.25 or more, large system text) `InspectorToolbar` becomes two 48 lines, the search alone on the second, and where the first line cannot then hold the 288 of tabs Clear is an icon button; it decides by the longest status-and-button pair, so a recording that stops moves nothing. That pair and Clear's word form are measured from hidden copies (`_Probe`), an exception to `measureLineWidth`: each is a composite (the dot, styled spans, a button with its padding) that a text measurement would not size. Info's Routing Inspector row carries `RecordingClock` as its second line while a recording runs. Share goes through `VpnService.recordRedactor`. A rule's named outcome is read back through `InspectorTargets` into `RouteTargetLine(dense: true)`. Details of a selected row are the caller's: both screens take `onSelect` and `selected`.
  K25, `record_details.dart`: `RecordDetailsOpener` holds the selected log or connection. Table puts
  `LogDetailsColumn` or `ConnectionDetailsColumn` beside the list (344, Esc and × close it).
  `showGlitchPanel` opens the F12 drawer over the list in Simple and on the tablet, or the F6 sheet
  on the phone. Dismissing a drawer or sheet clears the selection. Copy JSON uses `copyJson` on the
  `recordRedactor` record, and a connection's outcome is worked out again from the event.
  `ConnectionInfoPage` is the Info destination: on either desktop shell the strip over the Logs and
  Routing Inspector tabs, each view in the tree only while its tab is open, which leaves a recording
  as it is; on the phone the Info screen (the card and two link rows) with Logs and the inspector as
  in-body pushed screens, as the settings' Routing is. The tablet uses `TabletInfoLead` and
  `TabletInfoMain` instead. `lib/app/home_shell.dart` reads the home's selection into the
  `ConnectionSelection` the page takes.
- `lib/features/settings/` — the settings: routing, DNS, geo, the app picker, the interface controls and
  the balancer strategy rows, one per engine (wherever Advanced settings are on; Standard draws none).
- `lib/core/ui/` — the kit: `glitch_surface`, `glitch_tap_target`, `glyph_slot`, `glitch_button`, `glitch_toggle`,
  `glitch_checkbox`, `glitch_select`, `glitch_field`, `glitch_options_menu` (F18, and the anchored panel `glitch_select` shares; the panel stays inside the safe area, clear of the system bars), `overlay_back` (the system's Back for what stands open in an overlay and not on a route: `OverlayBackHost` above `MaterialApp` closes the menu, or a long press's link bubble, before any `PopScope` hears of it, and is `MaterialApp`'s `onNavigationNotification`, so Android is told that the app takes Back while one is open, whatever the page says), `glitch_settings_group` (F19), `glitch_section` (the overline caption and a section of it),
  `glitch_segmented` (K14, K16's outbound selector; `glitch_segmented_form` holds the choice of one row, two rows or a column, from the labels measured at the text size), `glitch_step_bars`, `keyboard_focus`,
  `glitch_expandable_card`, `glitch_leaving_row` (a row that closes its height as it leaves a block), `glitch_toast`, the containers (`glitch_sheet`, `glitch_drawer`,
  `glitch_dialog`, `glitch_container_route`), `connect_button` with its looks (`connect_look`, and `mascot_look` and `power_comet_look` in `connect_looks/`),
  `connection_status` (K9), `play_button` (K42), the badges, the glitch animator (`glitch/`), `app_icons.dart`.
- `lib/core/theme/` — `glitch_colors.dart`, `glitch_typography.dart`, `glitch_effects.dart`,
  `glitch_metrics.dart`, `glitch_tokens.dart`, `glitch_theme.dart` (`context.tokens`),
  `theme_variant.dart`, `glitch_icons.g.dart` (generated).
- `lib/core/layout/` (the shell mode and `container_regions.dart`), `lib/core/format/`, `lib/core/utils/{open_url,timestamp_format,share_cache}.dart`,
  `lib/core/result.dart`.
- `lib/gallery_main.dart`, `lib/gallery/` — the component gallery, a second entry point.
- `assets/icons_src/` (the icon vectors), `assets/fonts/`, `assets/images/`.

### Talks to

- vpn — through `VpnService` and `RoutingRulesService` only, from notifiers.
- data — `lib/data/data_providers.dart`.
- copy — `t.<section>.<key>` from `lib/i18n/translations.g.dart`; failures through
  `lib/core/l10n/failure_text.dart`.
- platform — window sizing (`lib/app/desktop_window.dart`), the pickers, as callbacks.
- design — the frames and the skill.

### Tests

- `test/app/`, `test/core/` (but `l10n`), `test/features/` — widget and notifier tests, one subject a
  file.
- `test/golden/` — the golden suites, images in `test/golden/goldens/`; a failed run writes
  `test/golden/failures/`, gitignored. On Windows, `dart_test.yaml` runs four test files at
  once, for the whole run. A golden file is its own Flutter process, and the runner's default
  of half the processors exhausts commit charge. A command that passes `--concurrency` uses
  that number, as CI does.
- `pumpScreen` and `pumpHome` pin `reduceMotionProvider` to false, so no header opens the real preferences stream
  (a drift stream that outlives the tree): a test that needs the look on, or that lets it follow the preferences
  it overrides, passes `reduceMotion: true` or `reduceMotion: null`.
- `test/support/pump_screen.dart` (`pumpScreen`, the golden matrix), `panel_host.dart` (a shell to open a sheet or drawer over, for a panel golden), `home_harness.dart`, `console.dart`.
