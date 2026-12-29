<!-- ABOUT: Where each UI-kit card is drawn, and each card, frame, component and flow step of the
Cross-platform design, with the cards and frames that use each component. Written by
tool/design/design_index.py; never edited by hand. -->

# Design index

Generated from `design/ui-kit/` and `design/cross-platform/` with the registry in each, `registry.json`,
by `python -I tool/design/design_index.py`. Rerun after changes to design files or golden tags. Line numbers
are 1-based. A component's users are the cards and frames that reach it, directly or through other components.
Each card and frame ends in its status: `proposal`, `approved` with the person's date and the card that records
it, `built` with its golden, or `unmarked`; only approved and built bind the code (`docs/map/design.md`, *Status*).

## UI-kit cards

In the registry's order: the system's sections S, then the cards F. A card a generator writes names it: change
that generator in `tool/design/cards/` and run `apply.py`, never the card's file.

- **S1** `design/ui-kit/palette.jsx:41` — Palette — roles × 4 themes
- **S2** `design/ui-kit/type.jsx:31` — Type, geometry, icons, wrapping
- **S3** `design/ui-kit/themes.jsx:11` — One screen in four themes — home, connected
- **F1** `design/ui-kit/buttons.jsx:90` — Buttons — 7 types × 6 states, “copied”, compact, desktop sizes; icon-btn ghost and tonal
- **F2** `design/ui-kit/fields.jsx:81` — Fields — 4 types × 7 states, desktop search and compact; config wraps on tokens and grows with its content, the config editor numbers lines and highlights INI, YAML and JSON, one line — only a short value that fits whole
- **F3** `design/ui-kit/toggles.jsx:23` — Toggler, checkbox and radio
- **F16** `design/ui-kit/toggler-motion.jsx:4` — Toggler — motion; written by `tool/design/cards/f16.py`
- **F4** `design/ui-kit/connect-button.jsx:26` — connect-btn — the mascot from the extension's code
- **F5** `design/ui-kit/cards.jsx:32` — Cards, list rows, navigation, messages
- **F17** `design/ui-kit/bottom-nav-motion.jsx:4` — Bottom nav — motion; written by `tool/design/cards/f17.py`
- **F6** `design/ui-kit/sheet.jsx:4` — Sheet — anatomy, kinds, limits; written by `tool/design/cards/f6.py`
- **F7** `design/ui-kit/long-names.jsx:14` — Long names — device and server
- **F8** `design/ui-kit/notification-components.jsx:3` — Notifications — components
- **F9** `design/ui-kit/notification-placement.jsx:3` — Notifications — placement and stack
- **F10** `design/ui-kit/notification-behaviour.jsx:3` — Notifications — interactions and behaviour
- **F11** `design/ui-kit/notification-motion.jsx:3` — Notifications — motion
- **F12** `design/ui-kit/drawer.jsx:4` — Drawer — the app desktop's right panel: anatomy, kinds, limits; written by `tool/design/cards/f12.py`
- **F13** `design/ui-kit/dialog.jsx:4` — Dialog — anatomy, kinds, limits; written by `tool/design/cards/f13.py`
- **F14** `design/ui-kit/container-motion.jsx:4` — Containers — motion; written by `tool/design/cards/f14.py`
- **F18** `design/ui-kit/menu.jsx:4` — Menu ⋮ — anatomy, kinds, limits; written by `tool/design/cards/f18.py`
- **F19** `design/ui-kit/settings-group.jsx:4` — Settings group — section block, rows, tall row, value row, summary row, states; written by `tool/design/cards/f19.py`
- **F20** `design/ui-kit/camera.jsx:4` — Camera — “Scan QR code” sheet: image, aim frame, message line, no access; written by `tool/design/cards/f20.py`

## Cards

- **K1** `design/cross-platform/cards/K1-window-header.jsx:249` — Window and header — win-header simple / advanced / under a dialog, the phone header; rules `design/cross-platform/cards/K1-window-header.rules.md`; approved 2026-12-23 #1023
- **K2** `design/cross-platform/cards/K2-rail.jsx:136` — Rail — 56 in advanced and simple, quick-theme-toggler; rules `design/cross-platform/cards/K2-rail.rules.md`; approved 2026-12-22 #904
- **K3** `design/cross-platform/cards/K3-empty-state.jsx:94` — Empty state — No servers; rules `design/cross-platform/cards/K3-empty-state.rules.md`; unmarked
- **K4** `design/cross-platform/cards/K4-status-bar.jsx:251` — bottom-status-bar — subscription status and the advanced footer; rules `design/cross-platform/cards/K4-status-bar.rules.md`; unmarked
- **K5** `design/cross-platform/cards/K5-advanced-table.jsx:184` — Advanced — the server table’s header and the connection details; rules `design/cross-platform/cards/K5-advanced-table.rules.md`; approved 2026-11-30 B-0595
- **K6** `design/cross-platform/cards/K6-supported-formats.jsx:83` — Supported formats — the list of formats; rules `design/cross-platform/cards/K6-supported-formats.rules.md`; unmarked
- **K7** `design/cross-platform/cards/K7-add-stepper.jsx:255` — add-config-stepper — the 7 steps of adding; rules `design/cross-platform/cards/K7-add-stepper.rules.md`; unmarked
- **K8** `design/cross-platform/cards/K8-ping-protocol.jsx:264` — Ping and protocol — ping thresholds, protocol colours, the mark on an unencrypted server; rules `design/cross-platform/cards/K8-ping-protocol.rules.md`; approved 2026-12-07 B-0675
- **K9** `design/cross-platform/cards/K9-mascot-status.jsx:246` — Status under the mascot — desktop simple and mobile, four states, and reconnecting when the link is lost; rules `design/cross-platform/cards/K9-mascot-status.rules.md`; approved 2026-12-03 B-0610
- **K10** `design/cross-platform/cards/K10-provider-choice.jsx:157` — Provider choice — choose-provider: Auto, providers, the meta line; rules `design/cross-platform/cards/K10-provider-choice.rules.md`; approved 2026-12-23 #968
- **K11** `design/cross-platform/cards/K11-server-choice.jsx:225` — Server choice — choose-server: the subscription summary, servers; rules `design/cross-platform/cards/K11-server-choice.rules.md`; unmarked
- **K12** `design/cross-platform/cards/K12-servers-table.jsx:230` — Advanced server table — rows, groups, the Automatic chip; rules `design/cross-platform/cards/K12-servers-table.rules.md`; approved 2026-12-23 #968
- **K13** `design/cross-platform/cards/K13-settings-page.jsx:74` — Settings page — tabs, desktop setting rows, the phone’s settings group (F19); rules `design/cross-platform/cards/K13-settings-page.rules.md`; approved 2026-12-23 #963
- **K14** `design/cross-platform/cards/K14-interface.jsx:302` — Interface — mode, engine and balancer strategies, language, theme, scale, Mimic to app; rules `design/cross-platform/cards/K14-interface.rules.md`; approved 2026-12-02 B-0628
- **K15** `design/cross-platform/cards/K15-connection.jsx:115` — Connection — HWID, IPv6, UDP, TLS fingerprint and Ping address (a row and a drawer or a sheet) on desktop and phone, Download updates (direct, own proxy, the server) in the sheet and the drawer; on the phone Kill switch, the engine and its balancer strategies, background downloads on Wi-Fi only; rules `design/cross-platform/cards/K15-connection.rules.md`; approved 2026-12-09 B-0186
- **K16** `design/cross-platform/cards/K16-routing.jsx:5` — Routing — Standard: toolbar, list sections, Block and Provider rules, DNS server, the Add rule wizard, a toast; Advanced: Catch All and FakeIp above the groups, the groups as one list with where they apply, a group header with ⋮, Applies to, New group, file preview and export, Delete, the What applies view, Rules, Add rule, the Add rule and Edit rule drawers, the copy; an outcome is a server, a group, a chain, or the Route to choice; rules `design/cross-platform/cards/K16-routing.rules.md`; unmarked
- **K17** `design/cross-platform/cards/K17-geo-files.jsx:112` — Geo files — geodat: not downloaded, loaded, downloading, failed, the built-in address; the Geo files row with its value and the body of its panel; rules `design/cross-platform/cards/K17-geo-files.rules.md`; unmarked
- **K18** `design/cross-platform/cards/K18-split-tunneling.jsx:162` — Split tunneling — the rule’s kind, an app row, running processes on Windows, a typed name and a file, the drawer and the sheet; rules `design/cross-platform/cards/K18-split-tunneling.rules.md`; unmarked
- **K19** `design/cross-platform/cards/K19-dns.jsx:218` — DNS — a routing group’s row with its value and its panel: servers, Domain Strategy, custom records in every group of your own; Standard: the DNS server section in Routing; rules `design/cross-platform/cards/K19-dns.rules.md`; unmarked
- **K20** `design/cross-platform/cards/K20-about.jsx:299` — About — versions, copying and the way into Support diagnostics, open-source licences; rules `design/cross-platform/cards/K20-about.rules.md`; unmarked
- **K21** `design/cross-platform/cards/K21-phone-routing.jsx:242` — Routing on the phone — the screen header, a row that opens, Advanced, a rule, an outcome that is a server; rules `design/cross-platform/cards/K21-phone-routing.rules.md`; approved 2026-12-23 #963
- **K22** `design/cross-platform/cards/K22-connection-info.jsx:238` — Connection details — the advanced strip and the phone’s card: server, time, addresses, protocol, traffic, status; rules `design/cross-platform/cards/K22-connection-info.rules.md`; unmarked
- **K23** `design/cross-platform/cards/K23-logs.jsx:112` — Logs — level, toolbar, table, a row; on the phone a row on two lines; rules `design/cross-platform/cards/K23-logs.rules.md`; unmarked
- **K24** `design/cross-platform/cards/K24-inspector.jsx:249` — Routing Inspector — a toolbar with outcome tabs All | direct | proxy | reject, the routes table, a row, the outcome in the exit’s colour; on the phone a row on two lines; rules `design/cross-platform/cards/K24-inspector.rules.md`; rules `design/cross-platform/cards/K24-inspector-recording.rules.md`; unmarked
- **K25** `design/cross-platform/cards/K25-record-details.jsx:114` — Record details — a column on the right in advanced and the phone’s sheet: fields, the message, the engine’s note, copying; rules `design/cross-platform/cards/K25-record-details.rules.md`; unmarked
- **K26** `design/cross-platform/cards/K26-diagnostics-provider.jsx:97` — Diagnostics, step 1 — the provider as K10 choice rows, the check addresses, Run; rules `design/cross-platform/cards/K26-diagnostics-provider.rules.md`; unmarked
- **K27** `design/cross-platform/cards/K27-diagnostics-run.jsx:159` — Diagnostics, step 2 — progress, the header and a server row: waiting, checking, ready, failed; rules `design/cross-platform/cards/K27-diagnostics-run.rules.md`; unmarked
- **K28** `design/cross-platform/cards/K28-diagnostics-result.jsx:58` — Diagnostics, step 3 — the summary, Save and Share, the provider’s support link; rules `design/cross-platform/cards/K28-diagnostics-result.rules.md`; unmarked
- **K29** `design/cross-platform/cards/K29-share-server.jsx:95` — Share a server of your own — a QR code, a link with copy, the system Share; rules `design/cross-platform/cards/K29-share-server.rules.md`; unmarked
- **K30** `design/cross-platform/cards/K30-notifications.jsx:66` — Notification centre — a provider’s announcement in an F8 card, a budget of 300 characters, an empty centre, provider switches in Settings; rules `design/cross-platform/cards/K30-notifications.rules.md`; unmarked
- **K31** `design/cross-platform/cards/K31-record-share.jsx:145` — Share logs and routes — a preview of what will go, Hide app names, Copy and Share; the drawer and the sheet; rules `design/cross-platform/cards/K31-record-share.rules.md`; unmarked
- **K32** `design/cross-platform/cards/K32-tv-shell.jsx:165` — Android TV: shell and focus — the canvas and the grid, F5 navigation at the top, the ring tight and on the visor, only the tile grows, Back; recording where focus lands; rules `design/cross-platform/cards/K32-tv-shell.rules.md`; approved 2026-12-03 B-0610
- **K33** `design/cross-platform/cards/K33-tv-home.jsx:116` — Android TV: Home — a hero with the mascot, provider tiles, the open tile’s servers, ★ and ping on the row, a column of countries; rules `design/cross-platform/cards/K33-tv-home.rules.md`; rules `design/cross-platform/cards/K33-tv-home-provider.rules.md`; unmarked
- **K34** `design/cross-platform/cards/K34-tv-link.jsx:243` — Android TV: the link with another device — a code, receiving a config, sending a report and logs, safety; ways to add; the text-entry overlay; rules `design/cross-platform/cards/K34-tv-link.rules.md`; rules `design/cross-platform/cards/K34-tv-link-typing.rules.md`; unmarked
- **K35** `design/cross-platform/cards/K35-tv-settings.jsx:366` — Android TV: Settings, diagnostics and Info for a remote — sections, a section as a plain list and a choice in place, what stays, Logs and Inspector with Send; rules `design/cross-platform/cards/K35-tv-settings.rules.md`; approved 2026-12-01 B-0593
- **K36** `design/cross-platform/cards/K36-tablet.jsx:66` — Tablet: when the layout applies, the TV Home grid for a finger, a row with ★ and ping, navigation, Settings and Info as a list and a detail, a drawer instead of a sheet, portrait; rules `design/cross-platform/cards/K36-tablet.rules.md`; approved 2026-12-01 B-0477
- **K37** `design/cross-platform/cards/K37-hotspot.jsx:10` — Wi-Fi hotspot (Windows) — a switch in Connection, a rail item, the screen: state and Share Wi-Fi, the network as a summary row and its panel, blocking without the VPN, a code to join, devices and blocking; rules `design/cross-platform/cards/K37-hotspot.rules.md`; unmarked
- **K38** `design/cross-platform/cards/K38-device-link.jsx:322` — The link with a TV on the phone and the computer — Send to TV and Receive from TV: address and code, a link into the scanner, what to send, sent, receiving, failures; rules `design/cross-platform/cards/K38-device-link.rules.md`; unmarked
- **K39** `design/cross-platform/cards/K39-auto-choice.jsx:3` — Auto without the strategy’s caption; rules `design/cross-platform/cards/K39-auto-choice.rules.md`; approved 2026-11-27 B-0587
- **K40** `design/cross-platform/cards/K40-reduce-motion.jsx:357` — Reduce motion — a still logo and a still mascot in every state on every shell; Power Comet, its own Connect look: states, sizes, focus on TV, the comet outside the mode (proposal B-0620); rules `design/cross-platform/cards/K40-reduce-motion.rules.md`; approved 2026-12-03 B-0610
- **K42** `design/cross-platform/cards/K42-play-home.jsx:371` — Home with Play — a round Play button by the bottom bar, the state and the chosen server at the top, countries in a strip, server search, a row in Settings; rules `design/cross-platform/cards/K42-play-home.rules.md`; rules `design/cross-platform/cards/K42-to-top.rules.md`; approved 2026-12-01 B-0605
- **K43** `design/cross-platform/cards/K43-home-style.jsx:252` — Home style and connect button — Home style (Button, List, Table) and Connect button (Glitch Dog, Power Comet) as thumbnails, the Advanced settings switch on its own; rules `design/cross-platform/cards/K43-home-style.rules.md`; approved 2026-12-02 B-0628
- **K44** `design/cross-platform/cards/K44-first-run.jsx:272` — First run — at most three steps, each one skippable: Add servers, Home style as K43 thumbnails, Settings mode; phone, tablet, desktop, TV; rules `design/cross-platform/cards/K44-first-run.rules.md`; approved 2026-12-03 B-0611
- **K45** `design/cross-platform/cards/K45-permissions.jsx:523` — Permission screens — the VPN disclosure before the system consent, at Connect and at Kill switch’s row, the notification explanation before Android’s request, after a denial, and a row in Settings; the VPN refused or taken, Battery usage after a stop by the system, Xiaomi’s Autostart, and the system’s state at the head of Connection; rules `design/cross-platform/cards/K45-permissions.rules.md`; approved 2026-12-09 B-0151
- **K46** `design/cross-platform/cards/K46-notification-history.jsx:549` — Notification centre with history — providers’ announcements and the app’s notices (a version, a refused update), Clear all, notification settings, channels and the Android notification, the centre on TV; rules `design/cross-platform/cards/K46-notification-history.rules.md`; approved 2026-12-04 B-0651
- **K47** `design/cross-platform/cards/K47-app-update.jsx:491` — App updates — a new-version window by the install source, and its variant for a security fix, the About row with Check now, one switch in Notifications, a GitHub build updating itself on Android (B-0149); rules `design/cross-platform/cards/K47-app-update.rules.md`; approved 2026-12-04 B-0149
- **K48** `design/cross-platform/cards/K48-notice-links.jsx:92` — Plain markup and links in a notice — italic, bold, https and http links, the full address before it opens, a warning with the host and the address, a QR on TV, plain text in the sheet; rules `design/cross-platform/cards/K48-notice-links.rules.md`; approved 2026-12-04 B-0651
- **K49** `design/cross-platform/cards/K49-tray.jsx:292` — Window and tray (Windows) — the Minimize to tray on close, Launch at sign-in and Connect on launch switches, the tray icon in four states, a tooltip, the right-click menu, the notice the first time the window closes; rules `design/cross-platform/cards/K49-tray.rules.md`; approved 2026-12-05 B-0147
- **K50** `design/cross-platform/cards/K50-own-traffic.jsx:140` — The app’s own traffic — one path for updates, the release check and server names: a row at both depths, a choice with one exception open, a not-answering toast and the row it found (B-0460); rules `design/cross-platform/cards/K50-own-traffic.rules.md`; approved 2026-12-05 B-0460
- **K51** `design/cross-platform/cards/K51-autostart.jsx:183` — Autostart — a Start automatically switch in Connection, off by default; under it, while it is on, permissions with the state from the system and the way to grant them; two rows of the update window (B-0672); rules `design/cross-platform/cards/K51-autostart.rules.md`; approved 2026-12-07 B-0672
- **K52** `design/cross-platform/cards/K52-repository-banner.jsx:122` — Repository banner, social preview and README screens — made-up configuration links behind the glitch mark, under the background’s veil; a banner looping in dark and light, a still frame, a 1280 × 640 preview, and phone, computer and TV screens in device frames (B-0685); rules `design/cross-platform/cards/K52-repository-banner.rules.md`; proposal B-0685
- **K53** `design/cross-platform/cards/K53-quick-actions.jsx:212` — Quick actions (Android) — the Quick Settings tile in four states, the three icons proposed for it, and Connect or Disconnect on a long press of the app’s icon (#35); rules `design/cross-platform/cards/K53-quick-actions.rules.md`; approved 2026-12-17 #35

## Frames

- **AS0** `design/cross-platform/screens/A-desktop-add.jsx:22` — A Add Config · Desktop · simple · No servers; built test/golden/goldens/add_stepper_as0_dark.png
- **AS1** `design/cross-platform/screens/A-desktop-add.jsx:23` — A Add Config · Desktop · simple · Step 1 · an empty field; built test/golden/goldens/add_stepper_as1_dark.png
- **AS2** `design/cross-platform/screens/A-desktop-add.jsx:24` — A Add Config · Desktop · simple · Step 2.1 · a config pasted; built test/golden/goldens/add_stepper_as2_dark.png
- **AS3** `design/cross-platform/screens/A-desktop-add.jsx:25` — A Add Config · Desktop · simple · Step 2.2 · a subscription pasted; built test/golden/goldens/add_stepper_as3_dark.png
- **AS4** `design/cross-platform/screens/A-desktop-add.jsx:26` — A Add Config · Desktop · simple · Step 2.3 · a warning; built test/golden/goldens/add_stepper_as4_dark.png
- **AS5** `design/cross-platform/screens/A-desktop-add.jsx:27` — A Add Config · Desktop · simple · Step 3 · fetching; built test/golden/goldens/add_stepper_as5_dark.png
- **AS6** `design/cross-platform/screens/A-desktop-add.jsx:28` — A Add Config · Desktop · simple · Step 4 · the subscription added; built test/golden/goldens/add_stepper_as6_dark.png
- **AS7** `design/cross-platform/screens/A-desktop-add.jsx:29` — A Add Config · Desktop · simple · Step 2.2 → close · the dialog; built test/golden/goldens/add_stepper_as7_dark.png
- **AP0** `design/cross-platform/screens/A-desktop-add.jsx:31` — A Add Config · Desktop · advanced · No servers; unmarked
- **AP1** `design/cross-platform/screens/A-desktop-add.jsx:32` — A Add Config · Desktop · advanced · Step 1 · an empty field; unmarked
- **AP2** `design/cross-platform/screens/A-desktop-add.jsx:33` — A Add Config · Desktop · advanced · Step 2.1 · a config pasted; built test/golden/goldens/add_stepper_ap2_dark.png
- **AP3** `design/cross-platform/screens/A-desktop-add.jsx:34` — A Add Config · Desktop · advanced · Step 2.2 · a subscription pasted; unmarked
- **AP5** `design/cross-platform/screens/A-desktop-add.jsx:35` — A Add Config · Desktop · advanced · Step 3 · fetching; unmarked
- **AP6** `design/cross-platform/screens/A-desktop-add.jsx:36` — A Add Config · Desktop · advanced · Step 4 · the subscription added; unmarked
- **AM0** `design/cross-platform/screens/A-phone-add.jsx:32` — A Add Config · Mobile · No servers; built test/golden/goldens/add_stepper_am0_dark.png
- **AM1** `design/cross-platform/screens/A-phone-add.jsx:33` — A Add Config · Mobile · Step 1 · an empty field; built test/golden/goldens/add_stepper_am1_dark.png
- **AM2** `design/cross-platform/screens/A-phone-add.jsx:34` — A Add Config · Mobile · Step 2.1 · a config pasted; built test/golden/goldens/add_stepper_am2_dark.png
- **AM3** `design/cross-platform/screens/A-phone-add.jsx:35` — A Add Config · Mobile · Step 2.2 · a subscription pasted; built test/golden/goldens/add_stepper_am3_dark.png
- **AM4** `design/cross-platform/screens/A-phone-add.jsx:36` — A Add Config · Mobile · Step 2.3 · a warning; built test/golden/goldens/add_stepper_am4_dark.png
- **AM5** `design/cross-platform/screens/A-phone-add.jsx:37` — A Add Config · Mobile · Step 3 · fetching; built test/golden/goldens/add_stepper_am5_dark.png
- **AM6** `design/cross-platform/screens/A-phone-add.jsx:38` — A Add Config · Mobile · Step 4 · the subscription added; built test/golden/goldens/add_stepper_am6_dark.png
- **AM7** `design/cross-platform/screens/A-phone-add.jsx:39` — A Add Config · Mobile · Step 2.2 → close · the dialog; built test/golden/goldens/add_stepper_am7_dark.png
- **AM35** `design/cross-platform/screens/A-phone-add.jsx:40` — A Add Config · Mobile · small phone, large text · Step 2.2, the caret in the field — the sheet’s header has scrolled away, the handle stays, and the field and Paste stand above the keyboard; approved 2026-12-22 #909
- **AS8** `design/cross-platform/screens/A-desktop-links-details.jsx:46` — A Add Config · Desktop · simple — links and details · A link from outside · a subscription; built test/golden/goldens/add_stepper_as8_dark.png
- **AS14** `design/cross-platform/screens/A-desktop-links-details.jsx:51` — A Add Config · Desktop · simple — links and details · A link from outside · one server; built test/golden/goldens/add_stepper_as14_dark.png
- **AS27** `design/cross-platform/screens/A-desktop-links-details.jsx:52` — A Add Config · Desktop · simple — links and details · A link from outside · a server whose certificate is not checked; built test/golden/goldens/add_stepper_as27_dark.png
- **AS17** `design/cross-platform/screens/A-desktop-links-details.jsx:53` — A Add Config · Desktop · simple — links and details · A link from outside · a subscription over http; built test/golden/goldens/add_stepper_as17_dark.png
- **AS15** `design/cross-platform/screens/A-desktop-links-details.jsx:54` — A Add Config · Desktop · simple — links and details · A link from outside · step 3, the address hidden; built test/golden/goldens/add_stepper_as15_dark.png
- **AS9** `design/cross-platform/screens/A-desktop-links-details.jsx:47` — A Add Config · Desktop · simple — links and details · A Routing link · the group’s name; built test/golden/goldens/routing_import_filled_simple_dark.png
- **AS10** `design/cross-platform/screens/A-desktop-links-details.jsx:48` — A Add Config · Desktop · simple — links and details · Step 4 · the subscription’s details; unmarked
- **AS11** `design/cross-platform/screens/A-desktop-links-details.jsx:49` — A Add Config · Desktop · simple — links and details · The provider’s menu · Details; built test/golden/goldens/server_favourites_providers_menu_simple_dark.png
- **AS12** `design/cross-platform/screens/A-desktop-links-details.jsx:50` — A Add Config · Desktop · simple — links and details · Details from the menu · the address revealed, copied; built test/golden/goldens/subscription_details_simple_dark.png
- **AP7** `design/cross-platform/screens/A-desktop-links-details.jsx:56` — A Add Config · Desktop · advanced — links and details · A link from outside · a subscription; unmarked
- **AP12** `design/cross-platform/screens/A-desktop-links-details.jsx:57` — A Add Config · Desktop · advanced — links and details · A link from outside · a subscription over http; built test/golden/goldens/add_stepper_ap12_dark.png
- **AP8** `design/cross-platform/screens/A-desktop-links-details.jsx:58` — A Add Config · Desktop · advanced — links and details · A Routing link · the group’s name; built test/golden/goldens/routing_import_filled_advanced_dark.png
- **AP9** `design/cross-platform/screens/A-desktop-links-details.jsx:59` — A Add Config · Desktop · advanced — links and details · The group’s menu · Details; built test/golden/goldens/advanced_home_options_group_dark.png
- **AP10** `design/cross-platform/screens/A-desktop-links-details.jsx:60` — A Add Config · Desktop · advanced — links and details · Details from the menu; built test/golden/goldens/subscription_details_advanced_dark.png
- **AS21** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:9` — A Add Config · Desktop · simple — Send to TV · Send to TV · address and code; built test/golden/goldens/send_to_tv_form_simple_dark.png
- **AS22** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:10` — A Add Config · Desktop · simple — Send to TV · Send to TV · a wrong code; built test/golden/goldens/send_to_tv_wrongCode_simple_dark.png
- **AS26** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:14` — A Add Config · Desktop · simple — Send to TV · Send to TV · the code expired; built test/golden/goldens/send_to_tv_expired_simple_dark.png
- **AS25** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:13` — A Add Config · Desktop · simple — Send to TV · Send to TV · the TV did not answer; built test/golden/goldens/send_to_tv_unreached_simple_dark.png
- **AS23** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:11` — A Add Config · Desktop · simple — Send to TV · Send to TV · a config chosen, sending; built test/golden/goldens/send_to_tv_sending_simple_dark.png
- **AS24** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:12` — A Add Config · Desktop · simple — Send to TV · Send to TV · sent; built test/golden/goldens/send_to_tv_sent_simple_dark.png
- **AP16** `design/cross-platform/screens/A-desktop-send-to-tv.jsx:16` — A Add Config · Desktop · advanced — Send to TV · Send to TV · what to send; built test/golden/goldens/send_to_tv_choose_advanced_dark.png
- **AM24** `design/cross-platform/screens/A-phone-send-to-tv.jsx:11` — A Add Config · Mobile — Send to TV · Send to TV · address and code, a «Scan QR code» link; built test/golden/goldens/send_to_tv_am24_mobile_dark.png
- **AM34** `design/cross-platform/screens/A-phone-send-to-tv.jsx:13` — A Add Config · Mobile — Send to TV · «Scan QR code» from the form · ← back to the fields, the camera denied; built test/golden/goldens/qr_scanner_am34_mobile_dark.png
- **AM25** `design/cross-platform/screens/A-phone-send-to-tv.jsx:14` — A Add Config · Mobile — Send to TV · Send to TV · what to send; built test/golden/goldens/send_to_tv_choose_mobile_dark.png
- **AM31** `design/cross-platform/screens/A-phone-send-to-tv.jsx:15` — A Add Config · Mobile — Send to TV · Send to TV · a TV with no name; built test/golden/goldens/send_to_tv_am31_mobile_dark.png
- **AM26** `design/cross-platform/screens/A-phone-send-to-tv.jsx:16` — A Add Config · Mobile — Send to TV · Send to TV · sent; built test/golden/goldens/send_to_tv_sent_mobile_dark.png
- **AM29** `design/cross-platform/screens/A-phone-send-to-tv.jsx:20` — A Add Config · Mobile — Send to TV · Send to TV · a wrong code typed; approved 2026-11-18 B-0473
- **AM8** `design/cross-platform/screens/A-phone-scanner.jsx:11` — A Add Config · Mobile — QR · QR · the camera is reading; built test/golden/goldens/qr_scanner_am8_mobile_dark.png
- **AM32** `design/cross-platform/screens/A-phone-scanner.jsx:12` — A Add Config · Mobile — QR · QR · not a Glitch code; built test/golden/goldens/qr_scanner_am32_mobile_dark.png
- **AM33** `design/cross-platform/screens/A-phone-send-to-tv.jsx:17` — A Add Config · Mobile — QR · QR · a TV code, the link is opening; built test/golden/goldens/qr_scanner_am33_mobile_dark.png
- **AM27** `design/cross-platform/screens/A-phone-send-to-tv.jsx:18` — A Add Config · Mobile — QR · QR · the TV’s code expired; built test/golden/goldens/qr_scanner_am27_mobile_dark.png
- **AM28** `design/cross-platform/screens/A-phone-send-to-tv.jsx:19` — A Add Config · Mobile — QR · QR · the TV did not answer; built test/golden/goldens/qr_scanner_am28_mobile_dark.png
- **AM9** `design/cross-platform/screens/A-phone-scanner.jsx:13` — A Add Config · Mobile — QR · QR · no access to the camera; built test/golden/goldens/qr_scanner_am9_mobile_dark.png
- **AM19** `design/cross-platform/screens/A-phone-scanner.jsx:14` — A Add Config · Mobile — QR · QR · the camera is unavailable; built test/golden/goldens/qr_scanner_am19_mobile_dark.png
- **AM10** `design/cross-platform/screens/A-phone-links-details.jsx:35` — A Add Config · Mobile — links and details · A link from outside · a subscription; built test/golden/goldens/add_stepper_am10_dark.png
- **AM16** `design/cross-platform/screens/A-phone-links-details.jsx:41` — A Add Config · Mobile — links and details · A link from outside · one server; built test/golden/goldens/add_stepper_am16_dark.png
- **AM36** `design/cross-platform/screens/A-phone-links-details.jsx:42` — A Add Config · Mobile — links and details · A link from outside · a server whose certificate is not checked; built test/golden/goldens/add_stepper_am36_dark.png
- **AM20** `design/cross-platform/screens/A-phone-links-details.jsx:40` — A Add Config · Mobile — links and details · A link from outside · a subscription over http; built test/golden/goldens/add_stepper_am20_dark.png
- **AM17** `design/cross-platform/screens/A-phone-links-details.jsx:43` — A Add Config · Mobile — links and details · A link from outside · step 3, the address hidden; built test/golden/goldens/add_stepper_am17_dark.png
- **AM11** `design/cross-platform/screens/A-phone-links-details.jsx:36` — A Add Config · Mobile — links and details · A Routing link · the group’s name; built test/golden/goldens/routing_import_filled_mobile_dark.png
- **AM12** `design/cross-platform/screens/A-phone-links-details.jsx:37` — A Add Config · Mobile — links and details · Step 4 · the subscription’s details; unmarked
- **AM13** `design/cross-platform/screens/A-phone-links-details.jsx:38` — A Add Config · Mobile — links and details · The provider’s menu · Details; built test/golden/goldens/server_favourites_providers_menu_mobile_dark.png
- **AM14** `design/cross-platform/screens/A-phone-links-details.jsx:39` — A Add Config · Mobile — links and details · Details from the menu · choosing a TLS fingerprint; built test/golden/goldens/subscription_details_mobile_dark.png
- **AM37** `design/cross-platform/screens/A-no-servers.jsx:31` — A Add Config · Mobile — no servers came · No internet — Try again; the servers will also load by themselves when the network is back; Later closes, the subscription is on Home (SM79); built test/golden/goldens/add_stepper_am37_dark.png
- **AM38** `design/cross-platform/screens/A-no-servers.jsx:32` — A Add Config · Mobile — no servers came · The provider's address does not open on this network — the host and why under it, muted; built test/golden/goldens/add_stepper_am38_dark.png
- **AM39** `design/cross-platform/screens/A-no-servers.jsx:33` — A Add Config · Mobile — no servers came · Too many devices, the provider's words in the line's place — Account opens its page, and the app tries again when the person comes back; built test/golden/goldens/add_stepper_am39_dark.png
- **AM40** `design/cross-platform/screens/A-no-servers.jsx:34` — A Add Config · Mobile — no servers came · The link refused for good — Paste link takes the place of Paste over it; the subscription stays the same one, with a new address; built test/golden/goldens/add_stepper_am40_dark.png
- **AM41** `design/cross-platform/screens/A-no-servers.jsx:35` — A Add Config · Mobile — no servers came · Servers came, none the app can read — Support; built test/golden/goldens/add_stepper_am41_dark.png
- **AM42** `design/cross-platform/screens/A-no-servers.jsx:36` — A Add Config · Mobile — no servers came · A link for Happ — whose it is and what to ask the provider for, on as many lines as it needs; built test/golden/goldens/add_stepper_am42_dark.png
- **AM43** `design/cross-platform/screens/A-no-servers.jsx:37` — A Add Config · Mobile — no servers came · Two subscription links in the text — keep one; built test/golden/goldens/add_stepper_am43_dark.png
- **AM44** `design/cross-platform/screens/A-no-servers.jsx:39` — A Add Config · Mobile — no servers came, small phone, large text · Text size 2.0, German — the sheet opens on what happened, the field a scroll up; the technical reason goes, the two buttons stand one over the other; built test/golden/goldens/add_stepper_am44_dark.png
- **AS28** `design/cross-platform/screens/A-no-servers.jsx:52` — A Add Config · Desktop · simple — no servers came · The address does not open — the words stand right under the link, not at the drawer's far end; built test/golden/goldens/add_stepper_as28_dark.png
- **AS30** `design/cross-platform/screens/A-no-servers.jsx:53` — A Add Config · Desktop · simple — no servers came · Too many devices, the provider's words — Account; built test/golden/goldens/add_stepper_as30_dark.png
- **AS33** `design/cross-platform/screens/A-no-servers.jsx:54` — A Add Config · Desktop · simple — no servers came · The service did not let it through — Try again asks anew; built test/golden/goldens/add_stepper_as33_dark.png
- **AS34** `design/cross-platform/screens/A-no-servers.jsx:55` — A Add Config · Desktop · simple — no servers came · The download was cut — Try again asks anew; built test/golden/goldens/add_stepper_as34_dark.png
- **AS35** `design/cross-platform/screens/A-no-servers.jsx:56` — A Add Config · Desktop · simple — no servers came · The download cannot be let through (the local network, a core without passes): Kill switch opens its row in Settings, and the next Add holds the link; built test/golden/goldens/add_stepper_as35_dark.png
- **AS36** `design/cross-platform/screens/A-no-servers.jsx:57` — A Add Config · Desktop · simple — no servers came · The service does not start — Try again goes on with what was allowed; built test/golden/goldens/add_stepper_as36_dark.png
- **AP17** `design/cross-platform/screens/A-no-servers.jsx:58` — A Add Config · Desktop · advanced — no servers came · Advanced: the same drawer over the table; built test/golden/goldens/add_stepper_ap17_dark.png
- **TV189** `design/cross-platform/screens/A-no-servers.jsx:60` — A Add Config · Android TV — no servers came · The address does not open. D-pad: focus on Try again (OK — step 3); ← Later (OK — Home, TV191); ↑ or Back — Home, the subscription kept, no question; built test/golden/goldens/tv_add_tv189_dark.png
- **TV190** `design/cross-platform/screens/A-no-servers.jsx:61` — A Add Config · Android TV — no servers came · Too many devices: no browser on a TV, so the support address is text and the step is Try again. D-pad: as TV189; built test/golden/goldens/tv_add_tv190_dark.png
- **AM45** `design/cross-platform/screens/A-incoming-link.jsx:52` — A Add Config · Mobile — incoming link · A partly entered rule stays in its sheet; unmarked
- **AM46** `design/cross-platform/screens/A-incoming-link.jsx:57` — A Add Config · Mobile — incoming link · Diagnostics keeps running until Open; unmarked
- **AM47** `design/cross-platform/screens/A-incoming-link.jsx:58` — A Add Config · Mobile — incoming link · Diagnostics finished, report still to save; unmarked
- **AM48** `design/cross-platform/screens/A-incoming-link.jsx:59` — A Add Config · Mobile — incoming link · A different subscription awaits Add; unmarked
- **AM49** `design/cross-platform/screens/A-incoming-link.jsx:64` — A Add Config · Mobile — incoming link · Send to TV is connected; unmarked
- **AM50** `design/cross-platform/screens/A-incoming-link.jsx:69` — A Add Config · Mobile — incoming link · A question alone — no input to lose; unmarked
- **AP18** `design/cross-platform/screens/A-incoming-link.jsx:74` — A Add Config · Desktop · advanced — incoming link · A partly entered rule stays in its drawer; unmarked
- **AP19** `design/cross-platform/screens/A-incoming-link.jsx:79` — A Add Config · Desktop · advanced — incoming link · Diagnostics keeps running until Open; unmarked
- **TV209** `design/cross-platform/screens/A-incoming-link.jsx:80` — A Add Config · Android TV — incoming link · A received config awaits Add. OK gives it up and opens the new link.; unmarked
- **TV210** `design/cross-platform/screens/A-incoming-link.jsx:81` — A Add Config · Android TV — incoming link · A subscription awaits Add. OK replaces it with the latest link.; unmarked
- **AS37** `design/cross-platform/screens/S-bypass-kill-switch.jsx:36` — A Add Config · Desktop · simple — Add, round the kill switch · Add pressed — the question over the drawer, which keeps the link; Add goes on to step 3 (AS5), Cancel back to step 2.2 (AS3); built test/golden/goldens/add_stepper_as37_dark.png
- **AS38** `design/cross-platform/screens/S-bypass-kill-switch.jsx:37` — A Add Config · Desktop · simple — Add, round the kill switch · An http link — without the VPN or encryption; built test/golden/goldens/add_stepper_as38_dark.png
- **SS1** `design/cross-platform/screens/S-desktop-servers.jsx:61` — S Server selection · Desktop · simple · Home, not connected; built test/golden/goldens/home_select_server_simple_dark.png
- **SS2** `design/cross-platform/screens/S-desktop-servers.jsx:62` — S Server selection · Desktop · simple · Home, connected; unmarked
- **SS19** `design/cross-platform/screens/S-desktop-servers.jsx:107` — S Server selection · Desktop · simple · Power Comet and Reduce motion, Home, not connected; built test/golden/goldens/reduce_motion_home_simple_disconnected_dark.png
- **SS20** `design/cross-platform/screens/S-desktop-servers.jsx:108` — S Server selection · Desktop · simple · Power Comet and Reduce motion, Home, connecting; built test/golden/goldens/reduce_motion_home_simple_connecting_dark.png
- **SS21** `design/cross-platform/screens/S-desktop-servers.jsx:109` — S Server selection · Desktop · simple · Power Comet and Reduce motion, Home, connected; built test/golden/goldens/reduce_motion_home_simple_connected_dark.png
- **SS22** `design/cross-platform/screens/S-desktop-servers.jsx:110` — S Server selection · Desktop · simple · Power Comet and Reduce motion, Home, error; built test/golden/goldens/reduce_motion_home_simple_error_dark.png
- **SS23** `design/cross-platform/screens/S-desktop-servers.jsx:117` — S Server selection · Desktop · simple · Reduce motion, Home, not connected — the mascot stands still; built test/golden/goldens/still_mascot_home_simple_disconnected_dark.png
- **SS24** `design/cross-platform/screens/S-desktop-servers.jsx:118` — S Server selection · Desktop · simple · Reduce motion, Home, connecting — the mascot stands still; built test/golden/goldens/still_mascot_home_simple_connecting_dark.png
- **SS25** `design/cross-platform/screens/S-desktop-servers.jsx:119` — S Server selection · Desktop · simple · Reduce motion, Home, connected — the mascot stands still; built test/golden/goldens/still_mascot_home_simple_connected_dark.png
- **SS26** `design/cross-platform/screens/S-desktop-servers.jsx:120` — S Server selection · Desktop · simple · Reduce motion, Home, error — the mascot stands still; built test/golden/goldens/still_mascot_home_simple_error_dark.png
- **SS27** `design/cross-platform/screens/S-desktop-servers.jsx:129` — S Server selection · Desktop · simple · Reconnecting, Home — mascot: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_mascot_dark.png
- **SS28** `design/cross-platform/screens/S-desktop-servers.jsx:130` — S Server selection · Desktop · simple · Reconnecting, Home — mascot still (Reduce motion): connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_still_mascot_dark.png
- **SS29** `design/cross-platform/screens/S-desktop-servers.jsx:131` — S Server selection · Desktop · simple · Reconnecting, Home — Power Comet: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_power_comet_dark.png
- **SS30** `design/cross-platform/screens/S-desktop-servers.jsx:132` — S Server selection · Desktop · simple · Reconnecting, Home — Power Comet and Reduce motion: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_simple_still_power_comet_dark.png
- **SS69** `design/cross-platform/screens/S-causes.jsx:51` — S Server selection · Desktop · simple · Windows, tunnel gone and Kill switch off. The loader keeps running. A muted status hides the risk to traffic and a red error invites a retry already in progress. The warning fits on one line even in Russian. If space runs short, wrap after the comma.; built test/golden/goldens/link_lost_home_ss69_dark.png
- **SS31** `design/cross-platform/screens/S-desktop-servers.jsx:139` — S Server selection · Desktop · simple · Connecting, pointer on Connect — mascot: F4 hover over the loader, the frame cycles; a press stops the attempt; approved 2026-12-03 B-0610
- **SS32** `design/cross-platform/screens/S-desktop-servers.jsx:140` — S Server selection · Desktop · simple · Connecting, pointer on Connect — Power Comet: the track lightens under the running comet; a press stops the attempt; approved 2026-12-03 B-0610
- **SS3** `design/cross-platform/screens/S-desktop-servers.jsx:63` — S Server selection · Desktop · simple · Provider choice; built test/golden/goldens/server_selection_providers_simple_dark.png
- **SS4** `design/cross-platform/screens/S-desktop-servers.jsx:64` — S Server selection · Desktop · simple · Server choice; built test/golden/goldens/server_selection_servers_simple_dark.png
- **SS5** `design/cross-platform/screens/S-desktop-servers.jsx:65` — S Server selection · Desktop · simple · Share an own server; built test/golden/goldens/share_server_simple_dark.png
- **SS7** `design/cross-platform/screens/S-desktop-servers.jsx:67` — S Server selection · Desktop · simple · Home, Proxy mode; built test/golden/goldens/proxy_session_ss7_dark.png
- **SS8** `design/cross-platform/screens/S-desktop-servers.jsx:69` — S Server selection · Desktop · simple · Home, Proxy mode, address open; built test/golden/goldens/proxy_session_ss8_dark.png
- **SS9** `design/cross-platform/screens/S-desktop-servers.jsx:70` — S Server selection · Desktop · simple · Favourites; built test/golden/goldens/server_favourites_list_simple_dark.png
- **SS10** `design/cross-platform/screens/S-desktop-servers.jsx:71` — S Server selection · Desktop · simple · Server options; unmarked
- **SS11** `design/cross-platform/screens/S-desktop-servers.jsx:72` — S Server selection · Desktop · simple · Ping of one server; unmarked
- **SS12** `design/cross-platform/screens/S-desktop-servers.jsx:73` — S Server selection · Desktop · simple · The last star removed; built test/golden/goldens/server_favourites_unstarred_simple_dark.png
- **SS13** `design/cross-platform/screens/S-desktop-servers.jsx:74` — S Server selection · Desktop · simple · After leaving Favourites; built test/golden/goldens/server_favourites_empty_simple_dark.png
- **SS14** `design/cross-platform/screens/S-desktop-servers.jsx:75` — S Server selection · Desktop · simple · Favourites' Auto; built test/golden/goldens/server_favourites_providers_auto_simple_dark.png
- **SS15** `design/cross-platform/screens/S-desktop-servers.jsx:76` — S Server selection · Desktop · simple · A server from Favourites; built test/golden/goldens/server_favourites_providers_picked_simple_dark.png
- **SS16** `design/cross-platform/screens/S-desktop-servers.jsx:77` — S Server selection · Desktop · simple · An own server's options: Send to TV after Share; built test/golden/goldens/server_favourites_options_simple_dark.png
- **SS17** `design/cross-platform/screens/S-desktop-send-to-tv.jsx:10` — S Server selection · Desktop · simple · Send to TV from a subscription's options: the subscription chosen, Address and Code; built test/golden/goldens/send_to_tv_from_options_ss17_simple_dark.png
- **SS18** `design/cross-platform/screens/S-desktop-send-to-tv.jsx:11` — S Server selection · Desktop · simple · Send to TV from the options: To <TV>, Send active; built test/golden/goldens/send_to_tv_from_options_ss18_simple_dark.png
- **SS33** `design/cross-platform/screens/S-desktop-edit-config.jsx:14` — S Server selection · Desktop · simple · Edit config from an own server's options: K7's editor in the drawer with ←, the Endpoint typed over, Save on; approved 2026-12-09 B-0691
- **SS34** `design/cross-platform/screens/S-desktop-edit-config.jsx:15` — S Server selection · Desktop · simple · Edit config: a bare address saved — unsupported format under the field; approved 2026-12-09 B-0691
- **SS36** `design/cross-platform/screens/S-desktop-servers.jsx:149` — S Server selection · Desktop · simple · Home, not connected, the kill switch holds: «Internet blocked by kill switch» in the empty name line; built test/golden/goldens/home_kill_switch_held_simple_dark.png
- **SS37** `design/cross-platform/screens/S-desktop-servers.jsx:150` — S Server selection · Desktop · simple · Home, error, the kill switch holds: the line under the server; built test/golden/goldens/home_kill_switch_error_simple_dark.png
- **SS39** `design/cross-platform/screens/S-proxy.jsx:6` — S Server selection · Desktop · simple · Home, Proxy mode, not connected: «Proxy not running»; built test/golden/goldens/proxy_session_ss39_dark.png
- **SS40** `design/cross-platform/screens/S-proxy.jsx:14` — S Server selection · Desktop · simple · Home, Proxy mode, Connect refused: the port in use — the error and its toast; built test/golden/goldens/proxy_session_ss40_dark.png
- **SS41** `design/cross-platform/screens/S-proxy.jsx:16` — S Server selection · Desktop · simple · Home, Proxy mode, Connect refused: the kill switch blocks the proxy — not running, the kill switch’s line and the toast; built test/golden/goldens/proxy_session_ss41_dark.png
- **SS42** `design/cross-platform/screens/S-proxy.jsx:17` — S Server selection · Desktop · simple · Home, System proxy mode, Connect refused by Windows — not running and the toast; built test/golden/goldens/proxy_session_ss42_dark.png
- **SS43** `design/cross-platform/screens/S-switch.jsx:32` — S Server selection · Desktop · simple · The visor shows the loader while the tunnel stays up. A press disconnects.; approved 2026-12-17 #840
- **SS48** `design/cross-platform/screens/S-switch.jsx:33` — S Server selection · Desktop · simple · Connected to the selected server. The timer starts over in the bar below.; proposal #840
- **SS45** `design/cross-platform/screens/S-switch.jsx:34` — S Server selection · Desktop · simple · The previous server is active again. The toast confirms its name.; proposal #840
- **SS46** `design/cross-platform/screens/S-switch.jsx:47` — S Server selection · Desktop · simple · Power Comet: the contour and the sign stay green, the comet of connecting runs on the contour in green, «Switching» under it; proposal #840
- **SS47** `design/cross-platform/screens/S-switch.jsx:52` — S Server selection · Desktop · simple · Power Comet and Reduce motion: the closed green contour stands, «Switching» under it; proposal #840
- **SS49** `design/cross-platform/screens/S-geo-files.jsx:78` — S Server selection · Desktop · simple · Geo files coming, not connected: «Geo files Downloading…» in the date's place; built test/golden/goldens/provider_geo_files_ss49_dark.png
- **SS50** `design/cross-platform/screens/S-geo-files.jsx:79` — S Server selection · Desktop · simple · Geo files did not come, connected: «Not downloaded yet» and Refresh; built test/golden/goldens/provider_geo_files_ss50_dark.png
- **SS55** `design/cross-platform/screens/S-geo-files.jsx:80` — S Server selection · Desktop · simple · Geo files are there and taken up: the date is back, nothing is said; approved 2026-12-23 #1012
- **SS56** `design/cross-platform/screens/S-geo-files.jsx:98` — S Server selection · Desktop · simple · Geo files coming, Auto with one provider, not connected: the bar already names the provider, whose servers are the whole pool, and says it there; built test/golden/goldens/provider_geo_files_ss56_dark.png
- **SP1** `design/cross-platform/screens/S-desktop-servers.jsx:79` — S Server selection · Desktop · advanced · Home, not connected; built test/golden/goldens/advanced_home_favourites_dark.png
- **SP2** `design/cross-platform/screens/S-desktop-servers.jsx:80` — S Server selection · Desktop · advanced · Home, connected; built test/golden/goldens/advanced_home_connected_dark.png
- **SP32** `design/cross-platform/screens/S-desktop-servers.jsx:82` — S Server selection · Desktop · advanced · Home, connected, an IPv6 address written out in full: two lines, never cut; built test/golden/goldens/proxy_session_sp32_dark.png
- **SP34** `design/cross-platform/screens/S-desktop-servers.jsx:84` — S Server selection · Desktop · advanced · Home, connected to a server whose certificate is not checked: K8’s mark in the details, none in the table; built test/golden/goldens/advanced_home_unverified_dark.png
- **SP14** `design/cross-platform/screens/S-desktop-servers.jsx:111` — S Server selection · Desktop · advanced · Power Comet and Reduce motion, Home, not connected; built test/golden/goldens/reduce_motion_home_advanced_disconnected_dark.png
- **SP15** `design/cross-platform/screens/S-desktop-servers.jsx:112` — S Server selection · Desktop · advanced · Power Comet and Reduce motion, Home, connecting; built test/golden/goldens/reduce_motion_home_advanced_connecting_dark.png
- **SP16** `design/cross-platform/screens/S-desktop-servers.jsx:113` — S Server selection · Desktop · advanced · Power Comet and Reduce motion, Home, connected; built test/golden/goldens/reduce_motion_home_advanced_connected_dark.png
- **SP17** `design/cross-platform/screens/S-desktop-servers.jsx:114` — S Server selection · Desktop · advanced · Power Comet and Reduce motion, Home, error; built test/golden/goldens/reduce_motion_home_advanced_error_dark.png
- **SP18** `design/cross-platform/screens/S-desktop-servers.jsx:121` — S Server selection · Desktop · advanced · Reduce motion, Home, not connected — the mascot stands still; built test/golden/goldens/still_mascot_home_advanced_disconnected_dark.png
- **SP19** `design/cross-platform/screens/S-desktop-servers.jsx:122` — S Server selection · Desktop · advanced · Reduce motion, Home, connecting — the mascot stands still; built test/golden/goldens/still_mascot_home_advanced_connecting_dark.png
- **SP20** `design/cross-platform/screens/S-desktop-servers.jsx:123` — S Server selection · Desktop · advanced · Reduce motion, Home, connected — the mascot stands still; built test/golden/goldens/still_mascot_home_advanced_connected_dark.png
- **SP21** `design/cross-platform/screens/S-desktop-servers.jsx:124` — S Server selection · Desktop · advanced · Reduce motion, Home, error — the mascot stands still; built test/golden/goldens/still_mascot_home_advanced_error_dark.png
- **SP22** `design/cross-platform/screens/S-desktop-servers.jsx:133` — S Server selection · Desktop · advanced · Reconnecting, Home — mascot: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_mascot_dark.png
- **SP23** `design/cross-platform/screens/S-desktop-servers.jsx:134` — S Server selection · Desktop · advanced · Reconnecting, Home — mascot still (Reduce motion): connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_still_mascot_dark.png
- **SP24** `design/cross-platform/screens/S-desktop-servers.jsx:135` — S Server selection · Desktop · advanced · Reconnecting, Home — Power Comet: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_power_comet_dark.png
- **SP25** `design/cross-platform/screens/S-desktop-servers.jsx:136` — S Server selection · Desktop · advanced · Reconnecting, Home — Power Comet and Reduce motion: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_advanced_still_power_comet_dark.png
- **SP42** `design/cross-platform/screens/S-causes.jsx:52` — S Server selection · Desktop · advanced · Windows, tunnel gone and Kill switch off. The loader keeps running. A muted status hides the risk to traffic and a red error invites a retry already in progress. The warning fits on one line even in Russian. If space runs short, wrap after the comma.; built test/golden/goldens/link_lost_home_sp42_dark.png
- **SP3** `design/cross-platform/screens/S-desktop-servers.jsx:85` — S Server selection · Desktop · advanced · Share an own server; built test/golden/goldens/share_server_advanced_dark.png
- **SP5** `design/cross-platform/screens/S-desktop-servers.jsx:87` — S Server selection · Desktop · advanced · Mode chip; built test/golden/goldens/proxy_session_sp5_dark.png
- **SP6** `design/cross-platform/screens/S-desktop-servers.jsx:88` — S Server selection · Desktop · advanced · Mode chip, menu; built test/golden/goldens/proxy_session_sp6_dark.png
- **SP7** `design/cross-platform/screens/S-desktop-servers.jsx:89` — S Server selection · Desktop · advanced · Server options; built test/golden/goldens/advanced_home_options_dark.png
- **SP8** `design/cross-platform/screens/S-desktop-servers.jsx:90` — S Server selection · Desktop · advanced · Ping of one server; built test/golden/goldens/advanced_home_pinging_dark.png
- **SP9** `design/cross-platform/screens/S-desktop-servers.jsx:91` — S Server selection · Desktop · advanced · The last star removed; unmarked
- **SP10** `design/cross-platform/screens/S-desktop-servers.jsx:92` — S Server selection · Desktop · advanced · After leaving Favourites; built test/golden/goldens/advanced_home_empty_dark.png
- **SP11** `design/cross-platform/screens/S-desktop-servers.jsx:93` — S Server selection · Desktop · advanced · Favourites' Auto; unmarked
- **SP12** `design/cross-platform/screens/S-desktop-servers.jsx:94` — S Server selection · Desktop · advanced · A server from Favourites; built test/golden/goldens/advanced_home_favourites_picked_dark.png
- **SP13** `design/cross-platform/screens/S-desktop-servers.jsx:96` — S Server selection · Desktop · advanced · An own server's options: Send to TV after Share; built test/golden/goldens/advanced_home_options_own_dark.png
- **SP26** `design/cross-platform/screens/S-desktop-edit-config.jsx:16` — S Server selection · Desktop · advanced · Edit config from an own server's ⋮ in the table: K7's editor in a drawer of its own, Save on; approved 2026-12-09 B-0691
- **SP28** `design/cross-platform/screens/S-desktop-servers.jsx:151` — S Server selection · Desktop · advanced · Home, not connected, the kill switch holds: the line 16 after the state in the details; built test/golden/goldens/home_kill_switch_held_advanced_dark.png
- **SP29** `design/cross-platform/screens/S-proxy.jsx:7` — S Server selection · Desktop · advanced · Home, Proxy mode, not connected: «Proxy not running» in the details, the mode chip with no address; built test/golden/goldens/proxy_session_sp29_dark.png
- **SP31** `design/cross-platform/screens/S-proxy.jsx:10` — S Server selection · Desktop · advanced · Home, System proxy mode, connected: the session's facts whole, the address beside the mode chip; built test/golden/goldens/proxy_session_sp31_dark.png
- **SP33** `design/cross-platform/screens/S-proxy.jsx:11` — S Server selection · Desktop · advanced · Home, System proxy mode, not connected, the kill switch holds: its line wraps under the state, and the values are whole; built test/golden/goldens/proxy_session_sp33_dark.png
- **SP30** `design/cross-platform/screens/S-switch.jsx:53` — S Server selection · Desktop · advanced · The selected row and «Switching to Drexel» in the details identify the requested server.; approved 2026-12-17 #840
- **SP35** `design/cross-platform/screens/S-geo-files.jsx:81` — S Server selection · Desktop · advanced · Geo files coming, the table: in the group's header, in the count's place; built test/golden/goldens/provider_geo_files_sp35_dark.png
- **SP36** `design/cross-platform/screens/S-geo-files.jsx:82` — S Server selection · Desktop · advanced · Geo files did not come, the table: «Not downloaded yet» in the header, whose Refresh fetches them again; built test/golden/goldens/provider_geo_files_sp36_dark.png
- **SM9** `design/cross-platform/screens/S-phone-servers.jsx:74` — S Server selection · Mobile · Home, launch; unmarked
- **SM1** `design/cross-platform/screens/S-phone-servers.jsx:65` — S Server selection · Mobile · Home, not connected; built test/golden/goldens/home_select_server_mobile_dark.png
- **SM2** `design/cross-platform/screens/S-phone-servers.jsx:68` — S Server selection · Mobile · Home, connected; built test/golden/goldens/home_select_server_mobile_connected_subscription_dark.png
- **SM27** `design/cross-platform/screens/S-phone-servers.jsx:95` — S Server selection · Mobile · Power Comet and Reduce motion, Home, not connected; built test/golden/goldens/reduce_motion_home_mobile_disconnected_dark.png
- **SM28** `design/cross-platform/screens/S-phone-servers.jsx:96` — S Server selection · Mobile · Power Comet and Reduce motion, Home, connecting; built test/golden/goldens/reduce_motion_home_mobile_connecting_dark.png
- **SM29** `design/cross-platform/screens/S-phone-servers.jsx:97` — S Server selection · Mobile · Power Comet and Reduce motion, Home, connected; built test/golden/goldens/reduce_motion_home_mobile_connected_dark.png
- **SM30** `design/cross-platform/screens/S-phone-servers.jsx:98` — S Server selection · Mobile · Power Comet and Reduce motion, Home, error; built test/golden/goldens/reduce_motion_home_mobile_error_dark.png
- **SM31** `design/cross-platform/screens/S-phone-servers.jsx:100` — S Server selection · Mobile · Reduce motion, Home, not connected — the mascot stands still; built test/golden/goldens/still_mascot_home_mobile_disconnected_dark.png
- **SM32** `design/cross-platform/screens/S-phone-servers.jsx:101` — S Server selection · Mobile · Reduce motion, Home, connecting — the mascot stands still; built test/golden/goldens/still_mascot_home_mobile_connecting_dark.png
- **SM33** `design/cross-platform/screens/S-phone-servers.jsx:102` — S Server selection · Mobile · Reduce motion, Home, connected — the mascot stands still; built test/golden/goldens/still_mascot_home_mobile_connected_dark.png
- **SM34** `design/cross-platform/screens/S-phone-servers.jsx:103` — S Server selection · Mobile · Reduce motion, Home, error — the mascot stands still; built test/golden/goldens/still_mascot_home_mobile_error_dark.png
- **SM35** `design/cross-platform/screens/S-phone-servers.jsx:107` — S Server selection · Mobile · Reconnecting, Home — mascot: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_mascot_dark.png
- **SM36** `design/cross-platform/screens/S-phone-servers.jsx:112` — S Server selection · Mobile · Reconnecting, Home — mascot still (Reduce motion): connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_still_mascot_dark.png
- **SM37** `design/cross-platform/screens/S-phone-servers.jsx:113` — S Server selection · Mobile · Reconnecting, Home — Power Comet: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_power_comet_dark.png
- **SM38** `design/cross-platform/screens/S-phone-servers.jsx:114` — S Server selection · Mobile · Reconnecting, Home — Power Comet and Reduce motion: connecting's look, K9 «Reconnecting»; built test/golden/goldens/link_lost_home_mobile_still_power_comet_dark.png
- **SM45** `design/cross-platform/screens/S-phone-servers.jsx:110` — S Server selection · Mobile · Connecting, finger on Connect — mascot: F4 hover over the loader, the frame cycles; a press stops the attempt; approved 2026-12-03 B-0610
- **SM46** `design/cross-platform/screens/S-phone-servers.jsx:111` — S Server selection · Mobile · Connecting, finger on Connect — Power Comet: the track lightens under the running comet; a press stops the attempt; approved 2026-12-03 B-0610
- **SM39** `design/cross-platform/screens/S-phone-servers.jsx:117` — S Server selection · Mobile · Power Comet in motion, Home — connecting, 300 ms: the lap starts at 12 o'clock, the tail grows out; built test/golden/goldens/power_comet_look_motion_sm39_dark.png
- **SM40** `design/cross-platform/screens/S-phone-servers.jsx:118` — S Server selection · Mobile · Power Comet in motion, Home — connecting, the lap runs: the head at 250°, the tail 120°; built test/golden/goldens/power_comet_look_motion_sm40_dark.png
- **SM41** `design/cross-platform/screens/S-phone-servers.jsx:119` — S Server selection · Mobile · Power Comet in motion, Home — Connected arrives at 250°: the comet runs on to 12 and speeds up, K9 is already Connected; built test/golden/goldens/power_comet_look_motion_sm41_dark.png
- **SM42** `design/cross-platform/screens/S-phone-servers.jsx:120` — S Server selection · Mobile · Power Comet in motion, Home — Connected, Impulse: the head at 12, the green contour and the sign come in over 100 ms, a ring of 2 px goes outward; built test/golden/goldens/power_comet_look_motion_sm42_dark.png
- **SM43** `design/cross-platform/screens/S-phone-servers.jsx:121` — S Server selection · Mobile · Power Comet in motion, Home — Error mid-lap: the comet fades where it stands, the broken contour comes in; built test/golden/goldens/power_comet_look_motion_sm43_dark.png
- **SM44** `design/cross-platform/screens/S-phone-servers.jsx:122` — S Server selection · Mobile · Power Comet in motion, Home — Disconnect mid-lap: the comet fades where it stands, the sign turns blue; built test/golden/goldens/power_comet_look_motion_sm44_dark.png
- **SM6** `design/cross-platform/screens/S-phone-servers.jsx:72` — S Server selection · Mobile · Home, own server, not connected; built test/golden/goldens/home_select_server_mobile_idle_own_dark.png
- **SM7** `design/cross-platform/screens/S-phone-servers.jsx:73` — S Server selection · Mobile · Home, own server, connected; built test/golden/goldens/home_select_server_mobile_connected_own_dark.png
- **SM3** `design/cross-platform/screens/S-phone-servers.jsx:69` — S Server selection · Mobile · Provider choice; built test/golden/goldens/server_selection_providers_mobile_dark.png
- **SM4** `design/cross-platform/screens/S-phone-servers.jsx:70` — S Server selection · Mobile · Server choice; built test/golden/goldens/server_selection_servers_mobile_dark.png
- **SM10** `design/cross-platform/screens/S-phone-servers.jsx:75` — S Server selection · Mobile · Own servers, Ping all running — pulse is the stop, its ring gauge at 2 of 5 measured (accessibility name «Stop ping, 2 of 5»), a tap ends the run; the three rows not measured yet keep the loader in their ping slot, the two measured show their new number, and the order holds; built test/golden/goldens/ping_all_running_sm10_dark.png
- **SM11** `design/cross-platform/screens/S-phone-servers.jsx:76` — S Server selection · Mobile · Own server, rename; unmarked
- **SM5** `design/cross-platform/screens/S-phone-servers.jsx:71` — S Server selection · Mobile · Share an own server; built test/golden/goldens/share_server_mobile_dark.png
- **SM12** `design/cross-platform/screens/S-phone-servers.jsx:77` — S Server selection · Mobile · Home, Proxy mode; built test/golden/goldens/proxy_session_sm12_dark.png
- **SM13** `design/cross-platform/screens/S-phone-servers.jsx:79` — S Server selection · Mobile · Home, Proxy mode, address open; built test/golden/goldens/proxy_session_sm13_dark.png
- **SM14** `design/cross-platform/screens/S-phone-servers.jsx:80` — S Server selection · Mobile · Favourites; built test/golden/goldens/server_favourites_list_mobile_dark.png
- **SM15** `design/cross-platform/screens/S-phone-servers.jsx:81` — S Server selection · Mobile · Server options; unmarked
- **SM16** `design/cross-platform/screens/S-phone-servers.jsx:82` — S Server selection · Mobile · Ping of one server; unmarked
- **SM17** `design/cross-platform/screens/S-phone-servers.jsx:83` — S Server selection · Mobile · The last star removed; built test/golden/goldens/server_favourites_unstarred_mobile_dark.png
- **SM18** `design/cross-platform/screens/S-phone-servers.jsx:84` — S Server selection · Mobile · After leaving Favourites; built test/golden/goldens/server_favourites_empty_mobile_dark.png
- **SM19** `design/cross-platform/screens/S-phone-servers.jsx:85` — S Server selection · Mobile · Home, Favourites' Auto; unmarked
- **SM20** `design/cross-platform/screens/S-phone-servers.jsx:86` — S Server selection · Mobile · Favourites, Auto selected; built test/golden/goldens/server_favourites_list_auto_mobile_dark.png
- **SM21** `design/cross-platform/screens/S-phone-servers.jsx:87` — S Server selection · Mobile · A server from Favourites, the provider choice; built test/golden/goldens/server_favourites_providers_picked_mobile_dark.png
- **SM22** `design/cross-platform/screens/S-phone-servers.jsx:91` — S Server selection · Mobile · A server from Favourites, favourites open; built test/golden/goldens/server_favourites_list_picked_mobile_dark.png
- **SM23** `design/cross-platform/screens/S-phone-servers.jsx:90` — S Server selection · Mobile · An own server's options: Rename, Share, Send to TV, Delete; built test/golden/goldens/server_favourites_options_mobile_dark.png
- **SM24** `design/cross-platform/screens/S-phone-send-to-tv.jsx:11` — S Server selection · Mobile · Send to TV from an own server's options: the server chosen, Address and Code; built test/golden/goldens/send_to_tv_from_options_sm24_mobile_dark.png
- **SM25** `design/cross-platform/screens/S-phone-send-to-tv.jsx:12` — S Server selection · Mobile · Send to TV from the options: To <TV>, Send active; built test/golden/goldens/send_to_tv_from_options_sm25_mobile_dark.png
- **SM26** `design/cross-platform/screens/S-phone-send-to-tv.jsx:13` — S Server selection · Mobile · Send to TV from a subscription's options: the subscription chosen, Address and Code; built test/golden/goldens/send_to_tv_from_options_sm26_mobile_dark.png
- **SM47** `design/cross-platform/screens/S-phone-edit-config.jsx:25` — S Server selection · Mobile · Edit config from an own server's options: K7's editor filled with its config in the sheet with ←, Save off; approved 2026-12-09 B-0691
- **SM48** `design/cross-platform/screens/S-phone-edit-config.jsx:26` — S Server selection · Mobile · Edit config: the Endpoint typed over, Save on; approved 2026-12-09 B-0691
- **SM49** `design/cross-platform/screens/S-phone-edit-config.jsx:27` — S Server selection · Mobile · Edit config: a bare address saved — unsupported format under the field; approved 2026-12-09 B-0691
- **SM50** `design/cross-platform/screens/S-phone-edit-config.jsx:28` — S Server selection · Mobile · Edit config: three links saved — 3 servers found, keep one; approved 2026-12-09 B-0691
- **SM51** `design/cross-platform/screens/S-phone-edit-config.jsx:29` — S Server selection · Mobile · Edit config: another own server's link saved — Already in My own servers; approved 2026-12-09 B-0691
- **SM53** `design/cross-platform/screens/S-phone-edit-config.jsx:30` — S Server selection · Mobile · Edit config closed with a change not saved: F13 «Discard changes?»; approved 2026-12-09 B-0691
- **SM54** `design/cross-platform/screens/S-phone-servers.jsx:67` — S Server selection · Mobile · Home, not connected after a session that saw Android’s lockdown: the line in the empty name line; approved 2026-12-09 B-0186
- **SM55** `design/cross-platform/screens/S-proxy.jsx:12` — S Server selection · Mobile · Home, Proxy mode, not connected: «Proxy not running»; built test/golden/goldens/proxy_session_sm55_dark.png
- **SM56** `design/cross-platform/screens/S-proxy.jsx:15` — S Server selection · Mobile · Home, Proxy mode, Connect refused: the port in use — the error and its toast; built test/golden/goldens/proxy_session_sm56_dark.png
- **SM57** `design/cross-platform/screens/S-switch.jsx:20` — S Server selection · Mobile · The status reads «Switching» and the green dog shows the loader. A tap disconnects.; approved 2026-12-17 #840
- **SM59** `design/cross-platform/screens/S-switch.jsx:21` — S Server selection · Mobile · The same with Reduce motion: the dog on one frame, the loader's bars at full height; approved 2026-12-17 #840
- **SM60** `design/cross-platform/screens/S-switch.jsx:26` — S Server selection · Mobile · The previous server is active again. The toast confirms its name.; proposal #840
- **SM61** `design/cross-platform/screens/S-switch.jsx:41` — S Server selection · Mobile · Power Comet: the contour and the sign stay green, the comet of connecting runs on the contour in green, «Switching» under it; proposal #840
- **SM62** `design/cross-platform/screens/S-switch.jsx:46` — S Server selection · Mobile · Power Comet and Reduce motion: the closed green contour stands, «Switching» under it; proposal #840
- **SM63** `design/cross-platform/screens/S-switch.jsx:31` — S Server selection · Mobile · The new session starts its own timer and traffic totals.; proposal #840
- **SM64** `design/cross-platform/screens/S-geo-files.jsx:73` — S Server selection · Mobile · Geo files coming, not connected: «Geo files Downloading…» in the date's place; built test/golden/goldens/provider_geo_files_sm64_dark.png
- **SM65** `design/cross-platform/screens/S-geo-files.jsx:74` — S Server selection · Mobile · Geo files coming, connected without the rules; built test/golden/goldens/provider_geo_files_sm65_dark.png
- **SM66** `design/cross-platform/screens/S-geo-files.jsx:75` — S Server selection · Mobile · Geo files did not come: «Not downloaded yet» and Refresh; built test/golden/goldens/provider_geo_files_sm66_dark.png
- **SM67** `design/cross-platform/screens/S-geo-files.jsx:76` — S Server selection · Mobile · Geo files coming, a provider with neither traffic nor a date: the note over the server's button, nothing moves; built test/golden/goldens/provider_geo_files_sm67_dark.png
- **SM73** `design/cross-platform/screens/S-geo-files.jsx:77` — S Server selection · Mobile · Geo files are there and taken up: the date is back, nothing is said; approved 2026-12-23 #1012
- **SM76** `design/cross-platform/screens/S-geo-files.jsx:95` — S Server selection · Mobile · Geo files coming, Auto with one provider, not connected: the note over the server's button, led by the provider's name; built test/golden/goldens/provider_geo_files_sm76_dark.png
- **SM74** `design/cross-platform/screens/S-geo-files.jsx:89` — S Server selection · Mobile 360, and large text · Geo files did not come, a phone of 360: the bar gives way, the figures stay; built test/golden/goldens/provider_geo_files_sm74_dark.png
- **SM75** `design/cross-platform/screens/S-geo-files.jsx:90` — S Server selection · Mobile 360, and large text · Geo files did not come, text size 2.0: the note on a line of its own under the traffic, its state with Refresh under the name; the mascot and its status scroll; built test/golden/goldens/provider_geo_files_sm75_dark.png
- **SM77** `design/cross-platform/screens/S-geo-files.jsx:96` — S Server selection · Mobile 360, and large text · Geo files did not come, Auto with one provider, a phone of 360: the note in German, the longest of the six languages, on one line with Refresh; built test/golden/goldens/provider_geo_files_sm77_dark.png
- **SM78** `design/cross-platform/screens/S-geo-files.jsx:97` — S Server selection · Mobile 360, and large text · Geo files did not come, Auto with one provider, text size 2.0: the note a line of the column, its state with Refresh under the name; the mascot and its status scroll; built test/golden/goldens/provider_geo_files_sm78_dark.png
- **SM79** `design/cross-platform/screens/S-no-servers.jsx:101` — S Server selection · Mobile — a subscription with no servers · No internet — why, and Update; the subscription stands in the select-server button's place, its last try and ⋮; built test/golden/goldens/no_servers_home_sm79_dark.png
- **SM80** `design/cross-platform/screens/S-no-servers.jsx:102` — S Server selection · Mobile — a subscription with no servers · The app tries by itself — the network is back, or the app is on the screen again; the same as a press on Update, and nothing moves; built test/golden/goldens/no_servers_home_sm80_dark.png
- **SM81** `design/cross-platform/screens/S-no-servers.jsx:103` — S Server selection · Mobile — a subscription with no servers · The servers are in: Home with a server to connect, and one toast; built test/golden/goldens/no_servers_home_sm81_dark.png
- **SM82** `design/cross-platform/screens/S-no-servers.jsx:109` — S Server selection · Mobile — a subscription with no servers · Too many devices — the provider's words, Account and Update; the mascot gives the room the words need; built test/golden/goldens/no_servers_home_sm82_dark.png
- **SM83** `design/cross-platform/screens/S-no-servers.jsx:110` — S Server selection · Mobile — a subscription with no servers · The subscription's ⋮ — Details and Delete; built test/golden/goldens/no_servers_home_sm83_dark.png
- **SM86** `design/cross-platform/screens/S-no-servers.jsx:117` — S Server selection · Mobile — a subscription with no servers · One of several providers: Home is as usual, and the provider opened in the choice says why in its list's place; built test/golden/goldens/no_servers_home_sm86_dark.png
- **SM85** `design/cross-platform/screens/S-no-servers.jsx:116` — S Server selection · Mobile — a subscription with no servers · The other answer — one card with the name, why, Delete and Update; not recommended; proposal
- **SM84** `design/cross-platform/screens/S-no-servers.jsx:111` — S Server selection · Mobile 320, large text — a subscription with no servers · Text size 2.0, German — the mascot leaves, the words and Update come first, the subscription under them on a scroll; built test/golden/goldens/no_servers_home_sm84_dark.png
- **SS57** `design/cross-platform/screens/S-no-servers.jsx:119` — S Server selection · Desktop · simple — a subscription with no servers · The provider's address does not open — the host and why under the title; built test/golden/goldens/no_servers_home_ss57_dark.png
- **SS59** `design/cross-platform/screens/S-no-servers.jsx:121` — S Server selection · Desktop · simple — a subscription with no servers · Too many devices — the provider's words, Account and Update; built test/golden/goldens/no_servers_home_ss59_dark.png
- **SP37** `design/cross-platform/screens/S-no-servers.jsx:123` — S Server selection · Desktop · advanced — a subscription with no servers · The table — the subscription's group with its last try, Refresh and ⋮, and why under it; built test/golden/goldens/no_servers_home_sp37_dark.png
- **SM92** `design/cross-platform/screens/S-causes.jsx:41` — S Server selection · Mobile — why there is no VPN · The link is lost and there is no network: nothing to press, the session reconnects by itself; built test/golden/goldens/home_cause_sm92_dark.png
- **SM93** `design/cross-platform/screens/S-causes.jsx:42` — S Server selection · Mobile — why there is no VPN · Error: the engine refuses the server's config. Change server opens the choice (SM3); built test/golden/goldens/home_cause_sm93_dark.png
- **SM94** `design/cross-platform/screens/S-causes.jsx:43` — S Server selection · Mobile — why there is no VPN · Error: the VPN permission was declined. No button: Retry asks again; built test/golden/goldens/home_cause_sm94_dark.png
- **SM96** `design/cross-platform/screens/S-causes.jsx:44` — S Server selection · Mobile — why there is no VPN · Deleting the provider in use: the question says what goes with it, one press does both; approved 2026-12-24 #1068
- **SM97** `design/cross-platform/screens/S-causes.jsx:45` — S Server selection · Mobile — why there is no VPN · The shade, no network — the ongoing notification in the words of Home; proposal
- **SM99** `design/cross-platform/screens/S-causes.jsx:46` — S Server selection · Mobile — why there is no VPN · The shade, a connect that failed with the app closed (the tile, a start with the phone) — the cause; a tap opens Home, a swipe takes it away; approved 2026-12-24 #1068
- **SM100** `design/cross-platform/screens/S-causes.jsx:47` — S Server selection · Mobile 360 — why there is no VPN · 360 wide, German: the mascot gives way, and nothing is cut; built test/golden/goldens/home_cause_sm100_dark.png
- **SM101** `design/cross-platform/screens/S-causes.jsx:48` — S Server selection · Mobile 360 — why there is no VPN · 360 wide, German, no network; built test/golden/goldens/home_cause_sm101_dark.png
- **SM102** `design/cross-platform/screens/S-causes.jsx:49` — S Server selection · Mobile 320, large text — why there is no VPN · 320 × 640, text size 2.0, German: the mascot goes down to 152 and scrolls up, so the cause and its button are in view; built test/golden/goldens/home_cause_sm102_dark.png
- **SS61** `design/cross-platform/screens/S-causes.jsx:56` — S Server selection · Desktop · simple — why there is no VPN · The link is lost, no network: the timer in the bar goes on in muted-fg; built test/golden/goldens/home_cause_ss61_dark.png
- **SS62** `design/cross-platform/screens/S-causes.jsx:57` — S Server selection · Desktop · simple — why there is no VPN · Error: the server is not supported; built test/golden/goldens/home_cause_ss62_dark.png
- **SS65** `design/cross-platform/screens/S-causes.jsx:58` — S Server selection · Desktop · simple — why there is no VPN · Deleting the provider in use; approved 2026-12-24 #1068
- **SS66** `design/cross-platform/screens/S-causes.jsx:59` — S Server selection · Desktop · simple — why there is no VPN · Error in a portable copy beside an installed Glitch: Open shows the installed one or starts it, and this one stays; built test/golden/goldens/home_cause_ss66_dark.png
- **SP40** `design/cross-platform/screens/S-causes.jsx:61` — S Server selection · Desktop · advanced — why there is no VPN · The link is lost, no network: the cause in the place of the session's values; built test/golden/goldens/home_cause_sp40_dark.png
- **SP41** `design/cross-platform/screens/S-causes.jsx:62` — S Server selection · Desktop · advanced — why there is no VPN · Error, the app cannot start the VPN and Kill switch holds; built test/golden/goldens/home_cause_sp41_dark.png
- **SP54** `design/cross-platform/screens/S-bypass-kill-switch.jsx:32` — S Server selection · Desktop · advanced — Update, round the kill switch · Update of one, the group's Refresh pressed — the question names it and the host. Cancel in focus; built test/golden/goldens/bypass_kill_switch_sp54_dark.png
- **SP55** `design/cross-platform/screens/S-bypass-kill-switch.jsx:33` — S Server selection · Desktop · advanced — Update, round the kill switch · Update all — one question for all of them; built test/golden/goldens/bypass_kill_switch_sp55_dark.png
- **SP56** `design/cross-platform/screens/S-no-servers.jsx:125` — S Server selection · Desktop · advanced — Update, round the kill switch · One of several with no servers — the reason and Update, which asks SP54's question; built test/golden/goldens/no_servers_home_sp56_dark.png
- **SS67** `design/cross-platform/screens/S-no-servers.jsx:120` — S Server selection · Desktop · simple — Update, round the kill switch · A subscription with no servers — the reason and Update, which asks; built test/golden/goldens/no_servers_home_ss67_dark.png
- **SM103** `design/cross-platform/screens/S-update-refused.jsx:29` — S Server selection · Mobile · refused update · The reply above Account and Support, Update and Ping all; approved 2026-12-28 #1348
- **SM104** `design/cross-platform/screens/S-update-refused.jsx:30` — S Server selection · Mobile · refused update · All 300 characters, with the renewal address wrapping inside the plate. Scroll the sheet for the rest of the servers.; approved 2026-12-28 #1348
- **SS68** `design/cross-platform/screens/S-update-refused.jsx:31` — S Server selection · Desktop · simple · refused update · The same 300 characters inside the server drawer; approved 2026-12-28 #1348
- **SP50** `design/cross-platform/screens/L-long-lists.jsx:59` — S Server selection · Desktop · advanced — a long table · StreamGuard VPN's servers scrolled: its header holds under the columns' names and folds, updates and pings from there. Back to top over the foot of the table; built test/golden/goldens/long_table_held_dark.png
- **SP52** `design/cross-platform/screens/L-long-lists.jsx:60` — S Server selection · Desktop · advanced — a long table · The next provider's header pushes the held one out; built test/golden/goldens/long_table_pushed_dark.png
- **SP53** `design/cross-platform/screens/L-long-lists.jsx:61` — S Server selection · Desktop · advanced — a long table · Folded from the held header: StreamGuard VPN stays on its line under the pointer, and PrivacyLink comes up under it; built test/golden/goldens/long_table_folded_dark.png
- **NS1** `design/cross-platform/screens/N-desktop-settings.jsx:91` — N Settings · Desktop · simple · General; unmarked
- **NS16** `design/cross-platform/screens/N-desktop-settings.jsx:40` — N Settings · Desktop · simple · Interface, Reduce motion on (Reduce motion, K40); built test/golden/goldens/settings_reduce_motion_simple_dark.png
- **NS17** `design/cross-platform/screens/N-desktop-settings.jsx:54` — N Settings · Desktop · simple · Interface per K43 — Advanced settings off in its own block, Home style thumbnails in place (Button selected, the pointer over Table) and Connect button (Glitch Dog), Interface scale is a select; built test/golden/goldens/settings_simple_dark.png
- **NS18** `design/cross-platform/screens/N-desktop-settings.jsx:68` — N Settings · Desktop · simple · Interface per K43 — Home style: List — no Connect button row; built test/golden/goldens/settings_list_simple_dark.png
- **NS21** `design/cross-platform/screens/N-desktop-settings.jsx:61` — N Settings · Desktop · simple · Interface per K43 — pressing the Interface scale select — four scales, 1 marked; the choice closes the list, the scale changes afterwards; built test/golden/goldens/settings_scale_select_simple_dark.png
- **NS22** `design/cross-platform/screens/N-desktop-settings.jsx:84` — N Settings · Desktop · simple · Window and tray (K49, flow W) — «Minimize to tray on close» on, «Launch at sign-in» and «Connect on launch» off, in their own block after the app’s look; the page scrolled to the last blocks, the pointer over the second; built test/golden/goldens/settings_windows_tray_simple_dark.png
- **NS8** `design/cross-platform/screens/N-desktop-settings.jsx:14` — N Settings · Desktop · simple · Language; built test/golden/goldens/settings_language_simple_dark.png
- **NS9** `design/cross-platform/screens/N-desktop-settings.jsx:24` — N Settings · Desktop · simple · Mode; unmarked
- **NS2** `design/cross-platform/screens/N-desktop-settings.jsx:98` — N Settings · Desktop · simple · Routing, Standard; unmarked
- **NS3** `design/cross-platform/screens/N-desktop-settings.jsx:139` — N Settings · Desktop · simple · Add rule, type; built test/golden/goldens/standard_routing_add_type_simple_dark.png
- **NS4** `design/cross-platform/screens/N-desktop-settings.jsx:146` — N Settings · Desktop · simple · Add rule, country; built test/golden/goldens/standard_routing_add_country_simple_dark.png
- **NS5** `design/cross-platform/screens/N-desktop-settings.jsx:153` — N Settings · Desktop · simple · Add rule, site; built test/golden/goldens/standard_routing_add_site_simple_dark.png
- **NS6** `design/cross-platform/screens/N-desktop-settings.jsx:160` — N Settings · Desktop · simple · Routing, Standard, DNS server; unmarked
- **NS7** `design/cross-platform/screens/N-desktop-settings.jsx:167` — N Settings · Desktop · simple · About; built test/golden/goldens/about_simple_dark.png
- **NS10** `design/cross-platform/screens/N-desktop-settings.jsx:371` — N Settings · Desktop · simple · Open-source licences; built test/golden/goldens/licences_list_simple_dark.png
- **NS11** `design/cross-platform/screens/N-desktop-settings.jsx:376` — N Settings · Desktop · simple · Open-source licences, Mihomo; built test/golden/goldens/licences_text_simple_dark.png
- **NS12** `design/cross-platform/screens/N-desktop-settings.jsx:386` — N Settings · Desktop · simple · Connection mode, Proxy; built test/golden/goldens/settings_mode_proxy_simple_dark.png
- **NS13** `design/cross-platform/screens/N-desktop-settings.jsx:393` — N Settings · Desktop · simple · Proxy panel; built test/golden/goldens/settings_proxy_drawer_simple_dark.png
- **NS31** `design/cross-platform/screens/N-desktop-settings.jsx:437` — N Settings · Desktop · simple · Proxy panel, the port in use — the field’s ring and the row’s second line in danger; built test/golden/goldens/settings_proxy_port_taken_simple_dark.png
- **NS36** `design/cross-platform/screens/N-desktop-settings.jsx:446` — N Settings · Desktop · simple · Proxy panel, the password left out what it cannot hold — the message line says what it takes; built test/golden/goldens/settings_proxy_characters_simple_dark.png
- **NS30** `design/cross-platform/screens/N-desktop-settings.jsx:422` — N Settings · Desktop · simple · Connection mode, Proxy with the kill switch on — «Kill switch blocks the proxy» as the mode row’s second line; built test/golden/goldens/settings_proxy_kill_switch_simple_dark.png
- **NS35** `design/cross-platform/screens/N-desktop-settings.jsx:400` — N Settings · Desktop · simple · Connection mode, System proxy — the same line under it; built test/golden/goldens/settings_mode_system_proxy_simple_dark.png
- **NS14** `design/cross-platform/screens/N-desktop-settings.jsx:456` — N Settings · Desktop · simple · Wi-Fi hotspot; built test/golden/goldens/hotspot_switch_on_simple_dark.png
- **NS15** `design/cross-platform/screens/N-desktop-settings.jsx:463` — N Settings · Desktop · simple · Wi-Fi hotspot unavailable; built test/golden/goldens/hotspot_switch_unavailable_noAdapter_simple_dark.png
- **NS24** `design/cross-platform/screens/N-desktop-settings.jsx:480` — N Settings · Desktop · simple · Kill switch — the connection block under the mode’s holds it alone, off, the pointer on the row; built test/golden/goldens/settings_windows_kill_switch_off_simple_dark.png
- **NS25** `design/cross-platform/screens/N-desktop-settings.jsx:487` — N Settings · Desktop · simple · Kill switch, the keep — turning it on, step 1 of 2: the neutral dialog over Connection, the step bars over the icon, Cancel and Turn on; built test/golden/goldens/settings_windows_kill_switch_on_dialog_simple_dark.png
- **NS28** `design/cross-platform/screens/N-desktop-settings.jsx:581` — N Settings · Desktop · simple · Kill switch, the keep — step 2 in the same dialog: the block on, «Keep kill switch on?» counting 15 s down, Turn off and Keep; built test/golden/goldens/settings_windows_kill_switch_keep_simple_dark.png
- **NS29** `design/cross-platform/screens/N-desktop-settings.jsx:588` — N Settings · Desktop · simple · Kill switch, the keep — no answer in 15 s: the switch back off, toast «Kill switch is off. It was not kept.»; built test/golden/goldens/settings_windows_kill_switch_not_kept_simple_dark.png
- **NS26** `design/cross-platform/screens/N-desktop-settings.jsx:515` — N Settings · Desktop · simple · Kill switch — Launch at sign-in turned off while it is on: toast «Kill switch stays on after a restart» with Show over General; built test/golden/goldens/settings_launch_off_toast_simple_dark.png
- **NS27** `design/cross-platform/screens/N-desktop-settings.jsx:524` — N Settings · Desktop · simple · Kill switch — after Show: Connection, the focus on the switch’s row (F19 focus); built test/golden/goldens/settings_kill_switch_focused_simple_dark.png
- **NS23** `design/cross-platform/screens/N-desktop-settings.jsx:358` — N Settings · Desktop · simple · About, the Telegram group; approved 2026-12-09 B-0687
- **NS37** `design/cross-platform/screens/N-desktop-settings.jsx:108` — N Settings · Desktop · simple · Routing, Standard, the geo file is coming — Ads and trackers just turned on, «Downloading…» with the bar and the size under it, and under Russia, which waits for the same file; no toast yet; built test/golden/goldens/geo_file_wait_ns37_dark.png
- **NS38** `design/cross-platform/screens/N-desktop-settings.jsx:115` — N Settings · Desktop · simple · Routing, Standard, the geo file is there — the lines are gone, and both rules take hold by themselves; built test/golden/goldens/geo_file_wait_ns38_dark.png
- **NS39** `design/cross-platform/screens/N-desktop-settings.jsx:122` — N Settings · Desktop · simple · Routing, Standard, the geo file did not come — the reason in danger under each rule, Refresh before the toggle and the ×; no toast; built test/golden/goldens/geo_file_wait_ns39_dark.png
- **NP37** `design/cross-platform/screens/N-desktop-settings.jsx:75` — N Settings · Desktop · advanced · Interface per K43 — Advanced settings on, Engine and the strategies under it, Home style thumbnails in place (Table) and Connect button (Power Comet), Interface scale is a select; built test/golden/goldens/settings_advanced_dark.png
- **NP1** `design/cross-platform/screens/N-desktop-settings.jsx:172` — N Settings · Desktop · advanced · General; unmarked
- **NP18** `design/cross-platform/screens/N-desktop-settings.jsx:19` — N Settings · Desktop · advanced · Language; built test/golden/goldens/settings_language_advanced_dark.png
- **NP24** `design/cross-platform/screens/N-desktop-settings.jsx:29` — N Settings · Desktop · advanced · Mode; unmarked
- **NP30** `design/cross-platform/screens/N-desktop-settings.jsx:34` — N Settings · Desktop · advanced · Balancer strategy; built test/golden/goldens/settings_balancer_advanced_dark.png
- **NP2** `design/cross-platform/screens/N-desktop-settings.jsx:179` — N Settings · Desktop · advanced · Connection; built test/golden/goldens/settings_connection_advanced_dark.png
- **NP19** `design/cross-platform/screens/N-desktop-settings.jsx:207` — N Settings · Desktop · advanced · TLS fingerprint; unmarked
- **NP27** `design/cross-platform/screens/N-desktop-settings.jsx:214` — N Settings · Desktop · advanced · Ping address; built test/golden/goldens/ping_address_panel_default_advanced_dark.png
- **NP28** `design/cross-platform/screens/N-desktop-settings.jsx:221` — N Settings · Desktop · advanced · Ping address, a custom address; built test/golden/goldens/ping_address_panel_own_advanced_dark.png
- **NP29** `design/cross-platform/screens/N-desktop-settings.jsx:228` — N Settings · Desktop · advanced · Ping address, the address cannot be read; built test/golden/goldens/ping_address_panel_invalid_advanced_dark.png
- **NP15** `design/cross-platform/screens/N-desktop-settings.jsx:186` — N Settings · Desktop · advanced · Connection, Download updates, own proxy, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_advanced_dark.png
- **NP16** `design/cross-platform/screens/N-desktop-settings.jsx:193` — N Settings · Desktop · advanced · Connection, Download updates, server, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_server_advanced_dark.png
- **NP17** `design/cross-platform/screens/N-desktop-settings.jsx:200` — N Settings · Desktop · advanced · Connection, Download updates, choosing a server, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_picker_advanced_dark.png
- **NP35** `design/cross-platform/screens/N-desktop-settings.jsx:414` — N Settings · Desktop · advanced · Connection mode, System proxy, panel; built test/golden/goldens/settings_system_proxy_advanced_dark.png
- **NP43** `design/cross-platform/screens/N-desktop-settings.jsx:429` — N Settings · Desktop · advanced · Connection mode, System proxy with the kill switch on — the same warning; the kill switch is the connection block’s first row; Disable IPv6 has no line; built test/golden/goldens/settings_proxy_kill_switch_advanced_dark.png
- **NP44** `design/cross-platform/screens/N-desktop-settings.jsx:407` — N Settings · Desktop · advanced · Connection mode, System proxy — no line in Advanced, no kill switch row while the switch is off, and Disable IPv6 with no line; built test/golden/goldens/settings_mode_system_proxy_advanced_dark.png
- **NP36** `design/cross-platform/screens/N-desktop-settings.jsx:470` — N Settings · Desktop · advanced · Wi-Fi hotspot unavailable; unmarked
- **NP3** `design/cross-platform/screens/N-desktop-settings.jsx:240` — N Settings · Desktop · advanced · Routing, provider group; built test/golden/goldens/routing_advanced_provider_advanced_dark.png
- **NP6** `design/cross-platform/screens/N-desktop-settings.jsx:285` — N Settings · Desktop · advanced · Routing, My rules, DNS; built test/golden/goldens/routing_advanced_dns_advanced_dark.png
- **NP8** `design/cross-platform/screens/N-desktop-settings.jsx:245` — N Settings · Desktop · advanced · Routing, Geo files; built test/golden/goldens/routing_advanced_geo_advanced_dark.png
- **NP33** `design/cross-platform/screens/N-desktop-settings.jsx:250` — N Settings · Desktop · advanced · Routing, Applies to; built test/golden/goldens/routing_advanced_appliesto_advanced_dark.png
- **NP34** `design/cross-platform/screens/N-desktop-settings.jsx:255` — N Settings · Desktop · advanced · Routing, the provider group’s DNS; built test/golden/goldens/routing_advanced_dnsprovider_advanced_dark.png
- **NP4** `design/cross-platform/screens/N-desktop-settings.jsx:265` — N Settings · Desktop · advanced · Routing, text; unmarked
- **NP5** `design/cross-platform/screens/N-desktop-settings.jsx:270` — N Settings · Desktop · advanced · Routing, split tunneling; built test/golden/goldens/process_picker_installed_advanced_dark.png
- **NP25** `design/cross-platform/screens/N-desktop-settings.jsx:275` — N Settings · Desktop · advanced · Routing, split tunneling, a typed name; built test/golden/goldens/process_picker_typed_advanced_dark.png
- **NP26** `design/cross-platform/screens/N-desktop-settings.jsx:280` — N Settings · Desktop · advanced · Routing, split tunneling, running; built test/golden/goldens/process_picker_running_advanced_dark.png
- **NP9** `design/cross-platform/screens/N-desktop-settings.jsx:290` — N Settings · Desktop · advanced · Routing, ⋮ of your own group; unmarked
- **NP10** `design/cross-platform/screens/N-desktop-settings.jsx:295` — N Settings · Desktop · advanced · Routing, deleting a group; built test/golden/goldens/routing_advanced_delete_advanced_dark.png
- **NP55** `design/cross-platform/screens/N-routing-files.jsx:51` — N Settings · Desktop · advanced · Export — four rules would stay out of the file; unmarked
- **NP56** `design/cross-platform/screens/N-routing-files.jsx:52` — N Settings · Desktop · advanced · Export — only rules to named targets, no file; unmarked
- **NP57** `design/cross-platform/screens/N-routing-files.jsx:53` — N Settings · Desktop · advanced · Export — empty group, no file; unmarked
- **NP11** `design/cross-platform/screens/N-desktop-settings.jsx:300` — N Settings · Desktop · advanced · Routing, New group; unmarked
- **NP61** `design/cross-platform/screens/N-routing-files.jsx:48` — N Settings · Desktop · advanced · Import from file — zero rules, one custom DNS record, ready to create; unmarked
- **NP53** `design/cross-platform/screens/N-routing-files.jsx:49` — N Settings · Desktop · advanced · Import from file — name, scope, priority and settings before Create; unmarked
- **NP54** `design/cross-platform/screens/N-routing-files.jsx:50` — N Settings · Desktop · advanced · Import from file — off, the records and rules, Create still in reach; unmarked
- **NP59** `design/cross-platform/screens/N-routing-files.jsx:54` — N Settings · Desktop · advanced · Import from file — some settings refused, name already taken; unmarked
- **NP60** `design/cross-platform/screens/N-routing-files.jsx:55` — N Settings · Desktop · advanced · Import from file — unreadable profile, the previous choice stays; unmarked
- **NP58** `design/cross-platform/screens/N-desktop-settings.jsx:260` — N Settings · Desktop · advanced · Work — a custom record in the DNS panel of a group of your own; unmarked
- **NP12** `design/cross-platform/screens/N-desktop-settings.jsx:305` — N Settings · Desktop · advanced · Routing, What applies; built test/golden/goldens/routing_advanced_whatapplies_advanced_dark.png
- **NP13** `design/cross-platform/screens/N-desktop-settings.jsx:310` — N Settings · Desktop · advanced · Routing, http profile waits for Apply; unmarked
- **NP14** `design/cross-platform/screens/N-desktop-settings.jsx:315` — N Settings · Desktop · advanced · Routing, entries left out; unmarked
- **NP20** `design/cross-platform/screens/N-desktop-settings.jsx:320` — N Settings · Desktop · advanced · Routing, outcome — a server; built test/golden/goldens/route_rules_advanced_dark.png
- **NP21** `design/cross-platform/screens/N-desktop-settings.jsx:325` — N Settings · Desktop · advanced · Routing, Route to; built test/golden/goldens/route_to_advanced_dark.png
- **NP22** `design/cross-platform/screens/N-desktop-settings.jsx:330` — N Settings · Desktop · advanced · Routing, Route to, the provider’s servers; built test/golden/goldens/route_to_server_advanced_dark.png
- **NP23** `design/cross-platform/screens/N-desktop-settings.jsx:335` — N Settings · Desktop · advanced · Routing, Route to, a chain; built test/golden/goldens/route_to_chain_advanced_dark.png
- **NP62** `design/cross-platform/screens/N-chain-back.jsx:18` — N Settings · Desktop · advanced · Back from Route to before Done — Cancel keeps both servers in the editor, Discard returns to the unchanged rule; approved 2026-12-28 #1292
- **NP31** `design/cross-platform/screens/N-desktop-settings.jsx:340` — N Settings · Desktop · advanced · Routing, Add rule; unmarked
- **NP32** `design/cross-platform/screens/N-desktop-settings.jsx:345` — N Settings · Desktop · advanced · Routing, Edit rule; unmarked
- **NP7** `design/cross-platform/screens/N-desktop-settings.jsx:350` — N Settings · Desktop · advanced · About; built test/golden/goldens/about_advanced_dark.png
- **NP39** `design/cross-platform/screens/N-desktop-settings.jsx:494` — N Settings · Desktop · advanced · Kill switch — on, the connection block’s first row, no line under the label; built test/golden/goldens/settings_windows_kill_switch_on_advanced_dark.png
- **NP40** `design/cross-platform/screens/N-desktop-settings.jsx:531` — N Settings · Desktop · advanced · Kill switch — Launch at sign-in turned off while it is on: the toast with Show over General; built test/golden/goldens/settings_launch_off_toast_advanced_dark.png
- **NP41** `design/cross-platform/screens/N-desktop-settings.jsx:540` — N Settings · Desktop · advanced · Kill switch — after Show: Connection, the focus on the switch’s row; built test/golden/goldens/settings_kill_switch_focused_advanced_dark.png
- **NP42** `design/cross-platform/screens/N-desktop-settings.jsx:597` — N Settings · Desktop · advanced · Kill switch, the keep — no answer in 15 s: the switch back off, the toast over Connection; built test/golden/goldens/settings_windows_kill_switch_not_kept_advanced_dark.png
- **NP38** `design/cross-platform/screens/N-desktop-settings.jsx:363` — N Settings · Desktop · advanced · About, the Telegram group; approved 2026-12-09 B-0687
- **NP45** `design/cross-platform/screens/N-desktop-settings.jsx:129` — N Settings · Desktop · advanced · Routing, Advanced, the geo file is coming — «Downloading…» under each rule that waits and as the Geo files row’s value; built test/golden/goldens/geo_file_wait_np45_dark.png
- **NP46** `design/cross-platform/screens/N-desktop-settings.jsx:134` — N Settings · Desktop · advanced · Routing, Advanced, the geo file did not come — the reason in danger under each rule; Refresh is in Geo files; built test/golden/goldens/geo_file_wait_np46_dark.png
- **NP47** `design/cross-platform/screens/N-desktop-settings.jsx:560` — N Settings · Desktop · advanced · HWID — the number under the switch, change and copy at the end of its line; the pointer on copy; approved 2026-12-25 #1179
- **NP48** `design/cross-platform/screens/N-desktop-settings.jsx:561` — N Settings · Desktop · advanced · HWID — just copied: the button confirms it; approved 2026-12-25 #1179
- **NP49** `design/cross-platform/screens/N-desktop-settings.jsx:562` — N Settings · Desktop · advanced · HWID — changing it asks first; approved 2026-12-25 #1179
- **NP50** `design/cross-platform/screens/N-desktop-settings.jsx:563` — N Settings · Desktop · advanced · HWID — just changed: the new number, the button confirms it; approved 2026-12-25 #1179
- **NP51** `design/cross-platform/screens/N-desktop-settings.jsx:564` — N Settings · Desktop · advanced · HWID — switching off asks first; built test/golden/goldens/settings_hwid_turn_off_advanced_dark.png
- **NP52** `design/cross-platform/screens/N-desktop-settings.jsx:565` — N Settings · Desktop · advanced · HWID — not shared: the number stays, muted; built test/golden/goldens/settings_hwid_not_shared_advanced_dark.png
- **NP63** `design/cross-platform/screens/N-desktop-settings.jsx:235` — N Settings · Desktop · advanced · Advanced Routing, Catch All direct and FakeIp off. Keep the description. A separate yellow warning with its own sign names the DNS leak. A muted line reads like help and a toast disappears while the setting still applies.; built test/golden/goldens/routing_advanced_fake_ip_warning_advanced_dark.png
- **NM1** `design/cross-platform/screens/N-phone-settings.jsx:15` — N Settings · Mobile · Settings, Standard; built test/golden/goldens/settings_home_mobile_dark.png
- **NM69** `design/cross-platform/screens/N-phone-settings.jsx:16` — N Settings · Mobile · Settings, Advanced; built test/golden/goldens/settings_home_advanced_mobile_dark.png
- **NM52** `design/cross-platform/screens/N-phone-settings.jsx:23` — N Settings · Mobile · Interface — every choice but the scale stands on the page, in three blocks: Home style and Connect button; App theme, Interface scale and Reduce motion; Disguise as app; built test/golden/goldens/settings_mobile_dark.png
- **NM53** `design/cross-platform/screens/N-phone-settings.jsx:24` — N Settings · Mobile · Interface — List picked: the Connect button row has left; built test/golden/goldens/settings_list_mobile_dark.png
- **NM54** `design/cross-platform/screens/N-phone-settings.jsx:25` — N Settings · Mobile · Interface — a finger on List: the tile is surface3, the ring still on Button; built test/golden/goldens/settings_home_style_mobile_dark.png
- **NM55** `design/cross-platform/screens/N-phone-settings.jsx:26` — N Settings · Mobile · Interface — Power Comet picked: the ring moved, nothing opened or closed; built test/golden/goldens/settings_connect_button_mobile_dark.png
- **NM56** `design/cross-platform/screens/N-phone-settings.jsx:27` — N Settings · Mobile · Interface — Light Rose picked: the page repainted where it stood, the name under the label with it; built test/golden/goldens/settings_theme_mobile_dark.png
- **NM51** `design/cross-platform/screens/N-phone-settings.jsx:18` — N Settings · Mobile · Interface — Reduce motion on (K40); built test/golden/goldens/settings_reduce_motion_mobile_dark.png
- **NM57** `design/cross-platform/screens/N-phone-settings.jsx:31` — N Settings · Mobile · Interface — pressing Interface scale — sheet F6 with no ×, four scales, 1 in effect; the page’s one sheet; built test/golden/goldens/settings_scale_mobile_dark.png
- **NM58** `design/cross-platform/screens/N-phone-settings.jsx:32` — N Settings · Mobile · Interface — 1.25 picked — the sheet closed, the app under the system status bar at scale 1.25; approved 2026-12-27 #1239
- **NM59** `design/cross-platform/screens/N-phone-settings.jsx:39` — N Settings · Mobile · Interface — the page at its end: Disguise as app, its line and three tiles, Glitch in effect; approved 2026-12-27 #1239
- **NM60** `design/cross-platform/screens/N-phone-settings.jsx:40` — N Settings · Mobile · Disguise as app, no session — only the window closes; unmarked
- **NM87** `design/cross-platform/screens/N-phone-settings.jsx:42` — N Settings · Mobile · Disguise as app, VPN connected — the VPN stays on; unmarked
- **NM86** `design/cross-platform/screens/N-phone-settings.jsx:41` — N Settings · Mobile · Disguise as app, proxy running — the proxy stays on; unmarked
- **NM27** `design/cross-platform/screens/N-phone-settings.jsx:12` — N Settings · Mobile · Language; built test/golden/goldens/settings_language_mobile_dark.png
- **NM34** `design/cross-platform/screens/N-phone-settings.jsx:13` — N Settings · Mobile · Mode; unmarked
- **NM35** `design/cross-platform/screens/N-phone-settings.jsx:14` — N Settings · Mobile · Disguise as app, changing the look; unmarked
- **NM2** `design/cross-platform/screens/N-phone-settings.jsx:19` — N Settings · Mobile · Connection; built test/golden/goldens/settings_connection_mobile_dark.png
- **NM33** `design/cross-platform/screens/N-phone-settings.jsx:56` — N Settings · Mobile · Connection, Advanced; built test/golden/goldens/settings_kill_switch_on_mobile_dark.png
- **NM36** `design/cross-platform/screens/N-phone-settings.jsx:94` — N Settings · Mobile · Engine; built test/golden/goldens/settings_engine_mobile_dark.png
- **NM40** `design/cross-platform/screens/N-phone-settings.jsx:95` — N Settings · Mobile · Balancer strategy; built test/golden/goldens/settings_balancer_mobile_dark.png
- **NM28** `design/cross-platform/screens/N-phone-settings.jsx:99` — N Settings · Mobile · TLS fingerprint; unmarked
- **NM37** `design/cross-platform/screens/N-phone-settings.jsx:96` — N Settings · Mobile · Ping address; built test/golden/goldens/ping_address_panel_default_mobile_dark.png
- **NM38** `design/cross-platform/screens/N-phone-settings.jsx:97` — N Settings · Mobile · Ping address, a custom address; built test/golden/goldens/ping_address_panel_own_mobile_dark.png
- **NM39** `design/cross-platform/screens/N-phone-settings.jsx:98` — N Settings · Mobile · Ping address, the address cannot be read; built test/golden/goldens/ping_address_panel_invalid_mobile_dark.png
- **NM3** `design/cross-platform/screens/N-phone-settings.jsx:57` — N Settings · Mobile · Routing, Standard; built test/golden/goldens/settings_routing_screen_mobile_dark.png
- **NM4** `design/cross-platform/screens/N-phone-settings.jsx:64` — N Settings · Mobile · Add rule, type; built test/golden/goldens/standard_routing_add_type_mobile_dark.png
- **NM5** `design/cross-platform/screens/N-phone-settings.jsx:65` — N Settings · Mobile · Add rule, app; built test/golden/goldens/standard_routing_add_app_mobile_dark.png
- **NM6** `design/cross-platform/screens/N-phone-settings.jsx:66` — N Settings · Mobile · Routing, Standard, DNS server; unmarked
- **NM7** `design/cross-platform/screens/N-phone-settings.jsx:72` — N Settings · Mobile · Routing, Advanced, text; unmarked
- **NM23** `design/cross-platform/screens/N-phone-settings.jsx:86` — N Settings · Mobile · Routing, rules; unmarked
- **NM8** `design/cross-platform/screens/N-phone-settings.jsx:73` — N Settings · Mobile · Routing, Advanced, selection; built test/golden/goldens/routing_advanced_selection_mobile_dark.png
- **NM24** `design/cross-platform/screens/N-phone-settings.jsx:87` — N Settings · Mobile · Routing, Add rule; unmarked
- **NM25** `design/cross-platform/screens/N-phone-settings.jsx:88` — N Settings · Mobile · Routing, Add rule, filled; unmarked
- **NM26** `design/cross-platform/screens/N-phone-settings.jsx:89` — N Settings · Mobile · Routing, Edit rule; unmarked
- **NM29** `design/cross-platform/screens/N-phone-settings.jsx:90` — N Settings · Mobile · Routing, outcome — a server; built test/golden/goldens/route_rules_mobile_dark.png
- **NM30** `design/cross-platform/screens/N-phone-settings.jsx:91` — N Settings · Mobile · Routing, Add rule, server; unmarked
- **NM31** `design/cross-platform/screens/N-phone-settings.jsx:92` — N Settings · Mobile · Routing, Route to; built test/golden/goldens/route_to_mobile_dark.png
- **NM32** `design/cross-platform/screens/N-phone-settings.jsx:93` — N Settings · Mobile · Routing, Route to, a chain; built test/golden/goldens/route_to_chain_mobile_dark.png
- **NM98** `design/cross-platform/screens/N-chain-back.jsx:12` — N Settings · Mobile · Back from Route to before Done — Cancel keeps both servers in the editor, Discard returns to the unchanged rule; approved 2026-12-28 #1292
- **NM9** `design/cross-platform/screens/N-phone-settings.jsx:74` — N Settings · Mobile · Routing, provider group; built test/golden/goldens/routing_advanced_provider_mobile_dark.png
- **NM10** `design/cross-platform/screens/N-phone-settings.jsx:75` — N Settings · Mobile · Routing, My rules, DNS; built test/golden/goldens/routing_advanced_dns_mobile_dark.png
- **NM41** `design/cross-platform/screens/N-phone-settings.jsx:76` — N Settings · Mobile · Routing, Applies to; built test/golden/goldens/routing_advanced_appliesto_mobile_dark.png
- **NM42** `design/cross-platform/screens/N-phone-settings.jsx:77` — N Settings · Mobile · Routing, the provider group’s DNS; built test/golden/goldens/routing_advanced_dnsprovider_mobile_dark.png
- **NM43** `design/cross-platform/screens/N-phone-settings.jsx:79` — N Settings · Mobile · Routing, Geo files; built test/golden/goldens/routing_advanced_geo_mobile_dark.png
- **NM11** `design/cross-platform/screens/N-phone-settings.jsx:80` — N Settings · Mobile · Routing, ⋮ of your own group; unmarked
- **NM12** `design/cross-platform/screens/N-phone-settings.jsx:81` — N Settings · Mobile · Routing, deleting a group; built test/golden/goldens/routing_advanced_delete_mobile_dark.png
- **NM90** `design/cross-platform/screens/N-routing-files.jsx:43` — N Settings · Mobile · Export — four rules would stay out of the file; unmarked
- **NM91** `design/cross-platform/screens/N-routing-files.jsx:44` — N Settings · Mobile · Export — only rules to named targets, no file; unmarked
- **NM92** `design/cross-platform/screens/N-routing-files.jsx:45` — N Settings · Mobile · Export — empty group, no file; unmarked
- **NM13** `design/cross-platform/screens/N-phone-settings.jsx:82` — N Settings · Mobile · Routing, New group; built test/golden/goldens/routing_advanced_newgroup_mobile_dark.png
- **NM97** `design/cross-platform/screens/N-routing-files.jsx:39` — N Settings · Mobile · Import from file — zero rules, one custom DNS record, ready to create; unmarked
- **NM88** `design/cross-platform/screens/N-routing-files.jsx:40` — N Settings · Mobile · Import from file — name, scope, priority and settings before Create; unmarked
- **NM96** `design/cross-platform/screens/N-routing-files.jsx:41` — N Settings · Mobile · Import from file — full addresses, including DNS that can bypass the VPN; unmarked
- **NM89** `design/cross-platform/screens/N-routing-files.jsx:42` — N Settings · Mobile · Import from file — off, the records and rules, Create still in reach; unmarked
- **NM94** `design/cross-platform/screens/N-routing-files.jsx:46` — N Settings · Mobile · Import from file — some settings refused, name already taken; unmarked
- **NM95** `design/cross-platform/screens/N-routing-files.jsx:47` — N Settings · Mobile · Import from file — unreadable profile, the previous choice stays; unmarked
- **NM93** `design/cross-platform/screens/N-phone-settings.jsx:78` — N Settings · Mobile · Work — a custom record in the DNS panel of a group of your own; unmarked
- **NM14** `design/cross-platform/screens/N-phone-settings.jsx:85` — N Settings · Mobile · Routing, What applies; unmarked
- **NM15** `design/cross-platform/screens/N-phone-settings.jsx:83` — N Settings · Mobile · Routing, http profile waits for Apply; unmarked
- **NM16** `design/cross-platform/screens/N-phone-settings.jsx:84` — N Settings · Mobile · Routing, entries left out; unmarked
- **NM17** `design/cross-platform/screens/N-phone-settings.jsx:100` — N Settings · Mobile · Download updates, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_sheet_directly_mobile_dark.png
- **NM18** `design/cross-platform/screens/N-phone-settings.jsx:101` — N Settings · Mobile · Download updates, own proxy, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_sheet_proxy_mobile_dark.png
- **NM19** `design/cross-platform/screens/N-phone-settings.jsx:102` — N Settings · Mobile · Download updates, server, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_sheet_server_mobile_dark.png
- **NM20** `design/cross-platform/screens/N-phone-settings.jsx:103` — N Settings · Mobile · Download updates, choosing a server, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_picker_mobile_dark.png
- **NM21** `design/cross-platform/screens/N-phone-settings.jsx:104` — N Settings · Mobile · Download updates, reset to Auto, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_toast_provider_mobile_dark.png
- **NM22** `design/cross-platform/screens/N-phone-settings.jsx:105` — N Settings · Mobile · Download updates, reset to Direct, replaced by K50 (B-0460); built test/golden/goldens/settings_updates_toast_own_mobile_dark.png
- **NM44** `design/cross-platform/screens/N-phone-settings.jsx:50` — N Settings · Mobile · Open-source licences; built test/golden/goldens/licences_list_mobile_dark.png
- **NM45** `design/cross-platform/screens/N-phone-settings.jsx:51` — N Settings · Mobile · Open-source licences, Flutter packages; built test/golden/goldens/licences_packages_mobile_dark.png
- **NM46** `design/cross-platform/screens/N-phone-settings.jsx:52` — N Settings · Mobile · Open-source licences, Mihomo; built test/golden/goldens/licences_text_mobile_dark.png
- **NM64** `design/cross-platform/screens/N-phone-settings.jsx:110` — N Settings · Mobile · Connection mode, Proxy; built test/golden/goldens/settings_mode_proxy_mobile_dark.png
- **NM49** `design/cross-platform/screens/N-phone-settings.jsx:111` — N Settings · Mobile · Proxy panel; built test/golden/goldens/settings_proxy_sheet_mobile_dark.png
- **NM63** `design/cross-platform/screens/N-phone-settings.jsx:114` — N Settings · Mobile · Proxy panel, the port in use; built test/golden/goldens/settings_proxy_port_taken_mobile_dark.png
- **NM65** `design/cross-platform/screens/N-phone-settings.jsx:116` — N Settings · Mobile · Proxy panel, the password left out what it cannot hold — the message line says what it takes; built test/golden/goldens/settings_proxy_characters_mobile_dark.png
- **NM48** `design/cross-platform/screens/N-phone-settings.jsx:112` — N Settings · Mobile · Turning Auth off; built test/golden/goldens/settings_proxy_auth_dialog_mobile_dark.png
- **NM50** `design/cross-platform/screens/N-phone-settings.jsx:117` — N Settings · Mobile · Android: block without VPN; built test/golden/goldens/settings_proxy_lockdown_mobile_dark.png
- **NM62** `design/cross-platform/screens/N-phone-settings.jsx:119` — N Settings · Mobile · Kill switch — not connected: the row has no value, ↗ still opens Android’s VPN settings, after the VPN consent where it is missing (OM21); built test/golden/goldens/settings_kill_switch_unread_mobile_dark.png
- **NM61** `design/cross-platform/screens/N-phone-settings.jsx:55` — N Settings · Mobile · About, the Telegram group; approved 2026-12-09 B-0687
- **NM70** `design/cross-platform/screens/N-phone-settings.jsx:59` — N Settings · Mobile · Routing, Standard, the geo file is coming — Ads and trackers just turned on, «Downloading…» with the bar and the size under it, and under Russia, which waits for the same file; no toast yet; built test/golden/goldens/geo_file_wait_nm70_dark.png
- **NM71** `design/cross-platform/screens/N-phone-settings.jsx:60` — N Settings · Mobile · Routing, Standard, the geo file is there — the lines are gone, and both rules take hold by themselves; built test/golden/goldens/geo_file_wait_nm71_dark.png
- **NM72** `design/cross-platform/screens/N-phone-settings.jsx:61` — N Settings · Mobile · Routing, Standard, the geo file did not come — the reason in danger under each rule, Refresh before the toggle and the ×; no toast; built test/golden/goldens/geo_file_wait_nm72_dark.png
- **NM73** `design/cross-platform/screens/N-phone-settings.jsx:62` — N Settings · Mobile · Routing, Advanced, the geo file is coming — «Downloading…» under each rule that waits and as the Geo files row’s value; built test/golden/goldens/geo_file_wait_nm73_dark.png
- **NM74** `design/cross-platform/screens/N-phone-settings.jsx:63` — N Settings · Mobile · Routing, Advanced, the geo file did not come — the reason in danger under each rule; Refresh is in Geo files; built test/golden/goldens/geo_file_wait_nm74_dark.png
- **NM106** `design/cross-platform/screens/N-phone-settings.jsx:67` — N Settings · Mobile · Advanced Routing, Catch All direct and FakeIp off. Keep the description. A separate yellow warning with its own sign names the DNS leak. A muted line reads like help and a toast disappears while the setting still applies.; built test/golden/goldens/routing_advanced_fake_ip_warning_mobile_dark.png
- **NM75** `design/cross-platform/screens/N-phone-settings.jsx:123` — N Settings · Mobile · HWID — Advanced: the number under the switch, change and copy at the end of its line; built test/golden/goldens/settings_hwid_mobile_dark.png
- **NM76** `design/cross-platform/screens/N-phone-settings.jsx:124` — N Settings · Mobile · HWID — changing it asks first; built test/golden/goldens/settings_hwid_change_mobile_dark.png
- **NM77** `design/cross-platform/screens/N-phone-settings.jsx:125` — N Settings · Mobile · HWID — just changed: the new number, the button confirms it; approved 2026-12-25 #1179
- **NM78** `design/cross-platform/screens/N-phone-settings.jsx:126` — N Settings · Mobile · HWID — switching off asks first; approved 2026-12-25 #1179
- **NM79** `design/cross-platform/screens/N-phone-settings.jsx:127` — N Settings · Mobile · HWID — not shared: the number stays, muted; approved 2026-12-25 #1179
- **NM83** `design/cross-platform/screens/N-phone-settings.jsx:44` — N Settings · Mobile · Interface at 360 × 780 · Interface — the page from its start; built test/golden/goldens/settings_interface_360_mobile_dark.png
- **NM84** `design/cross-platform/screens/N-phone-settings.jsx:45` — N Settings · Mobile · Interface at 360 × 640 · Interface — the first screen ends in App theme; built test/golden/goldens/settings_interface_small_mobile_dark.png
- **NM85** `design/cross-platform/screens/N-phone-settings.jsx:46` — N Settings · Mobile · Interface at 360 × 640 · Interface — scrolled: the last two blocks clear of the bottom bar; built test/golden/goldens/settings_interface_small_end_mobile_dark.png
- **NM66** `design/cross-platform/screens/N-phone-settings.jsx:141` — N Settings · Mobile · small phone, large text · Interface — Disguise as app, the confirmation — «Cancel» does not fit half the card, so the answers stand one above the other, Switch on top; approved 2026-12-27 #1239
- **NM67** `design/cross-platform/screens/N-phone-settings.jsx:146` — N Settings · Mobile · small phone, large text · Interface — the page at its end — «Fast Weather» does not fit its tile, so the tiles are a column, the name beside the icon; Home style and Connect button do the same; approved 2026-12-27 #1239
- **NM68** `design/cross-platform/screens/N-phone-settings.jsx:151` — N Settings · Mobile · small phone, large text · Routing, Standard — the bar and the size under «Downloading…», the tag under a value it does not fit beside; approved 2026-12-22 #909
- **NM81** `design/cross-platform/screens/N-phone-settings.jsx:128` — N Settings · Mobile · small phone, large text · HWID — the row at its end, a number of 36 characters wrapping at its dashes; approved 2026-12-25 #1179
- **NM82** `design/cross-platform/screens/N-phone-settings.jsx:133` — N Settings · Mobile · small phone, large text · HWID — changing it: the answers one above the other, what the card says scrolls; approved 2026-12-25 #1179
- **TV211** `design/cross-platform/screens/N-chain-back.jsx:24` — N Settings · Android TV · Route to, the remote layout only. Back opens the question on Cancel. OK or Back keeps editing. Right, then OK discards. Standard TV Settings has no chain editor.; approved 2026-12-28 #1292
- **TV40** `design/cross-platform/screens/N-tv-settings.jsx:15` — N Settings · Android TV · Open-source licences, a screen under Settings — D-pad: ↑↓ the rows (OK opens the text, TV41); ↑ from the first row — «Settings» in the bar; Back — About, the licences row; unmarked
- **TV41** `design/cross-platform/screens/N-tv-settings.jsx:24` — N Settings · Android TV · The Mihomo licence, a screen under the list — D-pad: on the text, ↑↓ scroll; ↑ at the start of the text — «Licences» in the bar; Back — the list on Mihomo; built test/golden/goldens/tv_settings_tv41_dark.png
- **TV165** `design/cross-platform/screens/N-tv-settings.jsx:6` — N Settings · Android TV · About, the Telegram group — its address written out after the versions, to read, with no focus (a TV has no browser to hand it to); the D-pad on Collect diagnostics, ↑↓ the rows as in TV27; approved 2026-12-09 B-0687
- **TB19** `design/cross-platform/screens/N-tablet-settings.jsx:23` — N Settings · Tablet · Settings › Connection, Proxy — the Proxy row opened the proxy panel in the touch drawer on the right; copying the login was confirmed by the button itself; ×, a tap on the scrim or the system back close it; built test/golden/goldens/tablet_settings_tb19_dark.png
- **TB40** `design/cross-platform/screens/N-tablet-settings.jsx:25` — N Settings · Tablet · Proxy panel, the login left out what it cannot hold — the message line says what it takes; built test/golden/goldens/tablet_settings_tb40_dark.png
- **TB18** `design/cross-platform/screens/N-tablet-settings.jsx:30` — N Settings · Tablet · Settings › About, Open-source licences — the list in the drawer on the right, rows of 56; a tap on a row opens the text in the same drawer with ←; unmarked
- **TB36** `design/cross-platform/screens/N-tablet-settings.jsx:49` — N Settings · Tablet · About, the Telegram group; approved 2026-12-09 B-0687
- **TB44** `design/cross-platform/screens/N-tablet-settings.jsx:43` — N Settings · Tablet · Routing, Standard, the geo file is coming — Ads and trackers just turned on, «Downloading…» with the bar and the size under it, and under Russia, which waits for the same file; no toast yet; built test/golden/goldens/geo_file_wait_tb44_dark.png
- **TB45** `design/cross-platform/screens/N-tablet-settings.jsx:44` — N Settings · Tablet · Routing, Standard, the geo file is there — the lines are gone, and both rules take hold by themselves; built test/golden/goldens/geo_file_wait_tb45_dark.png
- **TB46** `design/cross-platform/screens/N-tablet-settings.jsx:45` — N Settings · Tablet · Routing, Standard, the geo file did not come — the reason in danger under each rule, Refresh before the toggle and the ×; no toast; built test/golden/goldens/geo_file_wait_tb46_dark.png
- **NM99** `design/cross-platform/screens/N-disguise.jsx:11` — N Settings · Mobile · Disguise as app · The Home screen name and icon, Glitch selected; built test/golden/goldens/settings_interface_end_mobile_dark.png
- **NM100** `design/cross-platform/screens/N-disguise.jsx:12` — N Settings · Mobile · Disguise as app · Fast Weather, no session. The warning comes before Switch; built test/golden/goldens/settings_mimic_confirm_mobile_dark.png
- **NM101** `design/cross-platform/screens/N-disguise.jsx:13` — N Settings · Mobile · Disguise as app · The VPN stays on. Android still identifies Glitch; built test/golden/goldens/settings_mimic_vpn_mobile_dark.png
- **NM102** `design/cross-platform/screens/N-disguise.jsx:14` — N Settings · Mobile · Disguise as app · A running proxy keeps its own status; built test/golden/goldens/settings_mimic_proxy_mobile_dark.png
- **NM103** `design/cross-platform/screens/N-disguise.jsx:15` — N Settings · Mobile · Disguise as app · Only the ongoing notification. Android names Glitch above the live state, traffic and Disconnect; approved 2026-12-29 #1383
- **NM104** `design/cross-platform/screens/N-disguise.jsx:16` — N Settings · Mobile · Disguise as app · The installed app in Android VPN settings is still Glitch. A press opens session details; approved 2026-12-29 #1383
- **NM105** `design/cross-platform/screens/N-disguise.jsx:17` — N Settings · Mobile · Disguise as app · Android session details. The session is called VPN; approved 2026-12-29 #1383
- **US1** `design/cross-platform/screens/U-desktop-notifications.jsx:7` — U Notifications · Desktop · simple · A provider’s announcement; built test/golden/goldens/notification_centre_announcements_simple_dark.png
- **US2** `design/cross-platform/screens/U-desktop-notifications.jsx:8` — U Notifications · Desktop · simple · The longest announcement; built test/golden/goldens/notification_centre_at_limit_simple_dark.png
- **US3** `design/cross-platform/screens/U-desktop-notifications.jsx:39` — U Notifications · Desktop · simple · A toast in Russian, the longest: an error with no action over Home; approved 2026-12-01 B-0608
- **US4** `design/cross-platform/screens/U-desktop-notifications.jsx:40` — U Notifications · Desktop · simple · A toast in German, the longest: an error with no action over Home; approved 2026-12-01 B-0608
- **US8** `design/cross-platform/screens/U-desktop-history.jsx:18` — U Notifications · Desktop · simple · History in the drawer over Home — the head and the date headers; built test/golden/goldens/notification_centre_history_simple_dark.png
- **US12** `design/cross-platform/screens/U-desktop-history.jsx:29` — U Notifications · Desktop · simple · A long history — This week pinned under the head, November coming up below; built test/golden/goldens/notification_centre_scrolled_simple_dark.png
- **US13** `design/cross-platform/screens/U-desktop-history.jsx:30` — U Notifications · Desktop · simple · The filter open — All providers and the providers by name, the list scrolls after ten; built test/golden/goldens/notification_centre_filter_open_simple_dark.png
- **US9** `design/cross-platform/screens/U-desktop-history.jsx:19` — U Notifications · Desktop · simple · General — the Notifications section, Announcements ›; built test/golden/goldens/notifications_simple_dark.png
- **US10** `design/cross-platform/screens/U-desktop-history.jsx:20` — U Notifications · Desktop · simple · Announcements — All providers off: the rows at 0.4, in Settings — Off; built test/golden/goldens/notifications_providers_simple_dark.png
- **US11** `design/cross-platform/screens/U-desktop-history.jsx:21` — U Notifications · Desktop · simple · It arrived in the app — a push toast under the bell, a refused update, the edge error; approved 2026-12-27 #1238
- **US14** `design/cross-platform/screens/U-desktop-links.jsx:6` — U Notifications · Desktop · simple · The pointer on a link in the drawer — an underline of 2, a bubble with the host and the address under it; built test/golden/goldens/notice_links_hover_simple_dark.png
- **US15** `design/cross-platform/screens/U-desktop-links.jsx:7` — U Notifications · Desktop · simple · The warning — the address fits on one line; approved 2026-12-04 B-0651
- **US16** `design/cross-platform/screens/U-desktop-links.jsx:8` — U Notifications · Desktop · simple · The warning — a long address: 2.5 lines, a scroll down and a thumb; approved 2026-12-04 B-0651
- **UP1** `design/cross-platform/screens/U-desktop-notifications.jsx:9` — U Notifications · Desktop · advanced · A provider’s announcement; built test/golden/goldens/notification_centre_announcements_advanced_dark.png
- **UM1** `design/cross-platform/screens/U-phone-notifications.jsx:6` — U Notifications · Mobile · A provider’s announcement; built test/golden/goldens/notification_centre_announcements_mobile_dark.png
- **UM2** `design/cross-platform/screens/U-phone-notifications.jsx:7` — U Notifications · Mobile · The longest announcement; built test/golden/goldens/notification_centre_at_limit_mobile_dark.png
- **UM4** `design/cross-platform/screens/U-phone-notifications.jsx:9` — U Notifications · Mobile · Empty; built test/golden/goldens/notification_centre_empty_mobile_dark.png
- **UM3** `design/cross-platform/screens/U-phone-notifications.jsx:8` — U Notifications · Mobile · Settings, the provider switches; unmarked
- **UM5** `design/cross-platform/screens/U-phone-history.jsx:33` — U Notifications · Mobile · History under the top bar — a head with the filter, Mark all as read and ⋮; Today and This week, new on top, an announcement and a version; built test/golden/goldens/notification_centre_history_mobile_dark.png
- **UM6** `design/cross-platform/screens/U-phone-history.jsx:34` — U Notifications · Mobile · A long history in the middle — the November header pinned under the head, items from 20 providers, the thumb at the middle of 412; built test/golden/goldens/notification_centre_scrolled_mobile_dark.png
- **UM17** `design/cross-platform/screens/U-phone-history.jsx:45` — U Notifications · Mobile · The centre’s ⋮ menu — Notification settings and Clear all last; built test/golden/goldens/notification_centre_menu_mobile_dark.png
- **UM18** `design/cross-platform/screens/U-phone-history.jsx:46` — U Notifications · Mobile · The filter — a Provider sheet: All providers and the providers by name; built test/golden/goldens/notification_centre_filter_sheet_mobile_dark.png
- **UM19** `design/cross-platform/screens/U-phone-history.jsx:52` — U Notifications · Mobile · The filter on SecureNet VPN — its announcements and the notifications about its subscription, by date; built test/golden/goldens/notification_centre_filtered_mobile_dark.png
- **UM7** `design/cross-platform/screens/U-phone-history.jsx:35` — U Notifications · Mobile · Edge cases — one word, a long name, a security fix, text past 300 characters; built test/golden/goldens/notification_centre_corners_mobile_dark.png
- **UM9** `design/cross-platform/screens/U-phone-history.jsx:36` — U Notifications · Mobile · Settings — Notifications: App updates, Announcements ›; System notifications — the Android channels; built test/golden/goldens/notifications_mobile_dark.png
- **UM10** `design/cross-platform/screens/U-phone-history.jsx:37` — U Notifications · Mobile · The Android shade — the tunnel’s status and the app’s notification group, collapsed; approved 2026-12-04 B-0651
- **UM11** `design/cross-platform/screens/U-phone-history.jsx:38` — U Notifications · Mobile · Android settings — the app’s three channels; approved 2026-12-04 B-0651
- **UM12** `design/cross-platform/screens/U-phone-history.jsx:39` — U Notifications · Mobile · The Android shade — the group expanded, a security fix on top with Update; approved 2026-12-04 B-0651
- **UM13** `design/cross-platform/screens/U-phone-history.jsx:42` — U Notifications · Mobile · Could not update — 403 with a long response, 410 with no response; built test/golden/goldens/notification_centre_refusals_mobile_dark.png
- **UM14** `design/cross-platform/screens/U-phone-history.jsx:43` — U Notifications · Mobile · Announcements — a sheet with the provider list; built test/golden/goldens/notifications_providers_mobile_dark.png
- **UM15** `design/cross-platform/screens/U-phone-history.jsx:44` — U Notifications · Mobile · It arrived in the app — an announcement’s push toast over Home, the edge info; approved 2026-12-27 #1238
- **UM25** `design/cross-platform/screens/U-phone-history.jsx:41` — U Notifications · Mobile · The Android shade, a proxy running — the mode and the address as the title, the traffic and Disconnect; no VPN tile lit; approved 2026-12-17 #34
- **UM20** `design/cross-platform/screens/U-phone-links.jsx:34` — U Notifications · Mobile · Markup in the centre — italic, bold, a link «status page»; a link pretending to be another site, and tg: as plain text; approved 2026-12-04 B-0651
- **UM21** `design/cross-platform/screens/U-phone-links.jsx:35` — U Notifications · Mobile · A long press on the link «glitch-vpn.github.io» — a ground on it, the bubble above it shows the real host and the full address; built test/golden/goldens/notice_links_pressed_mobile_dark.png
- **UM22** `design/cross-platform/screens/U-phone-links.jsx:36` — U Notifications · Mobile · The warning — Open this link?, the host on its own line, the «status page» address in two lines; Cancel and Open, both ordinary; built test/golden/goldens/link_warning_short_mobile_dark.png
- **UM23** `design/cross-platform/screens/U-phone-links.jsx:37` — U Notifications · Mobile · The warning — a link pretending to be another site: the host whole, the address 2.5 lines, a scroll down and a thumb; built test/golden/goldens/link_warning_long_mobile_dark.png
- **UM24** `design/cross-platform/screens/U-phone-links.jsx:38` — U Notifications · Mobile · The Android shade — an announcement with markup, expanded: bold and italic stay, the link as its own text; approved 2026-12-04 B-0651
- **US5** `design/cross-platform/screens/U-desktop-notifications.jsx:41` — U Notifications · Desktop · toasts by language · Toasts in English; approved 2026-12-01 B-0608
- **US6** `design/cross-platform/screens/U-desktop-notifications.jsx:42` — U Notifications · Desktop · toasts by language · Toasts in Russian; built test/golden/goldens/toast_wrapped_ru_simple_dark.png
- **US7** `design/cross-platform/screens/U-desktop-notifications.jsx:43` — U Notifications · Desktop · toasts by language · Toasts in German; approved 2026-12-01 B-0608
- **TV109** `design/cross-platform/screens/U-tv-notifications.jsx:7` — U Notifications · Android TV · A toast in Russian: the routing write failed, no action; built test/golden/goldens/toast_wrapped_tv109_dark.png
- **TV110** `design/cross-platform/screens/U-tv-notifications.jsx:21` — U Notifications · Android TV · The toast of a removed rule in German, its Undo in focus; approved 2026-12-01 B-0608
- **TV111** `design/cross-platform/screens/U-tv-notifications.jsx:49` — U Notifications · Android TV · Toasts in English; approved 2026-12-01 B-0608
- **TV112** `design/cross-platform/screens/U-tv-notifications.jsx:50` — U Notifications · Android TV · Toasts in Russian; built test/golden/goldens/toast_wrapped_ru_television_dark.png
- **TV113** `design/cross-platform/screens/U-tv-notifications.jsx:51` — U Notifications · Android TV · Toasts in German; approved 2026-12-01 B-0608
- **TV130** `design/cross-platform/screens/U-tv-history.jsx:7` — U Notifications · Android TV · Settings › Notifications — the head (Provider, Mark all as read, Notification settings) and the history by date, a dot on Settings and on the section, D-pad on the new announcement; built test/golden/goldens/tv_notice_history_tv130_dark.png
- **TV134** `design/cross-platform/screens/U-tv-history.jsx:14` — U Notifications · Android TV · A long history in the middle — November pinned at the top of the column, the D-pad on a card; Back — to Provider at the top, CH± — through the dates; built test/golden/goldens/tv_notice_history_tv134_dark.png
- **TV135** `design/cross-platform/screens/U-tv-history.jsx:19` — U Notifications · Android TV · Provider in place — All providers and the providers by name, the D-pad on Example VPN; OK — select and return to the history at the top; built test/golden/goldens/tv_notice_history_tv135_dark.png
- **TV131** `design/cross-platform/screens/U-tv-history.jsx:12` — U Notifications · Android TV · Notification settings in place — the switches, Announcements › and Clear all on its own; built test/golden/goldens/tv_settings_tv131_dark.png
- **TV132** `design/cross-platform/screens/U-tv-history.jsx:13` — U Notifications · Android TV · Announcements in place — All providers, the D-pad on it, the provider switches below; built test/golden/goldens/tv_settings_tv132_dark.png
- **TV133** `design/cross-platform/screens/U-tv-history.jsx:20` — U Notifications · Android TV · It arrived in the app — a push toast at the bottom of the safe area, the edge info, no action, a dot on Settings; built test/golden/goldens/tv_notice_history_tv133_dark.png
- **TV136** `design/cross-platform/screens/U-tv-links.jsx:6` — U Notifications · Android TV · Settings › Notifications — D-pad focus on a link inside an item, a bubble with the address under it; built test/golden/goldens/notice_links_focus_television_dark.png
- **TV137** `design/cross-platform/screens/U-tv-links.jsx:11` — U Notifications · Android TV · A link on TV — its own screen: a QR of the address, the warning line, the address at 2.5 lines, focus on Close; built test/golden/goldens/link_warning_television_dark.png
- **TV138** `design/cross-platform/screens/U-tv-links.jsx:12` — U Notifications · Android TV · A link on TV — the D-pad on the address, ↓ scrolled it, the thumb at the middle; built test/golden/goldens/link_warning_television_scrolled_dark.png
- **IP1** `design/cross-platform/screens/I-desktop-info.jsx:33` — I Connection info · Desktop · advanced · Logs; built test/golden/goldens/info_logs_advanced_dark.png
- **IP2** `design/cross-platform/screens/I-desktop-info.jsx:48` — I Connection info · Desktop · advanced · Logs, a record open; built test/golden/goldens/info_log_open_advanced_dark.png
- **IP3** `design/cross-platform/screens/I-desktop-info.jsx:53` — I Connection info · Desktop · advanced · Routing Inspector, a Route open; built test/golden/goldens/info_inspector_open_advanced_dark.png
- **IP6** `design/cross-platform/screens/I-desktop-info.jsx:58` — I Connection info · Desktop · advanced · Routing Inspector, filtered by outcome; unmarked
- **IP4** `design/cross-platform/screens/I-desktop-info.jsx:63` — I Connection info · Desktop · advanced · Share, app names visible; built test/golden/goldens/share_logs_advanced_visible_dark.png
- **IP5** `design/cross-platform/screens/I-desktop-info.jsx:68` — I Connection info · Desktop · advanced · Share, app names hidden; built test/golden/goldens/share_inspector_advanced_hidden_dark.png
- **IP7** `design/cross-platform/screens/I-desktop-info.jsx:43` — I Connection info · Desktop · advanced · Proxy mode, the address and the credentials; built test/golden/goldens/proxy_session_ip7_dark.png
- **IP8** `design/cross-platform/screens/I-desktop-inspector.jsx:10` — I Connection info · Desktop · advanced · Routing Inspector, before the first recording; built test/golden/goldens/inspector_idle_advanced_dark.png
- **IP9** `design/cross-platform/screens/I-desktop-inspector.jsx:15` — I Connection info · Desktop · advanced · Routing Inspector, a recording going; built test/golden/goldens/inspector_recording_advanced_dark.png
- **IP10** `design/cross-platform/screens/I-desktop-inspector.jsx:20` — I Connection info · Desktop · advanced · Routing Inspector, the recording stopped; built test/golden/goldens/inspector_stopped_advanced_dark.png
- **IP11** `design/cross-platform/screens/I-desktop-inspector.jsx:25` — I Connection info · Desktop · advanced · Routing Inspector, back during a recording; built test/golden/goldens/inspector_background_advanced_dark.png
- **IP12** `design/cross-platform/screens/I-desktop-inspector.jsx:30` — I Connection info · Desktop · advanced · Routing Inspector in Russian, a record open, a recording going; built test/golden/goldens/inspector_toolbar_running_details_ru_advanced_dark.png
- **IP13** `design/cross-platform/screens/I-desktop-inspector.jsx:35` — I Connection info · Desktop · advanced · Routing Inspector in Russian, a record open, the recording stopped; built test/golden/goldens/inspector_toolbar_stopped_details_ru_advanced_dark.png
- **IP14** `design/cross-platform/screens/I-desktop-info.jsx:38` — I Connection info · Desktop · advanced · Connection info on a server whose certificate is not checked: K8’s mark after the protocol; built test/golden/goldens/info_unverified_advanced_dark.png
- **IS1** `design/cross-platform/screens/I-desktop-info.jsx:75` — I Connection info · Desktop · simple · Routing Inspector; built test/golden/goldens/info_inspector_simple_dark.png
- **IS2** `design/cross-platform/screens/I-desktop-info.jsx:80` — I Connection info · Desktop · simple · Routing Inspector, a Route open; built test/golden/goldens/info_inspector_open_simple_dark.png
- **IM1** `design/cross-platform/screens/I-phone-info.jsx:75` — I Connection info · Mobile · Connection info; built test/golden/goldens/info_mobile_dark.png
- **IM16** `design/cross-platform/screens/I-phone-info.jsx:77` — I Connection info · Mobile · Connection info on a server whose certificate is not checked: K8’s mark after the protocol; built test/golden/goldens/info_unverified_mobile_dark.png
- **IM15** `design/cross-platform/screens/I-phone-info.jsx:76` — I Connection info · Mobile · Proxy mode, the address and the credentials; built test/golden/goldens/proxy_session_im15_dark.png
- **IM2** `design/cross-platform/screens/I-phone-info.jsx:78` — I Connection info · Mobile · Logs; built test/golden/goldens/logs_info_mobile_dark.png
- **IM3** `design/cross-platform/screens/I-phone-info.jsx:79` — I Connection info · Mobile · Logs, a record open; unmarked
- **IM4** `design/cross-platform/screens/I-phone-info.jsx:80` — I Connection info · Mobile · Routing Inspector; unmarked
- **IM5** `design/cross-platform/screens/I-phone-info.jsx:81` — I Connection info · Mobile · Routing Inspector, a Route open; unmarked
- **IM8** `design/cross-platform/screens/I-phone-info.jsx:82` — I Connection info · Mobile · Routing Inspector, filtered by outcome; unmarked
- **IM6** `design/cross-platform/screens/I-phone-info.jsx:83` — I Connection info · Mobile · Share, app names visible; built test/golden/goldens/share_logs_mobile_visible_dark.png
- **IM7** `design/cross-platform/screens/I-phone-info.jsx:84` — I Connection info · Mobile · Share, app names hidden; built test/golden/goldens/share_logs_mobile_hidden_dark.png
- **IM10** `design/cross-platform/screens/I-phone-inspector.jsx:7` — I Connection info · Mobile · Routing Inspector, before the first recording; built test/golden/goldens/inspector_idle_mobile_dark.png
- **IM11** `design/cross-platform/screens/I-phone-inspector.jsx:8` — I Connection info · Mobile · Routing Inspector, a recording going; built test/golden/goldens/inspector_recording_mobile_dark.png
- **IM12** `design/cross-platform/screens/I-phone-inspector.jsx:9` — I Connection info · Mobile · Routing Inspector, the recording stopped; built test/golden/goldens/inspector_stopped_mobile_dark.png
- **IM13** `design/cross-platform/screens/I-phone-inspector.jsx:10` — I Connection info · Mobile · Routing Inspector, back during a recording; built test/golden/goldens/inspector_background_mobile_dark.png
- **IM14** `design/cross-platform/screens/I-phone-inspector.jsx:11` — I Connection info · Mobile · A recording in the background: the Routing Inspector row on the Info screen; built test/golden/goldens/info_recording_mobile_dark.png
- **DS1** `design/cross-platform/screens/D-desktop-diagnostics.jsx:23` — D Diagnostics for support · Desktop · simple · Provider; built test/golden/goldens/diagnostics_step_collapsed_simple_dark.png
- **DS2** `design/cross-platform/screens/D-desktop-diagnostics.jsx:24` — D Diagnostics for support · Desktop · simple · Check addresses; built test/golden/goldens/diagnostics_step_expanded_simple_dark.png
- **DS3** `design/cross-platform/screens/D-desktop-diagnostics.jsx:25` — D Diagnostics for support · Desktop · simple · The run; built test/golden/goldens/diagnostics_run_mixed_simple_dark.png
- **DS4** `design/cross-platform/screens/D-desktop-diagnostics.jsx:26` — D Diagnostics for support · Desktop · simple · The result, a support link; built test/golden/goldens/diagnostics_result_failed_simple_dark.png
- **DS5** `design/cross-platform/screens/D-desktop-diagnostics.jsx:27` — D Diagnostics for support · Desktop · simple · The result, close without saving; built test/golden/goldens/diagnostics_result_stopped_simple_dark.png
- **DS6** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:14` — D Diagnostics for support · Desktop · simple · Receive from TV, address and code; built test/golden/goldens/receive_from_tv_ds6_simple_dark.png
- **DS7** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:15` — D Diagnostics for support · Desktop · simple · A report arrived; built test/golden/goldens/receive_from_tv_ds7_simple_dark.png
- **DS8** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:16` — D Diagnostics for support · Desktop · simple · Routes arrived; built test/golden/goldens/receive_from_tv_ds8_simple_dark.png
- **DP1** `design/cross-platform/screens/D-desktop-diagnostics.jsx:29` — D Diagnostics for support · Desktop · advanced · Provider; built test/golden/goldens/diagnostics_step_collapsed_advanced_dark.png
- **DP2** `design/cross-platform/screens/D-desktop-diagnostics.jsx:30` — D Diagnostics for support · Desktop · advanced · The run; built test/golden/goldens/diagnostics_run_mixed_advanced_dark.png
- **DP3** `design/cross-platform/screens/D-desktop-diagnostics.jsx:31` — D Diagnostics for support · Desktop · advanced · The result; built test/golden/goldens/diagnostics_result_answered_advanced_dark.png
- **DP4** `design/cross-platform/screens/D-desktop-receive-from-tv.jsx:18` — D Diagnostics for support · Desktop · advanced · Logs arrived; built test/golden/goldens/receive_from_tv_dp4_advanced_dark.png
- **DM1** `design/cross-platform/screens/D-phone-diagnostics.jsx:21` — D Diagnostics for support · Mobile · Provider; built test/golden/goldens/diagnostics_step_collapsed_mobile_dark.png
- **DM2** `design/cross-platform/screens/D-phone-diagnostics.jsx:22` — D Diagnostics for support · Mobile · Check addresses; built test/golden/goldens/diagnostics_step_expanded_mobile_dark.png
- **DM5** `design/cross-platform/screens/D-phone-diagnostics.jsx:23` — D Diagnostics for support · Mobile · Check addresses, editing: an address removed; built test/golden/goldens/diagnostics_step_edit_mobile_dark.png
- **DM3** `design/cross-platform/screens/D-phone-diagnostics.jsx:24` — D Diagnostics for support · Mobile · The run; built test/golden/goldens/diagnostics_run_mixed_mobile_dark.png
- **DM4** `design/cross-platform/screens/D-phone-diagnostics.jsx:25` — D Diagnostics for support · Mobile · The result; built test/golden/goldens/diagnostics_result_answered_mobile_dark.png
- **DM6** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:8` — D Diagnostics for support · Mobile · Receive from TV, address and code, a «Scan QR code» link; built test/golden/goldens/receive_from_tv_dm6_mobile_dark.png
- **DM7** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:9` — D Diagnostics for support · Mobile · Receive from TV, receiving; built test/golden/goldens/receive_from_tv_dm7_mobile_dark.png
- **DM11** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:10` — D Diagnostics for support · Mobile · Receive from TV, receiving from a TV with no name; built test/golden/goldens/receive_from_tv_dm11_mobile_dark.png
- **DM8** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:11` — D Diagnostics for support · Mobile · A report arrived; built test/golden/goldens/receive_from_tv_dm8_mobile_dark.png
- **DM9** `design/cross-platform/screens/D-phone-receive-from-tv.jsx:12` — D Diagnostics for support · Mobile · Logs arrived; built test/golden/goldens/receive_from_tv_dm9_mobile_dark.png
- **TV1** `design/cross-platform/screens/T-tv-home.jsx:16` — T Android TV · Android TV · shell and Home · Home, not connected — D-pad: start on the mascot (a strong-muted ring on the visor in the bg band, and the F4 hover: the frame shimmers, the caption glitches as focus arrives); → the shelf; ↑ navigation above the mascot; ↓ the server in effect; OK connects; Back — the Exit dialog; built test/golden/goldens/tv_home_tv1_dark.png
- **TV2** `design/cross-platform/screens/T-tv-home.jsx:23` — T Android TV · Android TV · shell and Home · Navigation in the lead — D-pad: ←→ Home / Info / Settings, the caption follows the focus (the active Home is blue, with no word); OK — to the page; ↓ the mascot; → from the last item — the shelf; Back — the mascot; approved 2026-11-16 B-0469
- **TV3** `design/cross-platform/screens/T-tv-home.jsx:31` — T Android TV · Android TV · shell and Home · Home, connecting — D-pad: focus on the mascot plays the F4 hover over the loader (the frame shimmers); OK stops the attempt; Back — up a level, from the mascot the Exit dialog (TV127); approved 2026-12-03 B-0610
- **TV4** `design/cross-platform/screens/T-tv-home.jsx:38` — T Android TV · Android TV · shell and Home · Home, connected — D-pad: the mascot (OK — disconnect; the strong-muted ring in the bg band reads on the dog’s white art in the dark theme too, F4); → the shelf; ↓ the Auto row in effect; Amsterdam 1 — «Connected»; built test/golden/goldens/tv_home_tv4_dark.png
- **TV5** `design/cross-platform/screens/T-tv-home.jsx:45` — T Android TV · Android TV · shell and Home · Home, error — D-pad: the mascot RETRY (OK — retry); → the shelf; approved 2026-11-16 B-0469
- **TV6** `design/cross-platform/screens/T-tv-home.jsx:52` — T Android TV · Android TV · shell and Home · Home, no servers — D-pad: the only button «Add configuration» (the mascot does not take focus); ↑ or ← — navigation in the lead; Back — the Exit dialog; approved 2026-11-16 B-0469
- **TV7** `design/cross-platform/screens/T-tv-home.jsx:61` — T Android TV · Android TV · shell and Home · Back on Home — D-pad: ←→ Cancel / Exit, focus on Cancel; Back = Cancel; approved 2026-11-16 B-0469
- **TV87** `design/cross-platform/screens/T-tv-home.jsx:75` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, not connected — D-pad: start on the power button (an F1 ring of 3 around the circle, 2 off the orbit, nothing moves); → the shelf; ↑ navigation; ↓ the server in effect; OK connects; built test/golden/goldens/tv_home_tv87_dark.png
- **TV88** `design/cross-platform/screens/T-tv-home.jsx:85` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, connecting — D-pad: focus on the button, the outline and the glyph yellow, nothing moves; OK stops the attempt, Back — up a level (TV127); built test/golden/goldens/tv_home_tv88_dark.png
- **TV89** `design/cross-platform/screens/T-tv-home.jsx:95` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, connected — D-pad: the button (OK — disconnect); → the shelf; ↓ the Auto row in effect; Amsterdam 1 — «Connected»; built test/golden/goldens/tv_home_tv89_dark.png
- **TV90** `design/cross-platform/screens/T-tv-home.jsx:105` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, error — D-pad: the button (OK — retry); → the shelf; built test/golden/goldens/tv_home_tv90_dark.png
- **TV91** `design/cross-platform/screens/T-tv-home.jsx:115` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, focus on the Example VPN tile — the power button with no ring, at rest; built test/golden/goldens/tv_home_tv91_dark.png
- **TV92** `design/cross-platform/screens/T-tv-home.jsx:125` — T Android TV · Android TV · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, connected, focus in the list on Amsterdam 2 — the shelf collapsed, the button with no ring; ← from the list — onto the button; built test/golden/goldens/tv_home_tv92_dark.png
- **TV114** `design/cross-platform/screens/T-tv-home.jsx:140` — T Android TV · Android TV · Home, Reduce motion · Reduce motion, Home, not connected — the mascot is still; D-pad: start on the mascot, a ring on the visor in the bg band, the frame does not shimmer, the caption’s glitch shadow stands; → the shelf; ↑ navigation; OK to connect; built test/golden/goldens/tv_home_tv114_dark.png
- **TV115** `design/cross-platform/screens/T-tv-home.jsx:148` — T Android TV · Android TV · Home, Reduce motion · Reduce motion, Home, connecting — the mascot is still, four loader bars at full height, the frame gold, the reticle a ring on the visor; OK stops the attempt, Back — up a level (TV127); built test/golden/goldens/tv_home_tv115_dark.png
- **TV116** `design/cross-platform/screens/T-tv-home.jsx:156` — T Android TV · Android TV · Home, Reduce motion · Reduce motion, Home, connected — the dog on one frame of its glitch; D-pad: the mascot (OK — disconnect); → the shelf; ↓ the Auto row in effect; built test/golden/goldens/tv_home_tv116_dark.png
- **TV117** `design/cross-platform/screens/T-tv-home.jsx:164` — T Android TV · Android TV · Home, Reduce motion · Reduce motion, Home, error — the RETRY mascot is still (OK — retry); → the shelf; built test/golden/goldens/tv_home_tv117_dark.png
- **TV118** `design/cross-platform/screens/T-tv-home.jsx:172` — T Android TV · Android TV · Home, Reduce motion · Reduce motion, Home, connected, focus in the list on Amsterdam 2 — the shelf collapsed, the mascot with no ring and still; ← from the list — onto the mascot; built test/golden/goldens/tv_home_tv118_dark.png
- **TV121** `design/cross-platform/screens/T-tv-home.jsx:187` — T Android TV · Android TV · Home, connection lost · Reconnecting, Home — the mascot in the connecting look (a yellow dog, the loader), under it «Reconnecting», Amsterdam 1, the timer in muted-fg, no traffic; D-pad: focus on the mascot, OK disconnects and stops the attempts; built test/golden/goldens/link_lost_home_tv121_dark.png
- **TV122** `design/cross-platform/screens/T-tv-home.jsx:193` — T Android TV · Android TV · Home, connection lost · Reconnecting, Home, Reduce motion — the mascot is still, four loader bars at full height; «Reconnecting» under it; OK disconnects; built test/golden/goldens/link_lost_home_tv122_dark.png
- **TV123** `design/cross-platform/screens/T-tv-home.jsx:201` — T Android TV · Android TV · Home, connection lost · Reconnecting, Home, Power Comet — a closed yellow outline and glyph, «Reconnecting» under it; OK disconnects; built test/golden/goldens/link_lost_home_tv123_dark.png
- **TV124** `design/cross-platform/screens/T-tv-home.jsx:209` — T Android TV · Android TV · Home, connection lost · Reconnecting, Home, Power Comet and Reduce motion — the same button, the logo in the lead is still; OK disconnects; built test/golden/goldens/link_lost_home_tv124_dark.png
- **TV126** `design/cross-platform/screens/T-tv-home.jsx:223` — T Android TV · Android TV · Home, Connect while connecting · Power Comet, Home, connecting — D-pad on the button: the comet runs over the light track inside the F1 ring; OK stops the attempt; approved 2026-12-03 B-0610
- **TV127** `design/cross-platform/screens/T-tv-home.jsx:231` — T Android TV · Android TV · Home, Connect while connecting · Back while connecting — as always, up a level: from the mascot the dialog «Exit Glitch?», focus on Cancel; the body «The VPN stays on.» — the attempt goes on without the app; Back = Cancel; approved 2026-12-03 B-0610
- **TV172** `design/cross-platform/screens/T-tv-home.jsx:248` — T Android TV · Android TV · Home, another server under a connection that stays up · Amsterdam 3 is selected and the visor shows the loader. The D-pad stays on the row. Left moves to the mascot and OK disconnects.; approved 2026-12-17 #840
- **TV184** `design/cross-platform/screens/S-geo-files.jsx:163` — T Android TV · Android TV · Home, a provider's geo files still coming · Geo files coming, not connected — «Geo files Downloading…» after the traffic in the provider's head, the dates giving way; the line takes no focus, and the D-pad stays on the mascot as it comes and goes; OK connects without those rules; built test/golden/goldens/provider_geo_files_tv184_dark.png
- **TV185** `design/cross-platform/screens/S-geo-files.jsx:164` — T Android TV · Android TV · Home, a provider's geo files still coming · Geo files did not come, connected — «Not downloaded yet»; D-pad: ↓ from the mascot to Auto, → to Update, OK fetches them again and the focus stays on Update; built test/golden/goldens/provider_geo_files_tv185_dark.png
- **TV186** `design/cross-platform/screens/S-geo-files.jsx:165` — T Android TV · Android TV · Home, a provider's geo files still coming · Geo files are there and taken up — the dates are back, nothing is said, and the D-pad stays where it was; approved 2026-12-23 #1012
- **TV187** `design/cross-platform/screens/S-geo-files.jsx:148` — T Android TV · Android TV · Home, a provider's geo files still coming · Geo files coming, Auto open with one provider, not connected — after the number of servers «Example VPN Geo files Downloading…»; the line takes no focus; D-pad: ↓ from the mascot to Auto, → to Update all; built test/golden/goldens/provider_geo_files_tv187_dark.png
- **TV188** `design/cross-platform/screens/S-geo-files.jsx:153` — T Android TV · Android TV · Home, a provider's geo files still coming · Geo files did not come, a server picked from Favourites, connected — the note led by the provider's name; the head has no Update; D-pad: → to the shelf, on to the Example VPN tile, ↓ to Auto, → to Update; built test/golden/goldens/provider_geo_files_tv188_dark.png
- **TV8** `design/cross-platform/screens/T-tv-servers.jsx:12` — T Android TV · Android TV · provider and server on Home · The Example VPN tile — D-pad: ←→ along the shelf, the servers under it change at once; past the key line the row travels under the focus (Auto cut off on the left); ↓ or OK — onto Auto, another ↓ — into the list; ↑ navigation in the lead; ← from the first tile — the mascot. Enter: from the mascot by →, or Back from anywhere in the list; leave: Back — the mascot.; built test/golden/goldens/tv_home_tv8_dark.png
- **TV9** `design/cross-platform/screens/T-tv-servers.jsx:22` — T Android TV · Android TV · provider and server on Home · The list, the Amsterdam 2 row — D-pad: ↑↓ through the servers (country heads are skipped); → ★, then the ping; ← the country column, it expands with the ring on the country in view; OK selects and reconnects; ↑ from the top — Example VPN’s Auto, then the shelf. While the D-pad is in the servers, the country column is collapsed to flags (the country in view is surface3, its head at the top of the list), the rows took the width; Auto for the whole provider is pinned under the head. Enter: from TV8 through Auto — focus on a list row, the shelf collapsed to a strip above the head; leave: ↑ from the top row — Auto and the expanded shelf, another ↑ — the tile (TV8); Back — straight to the shelf, on the open tile.; built test/golden/goldens/tv_home_tv9_dark.png
- **TV73** `design/cross-platform/screens/T-tv-servers.jsx:33` — T Android TV · Android TV · provider and server on Home · The list with no focus — the D-pad left the Frankfurt 2 row by ← onto the country column and another ← onto the mascot: the shelf expanded, the country column expanded with Germany in view, the list stays where it was left. No row holds the D-pad — rows have no ping-button slot, the ★ slot remains (a filled ★ on a favourite), and each row’s ping stands at the right edge of the list (B-0565). Chosen: the ping at the end of the row in every state, the ★ and ping buttons before it. Rejected: the old order “ping, ★, ping button” with only the ★ slot (non-favourites had an empty 36 at the edge — the same hole, smaller); buttons only on the focused row (the focused row’s ping would jump on every D-pad step); not expanding the country column (that does not close the hole on the right, and countries lose their names). D-pad: OK — disconnect; ↓ Auto in effect, another ↓ — the first row of the country in view (TV74); → the shelf. Enter: from a list row ← onto the country column, another ← — the mascot; leave: ↓ — Auto, then the list (TV74).; built test/golden/goldens/tv_home_tv73_dark.png
- **TV74** `design/cross-platform/screens/T-tv-servers.jsx:44` — T Android TV · Android TV · provider and server on Home · Back in the list, the Frankfurt 1 row — the shelf collapsed to a strip, the column to flags, and every row opened the ping-button slot at once: the ★ stood in one column, the focused row has both buttons, the pings stayed at the edge and did not shift. One rearrangement, together with the column collapsing and on its curve (200ms; with reduced motion — a jump). D-pad: ↑↓ through the servers; → ★, another → — the ping button; ← the country column; OK selects. Enter: from the mascot (TV73) ↓ onto Auto, another ↓ — the first row of the country in view; leave: ← ← — the mascot (TV73); Back — the shelf (TV8).; built test/golden/goldens/tv_home_tv74_dark.png
- **TV75** `design/cross-platform/screens/T-tv-servers.jsx:54` — T Android TV · Android TV · provider and server on Home · The last server — D-pad on Ankara 2, Example VPN’s last row (B-0564): the list scrolled to the end, and the bottom fade left — it stands only while there are rows below, fades out (opacity 150ms) when the last row comes into view, and returns when the list leaves the end. Ankara 2 stands on the bottom edge of the area, with spare under it for the ring, the ring whole. Above the end the list holds the focused row 36 above the fade. The top row is cut under the pinned country head — that is how the list stands at the end. Rejected: an empty space the height of the fade after the last row (the fade would lie on emptiness and say there is more below, where there is nothing; the end of every list would lose a row); a shorter fade at the end (the focused row would still sit under the veil). D-pad: ↑ Ankara 1; ↓ — nowhere further; ← the country column. Enter: ↓ through Türkiye to the last row (or CH+ to Türkiye and ↓); leave: Back — the shelf (TV8).; built test/golden/goldens/tv_home_tv75_dark.png
- **TV10** `design/cross-platform/screens/T-tv-servers.jsx:63` — T Android TV · Android TV · provider and server on Home · The ★ button on Amsterdam 3 (outline: not in favourites) — D-pad: OK — into favourites (a filled ★) and back; → the ping; ← the row; ↑↓ the same button on the neighbouring rows. Enter: from TV9 by → from the row; leave: ← — the row (TV9); Back — the shelf (TV8), as from anywhere in the list.; approved 2026-11-16 B-0469
- **TV11** `design/cross-platform/screens/T-tv-servers.jsx:72` — T Android TV · Android TV · provider and server on Home · One server’s ping — D-pad: a loader in the button, focus stays; the number lands in the ping slot; ← ★. Enter: from TV10 by → and OK on the ping; leave: ← — ★ (TV10); Back — the shelf (TV8), the measurement runs to the end.; approved 2026-11-16 B-0469
- **TV12** `design/cross-platform/screens/T-tv-servers.jsx:82` — T Android TV · Android TV · provider and server on Home · The country column, Germany — D-pad: ↑↓ a country, the list follows at once; → the country’s first server (the column collapses to flags again); ← the mascot; CH± — the same from the list. The column is expanded: focus is in it. Auto for the whole of Example VPN is pinned under the head and does not leave with the country. Enter: from a list row by ← (the column expands, the ring on the country in view), then ↓ to Germany; leave: → — the country’s first server; ↑ from the first country — Auto, then the shelf; Back — the shelf (TV8).; built test/golden/goldens/tv_home_tv12_dark.png
- **TV13** `design/cross-platform/screens/T-tv-servers.jsx:108` — T Android TV · Android TV · provider and server on Home · The Auto tile — D-pad: ↓ the Auto row (OK — select Auto across all providers), the only row under the tile; → from Auto: Update and Ping all. Enter: from the shelf (TV8) by ← to the first tile; leave: → — Favourites; ↓ — the Auto row; ← — the mascot; ↑ — navigation; Back — the mascot.; approved 2026-12-15 #735
- **TV14** `design/cross-platform/screens/T-tv-servers.jsx:126` — T Android TV · Android TV · provider and server on Home · Favourites, the Frankfurt 1 row — under the head, Favourites’ Auto is pinned, and the Ping all icon on the right; D-pad: ↑↓ favourites from every provider; → ★ (remove) and the ping; OK selects; no country column. Enter: the Favourites tile on the shelf, then ↓ — the shelf collapsed to a strip; leave: ↑ from the first row — Favourites’ Auto (OK selects it), → — Ping all, ↑ — the Favourites tile; Back — straight there.; built test/golden/goldens/tv_home_tv14_dark.png
- **TV15** `design/cross-platform/screens/T-tv-servers.jsx:140` — T Android TV · Android TV · provider and server on Home · Ping all is running (#725, a proposal) — the button is the stop, the ring gauge at the run’s share with the focus ring on the button, named «Stop ping, 1,800 of 4,241»; the servers not measured yet keep the loader in their ping slot, each giving way to its number or n/a as its own result lands. D-pad: OK on the stop (or Play/Pause anywhere on Home) ends the run, the focus stays on the button, which is Ping all again, and the servers not reached keep what they showed before the run; ↓ into the list; the order holds while the run goes, and at its end the servers move to their places (K8); Back does not stop the measurement. Enter: ↑ from the start of the list onto Auto and → twice to Ping all, OK (or Play/Pause anywhere on Home); leave: ↓ — the list; ↑ — the shelf; Back — the shelf (TV8), the measurement goes on.; built test/golden/goldens/ping_all_running_tv15_dark.png
- **TV16** `design/cross-platform/screens/T-tv-servers.jsx:149` — T Android TV · Android TV · provider and server on Home · Update failed — D-pad: focus on Update, OK tries again; the warning does not take focus; ↓ into the list. Enter: OK on the Update icon to the right of Auto, or a scheduled update failed; leave: ↓ — the list; → — Ping all; ↑ — the shelf; Back — the shelf (TV8).; approved 2026-11-16 B-0469
- **TV17** `design/cross-platform/screens/T-tv-servers.jsx:159` — T Android TV · Android TV · provider and server on Home · An empty provider — D-pad: focus on the Update icon above the empty state; ↑ the shelf, it stays where focus left it. Enter: from the shelf → to SecureNet VPN and ↓ — the empty list has nothing to take, focus lands on Update; leave: ↑ or Back — the shelf on SecureNet VPN; ← — the mascot.; approved 2026-11-16 B-0469
- **TV34** `design/cross-platform/screens/T-tv-servers.jsx:174` — T Android TV · Android TV · provider and server on Home · Ten subscriptions, the shelf at the start — D-pad: focus on the mascot; → the shelf with Auto; a tile past the screen edge and a thumb under the shelf say there is more; Example VPN (the selection in effect) is the third. Enter: Home opens with focus on the mascot; leave: → — the shelf on Auto; ↑ — navigation; Back — the Exit dialog (TV7).; unmarked
- **TV35** `design/cross-platform/screens/T-tv-servers.jsx:200` — T Android TV · Android TV · provider and server on Home · Focus on the tenth tile — D-pad: the row has travelled to the end and stopped, focus has reached its tile; → «+»; ← the row travels back under the focus (holding — key repeat, the list waits 300 ms of rest); the long name is cut on the tile and whole in the head; ↓ into the Finland list. Enter: from TV34 → onto the shelf and → to the tenth tile (or hold →); leave: ← — the row travels back; ↓ — the Finland list; ↑ — navigation; Back — the mascot.; built test/golden/goldens/tv_home_tv35_dark.png
- **TV59** `design/cross-platform/screens/T-tv-servers.jsx:441` — T Android TV · Android TV · provider and server on Home · A long name under the D-pad — your own server with a name longer than the row, mid-marquee: 1 s after focus arrives the name travels left to the end, holds 1.5 s, returns to the start in 300 ms, waits 1 s and again, while focus stays; the hidden edges fade into the fill. A dashed arrow under the name is a page mark, not the TV. Rows not in focus — with an ellipsis; with motion off there is no marquee (K32); built test/golden/goldens/tv_home_tv59_dark.png
- **TV50** `design/cross-platform/screens/T-tv-servers.jsx:288` — T Android TV · Android TV · options and delete · My own servers, D-pad on the Office row — your own server: a long OK (or the remote’s Menu key) opens its menu on the row (TV51); there is no visible ⋮, the row has only ★ and the ping, like any other. OK — select the server; → ★, the ping. Enter: the My own servers tile, ↓ into the list; Back — the shelf on My own servers; built test/golden/goldens/tv_options_tv50_dark.png
- **TV51** `design/cross-platform/screens/T-tv-servers.jsx:299` — T Android TV · Android TV · options and delete · A long OK on Office — menu F18 on the row, 8 from its right edge, above it: under it would pass the bottom of the safe area. The row is raised with no ring, the ring is in the menu. D-pad: ↑↓ Rename, Edit config, Share, Delete (the item under the D-pad is surface3 and the ring); OK: Rename — the K34 typing overlay with the name, Edit config — screen TV162 (B-0691, a proposal), Share — screen TV58, Delete — dialog TV52; Back closes the menu, the ring on the Office row; built test/golden/goldens/tv_options_tv51_dark.png
- **TV52** `design/cross-platform/screens/T-tv-servers.jsx:308` — T Android TV · Android TV · options and delete · Delete server? — F13, the name in scope, Cancel in focus (as TV7). D-pad: → Delete; OK on Cancel or Back — close, the ring on the Office row; OK on Delete — the server is deleted (TV53); built test/golden/goldens/tv_options_tv52_dark.png
- **TV53** `design/cross-platform/screens/T-tv-servers.jsx:324` — T Android TV · Android TV · options and delete · The server is deleted — no toast: the rows closed up, the ring straight on Helsinki VPS, the row that took Office’s place (the last in the list deleted — onto the row above it; the last in the country — onto the first row of the next). D-pad: as in the list; built test/golden/goldens/tv_options_tv53_dark.png
- **TV54** `design/cross-platform/screens/T-tv-servers.jsx:334` — T Android TV · Android TV · options and delete · The last config is deleted — no toast: Home is empty (K3), the ring straight on Add configuration, the same Home as TV6. The last provider leaves the same way; built test/golden/goldens/tv_options_tv54_dark.png
- **TV55** `design/cross-platform/screens/T-tv-servers.jsx:358` — T Android TV · Android TV · options and delete · SpeedyVPN, the traffic is used up, a long OK on its tile — menu F18 under the tile, its left edge on the tile, over the head; the tile is raised with no ring. D-pad: ↑↓ Details, Delete; OK: Details — the subscription’s details, a screen under Home, Delete — TV56; Back — the menu closed, the ring on the SpeedyVPN tile; built test/golden/goldens/tv_home_tv55_dark.png
- **TV56** `design/cross-platform/screens/T-tv-servers.jsx:369` — T Android TV · Android TV · options and delete · Delete provider? — F13: «Its servers and routing group are deleted too.», the name in scope, Cancel in focus. D-pad: → Delete; OK on Cancel or Back — the ring on the SpeedyVPN tile; OK on Delete — the provider is deleted (TV57); built test/golden/goldens/tv_home_tv56_dark.png
- **TV57** `design/cross-platform/screens/T-tv-servers.jsx:388` — T Android TV · Android TV · options and delete · SpeedyVPN is deleted. Auto takes the focus and opens under the shelf. The choice in force stays on Example VPN.; built test/golden/goldens/tv_home_tv57_dark.png
- **TV58** `design/cross-platform/screens/T-tv-servers.jsx:396` — T Android TV · Android TV · options and delete · Share of your own server — a screen under Home: a K29 code for the phone’s camera, the link whole, no Copy and no Share. Nothing to choose: the ring on «Home» in the bar; OK or Back — Home, the ring on the Office row; built test/golden/goldens/tv_options_tv58_dark.png
- **TV162** `design/cross-platform/screens/T-tv-edit-config.jsx:14` — T Android TV · Android TV · edit an own server's config · Edit config for Home router — OK on Edit config in its menu (TV51): a screen under Home that waits for the new config from another device, as Receive from another device (TV19): the server it replaces as a card, its address now, the steps for the other device, the code. No editor: a room sees the screen, so no key stands on it (B-0648), and a D-pad cannot type a config. D-pad: the ring on «Home» in the bar; OK or Back — Home, the ring on the Home router row; built test/golden/goldens/tv_edit_config_tv162_dark.png
- **TV163** `design/cross-platform/screens/T-tv-edit-config.jsx:23` — T Android TV · Android TV · edit an own server's config · The new config arrived — TV152's Server block without the text: the name stays the user's, the address is the new one; Save at the band's end in focus. D-pad: OK — the server is replaced in place and Home returns, the ring on its row; while connected to it, the app reconnects by itself; ← «Home» in the bar; Back — F13 «Discard changes?», Cancel in focus; built test/golden/goldens/tv_edit_config_tv163_dark.png
- **TV164** `design/cross-platform/screens/T-tv-edit-config.jsx:31` — T Android TV · Android TV · edit an own server's config · What arrived cannot replace the server — three servers in one text: the listener closes and a new code opens with a full two minutes, the reason in danger-fg under the steps, as TV49 says a file did not read (also «unsupported format», «Already in My own servers»); another send replaces it. D-pad: as TV162; built test/golden/goldens/tv_edit_config_tv164_dark.png
- **TV63** `design/cross-platform/screens/T-tv-servers.jsx:415` — T Android TV · Android TV · subscription details · SpeedyVPN subscription details, a screen under Home — OK on Details in the tile’s menu (TV55). The title is the provider’s name, as for a licence’s text (TV41). In the lead, that the subscription is there: the address masked, with no reveal and no copy, the server count — it does not take focus. In main, what is in effect, first: Update (F1 secondary with the word) and Interval, then ROUTING PROFILE and DNS. TLS fingerprint is not carried over: on TV it is a shared setting, Settings › Connection, with no per-provider choice (the person’s decision 2026-11-23; TV158, TV66). D-pad: the screen opens on Update (OK — update, a loader in the button); ↓ Interval (←→ select at once, as on the phone); ↓ the profile block, ↓ the DNS block — reading stops; ↑ from Update — «Home» in the bar; Back and «Home» — the SpeedyVPN tile; built test/golden/goldens/tv_home_tv63_dark.png
- **TV64** `design/cross-platform/screens/T-tv-servers.jsx:423` — T Android TV · Android TV · subscription details · The DNS block — a reading stop: a hover fill and a ring outside the block, the column has travelled to the end and holds the block whole; OK does nothing. Addresses are code-s, they wrap on tokens and are not cut, so the blocks’ length is the provider’s. D-pad: ↑ — the profile block, another ↑ — Interval; Back — the SpeedyVPN tile; built test/golden/goldens/tv_home_tv64_dark.png
- **TV65** `design/cross-platform/screens/T-tv-servers.jsx:433` — T Android TV · Android TV · subscription details · The update failed — the TV16 warning under the Updates block, it stays until the next update and does not take focus; the D-pad stays on Update, OK tries again. ↓ Interval; Back — the SpeedyVPN tile; built test/golden/goldens/tv_home_tv65_dark.png
- **TV81** `design/cross-platform/screens/T-tv-servers.jsx:217` — T Android TV · Android TV · K33 shelf in Russian · Shelf in Russian, focus on the mascot. On the selected Favourites Auto, only Ping all is on the right. D-pad: → onto the shelf, ↑ into navigation.; built test/golden/goldens/tv_home_tv81_dark.png
- **TV82** `design/cross-platform/screens/T-tv-servers.jsx:253` — T Android TV · Android TV · K33 shelf in Russian · A long subscription name in focus. Mid-marquee in the tile, the full name in the title. Update and Ping all to the right of Авто. D-pad: ←→ between the tiles, ↓ or OK into the list.; built test/golden/goldens/tv_home_tv82_dark.png
- **TV83** `design/cross-platform/screens/T-tv-servers.jsx:254` — T Android TV · Android TV · K33 shelf in Russian · Ping all in focus. The subscription’s Auto stays selected, the ring takes only the button, with a pulse. D-pad: ← to Update, another ← to Авто; ↑ onto the open tile, ↓ into the list. OK starts the measurement and leaves focus on the button, which becomes the stop while it runs (TV15).; built test/golden/goldens/tv_home_tv83_dark.png
- **TV208** `design/cross-platform/screens/T-tv-servers.jsx:233` — T Android TV · Android TV · K33 shelf in Russian · A subscription with 22 minutes left, D-pad on its tile: the count in two lines beside the ping, the tile’s size as it was; the head says the same words. D-pad: ←→ between the tiles, ↓ or OK into the list.; approved 2026-12-27 #1237
- **TV18** `design/cross-platform/screens/T-tv-link.jsx:6` — T Android TV · Android TV · device link and add a config · Add a config (the «+» tile or an empty Home) — D-pad: ↑↓ Receive from phone or computer / Import from file / Type a link; OK opens; ↑ from the first row — «Home» in the bar; Back — Home, focus on «+»; built test/golden/goldens/tv_add_tv18_dark.png
- **TV20** `design/cross-platform/screens/T-tv-link.jsx:36` — T Android TV · Android TV · device link and add a config · Type a link — the K34 typing overlay over TV18, a panel across the safe area: a long link wraps on tokens, the panel grew to the top of the safe area, the field scrolls inside and shows the end with the caret. D-pad: on the keyboard; ← → move the caret, where the D-pad is on the field. Done with a link that can be read — step 2.2 of K7 (TV21); with one that cannot — the overlay stays, «This link could not be read»; on an empty one — as Cancel. The first Back hides the keyboard (Cancel and Save, as TV48), the second — TV18 on the «Type a link» row, what was typed is not kept; built test/golden/goldens/tv_add_tv20_dark.png
- **TV49** `design/cross-platform/screens/T-tv-link.jsx:44` — T Android TV · Android TV · device link and add a config · The file could not be read — TV18 again, focus on Import from file, a message as the second line of the row in danger-fg: «This file could not be read». D-pad: OK — choose a file again; ↑↓ the other ways, the message leaves; Back — Home, focus on «+»; built test/golden/goldens/tv_add_tv49_dark.png
- **TV19** `design/cross-platform/screens/T-tv-link.jsx:17` — T Android TV · Android TV · device link and add a config · Receive from phone or computer — D-pad: nothing to choose on the screen, focus on «Add configuration» in the bar (OK = Back, the link closes); a config arrived — on its own to step 2.2 of K7 — a confirmation with no config text (TV152–TV154, B-0648); built test/golden/goldens/tv_add_tv19_dark.png
- **TV71** `design/cross-platform/screens/T-tv-link.jsx:26` — T Android TV · Android TV · device link and add a config · Receiving (B-0553) — a computer proved the code, the config is coming: in the QR’s place a card with a loader and «Receiving from DESKTOP-4F7K2QX», the line under the QR, the address and the code are 0.4, no timer (the listener is paused, and «Closes in» was jumping to 2:00). D-pad: focus on «Add configuration» in the bar (OK = Back — the link is closed, the transfer is dropped); it arrived — on its own to step 2.2 of K7 — a confirmation with no config text (TV152–TV154, B-0648); built test/golden/goldens/tv_add_tv71_dark.png
- **TV21** `design/cross-platform/screens/T-tv-link.jsx:52` — T Android TV · Android TV · device link and add a config · A config arrived, step 2.2 of K7 — D-pad: ↑↓ Supported formats, Add (in focus, OK adds); ↑ — «Home» in the bar; Back or «Home» — the dialog «Stop adding?» (F13). B-0648 (approved 2026-12-06): a config sent by Send to TV is not an editor with the text, it is the confirmation TV152–TV154; built test/golden/goldens/tv_add_tv21_dark.png
- **TV152** `design/cross-platform/screens/T-tv-link.jsx:69` — T Android TV · Android TV · device link and add a config · B-0648 (approved 2026-12-06) — a config for your own AmneziaWG server arrived by Send to TV: instead of the TV21 editor, a confirmation, as for an outside link (TV86, B-0574): in main only the Server block — the name, the K8 protocol and the address (endpoint), no PrivateKey, PresharedKey or the rest of the text, no Connection; Add at the right edge of the bar. The screen is visible to the room. D-pad: focus on Add (OK — add the server and return to Home); ↓ the Server block (a reading stop); ← «Home» in the bar; Back or «Home» — «Stop adding?» (F13), as TV21: the link is closed, the config will not arrive again on its own; built test/golden/goldens/tv_add_tv152_dark.png
- **TV153** `design/cross-platform/screens/T-tv-link.jsx:72` — T Android TV · Android TV · device link and add a config · B-0648 (approved 2026-12-06) — a server link arrived by Send to TV: the Server block, as on TV86 (B-0574) — name, protocol, address, security, SNI; the UUID, password and keys are not shown, no Connection and no TLS fingerprint (TV66). D-pad: as TV152; built test/golden/goldens/tv_add_tv153_dark.png
- **TV154** `design/cross-platform/screens/T-tv-link.jsx:75` — T Android TV · Android TV · device link and add a config · B-0648 (approved 2026-12-06) — a subscription arrived by Send to TV: a masked line with no reveal and no copy, as on TV85 (B-0574); for http — a yellow frame and a warning, as there. D-pad: focus on Add (OK — the subscription loads, step 3, then TV84); ← «Home» in the bar; Back or «Home» — «Stop adding?», as TV21; built test/golden/goldens/tv_add_tv154_dark.png
- **TV155** `design/cross-platform/screens/T-tv-link.jsx:119` — T Android TV · Android TV · device link and add a config · B-0670 (approved 2026-12-06) — the text of a config sent by Send to TV holds several server links: the same confirmation as TV152–TV154, the Server block became a list. Above the list an overline with the K10 count «7 servers» (the row is already there), it stays put while the list scrolls; a server row is F19: the name over the K8 protocol (with an unencrypted mark on socks), the address in code-s on the right, wrapping on tokens and not cut. No keys, UUIDs, passwords or link text: the room can see the screen. A fade at the bottom — there are rows further on. D-pad: focus on Add (OK — add every server and return to Home); ↓ the first row; ← «Home» in the bar; Back or «Home» — «Stop adding?», as TV21; built test/golden/goldens/tv_add_tv155_dark.png
- **TV156** `design/cross-platform/screens/T-tv-link.jsx:122` — T Android TV · Android TV · device link and add a config · B-0670 (approved 2026-12-06) — the D-pad went through the list to the last server: each row is a reading stop (a fill and a ring, OK does nothing), the list scrolls, holding the focused row above the fade; at the end the fade leaves, the count stays at the top. D-pad: ↑↓ the rows; ↑ from the first — Add; ← «Home» in the bar; Back or «Home» — «Stop adding?»; built test/golden/goldens/tv_add_tv156_dark.png
- **TV157** `design/cross-platform/screens/T-tv-link.jsx:129` — T Android TV · Android TV · device link and add a config · B-0675 (a proposal, second round) — TV155 with the security word in the K8 protocol line, on the longest cases: «vless reality xhttp» on a long name, «trojan tls httpupgrade», «vless tls ws», «vmess tls grpc» — the security word in the protocol’s colour, the transport in muted-fg; hysteria2 and ss with no word (the protocol itself sets the protection); VLESS with no TLS and no VLESS encryption («Office») — no word, with an unencrypted mark, like socks. No row is cut: beside the address (up to half the width) the protocol line has 250, the longest needs 158. The rules are on K8, the security word. D-pad: as TV155; built test/golden/goldens/tv_add_tv157_dark.png
- **TV84** `design/cross-platform/screens/T-tv-link.jsx:134` — T Android TV · Android TV · device link and add a config · Subscription added, step 4 of K7 (B-0574) — two columns as in TV63: in the lead the K7 summary and the masked subscription address (no reveal and no copy, always in view, they do not take focus), in main the TV63 blocks (Updates, Routing profile, DNS), a Done button at the right edge of the bar (as Send on TV28). Rejected: one column in main with Done at the bottom — focus on Done took the summary and the address off the top of the screen, and the remote could not scroll back to them. D-pad: focus on Done (OK — Home); ← «Home» in the bar; ↓ Update, ↓ Interval (←→ select at once), ↓ Routing profile (a reading stop), ↓ DNS; Back — Home; built test/golden/goldens/tv_add_tv84_dark.png
- **TV85** `design/cross-platform/screens/T-tv-link.jsx:142` — T Android TV · Android TV · device link and add a config · An outside subscription link (B-0574) — the K7 confirmation for TV: in main a masked subscription line with no reveal and no copy (as on TV63: nowhere to copy to, the screen is the whole room; for http — a yellow frame and a warning), an Add button at the right edge of the bar. Until the screen has drawn, input is held, so a stray OK does not add the link. D-pad: focus on Add (OK — the subscription loads); ← «Home» in the bar; Back or «Home» — close without adding; built test/golden/goldens/tv_add_tv85_dark.png
- **TV86** `design/cross-platform/screens/T-tv-link.jsx:151` — T Android TV · Android TV · device link and add a config · An outside server link (B-0574) — the K7 confirmation for TV: in main only the Server block (no Connection and no TLS fingerprint — on TV that is a shared setting, TV66), as a reading stop when the fields are long; an Add button at the right edge of the bar, so Name and Address are in view from the top of the screen. D-pad: focus on Add (OK — add the server and return to Home); ↓ the Server block (a stop for reading and scrolling); ← «Home» in the bar; Back or «Home» — close without adding; built test/golden/goldens/tv_add_tv86_dark.png
- **TV173** `design/cross-platform/screens/T-tv-link.jsx:158` — T Android TV · Android TV · device link and add a config · #933 — TV86 with a link that turns the certificate check off: K8’s mark after the protocol, muted-fg. The mark takes no focus and OK on Add adds the server as any other. D-pad: as TV86; built test/golden/goldens/tv_add_tv173_dark.png
- **TV22** `design/cross-platform/screens/T-tv-link.jsx:161` — T Android TV · Android TV · device link and add a config · The code is closed (time ran out, or three wrong codes) — D-pad: «New code» in focus (a new port and key); ↑ — «Add configuration» in the bar; Back — the ways; built test/golden/goldens/tv_add_tv22_dark.png
- **TV69** `design/cross-platform/screens/T-tv-link.jsx:170` — T Android TV · Android TV · device link and add a config · No network (B-0551) — the TV has no address on Wi-Fi or Ethernet, the code did not open: in the QR’s place the TV22 card with wifi_off, «No network connection» and «Connect the TV to Wi-Fi or Ethernet». It was: «Connection closed» at once. D-pad: «New code» in focus (OK — open again, when there is a network; with no network — the same card); ↑ — «Add configuration» in the bar; Back — the ways; built test/golden/goldens/tv_add_tv69_dark.png
- **TV29** `design/cross-platform/screens/T-tv-link.jsx:180` — T Android TV · Android TV · device link and add a config · Sending the report — D-pad: nothing to choose, focus on «Diagnostics» in the bar (OK = Back, the link closes); a phone or computer accepted — on its own to TV30; built test/golden/goldens/tv_send_tv29_dark.png
- **TV72** `design/cross-platform/screens/T-tv-link.jsx:191` — T Android TV · Android TV · device link and add a config · Sending (B-0553) — a phone proved the code, the report is going: in the QR’s place a card with a loader and «Sending to Pixel 8», the line under the QR, the address and the code are 0.4, no timer. D-pad: focus on «Diagnostics» in the bar (OK = Back — the link is closed, the send is dropped); it accepted — on its own to TV30; built test/golden/goldens/tv_send_tv72_dark.png
- **TV30** `design/cross-platform/screens/T-tv-link.jsx:208` — T Android TV · Android TV · device link and add a config · Sent — D-pad: focus on «Diagnostics» in the bar; OK and Back — to the diagnostics result; built test/golden/goldens/tv_send_tv30_dark.png
- **TV70** `design/cross-platform/screens/T-tv-link.jsx:200` — T Android TV · Android TV · device link and add a config · No network on Send (B-0551) — the same card as TV69, in the QR’s place; what is going out stands on the left. The same on the screens that send logs and routes (TV33, TV36). D-pad: «New code» in focus; ↑ — «Diagnostics» in the bar; Back — the diagnostics result; built test/golden/goldens/tv_send_tv70_dark.png
- **TV33** `design/cross-platform/screens/T-tv-link.jsx:219` — T Android TV · Android TV · device link and add a config · Sending the logs — D-pad: «Hide app names» in focus (OK toggles, the code does not change); ↑ — «Logs» in the bar; Back — Logs; built test/golden/goldens/tv_send_tv33_dark.png
- **TV23** `design/cross-platform/screens/T-tv-settings.jsx:9` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, Interface — a plain list with no blocks: Language and App theme with a value and ›, Reduce motion — a switch. D-pad: ↑↓ the rows; OK (or →) on Language — the choice in place (TV24), on App theme — the same (TV106); OK on Reduce motion toggles; ← the sections; ↑ from the first row — navigation in the lead; built test/golden/goldens/tv_settings_tv23_dark.png
- **TV93** `design/cross-platform/screens/T-tv-settings.jsx:17` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, Interface, Reduce motion on — D-pad on the Reduce motion row (Reduce motion, K40): OK toggles, Home is in the new look at once; ↑ App theme; built test/golden/goldens/tv_settings_tv93_dark.png
- **TV119** `design/cross-platform/screens/T-tv-settings.jsx:28` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, Interface per K43 — no Home style (TV Home is one), a Connect button row with the value Power Comet (the default on TV); D-pad on it, OK opens the choice; built test/golden/goldens/tv_settings_tv119_dark.png
- **TV120** `design/cross-platform/screens/T-tv-settings.jsx:34` — T Android TV · Android TV · Settings, diagnostics and Info · Connect button — the looks in place with thumbnails, Power Comet in effect, D-pad on Glitch Dog: moving changes nothing, OK applies; built test/golden/goldens/tv_settings_tv120_dark.png
- **TV24** `design/cross-platform/screens/T-tv-settings.jsx:38` — T Android TV · Android TV · Settings, diagnostics and Info · OK on Language — the choice opened in place, in main: above it «Interface» (where Back and ← lead) and a title; the sections in the lead, Interface marked. D-pad: ↑↓ the six languages (the one in effect is marked with a radio and in focus on entry); OK applies and returns to the Language row; Back and ← — to the row with no change; ↑ from the first — nowhere; built test/golden/goldens/tv_settings_tv24_dark.png
- **TV106** `design/cross-platform/screens/T-tv-settings.jsx:42` — T Android TV · Android TV · Settings, diagnostics and Info · OK on App theme — four themes in place, under «Interface» and a title, each with a swatch of its colour at the start (K14). D-pad: it moved down onto Light Rose — moving changes nothing, Dark is in effect; OK applies the theme at once and returns to the App theme row; Back and ← — with no change; built test/golden/goldens/tv_settings_tv106_dark.png
- **TV175** `design/cross-platform/screens/T-tv-settings.jsx:237` — T Android TV · Android TV · Settings, diagnostics and Info · #934 — Settings › Connection, the D-pad on Share HWID with providers: K15’s switch, on by default, between Start automatically and Change HWID. D-pad: OK — on, it asks first (TV206); off, it turns on in place, no toast; ↑ — Start automatically; ↓ — Change HWID (TV204); ← and Back — the sections; built test/golden/goldens/tv_settings_tv175_dark.png
- **TV204** `design/cross-platform/screens/T-tv-settings.jsx:238` — T Android TV · Android TV · Settings, diagnostics and Info · #1179 — ↓ from TV175: Change HWID, the number in force as its second line, to read off the screen; no copy, a TV has nothing to paste it into. D-pad: OK — asks first (TV205); ↑ — Share HWID with providers; ↓ — TLS fingerprint; built test/golden/goldens/tv_settings_tv204_dark.png
- **TV205** `design/cross-platform/screens/T-tv-settings.jsx:239` — T Android TV · Android TV · Settings, diagnostics and Info · #1179 — OK on Change HWID: the dialog. D-pad: on Cancel; → Change. OK on Change — back on the row, the new number in its second line; Cancel and Back — the row, unchanged; built test/golden/goldens/tv_settings_tv205_dark.png
- **TV206** `design/cross-platform/screens/T-tv-settings.jsx:240` — T Android TV · Android TV · Settings, diagnostics and Info · #1179 — OK on the switch while it is on: the dialog. D-pad: on Cancel; → Turn off. OK on Turn off — back on the switch, off (TV207); Cancel and Back — the switch, on; approved 2026-12-25 #1179
- **TV207** `design/cross-platform/screens/T-tv-settings.jsx:241` — T Android TV · Android TV · Settings, diagnostics and Info · #1179 — not shared: the switch is off, Change HWID keeps the number. D-pad: on the switch, OK turns it on, with no question; approved 2026-12-25 #1179
- **TV66** `design/cross-platform/screens/T-tv-settings.jsx:62` — T Android TV · Android TV · Settings, diagnostics and Info · OK on TLS fingerprint in Connection (TV158) — the choice in place, as for the language (TV24): under «Connection» and a title, «From the server» and the K15 names at Engine Auto, K16 choice rows, the one in effect marked with a radio. The list is longer than the column and runs under its bottom into a fade. A shared setting, with no per-provider choice (the person’s decision 2026-11-23). D-pad: the level opens on the one in effect; ↑↓ through the names, the list scrolls with the focus; OK applies and returns to the TLS fingerprint row; Back and ← — to the row with no change; built test/golden/goldens/tv_settings_tv66_dark.png
- **TV25** `design/cross-platform/screens/T-tv-settings.jsx:69` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, Routing — a plain list with no blocks and no overlines. D-pad: ↑↓ Routing mode › (the choice in place, TV107), Ads and trackers (OK toggles), Split tunneling › (screen TV60), DNS server › (the choice in place, TV39); ← the sections; built test/golden/goldens/tv_settings_tv25_dark.png
- **TV107** `design/cross-platform/screens/T-tv-settings.jsx:66` — T Android TV · Android TV · Settings, diagnostics and Info · OK on Routing mode — two modes in place, under «Routing» and a title; All through VPN is in effect, D-pad on Selected only. OK applies and returns to the Routing mode row; Back and ← — with no change; built test/golden/goldens/tv_settings_tv107_dark.png
- **TV39** `design/cross-platform/screens/T-tv-settings.jsx:46` — T Android TV · Android TV · Settings, diagnostics and Info · OK on DNS server — the K19 choice in place, under «Routing» and a title; Custom last, its own address on the second line. D-pad: ↑↓ the servers and Custom; OK on a ready one applies and returns to the DNS server row; OK on Custom — the typing overlay (TV46); Back and ← — to the row with no change; built test/golden/goldens/tv_settings_tv39_dark.png
- **TV46** `design/cross-platform/screens/T-tv-settings.jsx:50` — T Android TV · Android TV · Settings, diagnostics and Info · DNS server in place, OK on Custom, no address of its own yet — the typing overlay over the page: «DNS server», an empty field with a placeholder, under it the K19 format line. D-pad: on the keyboard. Done (or Save with no keyboard) with an address that can be read selects Custom and returns to the DNS server row in Routing; on an empty one — as Cancel: to the Custom row, the choice does not change; the first Back hides the keyboard, the second — as Cancel; built test/golden/goldens/tv_settings_tv46_dark.png
- **TV47** `design/cross-platform/screens/T-tv-settings.jsx:56` — T Android TV · Android TV · Settings, diagnostics and Info · DNS server, Done or Save with an address that cannot be read — the overlay stays: a danger ring and «Not a DNS server address» in the message line, the keyboard in place (after Save it comes back on its own); typing clears the error. The first Back hides the keyboard, the second or Cancel close: Custom is not selected, the saved address is the previous one; built test/golden/goldens/tv_settings_tv47_dark.png
- **TV60** `design/cross-platform/screens/T-tv-settings.jsx:87` — T Android TV · Android TV · Settings, diagnostics and Info · Split tunneling, a screen under Settings — from the Split tunneling row in Routing. In the lead «Hide system apps» (checkbox F3, on by default, not remembered) and under it the rule type — the choice rows «Bypass VPN» and «Through VPN», like the Standard lists; Routing mode is All through VPN, so the screen opened on Bypass VPN. In main the apps by name in one F19 block under the overline «Choose apps», checked ones do not rise; the ones in the Bypass VPN list are checked. Twitch is in Through VPN: «Moves from Through VPN», checking it moves it. D-pad: the screen opens on the first row, here it is on Spotify; ↑↓ through the rows (one per press, holding — key repeat), OK sets or clears the check, the row does not leave; ← — the lead row the D-pad left (the first time — the type in effect); ↑ from the first row — «Settings» in the bar; Back and «Settings» — to the Split tunneling row; the ticks take hold together; built test/golden/goldens/tv_settings_tv60_dark.png
- **TV61** `design/cross-platform/screens/T-tv-settings.jsx:96` — T Android TV · Android TV · Settings, diagnostics and Info · «Hide system apps» is off — D-pad on it: the list is every package by name, system ones among the apps (Chromecast built-in — what a cast from the phone goes through; it has nothing you can launch). The list starts again from the top. D-pad: OK — hide again; ↓ — the rule type; → — the first row of the list; ↑ — «Settings» in the bar; Back — to the Split tunneling row; built test/golden/goldens/tv_settings_tv61_dark.png
- **TV67** `design/cross-platform/screens/T-tv-settings.jsx:105` — T Android TV · Android TV · Settings, diagnostics and Info · ↓ from «Bypass VPN» onto «Through VPN» — moving changes nothing: the ring and the hover fill are on «Through VPN», the radio and the list stay on Bypass VPN. Rejected: segments — arrows on them change the choice, and → to the list would switch the type on the way. D-pad: OK — select (TV68); ↑ — «Bypass VPN», another ↑ — «Hide system apps»; → — the first row of the list; Back — to the Split tunneling row; built test/golden/goldens/tv_settings_tv67_dark.png
- **TV68** `design/cross-platform/screens/T-tv-settings.jsx:114` — T Android TV · Android TV · Settings, diagnostics and Info · OK on «Through VPN» — the radio moved, the list was read again: the same rows in the same order, Twitch is checked, and Kodi, Plex and VLC are in Bypass VPN: «Moves from Bypass VPN», checking one moves it. Focus stayed on the pressed row. D-pad: ↑ «Bypass VPN» (OK — switch back); → — the first row of the list; Back — to the Split tunneling row; built test/golden/goldens/tv_settings_tv68_dark.png
- **TV181** `design/cross-platform/screens/T-tv-settings.jsx:129` — T Android TV · Android TV · Settings, diagnostics and Info · Ads and trackers just turned on, its geo file is coming — «Downloading…», the bar and the size as the row’s second line. No toast yet. D-pad: stays on the row; ↑↓ and ← as in TV25; OK turns the preset off and the line goes; built test/golden/goldens/geo_file_wait_tv181_dark.png
- **TV182** `design/cross-platform/screens/T-tv-settings.jsx:130` — T Android TV · Android TV · Settings, diagnostics and Info · The geo file is there — the line is gone, the rule takes hold by itself and the D-pad stays on the row; built test/golden/goldens/geo_file_wait_tv182_dark.png
- **TV183** `design/cross-platform/screens/T-tv-settings.jsx:131` — T Android TV · Android TV · Settings, diagnostics and Info · The geo file did not come — the reason in danger as the row’s second line; no toast, the preset stays on. D-pad: stays on the row; OK turns the preset off, OK again turns it on and fetches the file; built test/golden/goldens/geo_file_wait_tv183_dark.png
- **TV26** `design/cross-platform/screens/T-tv-settings.jsx:134` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, Announcements — a plain list of switches. D-pad: ↑↓ the providers, OK toggles; ← the sections; approved 2026-12-01 B-0593
- **TV27** `design/cross-platform/screens/T-tv-settings.jsx:142` — T Android TV · Android TV · Settings, diagnostics and Info · Settings, About — a plain list: versions to read, with no focus, then the Telegram group's address, also with no focus; Collect diagnostics and Open-source licences — rows with ›. D-pad: on Collect diagnostics, OK — diagnostics (TV37); ↓ — Open-source licences, OK — their screen (TV40, flow N); ← the sections; built test/golden/goldens/tv_settings_tv27_dark.png
- **TV37** `design/cross-platform/screens/T-tv-settings.jsx:171` — T Android TV · Android TV · Settings, diagnostics and Info · Diagnostics, step 1 — D-pad: ↑↓ the providers (OK sets the radio and moves focus to Run), Check addresses (OK expands), Run; ↑ from the first row — «Settings» in the bar; Back — About; built test/golden/goldens/tv_settings_tv37_dark.png
- **TV45** `design/cross-platform/screens/T-tv-settings.jsx:182` — T Android TV · Android TV · Settings, diagnostics and Info · Diagnostics, step 1, OK on a check address — the K34 typing overlay over TV37: the screen under a scrim, a «Check addresses» panel with the field in focus sits on the system keyboard. D-pad: on the keyboard; ← → move the caret, where the D-pad is on the field; ↑ ↓ nowhere. Done writes and closes, focus — on that address’s row; the first Back hides the keyboard (TV48); built test/golden/goldens/tv_settings_tv45_dark.png
- **TV48** `design/cross-platform/screens/T-tv-settings.jsx:192` — T Android TV · Android TV · Settings, diagnostics and Info · The first Back over TV45 — the system hid the keyboard, the panel stays with what was typed and in the same place, under the field Cancel and Save, focus on Save. D-pad: ← → Cancel / Save; ↑ — the field, OK on it brings the keyboard back (TV45); OK on Save writes, as Done; Cancel and a second Back close without writing — the address stays the previous one; focus — on that address’s row; built test/golden/goldens/tv_settings_tv48_dark.png
- **TV38** `design/cross-platform/screens/T-tv-settings.jsx:204` — T Android TV · Android TV · Settings, diagnostics and Info · Diagnostics, step 2, the run — D-pad: Stop in focus (OK — stop and go to the result); ← «Settings»: that also stops and leads to the result; Back — the same; built test/golden/goldens/tv_settings_tv38_dark.png
- **TV28** `design/cross-platform/screens/T-tv-settings.jsx:218` — T Android TV · Android TV · Settings, diagnostics and Info · Diagnostics, step 3, the result — D-pad: «Send» in focus, OK — the «Send to another device» link (TV29); ← «Settings» in the bar; ↓ the list (scroll); Back or «Settings» — «Discard the report?»; built test/golden/goldens/tv_settings_tv28_dark.png
- **TV31** `design/cross-platform/screens/T-tv-settings.jsx:245` — T Android TV · Android TV · Settings, diagnostics and Info · Info — D-pad: the rows Logs and Routing Inspector — in the lead under the navigation, like the Settings sections; ↑↓ through them, OK opens; ↑ from Logs — navigation; card K22 in main does not take focus; built test/golden/goldens/tv_info_tv31_dark.png
- **TV174** `design/cross-platform/screens/T-tv-settings.jsx:252` — T Android TV · Android TV · Settings, diagnostics and Info · #933 — TV31 on a server whose certificate is not checked: K8’s mark after the protocol in the K22 card, which takes no focus. D-pad: as TV31; built test/golden/goldens/tv_info_tv174_dark.png
- **TV32** `design/cross-platform/screens/T-tv-settings.jsx:262` — T Android TV · Android TV · Settings, diagnostics and Info · Logs, the D-pad has moved up into the bar — D-pad: focus on «Info» (OK = Back — to Info, focus on the Logs row); → Send (the device link, TV33); ↓ the level (←→ Off / Errors / Info / Debug), then the rows, scrolling. The screen opens with focus on the level; built test/golden/goldens/tv_info_tv32_dark.png
- **TV36** `design/cross-platform/screens/T-tv-settings.jsx:283` — T Android TV · Android TV · Settings, diagnostics and Info · Routing Inspector — D-pad: the screen opens on the outcome tab in effect (All); ←→ the tabs, the list follows at once; ↓ the rows, scrolling; ↑ — the bar: «Info», → Send (the device link, with «Hide app names», as TV33); Back — Info; built test/golden/goldens/tv_info_tv36_dark.png
- **TV76** `design/cross-platform/screens/T-tv-inspector.jsx:53` — T Android TV · Android TV · Routing Inspector, recording · Routing Inspector before the first recording (B-0577) — Start recording is already at the end of the tab row, as in TV78, the list is the header and «Nothing recorded»; the tabs and Send are off. D-pad: focus on Start recording in the tab row (the only stop); ↑ — «Info» in the bar; Back — Info; built test/golden/goldens/tv_info_tv76_dark.png
- **TV77** `design/cross-platform/screens/T-tv-inspector.jsx:54` — T Android TV · Android TV · Routing Inspector, recording · Recording is on — at the end of the tab row a dot, «4:48 left» and Stop, the list fills. D-pad: focus on Stop (it took Start’s place); ← the outcome tabs; ↑ — Send in the bar; ↓ the rows; Home on the remote — the recording goes on; built test/golden/goldens/tv_info_tv77_dark.png
- **TV78** `design/cross-platform/screens/T-tv-inspector.jsx:55` — T Android TV · Android TV · Routing Inspector, recording · Recording stopped — «1,284 routes» and Start recording at the end of the tab row; a new recording writes into the same buffer. D-pad: it ended with the screen open — focus on Start recording (in Stop’s place); ↑ — Send (the device link, with «Hide app names», as TV33); Back — Info; built test/golden/goldens/tv_info_tv78_dark.png
- **TV79** `design/cross-platform/screens/T-tv-inspector.jsx:56` — T Android TV · Android TV · Routing Inspector, recording · Back from another app during the recording — the list is full of video and messenger traffic, the view at the end, «2:31 left». D-pad: focus where it was — on Stop; Back — Info; built test/golden/goldens/tv_info_tv79_dark.png
- **TV80** `design/cross-platform/screens/T-tv-inspector.jsx:57` — T Android TV · Android TV · Routing Inspector, recording · Info during the recording — the Routing Inspector row has a second line: a dot and «2:31 left»; outside the app on TV there is no mark. D-pad: focus on Routing Inspector, OK opens the recording screen (TV79); ↑ from Logs — navigation; built test/golden/goldens/tv_info_tv80_dark.png
- **TV104** `design/cross-platform/screens/T-tv-focus.jsx:7` — T Android TV · Android TV · focus at the column’s edges · Focus at the left edge of main — ten subscriptions, D-pad on Auto, the first tile: ring 2 flush, the tile grew to 1.04 and entered the gap toward the lead by 5.4 of the row’s 6 of spare — the ring is whole. Under the shelf, the Auto pool, as in TV13. D-pad: ← the mascot; → Favourites; ↓ the Auto row; built test/golden/goldens/tv_home_tv104_dark.png
- **TV105** `design/cross-platform/screens/T-tv-focus.jsx:12` — T Android TV · Android TV · focus at the column’s edges · Focus at the right edge of main — the same shelf at its end, D-pad on Add, the last tile: the row has stopped, Add’s right edge is on main’s edge, the row’s clip runs on to the screen edge, the ring is whole. Under the shelf, the servers of the tile opened last, as in TV35. D-pad: ← Northern Lights Secure Network; OK — ways to add (TV18); ↑ navigation; built test/golden/goldens/tv_home_tv105_dark.png
- **TV191** `design/cross-platform/screens/S-no-servers.jsx:139` — T Android TV · Android TV · Home, a subscription with no servers · A subscription with no servers — D-pad: focus on Update (OK — TV192); ← Delete (OK — F13, Cancel in focus); ↑ the shelf: its tile, and + adds another; ← from Delete — the navigation; Back — the Exit dialog; built test/golden/goldens/tv_home_tv191_dark.png
- **TV192** `design/cross-platform/screens/S-no-servers.jsx:140` — T Android TV · Android TV · Home, a subscription with no servers · The app tries by itself, or Update was pressed — focus stays on the button; the servers in, the list takes the place and focus goes to Connect; built test/golden/goldens/tv_home_tv192_dark.png
- **TV193** `design/cross-platform/screens/S-no-servers.jsx:141` — T Android TV · Android TV · Home, a subscription with no servers · Too many devices — the provider's words and its support address in text. D-pad: as TV191; built test/golden/goldens/tv_home_tv193_dark.png
- **TV200** `design/cross-platform/screens/S-causes.jsx:71` — T Android TV · Android TV · Home, why there is no VPN · The link is lost, no network. D-pad: focus stays on Connect; OK — disconnects; built test/golden/goldens/home_cause_tv200_dark.png
- **TV202** `design/cross-platform/screens/S-causes.jsx:72` — T Android TV · Android TV · Home, why there is no VPN · Error, the VPN failed to start. D-pad: focus stays on Connect; OK — tries again; built test/golden/goldens/home_cause_tv202_dark.png
- **TV203** `design/cross-platform/screens/S-causes.jsx:73` — T Android TV · Android TV · Home, why there is no VPN · Deleting the provider in use: Cancel in focus, → Delete. After it the focus is on Auto, as in TV57; approved 2026-12-24 #1068
- **TV212** `design/cross-platform/screens/S-update-refused.jsx:91` — T Android TV · Android TV · refused update · Focus starts on Connect. The ellipsis marks a cut reply. The warning takes no focus and stays visible as the shelf folds. Read the full reply in Details.; approved 2026-12-28 #1348
- **TB1** `design/cross-platform/screens/B-tablet-layout.jsx:21` — B Tablet · Tablet · Home, landscape · Home, not connected — a tap on the mascot connects; a tap on a tile opens its servers; a tap on a row selects the server; a swipe on the shelf pages it; built test/golden/goldens/tablet_home_tb1_dark.png
- **TB2** `design/cross-platform/screens/B-tablet-layout.jsx:28` — B Tablet · Tablet · Home, landscape · Home, connected — Auto is selected (surface3), Amsterdam 1 is the tunnel's node («Connected»); the bell has an unread dot; built test/golden/goldens/tablet_home_tb2_dark.png
- **TB3** `design/cross-platform/screens/B-tablet-layout.jsx:53` — B Tablet · Tablet · Home, landscape · A tap on Germany in the countries column — the list has moved to Germany, the column stays; the country in view is surface3; approved 2026-12-01 B-0477
- **TB4** `design/cross-platform/screens/B-tablet-layout.jsx:61` — B Tablet · Tablet · Home, landscape · The Favourites tile — Favourites' Auto is pinned under the head, as a provider's, with no strategy caption (a tap selects it); below, the favourites of every provider, the provider and the protocol on the second line; a tap on ★ removes it; no countries column and no ⋮; approved 2026-12-03 B-0646
- **TB5** `design/cross-platform/screens/B-tablet-layout.jsx:76` — B Tablet · Tablet · Home, landscape · The Auto tile — the row for Auto across all providers, with Update all and Ping all to its right, and nothing under it; approved 2026-12-15 #735
- **TB6** `design/cross-platform/screens/B-tablet-layout.jsx:94` — B Tablet · Tablet · Home, landscape · A long press on Amsterdam 2 — the row is pressed, and under it the F18 menu: Remove from favourites, Check ping; an own server also has Rename, Edit config, Share, Send to TV and Delete; built test/golden/goldens/tablet_home_tb6_dark.png
- **TB7** `design/cross-platform/screens/B-tablet-layout.jsx:102` — B Tablet · Tablet · Home, landscape · Ping all is running (#725, a proposal) — the button reads «Stop» with the ring gauge of the share measured in the icon's slot, named «Stop ping, 1,800 of 4,241», and holds Ping all's width; a tap ends the run; a loader in the ping slot of the ones not measured yet, each giving way to its number or n/a as it lands; the row order does not change; a stopped run leaves the ones not reached as they were; built test/golden/goldens/ping_all_running_tb7_dark.png
- **TB8** `design/cross-platform/screens/B-tablet-layout.jsx:112` — B Tablet · Tablet · Home, landscape · Ten subscriptions, the shelf under a finger — the row has moved by two and a half tiles, cut tiles on both sides, the thumb visible while the row moves; Example VPN (open) is halfway off to the left; approved 2026-12-27 #1237
- **TB9** `design/cross-platform/screens/B-tablet-layout.jsx:127` — B Tablet · Tablet · Home, landscape · No servers — the mascot at 60 % and not pressable, the K3 empty state with «Add configuration» in main, no shelf; built test/golden/goldens/tablet_home_tb9_dark.png
- **TB10** `design/cross-platform/screens/B-tablet-layout.jsx:136` — B Tablet · Tablet · Home, landscape · The provider's ⋮ in the head — the K10 F18 menu: Account, Support, Details, Send to TV, Delete; the same menu by a long press on the tile; approved 2026-12-01 B-0477
- **TB57** `design/cross-platform/screens/B-tablet-layout.jsx:120` — B Tablet · Tablet · Home, subscriptions near their end · Three subscriptions near their end, the shelf in Russian — the count in two lines beside a ping, in one where there is none; every tile 152 × 72; a tap opens the tile's servers; approved 2026-12-27 #1237
- **TB42** `design/cross-platform/screens/B-tablet-layout.jsx:351` — B Tablet · Tablet · Home, search · Search inside the open provider, the keyboard up — the shelf and the head give way to the results; built test/golden/goldens/tablet_home_tb42_dark.png
- **TB43** `design/cross-platform/screens/B-tablet-layout.jsx:360` — B Tablet · Tablet · Home, search · Search across every server from the Auto tile — results by country, each naming its provider; built test/golden/goldens/tablet_home_tb43_dark.png
- **TB20** `design/cross-platform/screens/B-tablet-layout.jsx:240` — B Tablet · Tablet · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, not connected — a tap on the power button connects; the logo in the band stands still; built test/golden/goldens/tablet_home_tb20_dark.png
- **TB21** `design/cross-platform/screens/B-tablet-layout.jsx:250` — B Tablet · Tablet · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, connecting — the contour and the sign are yellow, nothing moves; the tap is blocked; built test/golden/goldens/tablet_home_tb21_dark.png
- **TB22** `design/cross-platform/screens/B-tablet-layout.jsx:260` — B Tablet · Tablet · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, connected — a tap on the button disconnects; built test/golden/goldens/tablet_home_tb22_dark.png
- **TB23** `design/cross-platform/screens/B-tablet-layout.jsx:270` — B Tablet · Tablet · Home, Power Comet and Reduce motion · Power Comet and Reduce motion, Home, error — a tap on the button retries; built test/golden/goldens/tablet_home_tb23_dark.png
- **TB26** `design/cross-platform/screens/B-tablet-layout.jsx:282` — B Tablet · Tablet · Home, Reduce motion · Reduce motion, Home, not connected — the mascot stands still; a tap on the mascot connects; the logo in the band stands still; built test/golden/goldens/tablet_home_tb26_dark.png
- **TB27** `design/cross-platform/screens/B-tablet-layout.jsx:290` — B Tablet · Tablet · Home, Reduce motion · Reduce motion, Home, connecting — four loader bars at full height, nothing moves; the tap is blocked; built test/golden/goldens/tablet_home_tb27_dark.png
- **TB28** `design/cross-platform/screens/B-tablet-layout.jsx:298` — B Tablet · Tablet · Home, Reduce motion · Reduce motion, Home, connected — the dog on one frame of its own glitch; a tap disconnects; built test/golden/goldens/tablet_home_tb28_dark.png
- **TB29** `design/cross-platform/screens/B-tablet-layout.jsx:306` — B Tablet · Tablet · Home, Reduce motion · Reduce motion, Home, error — the RETRY mascot stands still; a tap retries; built test/golden/goldens/tablet_home_tb29_dark.png
- **TB30** `design/cross-platform/screens/B-tablet-layout.jsx:317` — B Tablet · Tablet · Home, the link lost · Reconnecting, Home — the mascot in connecting's look (a yellow dog, the loader), under it «Reconnecting», Amsterdam 1, the timer in muted-fg, no traffic; a tap disconnects and stops the attempts; built test/golden/goldens/link_lost_home_tb30_dark.png
- **TB31** `design/cross-platform/screens/B-tablet-layout.jsx:323` — B Tablet · Tablet · Home, the link lost · Reconnecting, Home, Reduce motion — the mascot stands still, four loader bars at full height; a tap disconnects; built test/golden/goldens/link_lost_home_tb31_dark.png
- **TB32** `design/cross-platform/screens/B-tablet-layout.jsx:331` — B Tablet · Tablet · Home, the link lost · Reconnecting, Home, Power Comet — a closed yellow contour and the sign; a tap disconnects; built test/golden/goldens/link_lost_home_tb32_dark.png
- **TB33** `design/cross-platform/screens/B-tablet-layout.jsx:339` — B Tablet · Tablet · Home, the link lost · Reconnecting, Home, Power Comet and Reduce motion — the same button, the logo in the band stands still; a tap disconnects; built test/golden/goldens/link_lost_home_tb33_dark.png
- **TB37** `design/cross-platform/screens/B-tablet-layout.jsx:36` — B Tablet · Tablet · Home, Proxy mode · Home, Proxy mode, not connected — «Proxy not running» under the mascot; a tap on the mascot starts it; built test/golden/goldens/tablet_home_tb37_dark.png
- **TB38** `design/cross-platform/screens/B-tablet-layout.jsx:41` — B Tablet · Tablet · Home, Proxy mode · Home, Proxy mode, connected — the address for apps is a link in the state's place; a tap opens what an app needs (TB39); the server's row says «Proxy»; built test/golden/goldens/tablet_home_tb38_dark.png
- **TB39** `design/cross-platform/screens/B-tablet-layout.jsx:46` — B Tablet · Tablet · Home, Proxy mode · Home, Proxy mode, the address open — Address, Login, Password with copy and Copy as URL in the touch drawer on the right; ×, the scrim or back closes it; built test/golden/goldens/tablet_home_tb39_dark.png
- **TB47** `design/cross-platform/screens/S-geo-files.jsx:159` — B Tablet · Tablet · Home, a provider's geo files still coming · Geo files coming, not connected — «Geo files Downloading…» after the traffic in the provider's head, the dates giving way; a tap on the mascot connects without those rules; built test/golden/goldens/provider_geo_files_tb47_dark.png
- **TB48** `design/cross-platform/screens/S-geo-files.jsx:160` — B Tablet · Tablet · Home, a provider's geo files still coming · Geo files did not come, connected — «Not downloaded yet»; a tap on Update fetches them again; built test/golden/goldens/provider_geo_files_tb48_dark.png
- **TB49** `design/cross-platform/screens/S-geo-files.jsx:161` — B Tablet · Tablet · Home, a provider's geo files still coming · Geo files are there and taken up — the dates are back, nothing is said; approved 2026-12-23 #1012
- **TB50** `design/cross-platform/screens/S-geo-files.jsx:134` — B Tablet · Tablet · Home, a provider's geo files still coming · Geo files coming, Auto open with one provider, not connected — after the number of servers «Example VPN Geo files Downloading…»; a tap on Update all fetches again; built test/golden/goldens/provider_geo_files_tb50_dark.png
- **TB51** `design/cross-platform/screens/S-geo-files.jsx:141` — B Tablet · Tablet · Home, a provider's geo files still coming · Geo files did not come, a server picked from Favourites, connected — the note led by the provider's name; a tap on it, Refresh in it, fetches them again; built test/golden/goldens/provider_geo_files_tb51_dark.png
- **TB34** `design/cross-platform/screens/B-tablet-edit-config.jsx:30` — B Tablet · Tablet · Edit config · My own servers open, a long press on Proxy at work — the row is pressed, and over it the F18 menu (seven items fit only above the last row): Add to favourites, Check ping, Rename, Edit config, Share, Send to TV, Delete; approved 2026-12-09 B-0691
- **TB35** `design/cross-platform/screens/B-tablet-edit-config.jsx:36` — B Tablet · Tablet · Edit config · Edit config — K7's editor filled with the server's config in the touch drawer on the right, the Endpoint typed over, Save on; × or the scrim with a change not saved asks «Discard changes?»; approved 2026-12-09 B-0691
- **TB11** `design/cross-platform/screens/B-tablet-layout.jsx:150` — B Tablet · Tablet · Settings, Info and containers · Settings › Interface — the sections in the lead (a tap selects), in a column of 640 Advanced settings and the phone's page with its choices in place, Language among them, the theme swatches at the row's end; built test/golden/goldens/tablet_settings_tb11_dark.png
- **TB12** `design/cross-platform/screens/B-tablet-layout.jsx:156` — B Tablet · Tablet · Settings, Info and containers · Settings › Routing, Standard — the phone's Routing screen as a section; the column scrolls on its own; approved 2026-12-01 B-0477
- **TB13** `design/cross-platform/screens/B-tablet-layout.jsx:163` — B Tablet · Tablet · Settings, Info and containers · Language — the choice in a drawer on the right, F18 items at 48, the current one with check; ×, the scrim or back closes it; built test/golden/goldens/tablet_settings_tb13_dark.png
- **TB14** `design/cross-platform/screens/B-tablet-layout.jsx:189` — B Tablet · Tablet · Settings, Info and containers · Info › Logs — the K22 card in the lead; the tabs, and at the right pause, Clear, Share; the level and the search on one line; the phone's rows full width, and a tap opens the details in a drawer; built test/golden/goldens/tablet_info_tb14_dark.png
- **TB41** `design/cross-platform/screens/B-tablet-layout.jsx:192` — B Tablet · Tablet · Settings, Info and containers · Info on a server whose certificate is not checked — TB14, K8’s mark after the protocol in the K22 card; built test/golden/goldens/tablet_info_tb41_dark.png
- **TB15** `design/cross-platform/screens/B-tablet-layout.jsx:212` — B Tablet · Tablet · Settings, Info and containers · Add configuration with the keyboard — the link is pasted and read (K7, step 2.2), and the drawer ends above the keyboard: the title, the field and Paste are in view; built test/golden/goldens/tablet_add_tb15_dark.png
- **TB24** `design/cross-platform/screens/B-tablet-layout.jsx:196` — B Tablet · Tablet · Settings, Info and containers · Info › Routing Inspector, recording — at the end of the tab row, where Logs has pause, Clear and Share: «4:12 left» and Stop, then Clear and Share; under them the outcome tabs and the search on one line; the phone's rows full width, and a tap opens the details in a drawer; built test/golden/goldens/tablet_info_tb24_dark.png
- **TB16** `design/cross-platform/screens/B-tablet-layout.jsx:227` — B Tablet · Tablet · portrait · Portrait 800 × 1280 — the phone's shell: the header, the mascot and K9, a column of 500 with the server button and the subscription status, F5 at the bottom; built test/golden/goldens/tablet_portrait_tb16_dark.png
- **TB17** `design/cross-platform/screens/B-tablet-layout.jsx:231` — B Tablet · Tablet · small landscape · Landscape 960 × 600 — lead 240, the mascot at D 168, countries 160; the list shows Auto and about four servers; built test/golden/goldens/tablet_home_tb17_dark.png
- **TB25** `design/cross-platform/screens/B-tablet-layout.jsx:204` — B Tablet · Tablet · small landscape · Routing Inspector, 960 × 600, in Russian — the longest line: recording stopped, «1 284 маршрута» and «Начать запись», Clear and Share; the tab row fits with about 16 to spare (in German, about 30); in Russian, only the tab row and the toolbar, as in IP12; built test/golden/goldens/tablet_info_tb25_dark.png
- **TB52** `design/cross-platform/screens/S-no-servers.jsx:132` — B Tablet · Tablet · Home, a subscription with no servers · The address does not open — the shelf with its one tile, the head with ⋮, the state in the list's place; built test/golden/goldens/no_servers_home_tb52_dark.png
- **TB56** `design/cross-platform/screens/S-causes.jsx:69` — B Tablet · Tablet · Home, why there is no VPN · The tablet, the link is lost, no network; built test/golden/goldens/home_cause_tb56_dark.png
- **TB58** `design/cross-platform/screens/S-update-refused.jsx:81` — B Tablet · Tablet · refused update · The reply follows the warning above search. Tap the warning to read it all in a drawer. The chevron always fits.; approved 2026-12-28 #1348
- **HS1** `design/cross-platform/screens/H-desktop-hotspot.jsx:23` — H Wi-Fi hotspot · Desktop · simple · Running, devices on the network; built test/golden/goldens/hotspot_running_simple_dark.png
- **HS2** `design/cross-platform/screens/H-desktop-hotspot.jsx:28` — H Wi-Fi hotspot · Desktop · simple · Running, nobody; built test/golden/goldens/hotspot_nobody_simple_dark.png
- **HS3** `design/cross-platform/screens/H-desktop-hotspot.jsx:33` — H Wi-Fi hotspot · Desktop · simple · Running, VPN off; built test/golden/goldens/hotspot_vpn_off_blocked_simple_dark.png
- **HS4** `design/cross-platform/screens/H-desktop-hotspot.jsx:38` — H Wi-Fi hotspot · Desktop · simple · Starting; built test/golden/goldens/hotspot_starting_simple_dark.png
- **HS5** `design/cross-platform/screens/H-desktop-hotspot.jsx:43` — H Wi-Fi hotspot · Desktop · simple · Did not start; built test/golden/goldens/hotspot_failed_reason_simple_dark.png
- **HS6** `design/cross-platform/screens/H-desktop-hotspot.jsx:48` — H Wi-Fi hotspot · Desktop · simple · Network: the panel; built test/golden/goldens/hotspot_network_panel_simple_dark.png
- **HS7** `design/cross-platform/screens/H-desktop-hotspot.jsx:53` — H Wi-Fi hotspot · Desktop · simple · Share Wi-Fi; unmarked
- **HS8** `design/cross-platform/screens/H-desktop-hotspot.jsx:60` — H Wi-Fi hotspot · Desktop · simple · Running, VPN off, the kill switch on; built test/golden/goldens/hotspot_kill_switch_held_simple_dark.png
- **HP1** `design/cross-platform/screens/H-desktop-hotspot.jsx:65` — H Wi-Fi hotspot · Desktop · advanced · Running, devices on the network; built test/golden/goldens/hotspot_running_advanced_dark.png
- **HP2** `design/cross-platform/screens/H-desktop-hotspot.jsx:70` — H Wi-Fi hotspot · Desktop · advanced · Network: the panel; built test/golden/goldens/hotspot_network_panel_short_password_advanced_dark.png
- **LM1** `design/cross-platform/screens/L-play-home.jsx:6` — L Home with Play · Home with Play · phone · Not connected — a tap on Play connects to Amsterdam 1 (selected, surface3); a tap on the provider's name in the head opens the providers' sheet; a tap on a row selects the server; a tap on a country in the strip scrolls the list; built test/golden/goldens/play_home_lm1_dark.png
- **LM2** `design/cross-platform/screens/L-play-home.jsx:7` — L Home with Play · Home with Play · phone · Connecting — the contour and the stop sign are yellow; a tap cancels the attempt (q53, B-0610); nothing moves; built test/golden/goldens/play_home_lm2_dark.png
- **LM3** `design/cross-platform/screens/L-play-home.jsx:8` — L Home with Play · Home with Play · phone · Connected — the status «Connected», with the time and the traffic at the top; the contour and stop are green, and a tap disconnects; Amsterdam 1 shows «Connected» in place of the protocol; built test/golden/goldens/play_home_lm3_dark.png
- **LM4** `design/cross-platform/screens/L-play-home.jsx:9` — L Home with Play · Home with Play · phone · Error — the status «Error» in danger, a red contour with a break at the top right, the play sign, and a tap retries; built test/golden/goldens/play_home_lm4_dark.png
- **LM23** `design/cross-platform/screens/L-play-home.jsx:39` — L Home with Play · Home with Play · phone · Disconnecting — a yellow contour and the play sign: it already says what comes next; a tap connects once the stop is done; the status «Disconnecting»; built test/golden/goldens/play_home_lm23_dark.png
- **LM24** `design/cross-platform/screens/L-play-home.jsx:40` — L Home with Play · Home with Play · phone · Reconnecting after a drop — a yellow contour and stop, and a tap stops the attempts; the status «Reconnecting», the session time in muted-fg; built test/golden/goldens/play_home_lm24_dark.png
- **LM5** `design/cross-platform/screens/L-play-home.jsx:10` — L Home with Play · Home with Play · phone · The start, before the core's first status — «Collecting information», and the saved choice is named; Play is at 0.4 and not pressable; built test/golden/goldens/play_home_lm5_dark.png
- **LM6** `design/cross-platform/screens/L-play-home.jsx:11` — L Home with Play · Home with Play · phone · No servers — no status block, the K3 empty state with «Add configuration» in the centre; Play at 0.4; built test/golden/goldens/play_home_lm6_dark.png
- **LM7** `design/cross-platform/screens/L-play-home.jsx:12` — L Home with Play · Home with Play · phone · The list scrolled to Germany (#1240) — the state and the provider's block stay, a line under the countries; Auto has gone up with the list; built test/golden/goldens/play_home_lm7_dark.png
- **LM8** `design/cross-platform/screens/L-play-home.jsx:13` — L Home with Play · Home with Play · phone · A long press on Amsterdam 2 — the row is pressed, and under it the F18 menu: Remove from favourites, Check ping; built test/golden/goldens/play_home_lm8_dark.png
- **LM10** `design/cross-platform/screens/L-play-home.jsx:17` — L Home with Play · Home with Play · phone · Settings › Interface — the row «Server list on Home» is on (the words are placeholders); on the Settings tab, Play stands in the bar the same way; approved 2026-12-01 B-0605
- **LM11** `design/cross-platform/screens/L-play-home.jsx:21` — L Home with Play · Home with Play · phone · Reduce motion, connecting — the logo in the header stands still; Play is the same as without the mode, because nothing in it moves; built test/golden/goldens/play_home_lm11_dark.png
- **LM26** `design/cross-platform/screens/L-play-home.jsx:84` — L Home with Play · Home with Play · phone · Connecting — a finger on Play: the contour is 2 wider, a divider ring of 3; let go, and the attempt has stopped, the sign morphing into play (B-0610, B-0619); approved 2026-12-03 B-0610
- **LM27** `design/cross-platform/screens/L-play-home.jsx:87` — L Home with Play · Home with Play · phone · Proxy mode, not connected — «Proxy not running» at the top; built test/golden/goldens/proxy_session_lm27_dark.png
- **LM30** `design/cross-platform/screens/L-play-home.jsx:88` — L Home with Play · Home with Play · phone · Proxy mode, connected — the mode, the address for apps as a link and the time; the server's row says «Proxy» in «Connected»'s place; the traffic is in Info; built test/golden/goldens/proxy_session_lm30_dark.png
- **LM29** `design/cross-platform/screens/L-play-home.jsx:94` — L Home with Play · Home with Play · phone · The new selection has a hollow dot and the last confirmed server keeps its filled dot. The stop square disconnects.; approved 2026-12-17 #840
- **LM32** `design/cross-platform/screens/S-geo-files.jsx:83` — L Home with Play · Home with Play · phone · Geo files — the open provider's files are coming: «Geo files Downloading…» after the traffic, in the date's place; built test/golden/goldens/provider_geo_files_lm32_dark.png
- **LM33** `design/cross-platform/screens/S-geo-files.jsx:84` — L Home with Play · Home with Play · phone · Geo files — they did not come: «Not downloaded yet»; Refresh is the provider's, beside its name; built test/golden/goldens/provider_geo_files_lm33_dark.png
- **LM40** `design/cross-platform/screens/S-geo-files.jsx:99` — L Home with Play · Home with Play · phone · Geo files, Auto open with one provider, not connected — they are coming: after the number of servers the note, led by the provider's name; Refresh is Update all; built test/golden/goldens/provider_geo_files_lm40_dark.png
- **LM41** `design/cross-platform/screens/S-geo-files.jsx:100` — L Home with Play · Home with Play · phone · Geo files, a server picked from Favourites, connected — they did not come: the note led by the provider's name, with a Refresh of its own; the number of servers gives way; built test/golden/goldens/provider_geo_files_lm41_dark.png
- **LM36** `design/cross-platform/screens/L-play-home.jsx:103` — L Home with Play · Home with Play · phone · Not connected, the kill switch holds — «Internet blocked by kill switch» after the state; the server and the list stand where they do without it (LM1); approved 2026-12-23 #1021
- **LM37** `design/cross-platform/screens/L-play-home.jsx:104` — L Home with Play · Home with Play · phone · Error, the kill switch holds — the line after «Error», strong-muted beside the state's danger-fg; approved 2026-12-23 #1021
- **LM14** `design/cross-platform/screens/L-play-home.jsx:28` — L Home with Play · Home with Play · phone 360 — provider and search · 360 — the provider's name in the head, with an arrow, opens the sheet; under the head, search inside this provider; built test/golden/goldens/play_home_lm14_dark.png
- **LM15** `design/cross-platform/screens/L-play-home.jsx:29` — L Home with Play · Home with Play · phone 360 — provider and search · 360 — the sheet «Choose a provider»: the K10 search over all servers at the top, and under it K10's choice rows with a radio and the meta under the name; a tap shows the provider and closes the sheet; built test/golden/goldens/play_home_lm15_dark.png
- **LM20** `design/cross-platform/screens/L-play-home.jsx:33` — L Home with Play · Home with Play · phone 360 — provider and search · Search inside the provider — «Amst»: Auto and the countries strip have given way to the results, K11 rows by ping; Amsterdam 1 is selected (surface3); the keyboard is down (Done); built test/golden/goldens/play_home_lm20_dark.png
- **LM21** `design/cross-platform/screens/L-play-home.jsx:34` — L Home with Play · Home with Play · phone 360 — provider and search · Search inside the provider, nothing found — «Tokyo»: the K3 heading «No servers found» in the middle of the results' place; built test/golden/goldens/play_home_lm21_dark.png
- **LM22** `design/cross-platform/screens/L-play-home.jsx:35` — L Home with Play · Home with Play · phone 360 — provider and search · The providers' sheet, the K10 search over all servers — «United»: the providers have given way to results under country headings, with the provider and the protocol on the second line; a tap selects the server, shows its provider and closes the sheet; built test/golden/goldens/play_home_lm22_dark.png
- **LM54** `design/cross-platform/screens/L-play-home.jsx:54` — L Home with Play · Home with Play · phone 360 × 780 — what stays while the servers scroll · 360 × 780, scrolled — 732 of free height: four servers fit under both, so the state and the provider's block stay; built test/golden/goldens/play_home_lm54_dark.png
- **LM59** `design/cross-platform/screens/L-play-home.jsx:57` — L Home with Play · Home with Play · phone 360 × 780 — what stays while the servers scroll · 360 × 780 at text size 1.5, scrolled — the rows and the blocks have grown, so the state gives up its place first; built test/golden/goldens/play_home_lm59_dark.png
- **LM55** `design/cross-platform/screens/L-play-home.jsx:55` — L Home with Play · Home with Play · phone 360 × 640 — what stays while the servers scroll · 360 × 640, at rest — the state is a band under the header, apart from the provider; the same page as on a taller phone: nothing tells the cases apart until the list scrolls; built test/golden/goldens/play_home_lm55_dark.png
- **LM56** `design/cross-platform/screens/L-play-home.jsx:56` — L Home with Play · Home with Play · phone 360 × 640 — what stays while the servers scroll · 360 × 640, scrolled — 592 of free height: the state has gone up under the header, the provider's block stays with three servers or more under it; Play keeps the state's colour; built test/golden/goldens/play_home_lm56_dark.png
- **LM60** `design/cross-platform/screens/L-play-home.jsx:58` — L Home with Play · Home with Play · phone 360 × 640 — what stays while the servers scroll · 360 × 640, the search with the keyboard up — the keyboard does not count, so the field stays where it is; the bar is away; built test/golden/goldens/play_home_lm60_dark.png
- **LM9** `design/cross-platform/screens/L-play-home.jsx:14` — L Home with Play · Home with Play · narrow phone · A narrow screen, 300 (a 360 phone at the largest screen size) — Play over the bar, at the right edge; the rows keep ★; built test/golden/goldens/play_home_lm9_dark.png
- **LM25** `design/cross-platform/screens/L-play-home.jsx:41` — L Home with Play · Home with Play · narrow phone · A narrow screen at 300, connected — Stop floats over the bar at the right edge: a green contour, a green square; built test/golden/goldens/play_home_lm25_dark.png
- **LM31** `design/cross-platform/screens/L-play-home.jsx:44` — L Home with Play · Home with Play · small phone, large text · A phone of 320 at text size 2.0, Proxy mode, connected — the time goes under the mode and its address, at the left edge; nothing in the line is cut; approved 2026-12-22 #909
- **LM34** `design/cross-platform/screens/S-geo-files.jsx:91` — L Home with Play · Home with Play · phone 360, geo files and the kill switch · Geo files, a phone of 360 — they did not come: the bar gives way, the traffic's figures stay; built test/golden/goldens/provider_geo_files_lm34_dark.png
- **LM42** `design/cross-platform/screens/S-geo-files.jsx:101` — L Home with Play · Home with Play · phone 360, geo files and the kill switch · Geo files, Favourites on a phone of 360 — the note in German, the longest of the six languages: the state with Refresh goes under the name; built test/golden/goldens/provider_geo_files_lm42_dark.png
- **LM38** `design/cross-platform/screens/L-play-home.jsx:105` — L Home with Play · Home with Play · phone 360, geo files and the kill switch · A phone of 360, error, the kill switch holds and the provider's geo files did not come — the block says why there is no internet, the provider's head what its rules wait for; approved 2026-12-23 #1021
- **LM35** `design/cross-platform/screens/S-geo-files.jsx:92` — L Home with Play · Home with Play · phone 320, large text, geo files and the kill switch · Geo files, a phone of 320 at text size 2.0 — they did not come: the note alone in the head, its state under the name; Refresh is beside the provider's name; built test/golden/goldens/provider_geo_files_lm35_dark.png
- **LM43** `design/cross-platform/screens/S-geo-files.jsx:102` — L Home with Play · Home with Play · phone 320, large text, geo files and the kill switch · Geo files, Auto on a phone of 320 at text size 2.0 — the number of servers gives way, the state goes under the name; built test/golden/goldens/provider_geo_files_lm43_dark.png
- **LM39** `design/cross-platform/screens/L-play-home.jsx:106` — L Home with Play · Home with Play · phone 320, large text, geo files and the kill switch · A phone of 320 at text size 2.0, not connected, the kill switch holds, the geo files did not come — the line goes under the state and wraps; nothing is cut; approved 2026-12-23 #1021
- **LS1** `design/cross-platform/screens/L-play-home.jsx:61` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, not connected — Play at the start of the status block; on the left the search and the providers' tree, with Example VPN's countries under it; a click on Play connects to Amsterdam 1; built test/golden/goldens/play_home_ls1_dark.png
- **LS10** `design/cross-platform/screens/L-play-home.jsx:78` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, connecting — Play in the head: a yellow contour and stop; a click cancels the attempt; built test/golden/goldens/play_home_ls10_dark.png
- **LS2** `design/cross-platform/screens/L-play-home.jsx:62` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, connected — the pointer over Amsterdam 3: the row is surface2, and this server's ★ and ping are visible; the K4 strip with the session time is at the bottom; built test/golden/goldens/play_home_ls2_dark.png
- **LS11** `design/cross-platform/screens/L-play-home.jsx:79` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, error — keyboard focus on Play: the F1 ring outside, the contour's break at the top right; Enter retries; built test/golden/goldens/play_home_ls11_dark.png
- **LS4** `design/cross-platform/screens/L-play-home.jsx:75` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, connected — the pointer over SecureNet VPN in the tree (surface2); a click opens its servers on the right and its countries under it; built test/golden/goldens/play_home_ls4_dark.png
- **LS8** `design/cross-platform/screens/L-play-home.jsx:76` — L Home with Play · Home with Play · desktop Standard · Search over all servers — Ctrl+F has put the caret in, «United»: the results stand where the servers were, under country headings, with the provider and the protocol on the second line; the Example VPN branch is collapsed; the pointer over London 4 shows ★ and the ping; built test/golden/goldens/play_home_ls8_dark.png
- **LS9** `design/cross-platform/screens/L-play-home.jsx:77` — L Home with Play · Home with Play · desktop Standard · Nothing found — «Tokyo»: the K3 heading «No servers found» in the middle of the servers' place; Esc clears the search; built test/golden/goldens/play_home_ls9_dark.png
- **LS3** `design/cross-platform/screens/L-play-home.jsx:65` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, Settings › General — the row «Server list on Home» is on, after Reduce motion; approved 2026-12-01 B-0605
- **LS12** `design/cross-platform/screens/L-play-home.jsx:83` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, connecting — the pointer on Play: the contour is 1 wider, a divider ring of 2; a click stops the attempt, the hint «Cancel connection» (B-0610); approved 2026-12-03 B-0610
- **LS13** `design/cross-platform/screens/L-play-home.jsx:89` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, Proxy mode, not connected — «Proxy not running» beside Play; approved 2026-12-17 #34
- **LS14** `design/cross-platform/screens/L-play-home.jsx:90` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, Proxy mode, connected — the address for apps as a link beside Play; a click opens the K22 drawer; the server's row says «Proxy»; built test/golden/goldens/proxy_session_ls14_dark.png
- **LS15** `design/cross-platform/screens/S-geo-files.jsx:85` — L Home with Play · Home with Play · desktop Standard · Geo files — the open provider's files are coming: «Geo files Downloading…» after the traffic, the dates giving way; built test/golden/goldens/provider_geo_files_ls15_dark.png
- **LS16** `design/cross-platform/screens/S-geo-files.jsx:86` — L Home with Play · Home with Play · desktop Standard · Geo files — they did not come: «Not downloaded yet»; Refresh is the provider's, beside Auto; built test/golden/goldens/provider_geo_files_ls16_dark.png
- **LS20** `design/cross-platform/screens/S-geo-files.jsx:103` — L Home with Play · Home with Play · desktop Standard · Geo files, Auto open with one provider, not connected — they are coming: the head says it, led by the provider's name; the bar names the provider already, and does not say it again; built test/golden/goldens/provider_geo_files_ls20_dark.png
- **LS21** `design/cross-platform/screens/S-geo-files.jsx:117` — L Home with Play · Home with Play · desktop Standard · Geo files, a server picked from Favourites, connected — they did not come: the head says it with a Refresh of its own, the bar does not repeat it; built test/golden/goldens/provider_geo_files_ls21_dark.png
- **LS17** `design/cross-platform/screens/L-play-home.jsx:107` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, not connected, the kill switch holds — the line after the state, beside Play; built test/golden/goldens/play_home_ls17_dark.png
- **LS18** `design/cross-platform/screens/L-play-home.jsx:108` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, error, the kill switch holds and the provider's geo files did not come; built test/golden/goldens/play_home_ls18_dark.png
- **LS19** `design/cross-platform/screens/L-play-home.jsx:109` — L Home with Play · Home with Play · desktop Standard · Desktop Standard, no servers, the kill switch holds — the state and the line alone at the top of the page, over the K3 empty state; built test/golden/goldens/play_home_ls19_dark.png
- **LB1** `design/cross-platform/screens/L-play-home.jsx:97` — L Home with Play · Home with Play · Tablet, portrait · Tablet, portrait 800 × 1280, connected — full width inside the margins of 24: the provider in the head, Update and Ping all in words, the search, Auto; the countries as a column of 200 beside the servers, and the column and the list each scroll on their own; the bar with Play is centred. Approved (q60): a row is wide enough for the name, the ping, ★ and pulse, with no empty middle; built test/golden/goldens/play_home_lb1_dark.png
- **LB2** `design/cross-platform/screens/L-play-home.jsx:110` — L Home with Play · Home with Play · Tablet, portrait · Tablet, portrait, not connected, the kill switch holds — the line after the state; approved 2026-12-23 #1021
- **LB3** `design/cross-platform/screens/L-play-home.jsx:111` — L Home with Play · Home with Play · Tablet, portrait · Tablet, portrait, error, the kill switch holds and the provider's geo files did not come; approved 2026-12-23 #1021
- **LM44** `design/cross-platform/screens/S-no-servers.jsx:126` — L Home with Play · Home with Play · phone, a subscription with no servers · List: the head names the subscription, the last try where the facts stand; Play at 0.4; built test/golden/goldens/no_servers_home_lm44_dark.png
- **LM45** `design/cross-platform/screens/S-no-servers.jsx:127` — L Home with Play · Home with Play · phone, a subscription with no servers · List, the app tries by itself; built test/golden/goldens/no_servers_home_lm45_dark.png
- **LM46** `design/cross-platform/screens/S-no-servers.jsx:128` — L Home with Play · Home with Play · phone 320, large text, a subscription with no servers · List, text size 2.0, German — the last try goes from the head, and Play leaves: it would float over Update with nothing to connect; built test/golden/goldens/no_servers_home_lm46_dark.png
- **LS22** `design/cross-platform/screens/S-no-servers.jsx:129` — L Home with Play · Home with Play · desktop Standard, a subscription with no servers · List on the desktop — the head and the state, with no tree of one branch; built test/golden/goldens/no_servers_home_ls22_dark.png
- **LM51** `design/cross-platform/screens/S-causes.jsx:64` — L Home with Play · Home with Play · phone, why there is no VPN · List, the link is lost, no network; built test/golden/goldens/home_cause_lm51_dark.png
- **LM52** `design/cross-platform/screens/S-causes.jsx:65` — L Home with Play · Home with Play · phone 360, why there is no VPN · List, 360 wide, German: the port is taken; built test/golden/goldens/home_cause_lm52_dark.png
- **LM53** `design/cross-platform/screens/S-causes.jsx:66` — L Home with Play · Home with Play · phone 320, large text, why there is no VPN · List, 320 × 640, text size 2.0, German: the button goes under the cause; built test/golden/goldens/home_cause_lm53_dark.png
- **LS26** `design/cross-platform/screens/S-causes.jsx:67` — L Home with Play · Home with Play · desktop Standard, why there is no VPN · List on the desktop, error: the servers are on the page, so there is no Change server; built test/golden/goldens/home_cause_ls26_dark.png
- **LS33** `design/cross-platform/screens/S-bypass-kill-switch.jsx:34` — L Home with Play · Home with Play · desktop Standard, Update, round the kill switch · List, Update of the open provider; built test/golden/goldens/bypass_kill_switch_ls33_dark.png
- **LS34** `design/cross-platform/screens/S-bypass-kill-switch.jsx:35` — L Home with Play · Home with Play · desktop Standard, Update, round the kill switch · List, Update all under Auto; built test/golden/goldens/bypass_kill_switch_ls34_dark.png
- **LS35** `design/cross-platform/screens/S-no-servers.jsx:130` — L Home with Play · Home with Play · desktop Standard, Update, round the kill switch · List, a subscription with no servers — the reason and Update; built test/golden/goldens/no_servers_home_ls35_dark.png
- **LS36** `design/cross-platform/screens/S-update-refused.jsx:70` — L Home with Play · Home with Play · desktop Standard · refused update · Hover over the warning for the full reply or click it to open the drawer. The chevron stays even when no words fit.; approved 2026-12-28 #1348
- **LM70** `design/cross-platform/screens/L-long-lists.jsx:51` — L Home with Play · Home with Play · phone 360, a long list · Back to top over the bar, centred: the list has gone up by more than its height; a tap takes it to the provider's head; built test/golden/goldens/long_list_lm70_dark.png
- **LM72** `design/cross-platform/screens/L-long-lists.jsx:52` — L Home with Play · Home with Play · small phones, a long list · On 360 × 640 — the same place over the bar; built test/golden/goldens/long_list_lm72_dark.png
- **LM75** `design/cross-platform/screens/L-long-lists.jsx:55` — L Home with Play · Home with Play · small phones, a long list · At 320, text size 1.5 — the button does not grow with the text; built test/golden/goldens/long_list_lm75_dark.png
- **LM73** `design/cross-platform/screens/L-long-lists.jsx:53` — L Home with Play · Home with Play · narrow phone, a long list · At 300 — Play floats at the right, Back to top is in the centre; neither covers the other; built test/golden/goldens/long_list_lm73_dark.png
- **LM74** `design/cross-platform/screens/L-long-lists.jsx:54` — L Home with Play · Home with Play · phone on its side, a long list · On a phone on its side — nothing holds over the list, the button is over the bar as upright; built test/golden/goldens/long_list_lm74_dark.png
- **LS30** `design/cross-platform/screens/L-long-lists.jsx:56` — L Home with Play · Home with Play · desktop Standard, a long list · Back to top at the foot of the servers, in the empty room between the names and the pings; Germany is in view and marked in the tree; built test/golden/goldens/long_list_ls30_dark.png
- **LS32** `design/cross-platform/screens/L-long-lists.jsx:57` — L Home with Play · Home with Play · desktop Standard, a long list · The open provider folded by a press on it, the pointer still there: its countries are gone from the tree, its servers stand at the right as they stood; one more press brings them back; approved 2026-12-27 #1236
- **LB10** `design/cross-platform/screens/L-long-lists.jsx:58` — L Home with Play · Home with Play · Tablet, portrait, a long list · On the tablet in portrait — centred on the servers' column, 24 over the bar; built test/golden/goldens/long_list_lb10_dark.png
- **OM1** `design/cross-platform/screens/O-phone-first-run.jsx:8` — O First run and permissions · First run · phone · Add servers, nothing added — the mascot at rest, as on an empty Home; a tap on a row opens K7 (Paste) or the F20 scanner; the action is Skip; built test/golden/goldens/first_run_om1_dark.png
- **OM2** `design/cross-platform/screens/O-phone-first-run.jsx:9` — O First run and permissions · First run · phone · Add servers, Example VPN added through K7 — a block of 19 servers with a check, above the rows; the action is Next; built test/golden/goldens/first_run_om2_dark.png
- **OM3** `design/cross-platform/screens/O-phone-first-run.jsx:10` — O First run and permissions · First run · phone · Home style — Button selected (the picked ring), List beside it; ← back to Add servers; Next; built test/golden/goldens/first_run_om3_dark.png
- **OM4** `design/cross-platform/screens/O-phone-first-run.jsx:11` — O First run and permissions · First run · phone · Settings mode — Standard selected; Done closes the steps and opens Home; built test/golden/goldens/first_run_om4_dark.png
- **OM5** `design/cross-platform/screens/O-phone-first-run.jsx:12` — O First run and permissions · First run · phone · Opened by a provider import link — after Done in K7 the steps start at Home style, one of two; built test/golden/goldens/first_run_om5_dark.png
- **OM6** `design/cross-platform/screens/O-phone-first-run.jsx:15` — O First run and permissions · VPN disclosure · phone · The VPN disclosure on the first Connect — its own screen, two facts as lines: traffic through the chosen server, no telemetry; Continue is the system dialog, Not now goes back to Home; built test/golden/goldens/permission_vpn_disclosure_mobile_dark.png
- **OM9** `design/cross-platform/screens/O-phone-first-run.jsx:16` — O First run and permissions · VPN disclosure · phone · The Android system dialog after Continue — «Connection request», Cancel and OK; this is the system's screen, not the app's; approved 2026-12-03 B-0611
- **OM10** `design/cross-platform/screens/O-phone-first-run.jsx:28` — O First run and permissions · Notifications · phone · The first Connected — the «Notifications» screen, the same kind as the disclosure: connection status, announcements and updates; the thumbnail is the status and the app's notice group; Continue is the Android request, Not now closes it; built test/golden/goldens/permission_notifications_mobile_dark.png
- **OM11** `design/cross-platform/screens/O-phone-first-run.jsx:29` — O First run and permissions · Notifications · phone · The Android 13+ system request after Continue — Allow and Don't allow; approved 2026-12-03 B-0611
- **OM12** `design/cross-platform/screens/O-phone-first-run.jsx:37` — O First run and permissions · Notifications · phone · After a refusal, the first Connected of the next session — the same «Notifications» screen, with a way out Don't ask again; the app will not ask on its own again; built test/golden/goldens/permission_notifications_again_mobile_dark.png
- **OM13** `design/cross-platform/screens/O-phone-first-run.jsx:52` — O First run and permissions · Notifications · phone · Settings › Notifications — VPN status under System notifications: Off, and ↗ opens the app's notification settings in Android; proposal #963
- **OM25** `design/cross-platform/screens/O-phone-first-run.jsx:39` — O First run and permissions · Notifications · small phone, large text · OM12 on a phone of 320 at text size 2.0, in Russian — «Больше не спрашивать» takes two lines and is not cut; what the screen says scrolls above the two answers; approved 2026-12-22 #909
- **OM14** `design/cross-platform/screens/O-phone-first-run.jsx:71` — O First run and permissions · VPN refused or taken · phone · Connect, and Android closes the consent before drawing it: another app is set as always-on VPN — the cause under the state, VPN settings opens Android's page; approved 2026-12-09 B-0151
- **OM15** `design/cross-platform/screens/O-phone-first-run.jsx:72` — O First run and permissions · VPN refused or taken · phone · Another VPN app connected and took the tunnel — Home at Disconnected, a warning toast once, with no action; approved 2026-12-09 B-0151
- **OM16** `design/cross-platform/screens/O-phone-first-run.jsx:83` — O First run and permissions · Battery usage and Xiaomi · phone · The next open after the system stopped the VPN in the background — a warning toast, Battery usage; approved 2026-12-09 B-0151
- **OM17** `design/cross-platform/screens/O-phone-first-run.jsx:84` — O First run and permissions · Battery usage and Xiaomi · phone · Battery usage, while Optimized — Android's exemption request over Home, Deny and Allow; the system's screen, not the app's; approved 2026-12-09 B-0151
- **OM18** `design/cross-platform/screens/O-phone-first-run.jsx:92` — O First run and permissions · Battery usage and Xiaomi · phone · Settings › Connection — Battery usage Optimized with ↗; built test/golden/goldens/autostart_om18_dark.png
- **OM19** `design/cross-platform/screens/O-phone-first-run.jsx:93` — O First run and permissions · Battery usage and Xiaomi · phone · Xiaomi, Start automatically on — Autostart joins the head, the battery and Autostart read warning-fg; under the switch only VPN access; built test/golden/goldens/autostart_om19_dark.png
- **OM20** `design/cross-platform/screens/O-phone-first-run.jsx:95` — O First run and permissions · Battery usage and Xiaomi · phone · MIUI's list «Background autostart», where Autostart's ↗ leads — the apps allowed to start, then the ones that are not, Glitch among them; the system's screen; proposal #855
- **OM21** `design/cross-platform/screens/O-phone-first-run.jsx:101` — O First run and permissions · Kill switch, the VPN consent · phone · Kill switch pressed in NM62 with no VPN consent — the disclosure: the line adds why Kill switch leads here, the last line names the VPN settings; Not now goes back to Settings; built test/golden/goldens/permission_vpn_disclosure_kill_switch_mobile_dark.png
- **OM22** `design/cross-platform/screens/O-phone-first-run.jsx:102` — O First run and permissions · Kill switch, the VPN consent · phone · Continue — Android's dialog over Settings › Connection; Cancel leaves Settings as it was; the system's screen, not the app's; approved 2026-12-22 #892
- **OM23** `design/cross-platform/screens/O-phone-first-run.jsx:103` — O First run and permissions · Kill switch, the VPN consent · phone · OK — Android's VPN page with Glitch in its list, where Always-on VPN and «Block connections without VPN» are turned on; the system's screen; approved 2026-12-22 #892
- **OM24** `design/cross-platform/screens/O-phone-first-run.jsx:104` — O First run and permissions · Kill switch, the VPN consent · phone · Continue, and Android closes the consent before drawing it: another app is set as always-on VPN — a warning toast over Settings, VPN settings opens Android's page; approved 2026-12-22 #892
- **OS1** `design/cross-platform/screens/O-desktop-first-run.jsx:4` — O First run and permissions · First run · desktop · Desktop, Add servers — a window with no rail, a column of 560; with no camera, one row, Paste link or config; Skip on the right; built test/golden/goldens/first_run_os1_dark.png
- **OS2** `design/cross-platform/screens/O-desktop-first-run.jsx:5` — O First run and permissions · First run · desktop · Desktop, Home style — Button, List and Table, the pointer over List (surface2); Back on the left, Next on the right; built test/golden/goldens/first_run_os2_dark.png
- **OS3** `design/cross-platform/screens/O-desktop-first-run.jsx:6` — O First run and permissions · First run · desktop · Desktop, Settings mode — Standard selected; Done; built test/golden/goldens/first_run_os3_dark.png
- **OB1** `design/cross-platform/screens/O-tablet-first-run.jsx:5` — O First run and permissions · First run and permissions · Tablet · Tablet, Add servers — a column of 480 in the centre of the screen, at touch density; built test/golden/goldens/first_run_ob1_dark.png
- **OB2** `design/cross-platform/screens/O-tablet-first-run.jsx:6` — O First run and permissions · First run and permissions · Tablet · Tablet, Home style — List selected; phone thumbnails, as in the tablet's Settings (K43); built test/golden/goldens/first_run_ob2_dark.png
- **OB3** `design/cross-platform/screens/O-tablet-first-run.jsx:7` — O First run and permissions · First run and permissions · Tablet · Tablet, the VPN disclosure — the phone screen in a column of 480; built test/golden/goldens/permission_vpn_disclosure_tablet_dark.png
- **OB4** `design/cross-platform/screens/O-tablet-first-run.jsx:8` — O First run and permissions · First run and permissions · Tablet · Tablet, the first Connected — the «Notifications» screen, the phone screen in a column of 480; approved 2026-12-04 B-0651
- **OB5** `design/cross-platform/screens/O-tablet-first-run.jsx:12` — O First run and permissions · First run and permissions · Tablet · Tablet, Settings › Connection — what the system holds at its head, as OM18, then the mode and the connection; built test/golden/goldens/autostart_ob5_dark.png
- **TV128** `design/cross-platform/screens/O-tv-first-run.jsx:5` — O First run and permissions · First run and VPN disclosure · Android TV · TV, the first launch — one step, Add servers: the K34 link screen is already listening; focus on Other ways (TV18); ↑ is Skip, to an empty Home; built test/golden/goldens/first_run_tv128_dark.png
- **TV129** `design/cross-platform/screens/O-tv-first-run.jsx:6` — O First run and permissions · First run and VPN disclosure · Android TV · TV, the VPN disclosure on the first Connect — focus on Continue; Back and Not now go back to Home, with no consent; built test/golden/goldens/permission_vpn_disclosure_tv_dark.png
- **TV166** `design/cross-platform/screens/O-tv-first-run.jsx:11` — O First run and permissions · First run and VPN disclosure · Android TV · TV — another VPN app took the tunnel: Home at Disconnected, the toast with no action leaves by itself; approved 2026-12-09 B-0151
- **TV176** `design/cross-platform/screens/O-tv-first-run.jsx:31` — O First run and permissions · The first subscription is in · Android TV · A subscription arrived during the first run (TV154), its band goes back to Add servers. D-pad: focus on Add (OK — the subscription loads); ← «Add servers»; Back or «Add servers» — «Stop adding?», then TV128; built test/golden/goldens/first_run_tv176_dark.png
- **TV177** `design/cross-platform/screens/O-tv-first-run.jsx:39` — O First run and permissions · The first subscription is in · Android TV · Done on «Subscription added» (TV84): Home, Spellbox VPN's list open, Auto across all providers in force. D-pad: focus on Connect (OK — the VPN disclosure TV129, then the connection); → the shelf on Spellbox VPN, → + adds a second subscription; Back — the Exit dialog (TV7), never the first run; built test/golden/goldens/first_run_tv177_dark.png
- **TV178** `design/cross-platform/screens/O-tv-first-run.jsx:55` — O First run and permissions · The first subscription is in · Android TV · Add on a server of the user's own (TV152): Home at once, the toast takes no focus and leaves by itself. D-pad: as TV177; built test/golden/goldens/first_run_tv178_dark.png
- **OM27** `design/cross-platform/screens/O-saved-data.jsx:32` — O First run and permissions · Saved data · phone · No answer from the system. Try again reopens the same data; built test/golden/goldens/first_run_om27_dark.png
- **OM28** `design/cross-platform/screens/O-saved-data.jsx:33` — O First run and permissions · Saved data · phone · Saved data cannot be opened here. Start over asks first; built test/golden/goldens/first_run_om28_dark.png
- **OM29** `design/cross-platform/screens/O-saved-data.jsx:34` — O First run and permissions · Saved data · phone · Only Delete data clears this device. Cancel leaves the original files untouched; built test/golden/goldens/first_run_om29_dark.png
- **OS5** `design/cross-platform/screens/O-saved-data.jsx:35` — O First run and permissions · Saved data · Windows · No answer from the system. Try again reopens the same data; built test/golden/goldens/first_run_os5_dark.png
- **OS6** `design/cross-platform/screens/O-saved-data.jsx:36` — O First run and permissions · Saved data · Windows · Try again has focus. Signing in again may restore access; built test/golden/goldens/first_run_os6_dark.png
- **OS7** `design/cross-platform/screens/O-saved-data.jsx:37` — O First run and permissions · Saved data · Windows · Only Delete data clears this device. Cancel leaves the original files untouched; built test/golden/goldens/first_run_os7_dark.png
- **OM26** `design/cross-platform/screens/S-no-servers.jsx:144` — O First run and permissions · First run · phone, a subscription with no servers · First run, the subscription is in with no servers — why in its row, and Update; Next goes on, and Home says the same; built test/golden/goldens/no_servers_home_om26_dark.png
- **OS4** `design/cross-platform/screens/S-no-servers.jsx:145` — O First run and permissions · First run · desktop, a subscription with no servers · First run on the desktop, the same; built test/golden/goldens/no_servers_home_os4_dark.png
- **TV194** `design/cross-platform/screens/S-no-servers.jsx:143` — O First run and permissions · First run · Android TV, a subscription with no servers · First run: the row says why, with Delete and Update. D-pad: focus on Update (OK — fetches again; servers in, on to TV84); ← Delete; ↓ Other ways; ↑ Skip, to Home (TV191); another sent from the phone — TV176; Back leaves Glitch, and the next launch opens here; built test/golden/goldens/first_run_tv194_dark.png
- **VM1** `design/cross-platform/screens/V-phone-update.jsx:21` — V App updates · Window · phone · The window over Home — a GitHub build: Update downloads 31 MB, then the Android installer; built test/golden/goldens/app_update_self_offer_mobile_dark.png
- **VM2** `design/cross-platform/screens/V-phone-update.jsx:22` — V App updates · Window · phone · The window over Home — an install from Play: Update opens Play; built test/golden/goldens/app_update_window_mobile_dark.png
- **VM3** `design/cross-platform/screens/V-phone-update.jsx:23` — V App updates · Window · phone · A security fix — the warning tone and the F5 warning; built test/golden/goldens/app_update_window_security_dark.png
- **VM13** `design/cross-platform/screens/V-phone-update.jsx:33` — V App updates · Self-update · phone · The first update — the window’s step: allow installs from Glitch, Open settings; built test/golden/goldens/app_update_self_allow_mobile_dark.png
- **VM14** `design/cross-platform/screens/V-phone-update.jsx:38` — V App updates · Self-update · phone · Android — Install unknown apps for Glitch, Allow from this source on; approved 2026-12-04 B-0149
- **VM15** `design/cross-platform/screens/V-phone-update.jsx:39` — V App updates · Self-update · phone · Downloading — a K17 bar 12 / 31 MB, Cancel, Update disabled; built test/golden/goldens/app_update_self_downloading_mobile_dark.png
- **VM16** `design/cross-platform/screens/V-phone-update.jsx:40` — V App updates · Self-update · phone · Downloaded and checked — the Android installer over the window; the window has Install, the VPN pauses and connects on its own; built test/golden/goldens/app_update_self_install_mobile_dark.png
- **VM17** `design/cross-platform/screens/V-phone-update.jsx:46` — V App updates · Self-update · phone · A failure — no connection, Try again; built test/golden/goldens/app_update_self_network_mobile_dark.png
- **VM18** `design/cross-platform/screens/V-phone-update.jsx:47` — V App updates · Self-update · phone · A failure — the file is damaged, deleted, Try again; built test/golden/goldens/app_update_self_damaged_mobile_dark.png
- **VM19** `design/cross-platform/screens/V-phone-update.jsx:48` — V App updates · Self-update · phone · A failure — Android did not install, Open release; built test/golden/goldens/app_update_self_refused_mobile_dark.png
- **VM4** `design/cross-platform/screens/V-phone-update.jsx:24` — V App updates · About · phone · About — App updates as the first row: Up to date; built test/golden/goldens/app_update_row_up_to_date_mobile_dark.png
- **VM5** `design/cross-platform/screens/V-phone-update.jsx:25` — V App updates · About · phone · About — Checking…, Check now disabled; built test/golden/goldens/app_update_row_checking_mobile_dark.png
- **VM6** `design/cross-platform/screens/V-phone-update.jsx:26` — V App updates · About · phone · About — Check now found 1.4.0: the window over it at once; built test/golden/goldens/app_update_row_available_mobile_dark.png
- **VM7** `design/cross-platform/screens/V-phone-update.jsx:27` — V App updates · About · phone · About — after Later: 1.4.0 is available, What's new; built test/golden/goldens/app_update_row_available_mobile_dark.png
- **VM8** `design/cross-platform/screens/V-phone-update.jsx:28` — V App updates · About · phone · About — Couldn't reach GitHub, Check now tries again; built test/golden/goldens/app_update_row_failed_mobile_dark.png
- **VM9** `design/cross-platform/screens/V-phone-update.jsx:29` — V App updates · About · phone · About — checks off in Notifications: Automatic checks off; built test/golden/goldens/app_update_row_off_mobile_dark.png
- **VM10** `design/cross-platform/screens/V-phone-update.jsx:30` — V App updates · Notes · phone · No notes — a window with no paragraphs; built test/golden/goldens/app_update_window_no_notes_dark.png
- **VM11** `design/cross-platform/screens/V-phone-update.jsx:31` — V App updates · Notes · phone · Notes at the budget of 400 — German, five paragraphs; approved 2026-12-04 B-0149
- **VM12** `design/cross-platform/screens/V-phone-update.jsx:32` — V App updates · Notes · phone · No notes in the app’s language — the window is in Russian, the notes in English; built test/golden/goldens/app_update_window_english_notes_dark.png
- **VS1** `design/cross-platform/screens/V-desktop-update.jsx:5` — V App updates · Desktop · simple · Desktop — the window over Home, the Windows installer; built test/golden/goldens/app_update_window_simple_dark.png
- **VS2** `design/cross-platform/screens/V-desktop-update.jsx:6` — V App updates · Desktop · simple · Desktop — a security fix; approved 2026-12-04 B-0149
- **VS3** `design/cross-platform/screens/V-desktop-update.jsx:7` — V App updates · Desktop · simple · Desktop — About, App updates as the first row: Up to date; approved 2026-12-04 B-0149
- **VS4** `design/cross-platform/screens/V-desktop-update.jsx:12` — V App updates · Desktop · simple · Desktop — About, 1.4.1 fixes a security issue; approved 2026-12-04 B-0149
- **VB1** `design/cross-platform/screens/V-tablet-update.jsx:5` — V App updates · Tablet · Tablet — a window of 358 centred over Home, from Play; built test/golden/goldens/app_update_window_tablet_dark.png
- **VB2** `design/cross-platform/screens/V-tablet-update.jsx:6` — V App updates · Tablet · Tablet — Settings › About, 1.4.0 is available; approved 2026-12-04 B-0149
- **TV140** `design/cross-platform/screens/V-tv-update.jsx:7` — V App updates · Android TV · TV — the window’s screen, from Play, D-pad on Update; built test/golden/goldens/app_update_tv_tv140_dark.png
- **TV141** `design/cross-platform/screens/V-tv-update.jsx:8` — V App updates · Android TV · TV — a GitHub build: Update downloads, then the Android installer; built test/golden/goldens/app_update_tv_tv141_dark.png
- **TV142** `design/cross-platform/screens/V-tv-update.jsx:13` — V App updates · Android TV · TV — a security fix; built test/golden/goldens/app_update_tv_tv142_dark.png
- **TV143** `design/cross-platform/screens/V-tv-update.jsx:14` — V App updates · Android TV · TV — About, Check for updates as the first row, 1.4.0 was found; built test/golden/goldens/app_update_tv_tv143_dark.png
- **TV144** `design/cross-platform/screens/V-tv-update.jsx:9` — V App updates · Self-update · Android TV · TV — allow the install: the steps and a path in settings, D-pad on Open settings; built test/golden/goldens/app_update_tv_tv144_dark.png
- **TV145** `design/cross-platform/screens/V-tv-update.jsx:10` — V App updates · Self-update · Android TV · TV — the Android TV Unknown sources panel, Glitch on; approved 2026-12-04 B-0149
- **TV146** `design/cross-platform/screens/V-tv-update.jsx:11` — V App updates · Self-update · Android TV · TV — downloading, D-pad on Cancel; built test/golden/goldens/app_update_tv_tv146_dark.png
- **TV147** `design/cross-platform/screens/V-tv-update.jsx:12` — V App updates · Self-update · Android TV · TV — Android did not install: a QR of the release for the phone, Close; built test/golden/goldens/app_update_tv_tv147_dark.png
- **WS1** `design/cross-platform/screens/W-desktop-tray.jsx:7` — W Window and tray · Windows · taskbar · Menu, connected — the cursor on Disconnect; approved 2026-12-05 B-0147
- **WS2** `design/cross-platform/screens/W-desktop-tray.jsx:9` — W Window and tray · Windows · taskbar · Menu, not connected — the cursor on Connect; approved 2026-12-05 B-0147
- **WS3** `design/cross-platform/screens/W-desktop-tray.jsx:11` — W Window and tray · Windows · taskbar · Connecting — the tooltip under the cursor; approved 2026-12-05 B-0147
- **WS4** `design/cross-platform/screens/W-desktop-tray.jsx:13` — W Window and tray · Windows · taskbar · The first close — a Windows notification; approved 2026-12-05 B-0147
- **WS6** `design/cross-platform/screens/W-desktop-tray.jsx:15` — W Window and tray · Windows · taskbar · Proxy mode, not connected — the tooltip under the cursor; approved 2026-12-17 #34
- **WS7** `design/cross-platform/screens/W-desktop-tray.jsx:18` — W Window and tray · Windows · taskbar · Menu, a proxy running — the mode and the address, the server under them; the cursor on Disconnect; approved 2026-12-22 #34
- **WS8** `design/cross-platform/screens/W-desktop-tray.jsx:19` — W Window and tray · Windows · taskbar · A proxy running — the tooltip with the same lines; approved 2026-12-22 #34
- **WS13** `design/cross-platform/screens/S-causes.jsx:53` — W Window and tray · Windows · taskbar · Tunnel gone, Kill switch off. Hover for the status while the app connects again.; approved 2026-12-29 B-0762
- **WS14** `design/cross-platform/screens/S-causes.jsx:54` — W Window and tray · Windows · taskbar · The same status in the menu. Disconnect stops the attempts.; approved 2026-12-29 B-0762
- **WS9** `design/cross-platform/screens/S-causes.jsx:75` — W Window and tray · Windows · taskbar, why there is no VPN · After the sign-in, Kill switch on, Connect on launch off: why there is no internet. A press on it connects; approved 2026-12-24 #1068
- **WS10** `design/cross-platform/screens/S-causes.jsx:76` — W Window and tray · Windows · taskbar, why there is no VPN · Menu, the port is taken: the cause under the state, its step first; the cursor on Change port; approved 2026-12-24 #1068
- **WS11** `design/cross-platform/screens/S-causes.jsx:77` — W Window and tray · Windows · taskbar, why there is no VPN · No network — the tooltip; approved 2026-12-24 #1068
- **WS12** `design/cross-platform/screens/S-causes.jsx:78` — W Window and tray · Windows · taskbar, why there is no VPN · A connect from the tray failed with the window hidden: the cause. A press on it opens Home; approved 2026-12-24 #1068
- **RM1** `design/cross-platform/screens/R-own-traffic.jsx:10` — R The app's own traffic · Phone · Settings, Advanced — App's own traffic last in CONNECTION; approved 2026-12-05 B-0460
- **RM2** `design/cross-platform/screens/R-own-traffic.jsx:11` — R The app's own traffic · Phone · Sheet, Standard — Through a server, the exception under the server; approved 2026-12-05 B-0460
- **RM3** `design/cross-platform/screens/R-own-traffic.jsx:12` — R The app's own traffic · Phone · Sheet, Advanced — three options, Through a server; approved 2026-12-05 B-0460
- **RM4** `design/cross-platform/screens/R-own-traffic.jsx:13` — R The app's own traffic · Phone · A toast over Home — the server for the app's own traffic does not answer, Settings; approved 2026-12-05 B-0460
- **RM5** `design/cross-platform/screens/R-own-traffic.jsx:19` — R The app's own traffic · Phone · After Settings in the toast — Settings on CONNECTION, the focus on the row (F19 focus); approved 2026-12-09 B-0186
- **RS1** `design/cross-platform/screens/R-own-traffic.jsx:34` — R The app's own traffic · Desktop · simple · Settings › Connection, simple — the row in its own block under the mode; approved 2026-12-05 B-0460
- **RS2** `design/cross-platform/screens/R-own-traffic.jsx:35` — R The app's own traffic · Desktop · simple · Drawer, Standard — Through a server, the exception under the server; approved 2026-12-05 B-0460
- **RS3** `design/cross-platform/screens/R-own-traffic.jsx:36` — R The app's own traffic · Desktop · simple · A toast over Home — it does not answer, Settings; approved 2026-12-05 B-0460
- **RS4** `design/cross-platform/screens/R-own-traffic.jsx:44` — R The app's own traffic · Desktop · simple · After Settings in the toast — Settings › Connection, the focus on the row; approved 2026-12-09 B-0186
- **RP1** `design/cross-platform/screens/R-own-traffic.jsx:45` — R The app's own traffic · Desktop · advanced · Settings › Connection, advanced — the row last, and its drawer, three options; approved 2026-12-05 B-0460
- **TV148** `design/cross-platform/screens/R-own-traffic.jsx:57` — R The app's own traffic · Android TV · TV — Settings › Connection, the row last, the D-pad on it; Settings in the toast leads here too; approved 2026-12-05 B-0460
- **TV149** `design/cross-platform/screens/R-own-traffic.jsx:63` — R The app's own traffic · Android TV · TV — the choice in place: Direct and Through a server with a pool, the exception under the options; approved 2026-12-05 B-0460
- **TV150** `design/cross-platform/screens/R-own-traffic.jsx:65` — R The app's own traffic · Android TV · TV — OK on Through a server: the pools stay in place, Example VPN Auto in force; approved 2026-12-05 B-0460
- **TV151** `design/cross-platform/screens/R-own-traffic.jsx:67` — R The app's own traffic · Android TV · TV — a toast over Home, the D-pad on Settings at once; approved 2026-12-05 B-0460
- **GM1** `design/cross-platform/screens/G-autostart.jsx:25` — G Autostart · Phone · Settings, Standard — its own block under the mode: Connect on launch and Start automatically, both off; built test/golden/goldens/autostart_gm1_dark.png
- **GM2** `design/cross-platform/screens/G-autostart.jsx:26` — G Autostart · Phone · Both on, all granted — the head of CONNECTION muted, VPN access under Start automatically; built test/golden/goldens/autostart_gm2_dark.png
- **GM3** `design/cross-platform/screens/G-autostart.jsx:27` — G Autostart · Phone · On, Xiaomi — at the head battery Optimized and MIUI's Autostart unreadable: warning-fg and ↗; VPN access under the switch; built test/golden/goldens/autostart_gm3_dark.png
- **GM4** `design/cross-platform/screens/G-autostart.jsx:28` — G Autostart · Phone · The update window, Install, the tunnel up — on and everything granted: it reconnects by itself (the K47 line); built test/golden/goldens/autostart_gm4_dark.png
- **GM5** `design/cross-platform/screens/G-autostart.jsx:29` — G Autostart · Phone · The update window, Install — off, or something missing: Open the app to reconnect, and the Start automatically link; built test/golden/goldens/autostart_gm5_dark.png
- **GM6** `design/cross-platform/screens/G-autostart.jsx:30` — G Autostart · Phone · After the link — Settings on CONNECTION, the switch's row found (F19 found); built test/golden/goldens/autostart_gm6_dark.png
- **GM7** `design/cross-platform/screens/G-autostart.jsx:32` — G Autostart · Phone · The update window, Install, the tunnel not up — both on and everything granted: it connects after the install; built test/golden/goldens/autostart_gm7_dark.png
- **GM8** `design/cross-platform/screens/G-autostart.jsx:31` — G Autostart · Phone · After the update link with notifications denied — VPN status warns below Start automatically; built test/golden/goldens/autostart_gm8_dark.png
- **GB1** `design/cross-platform/screens/G-autostart.jsx:37` — G Autostart · Tablet · Tablet — Settings › Connection on a Xiaomi: the head with battery and Autostart warning-fg, the mode block, Start automatically on with VPN access, the connection block; built test/golden/goldens/autostart_gb1_dark.png
- **TV158** `design/cross-platform/screens/G-autostart.jsx:56` — G Autostart · Android TV · TV — Settings › Connection, the whole section: Connect on launch and Start automatically, both off, Share HWID with providers, Change HWID, TLS fingerprint and the app's own traffic; the D-pad on Start automatically; built test/golden/goldens/autostart_tv158_dark.png
- **TV159** `design/cross-platform/screens/G-autostart.jsx:57` — G Autostart · Android TV · TV — both on, another app took the VPN consent: an indented row, the D-pad on it, OK opens the VPN disclosure (TV129), then the Android dialog; built test/golden/goldens/autostart_tv159_dark.png
- **TV160** `design/cross-platform/screens/G-autostart.jsx:58` — G Autostart · Android TV · TV — the update screen, Install, the tunnel up, not ready: the line, and the path to the setting; built test/golden/goldens/autostart_tv160_dark.png
- **TV161** `design/cross-platform/screens/G-autostart.jsx:59` — G Autostart · Android TV · TV — the update screen, Install, the tunnel up, on and everything granted: it reconnects by itself; built test/golden/goldens/autostart_tv161_dark.png
- **QM1** `design/cross-platform/screens/Q-phone-quick-actions.jsx:7` — Q Quick actions · Phone · The shade, connected — the tile lit, a long server name cut by Android, the tunnel’s notification under it; approved 2026-12-17 #35
- **QM2** `design/cross-platform/screens/Q-phone-quick-actions.jsx:9` — Q Quick actions · Phone · A long press on the app’s icon, not connected — Connect over Android’s App info; approved 2026-12-17 #35

## Components

### `design/cross-platform/base.jsx`

- `Icon` :14 — The app's own icon font, GlitchIcons (glitch-icons.js): `size` is the artwork's longest side, and the element's box is size × size. — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 1040 more (52 cards, 1000 frames)
- `type` :24 — used by K3, K4, K5, K6, K7, K8, K9, K10, K11, K12, K13, K14 and 1009 more (49 cards, 972 frames)
- `Spec` :56 — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 40 more (52 cards, 0 frames)
- `SpecGrid` :61 — columns: header labels; rows: [{ label, cells: [node…] }]. — used by K2, K3, K4, K8, K9, K10, K11, K12, K15, K17, K27, K32 and 8 more (20 cards, 0 frames)
- `Specimen` :82 — A labelled specimen: the element, and a mono caption under it. — used by K1, K2, K3, K4, K5, K6, K7, K8, K10, K11, K12, K13 and 35 more (47 cards, 0 frames)
- `SpecRules` :94 — rules: [{ t: 'Heading', items: ['…'] }] The rules take the width the specimens give the card (at least 640) instead of widening it: unwrapped paragraphs woul… — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 40 more (52 cards, 0 frames)
- `rulesFrom` :114 — used by K1, K2, K3, K4, K5, K6, K7, K8, K9, K10, K11, K12 and 40 more (52 cards, 0 frames)
- `Missing` :136 — used by no card or frame
- `XpSpec` :145 — Keyed by theme: <glitch-art> reads its colour token once, so a theme switch remounts the subtree. — used by no card or frame
- `platformOf` :153 — A frame's platform from its id — the second letter: S simple and P advanced are the desktop, M the phone. — used by no card or frame
- `XpScreen` :157 — A frame is drawn with `{ theme }`, the theme it stands in, for a frame whose content names the theme in force (the App theme row: NM51–NM60, NM83–NM85, TB11,… — used by no card or frame

### `design/cross-platform/cards/K1-window-header.jsx`

- `ArtLayer` :5 — Single-colour art drawn as a mask, so the colour is a token and follows the theme. — used by K1, K21, K23, K24, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6 and 461 more (5 cards, 468 frames)
- `ArtGlyph` :26 — used by K1, K21, K23, K24, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6 and 461 more (5 cards, 468 frames)
- `LogoText` :38 — In Reduce motion (K40) the wordmark holds one frame of its glitch and never moves. — used by K1, K2, K33, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7 and 831 more (4 cards, 839 frames)
- `WindowControl` :64 — used by K1, K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0 and 343 more (3 cards, 352 frames)
- `HeaderBell` :94 — `plate` is the colour under the bell, which the dot's ring takes: the headers' surface, the tablet's band bg (K36). — used by K1, K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0 and 717 more (3 cards, 726 frames)
- `wordmarkLeft` :130 — Over the middle of the page: of the content's panel, `rail` 56 in, or of the window where there is no rail (the first run, K44); and never nearer than 24 to… — used by K1, K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0 and 343 more (3 cards, 352 frames)
- `WinHeader` :137 — The header is the desktop's only, so it opens the desktop scope of the page's tokens. — used by K1, K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0 and 343 more (3 cards, 352 frames)
- `IosStatusBar` :168 — ── Mobile header: iOS status bar 44 + top-bar 56 ── The iOS status bar is the device's own chrome, drawn at Apple's geometry, not the app's scale. — used by K1, K21, K23, K24, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6 and 394 more (5 cards, 401 frames)
- `MobileHeader` :203 — used by K1, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6, AM7, AM35, AM24 and 304 more (2 cards, 314 frames)
- `ScreenHeader` :233 — A pushed screen's header (Routing, DNS): the iOS status bar over the 56 top-bar, where the F1 ghost icon-btn arrow_back_ios returns to the screen under it an… — used by K21, K23, K24, AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60 and 146 more (3 cards, 155 frames)

### `design/cross-platform/cards/K10-provider-choice.jsx`

- `providerFact` :18 — K10 — the provider's reply takes priority over the saved expiry, traffic and server count. — used by K10, K15, K16, K21, K26, K32, K33, K36, K52, AS11, AM13, AM46 and 201 more (9 cards, 204 frames)
- `MetaLine` :30 — used by K10, K15, K16, K21, K26, AS11, AM13, AM46, AM47, AP19, SS3, SS13 and 86 more (5 cards, 93 frames)
- `ProviderRow` :41 — K10 — a provider: ⋮ at the left (my-config options for My own servers), the name over the meta line, the provider's best ping, and the chevron 12 in 32 that… — used by K10, K15, K16, K21, K26, AS11, AM13, AM46, AM47, AP19, SS3, SS13 and 86 more (5 cards, 93 frames)
- `FavouritesRow` :75 — used by K10, K15, K16, K21, AS11, AM13, SS3, SS13, SS14, SS15, SM3, SM18 and 16 more (4 cards, 24 frames)
- `ListHeadActions` :98 — The provider choice's two F1 ghost icon-btns (K10), the `actions` of its sheet or drawer: in the header row beside the title, before the close, 16 apart on t… — used by K10, AS11, AM13, SS3, SS13, SS14, SS15, SM3, SM18, SM21
- `ProviderList` :113 — K10 — choose-provider: the search, 12, the Auto row and the providers. — used by K10, K15, K16, K21, AS11, AM13, SS3, SS13, SS14, SS15, SM3, SM18 and 16 more (4 cards, 24 frames)
- `ProviderHead` :130 — The container's title row as the specimens draw it: the title and ListHeadActions. — used by K10

### `design/cross-platform/cards/K11-server-choice.jsx`

- `rowActionsWidth` :16 — The width a list's rows give their actions, so that Auto's empty slot holds the pings at the servers' edge: the desktop's star 28 and ⋮ 32 (the F18 anchor);… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)
- `RowActions` :18 — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 19 more (4 cards, 27 frames)
- `ProviderProtocolLine` :35 — K11 — the second line of a server in a list that gathers several providers' servers (Favourites; the search across every server, K42): the provider in body-s… — used by K8, K11, K16, K21, K32, K33, K36, K52, SS4, SS9, SS10, SS11 and 200 more (8 cards, 204 frames)
- `ServerRow` :54 — K11 — a server: flag 16, the name over its protocol line, the ping. — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 19 more (4 cards, 27 frames)
- `SUMMARY_TEXT` :86 — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)
- `UpdateRefusal` :100 — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)
- `SubscriptionSummary` :117 — K11 — the subscription summary at the top of choose-server, gap 8: [insecure warning] · traffic bar and value · status and refill · F1 ghost icon-btns (Accou… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)
- `ServerCountHead` :158 — K11 — the head of My own servers and of Favourites, in the summary's place: they have no subscription, so only its last facts stay — the server count in body… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)
- `serverCount` :168 — used by K11, K12, K16, K21, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SS4 and 72 more (4 cards, 80 frames)
- `ServerList` :180 — K11 — choose-server, sorted by ping: the summary (My own servers and Favourites have their count head in its place; none where a server is picked for somethi… — used by K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10, SM11 and 18 more (3 cards, 27 frames)

### `design/cross-platform/cards/K12-servers-table.jsx`

- `TableActions` :15 — The actions cell of a server line (B-0471, B-0472), TABLE_ACTIONS wide on every line so the columns never move: the favourite, a dense F1 icon-btn · toggle 2… — used by K8, K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32 and 41 more (2 cards, 51 frames)
- `TableLine` :32 — One line of the servers table: padding 0 16 0 8, gap 24, radius 12, no ring at rest. — used by K8, K12, K39, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2 and 42 more (3 cards, 51 frames)
- `TableRow` :78 — K12 — a server line, 32: flag 16, gap 8, the name in row-title, and at the end its actions (TableActions). — used by K8, K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32 and 41 more (2 cards, 51 frames)
- `TableAutoRow` :100 — Single-line Auto row (K39). — used by K12, K39, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32 and 40 more (2 cards, 50 frames)
- `AutoChip` :119 — K12 — the «Automatic» chip: 24, radius 8, padding 0 8, label-s. — used by K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34 and 41 more (1 cards, 52 frames)
- `GroupHeader` :135 — K12 — a group header, 40: the chevron 12 in 32, the name (label, strong-muted) and its count (body-s), a 1px border rule over the rest, reset (refresh the su… — used by K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34 and 41 more (1 cards, 52 frames)
- `FavouritesGroup` :158 — K12 — Favourites (B-0471), the group after Auto: the servers a user starred, each with its provider after the name, since they come from several. — used by K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34 and 39 more (1 cards, 50 frames)
- `TableGroup` :180 — K12 — a provider group: the header and, expanded, its 32 lines. — used by K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34 and 39 more (1 cards, 50 frames)
- `ServersTableBody` :196 — K12 — the table under ServersTableHead: the Auto line, Favourites, then the groups, gap 8. — used by K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34 and 39 more (1 cards, 50 frames)
- `PinnedTableBody` :212 — K12 — the body scrolled into a group: the group's head holds at the top on bg, right under the columns' names, and its lines run under it, `from` being the f… — used by SP50, SP52, SP53

### `design/cross-platform/cards/K13-settings-page.jsx`

- `SettingsTabStrip` :21 — The strip at the top of the body: K14's segmented control as tabs (`tabs`) — one row in a 1 px surface3 ring, radius 8, each tab 32 (--tab) with its icon 16… — used by K13, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4 and 132 more (1 cards, 143 frames)
- `FieldRow` :35 — The row whose control is a field or a list of them (a routing group's DNS servers, the records): the label in the 240 column, centred on the field's first 32… — used by no card or frame
- `SettingCard` :48 — A stand-alone card: CARD's fill, padding 12, gap 8. — used by K22, IM1, IM16, IM15, IM14, TV31, TV174, TV80, TB14, TB41, TB24, TB25
- `SectionOverline` :66 — A section head of the phone page and of the groups list: overline in muted-fg. — used by K13, K15, K16, K19, K20, K21, K26, K30, K35, K37, K38, K46 and 302 more (13 cards, 301 frames)

### `design/cross-platform/cards/K14-interface-appearance.jsx`

- `ThemePicker` :19 — theme-setting: four swatches at the control height — 40 on the phone, 32 on the desktop (--control) — radius 8, the glyph 16. — used by K13, K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 33 more (2 cards, 43 frames)
- `ScaleSlider` :63 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 7 more (1 cards, 18 frames)
- `PickerTile` :118 — used by K14, K43, K44, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53 and 35 more (3 cards, 44 frames)
- `PickerTiles` :149 — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `MimicChoices` :168 — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `MimicRow` :182 — The row: the label line with its description, the tiles 12 under it. — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `themeName` :193 — App theme on a touch shell: the swatches 12 under the label, and between them the name of the theme in force. — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `ThemeRow` :195 — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `ThemeDesktopRow` :206 — The desktop's App theme: the swatches are the row's control, 12 from the block's edge. — used by K13, K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 8 more (2 cards, 18 frames)
- `MimicDialog` :218 — used by K14, NM60, NM87, NM86, NM35, NM66, NM99, NM100, NM101, NM102
- `ScaleRow` :226 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 7 more (1 cards, 18 frames)
- `ReduceMotionRow` :240 — `description`: a draft in place of lib/i18n's line, where a proposal's frame needs one (K43). — used by K14, K35, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 36 more (2 cards, 46 frames)
- `PlayHomeRow` :249 — used by K14, K42, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 8 more (2 cards, 18 frames)
- `ScaleValueRow` :255 — Interface scale on a touch shell: the value in force and ›, its choice in a sheet. — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `ScaleSampleMark` :266 — used by K14, NM57
- `ScaleChoices` :270 — used by K14, NM57
- `ScaleSheet` :274 — used by K14, NM57
- `ScaleSelectRow` :282 — used by K14, NS17, NS18, NS21, NS22, NS26, NP37, NP40
- `AtInterfaceScale` :292 — used by NM58

### `design/cross-platform/cards/K14-interface.jsx`

- `Segmented` :20 — The segmented control: one row of segments in a 1 px surface3 ring, radius 8, 32 tall on the phone and 28 on the desktop (--segment) — or, on a filled contai… — used by K13, K14, K15, K16, K18, K19, K21, K23, K24, K37, K43, AS10 and 308 more (11 cards, 309 frames)
- `modeLabel` :84 — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 7 more (1 cards, 18 frames)
- `engineName` :94 — used by K14, K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 84 more (2 cards, 94 frames)
- `EngineSegmented` :97 — `unavailable`: engine ids the loaded binary does not link (settings.engine.unavailable on hover). — used by K14, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 8 more (2 cards, 18 frames)
- `EngineRow` :105 — The phone's Engine, as Mode: a row of the CONNECTION group in Advanced, the engine as its second line and ›; a tap opens the F6 sheet without × of the three… — used by K14, K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 84 more (2 cards, 94 frames)
- `EngineDesktopRow` :110 — The desktop's Engine: the K14 segments are the row's control, 12 from the block's edge. — used by K14, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37 and 8 more (2 cards, 18 frames)
- `EngineChoices` :114 — used by K14, NM36
- `EngineSheet` :126 — used by K14, NM36
- `SettingsSelect` :139 — The dropdown, which the UI-kit lacks: the F2 field's box (bg, 1 px strong-muted ring, fg on hover and while open; radius 8, padding 0 12) with the value in b… — used by K14, K15, K16, K46, AS8, AS14, AS27, AS17, AS10, AS12, AP7, AP12 and 93 more (4 cards, 101 frames)
- `LanguageRow` :202 — used by K13, K14, K35, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9 and 105 more (4 cards, 113 frames)
- `LanguageChoices` :206 — used by K14, NS8, NP18, NM27, TB13
- `LanguageSheet` :214 — used by NM27
- `LanguageDrawer` :218 — used by NS8, NP18
- `ModeRow` :225 — Mode, as Language: a row with the active mode and ›, opening the F6 sheet without × on the phone and the F12 drawer on the desktop. — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 7 more (1 cards, 18 frames)
- `ModeChoices` :229 — used by K14, NS9, NP24, NM34
- `ModeSheet` :233 — used by NM34
- `ModeDrawer` :237 — used by NS9, NP24
- `balancerEngine` :247 — used by K14, K15, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26 and 103 more (3 cards, 112 frames)
- `strategiesFor` :248 — used by K14, NP30, NM40
- `balancerEngines` :252 — The strategy rows the engine setting shows: both under Auto, the pinned engine's alone otherwise. — used by K14, K15, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26 and 103 more (3 cards, 112 frames)
- `BalancerStrategyRow` :259 — A balancer's strategy, as Mode and Engine: a row with the strategy in force and ›, titled with the engine's balancer, opening the F6 sheet without × on the p… — used by K14, K15, K43, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26 and 103 more (3 cards, 112 frames)
- `BalancerStrategyChoices` :263 — used by K14, NP30, NM40
- `BalancerStrategySheet` :267 — used by K14, NM40
- `BalancerStrategyDrawer` :275 — used by NP30
- `GeneralRows` :287 — The General tab's rows, desktop: one F19 block, Mode first in both modes; on advanced Engine, and under it the balancer strategy rows: Xray's and Mihomo's un… — used by K14, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 7 more (1 cards, 18 frames)

### `design/cross-platform/cards/K14-segmented-forms.jsx`

- `atTextSize` :6 — A type role at a text size: the font and its line grow, the paddings and the icons around it do not. — used by K14, K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4 and 10 more (2 cards, 20 frames)
- `grown` :9 — A box's height at a text size: the design height plus what its one line grew. — used by K14, K16, K32, K33, K36, K52, NS2, NS3, NS4, NS5, NS6, NS37 and 125 more (6 cards, 131 frames)
- `SegmentedForm` :17 — The switch in rows or in a column. — used by K14, K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4 and 10 more (2 cards, 20 frames)
- `UnderLabel` :78 — A switch under its label at a text size: the label over it at the left, 8 apart. — used by K14
- `SegmentedFormSpecimens` :93 — used by K14

### `design/cross-platform/cards/K15-connection-hwid.jsx`

- `HwidNumber` :13 — used by K13, K15, K35, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24 and 133 more (3 cards, 142 frames)
- `HwidActions` :17 — Change, then copy, as the proxy's password has them (ProxySettings). — used by K13, K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 124 more (2 cards, 134 frames)
- `numberInset` :30 — used by K13, K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 124 more (2 cards, 134 frames)
- `hwidRows` :38 — The HWID in the connection's block, as a list: SettingsGroup divides the rows it gets. — used by K13, K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 124 more (2 cards, 134 frames)
- `TvHwidRows` :51 — The TV's rows: the switch, and «Change HWID» with the number in force as its second line; OK asks. — used by K35, TV175, TV204, TV205, TV206, TV207, TV148, TV158, TV159
- `HwidChangeDialog` :78 — used by K15, NP49, NM76, NM82, TV205
- `HwidOffDialog` :79 — used by K15, NP51, NM78, TV206
- `HwidStates` :83 — used by K15
- `HwidSpecimens` :91 — used by K15

### `design/cross-platform/cards/K15-connection-kill-switch.jsx`

- `KillSwitchDesktopRow` :18 — The row: first in the connection block, the block simple keeps for it alone. — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 27 more (1 cards, 38 frames)
- `KillSwitchOnDialog` :48 — Turning it on takes two steps (B-0701, approved 2026-12-10): NS25 shows them with the first run's step bars over the icon (F13 «steps»); Turn on turns the bl… — used by K15, NS25
- `Countdown` :64 — used by K15, NS28
- `KillSwitchKeepDialog` :68 — used by K15, NS28
- `cutName` :77 — used by no card or frame
- `bypassRequest` :78 — used by K15, AS37, AS38, SP54, SP55, LS33, LS34
- `BypassKillSwitchDialog` :85 — used by K15, AS37, AS38, SP54, SP55, LS33, LS34
- `KillSwitchNote` :96 — used by K5, K9, K15, K32, K33, K40, K42, K52, AP0, AP1, AP2, AP3 and 460 more (8 cards, 464 frames)
- `KillSwitchSpecimens` :119 — The specimens K15's card shows for the kill switch. — used by K15

### `design/cross-platform/cards/K15-connection-mode.jsx`

- `connectionModes` :16 — used by K4, K15, K37, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8 and 185 more (3 cards, 194 frames)
- `connectionModeWord` :17 — used by K4, K8, K9, K15, K22, K32, K33, K36, K40, K42, K46, K48 and 497 more (15 cards, 494 frames)
- `SettingWarning` :43 — A warning by a setting: warning 12 in warning-mark, 4 to the words in body-s warning-fg. — used by K15, K16, K21, K37, AM50, NS12, NS13, NS31, NS36, NS30, NS35, NS14 and 194 more (4 cards, 202 frames)
- `ConnectionModeRow` :59 — The mode row. — used by K15, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 122 more (2 cards, 132 frames)
- `proxyAsksLogin` :79 — Whether the port asks an app to sign in. — used by K15, SS8, SM13, NS13, NS31, NS36, NP35, NM49, NM63, NM65, NM48, TB19 and 2 more (1 cards, 13 frames)
- `ProxyInForce` :83 — What the Proxy row holds in force, as its second line: the address apps reach in code-s, and in Proxy 8 after it whether they sign in — two slots told apart… — used by K15, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 122 more (2 cards, 132 frames)
- `ProxyRow` :95 — The Proxy row, under the mode row in a proxy mode: the label, what is in force as its second line, › 12; the whole row opens the panel (an F12 drawer on the… — used by K15, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 122 more (2 cards, 132 frames)
- `HotspotSwitchRow` :115 — used by K15, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 122 more (2 cards, 132 frames)
- `ConnectionModeGroup` :131 — The mode's block: the mode row and, in a proxy mode, the Proxy row. — used by K15, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25 and 122 more (2 cards, 132 frames)
- `ProxyValueRow` :144 — A value the user types and an app is given: an F19 value row, the label on its line with the row's actions at the right end, 8 under it the F2 one-line field… — used by K15, NS13, NS31, NS36, NP35, NM49, NM63, NM65, NM48, TB19, TB40
- `ProxySettings` :165 — The panel's body, one content in every container and at both depths: one F19 block. — used by K15, NS13, NS31, NS36, NP35, NM49, NM63, NM65, NM48, TB19, TB40
- `ProxySheet` :190 — The panel on the phone: the F6 sheet without ×, titled Proxy with its row's icon, by content up to 80 %. — used by NM49, NM63, NM65, NM48
- `ProxyDrawer` :199 — The panel on the desktop: the F12 drawer; `touch` is a tablet's, in the phone's scope of the tokens (K36). — used by NS13, NS31, NS36, NP35
- `AuthOffDialog` :210 — used by K15, NM48

### `design/cross-platform/cards/K15-connection-tls-ping.jsx`

- `tlsFingerprintsFor` :14 — used by K15, AS8, AS14, AS27, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16 and 55 more (1 cards, 66 frames)
- `fingerprintOptions` :22 — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 28 more (1 cards, 39 frames)
- `FingerprintDesktopRow` :30 — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 27 more (1 cards, 38 frames)
- `FingerprintRow` :46 — The phone: a row of the CONNECTION group, the current value at its right and ›; it opens the F6 sheet of the names, as Language does — the list is too long t… — used by K15, K35, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 92 more (2 cards, 102 frames)
- `FingerprintChoices` :50 — used by K15, NM28
- `FingerprintSheet` :58 — used by K15, NM28
- `probeInForce` :89 — The address in force: the stored one, or the default when none is stored (''). — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 121 more (1 cards, 132 frames)
- `ProbeAddressValue` :92 — An address as a row's value: code-s muted-fg, wrapping at its tokens and never cut (F2, «Width and wrap»). — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 121 more (1 cards, 132 frames)
- `ProbeAddressDesktopRow` :96 — The desktop: the phone's row in the Connection tab's group — the address in force as its second line, the description under it, › 12; the whole row opens the… — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 27 more (1 cards, 38 frames)
- `ProbeAddressRow` :102 — The phone: a row of the CONNECTION group, the address in force as its second line and the description under it, › 12; a tap raises the sheet. — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `ProbeAddressChoices` :109 — The panel's body: Default with the default address as its second line, Custom with the address field under it when chosen. — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressFooter` :128 — used by K15, NP27, NP28, NP29, NM37, NM38, NM39
- `ProbeAddressSheet` :131 — The setting's F6 sheet, without × on the phone. — used by K15, NM37, NM38, NM39
- `ProbeAddressDrawer` :140 — The setting's F12 drawer on the desktop. — used by K15, NP27, NP28, NP29

### `design/cross-platform/cards/K15-connection-updates.jsx`

- `UpdatesRouteRow` :24 — The row of the CONNECTION group: the label, the current route at its right and ›; a tap opens the setting's sheet. — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `UpdatesDesktopRow` :30 — Desktop: a row of the Connection tab's group — the label, the current route as its second line, «Subscriptions and geo files» under it, › 12; the whole row o… — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 27 more (1 cards, 38 frames)
- `UpdatesProxyField` :41 — used by K15, K50, NP15, NP16, NP17, NM17, NM18, NM19, NM20, RM2, RM3, RS2 and 1 more (2 cards, 11 frames)
- `UpdatesServerButton` :51 — The desktop's button ends in «Change» (32), the phone's in ›. — used by K15, K50, NP15, NP16, NP17, NM17, NM18, NM19, NM20, RM2, RM3, RS2 and 1 more (2 cards, 11 frames)
- `UpdatesChoices` :57 — The container's body: on the phone the line saying what downloads, then the three routes as K16 choice rows, the chosen one carrying its proxy or its server. — used by K15, NP15, NP16, NP17, NM17, NM18, NM19, NM20
- `UpdatesSheet` :76 — The setting's F6 sheet, without × on the phone. — used by K15, NM17, NM18, NM19, NM20
- `UpdatesDrawer` :92 — The setting's F12 drawer on the desktop; `picker` as the sheet's. — used by NP15, NP16, NP17

### `design/cross-platform/cards/K15-connection.jsx`

- `connectionSettingLine` :12 — A setting's line under its label. — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 121 more (1 cards, 132 frames)
- `ConnectionRows` :23 — The Connection tab (advanced only): one F19 block of rows, the HWID's (`hwid`: hwidRows' props), two ending in their toggle, then the TLS fingerprint (`finge… — used by K15, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28 and 27 more (1 cards, 38 frames)
- `ConnectionRow` :40 — The same setting as a row of the phone's CONNECTION group: icon, label and toggle, its one line under the label — the description in muted-fg, or the danger… — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `KillSwitchRow` :54 — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `WifiOnlyRow` :59 — The background-download switch as a row of the phone's CONNECTION group: icon, label, toggle, 48. — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `ConnectionGroup` :73 — The phone's CONNECTION section: one F19 group, its rows depending on the mode. — used by K15, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 83 more (1 cards, 94 frames)
- `ConnectionTab` :99 — The desktop's Connection tab: the mode's block, and in advanced 24 under it the connection's rows (ConnectionRows). — used by NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15, NS24, NS25, NS28, NS29 and 26 more (0 cards, 38 frames)

### `design/cross-platform/cards/K16-routing-add-rule.jsx`

- `StepSegments` :15 — The step indicator: one 4 segment per step, gap 8, sharing the width; the steps reached in accent-green, the rest surface3. — used by K15, K16, K26, AM46, AM47, AP19, NS3, NS4, NS5, NS25, NS28, NM4 and 31 more (3 cards, 40 frames)
- `WizardTypeStep` :26 — Step 1: the four kinds as choice rows with their marks; a tap goes to step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardTextStep` :36 — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardCountryStep` :47 — Country: the F2 search over the countries as choice rows, each with its mark; one is picked. — used by K16, NS3, NS4, NS5, NM4, NM5
- `WizardFooter` :61 — The action and the button, pinned under step 2. — used by K16, NS3, NS4, NS5, NM4, NM5
- `AddRuleWizard` :82 — The wizard in its container. — used by NS3, NS4, NS5, NM4, NM5
- `UndoToast` :113 — A change says nothing. — used by K16, K19, K26, DM5

### `design/cross-platform/cards/K16-routing-groups.jsx`

- `groupById` :29 — used by K16, K19, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)
- `groupName` :30 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `appliesEverywhere` :31 — used by K16, NP12, NM14
- `groupApplies` :32 — used by K16, NP12, NM14
- `providerServers` :43 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `serverGroupLabel` :44 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `groupScope` :47 — A group's second line: where it applies. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `UngroupedSettings` :65 — The settings that belong to no group, at the top of the groups column over a divider. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `OrderedGroupRow` :99 — A group row: 48 (a list row with its second line), padding 0 12 0 4, radius 12 — the drag handle (drag_indicator 16 muted in 24), the order number in code-s… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `PreviewAction` :124 — The way into the preview of one server's routing: not a setting, so it does not look like a row or a button of the list — the whole column's width, the contr… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `OrderedGroupsList` :138 — The groups column: the settings that belong to no group, a 1 px border divider 12 above and under it, then every group in one ordered list — the user's and t… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `groupMenu` :172 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `leftOut` :184 — used by K15, K16, K21, AM50, NS13, NS31, NS36, NP35, NP3, NP6, NP8, NP33 and 71 more (3 cards, 80 frames)
- `ProviderProfileState` :186 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `RoutingGroupHeader` :205 — The selected group's header: its name in the title role and its ⋮ (F18) at the column's edge, the menu right-aligned under it; a provider's group carries the… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `LockedField` :230 — A value the group cannot change, drawn as a locked field: the F2 field's box (bg, radius 8, 32 on both platforms, padding 0 12), its ring a step quieter than… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `AppliesToChoice` :247 — Where a group of the user's own applies, open under its row: «All servers» (the default), or «Selected servers» and, under its label, the server groups as ch… — used by K16, NP33, NM41
- `AppliesToRow` :269 — Every group says where it applies, as the first row of its head. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `AppliesToSheet` :283 — «Applies to» of a group of the user's own: the choice as the body of the F6 sheet without × on the phone and of the F12 drawer on the desktop, titled with th… — used by NM41
- `AppliesToDrawer` :291 — used by NP33
- `DeleteGroupDialog` :301 — The confirmation Delete opens (F13): the title names the group, the body says its rules go with it (draft strings). — used by K16, AM50, NP10, NM12
- `NewGroupForm` :355 — Pick the file from its choice row. — used by K16, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97, NM88, NM96, NM89 and 2 more (1 cards, 13 frames)
- `ExportGroupDialog` :407 — used by K16, NP55, NP56, NP57, NM90, NM91, NM92
- `NewGroupFooter` :412 — used by K16, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97, NM88, NM96, NM89 and 2 more (1 cards, 13 frames)
- `NewGroup` :416 — used by NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97, NM88, NM96, NM89, NM94 and 1 more (0 cards, 13 frames)

### `design/cross-platform/cards/K16-routing-outcomes.jsx`

- `outcomesFor` :22 — used by K16, K21, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30
- `OutboundSegment` :27 — `focus`: the keyboard is on this segment — the F1 ring outside it, 2px accent-blue at offset 2, drawn over its neighbours with its 2px gap painted bg, so the… — used by K16, K18, K21, AM45, AM50, AP18, NS3, NS4, NS5, NP3, NP6, NP8 and 68 more (3 cards, 77 frames)
- `OutboundSelector` :59 — rule-out-selector: the outbounds side by side, 24 tall, padding 0 8, label 14/20, the row rounded 8. — used by K16, K18, K21, AM45, AM50, AP18, NS3, NS4, NS5, NP3, NP6, NP8 and 68 more (3 cards, 77 frames)
- `OutboundForm` :70 — The selector whose labels do not fit one row, in even rows or a column (K14, SegmentedForm), in the outbounds' colours. — used by K16
- `OutboundFormSpecimens` :79 — used by K16
- `OutboundChip` :99 — A rule's outbound on its own: one unselected segment, rounded 8 (the phone's rule card). — used by K16
- `groupLabel` :120 — used by K16, K21, K24, K25, AM45, AM50, AP18, NP3, NP6, NP8, NP33, NP34 and 89 more (4 cards, 97 frames)
- `TargetName` :124 — One hop or server as a rule writes it: the flag 16 × 12 and the name in code-s fg, one line with an ellipsis (F7); a server that is gone takes warning 12 in… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `RuleOutcome` :143 — A rule's outcome, as the table and the phone's row write it: an outbound's word in its accent; a named outcome in fg with its glyph, as everywhere a target i… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `TargetLine` :179 — The named outcome inside a control, on one line: a server by its flag and name, a group as its provider's Auto, a chain's hops with arrow_forward 12 muted be… — used by K16, K21, K24, K25, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30 and 25 more (4 cards, 33 frames)
- `RouteTarget` :220 — The rule's target, once its outcome is «server»: the K14 select's box (bg, the strong-muted ring, fg under the pointer), the control's height — 32 on the des… — used by K16, K21, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30
- `ChainHop` :251 — One hop of a chain: its number in code-s muted in a 12 column, the server as the home's select-server-btn on a surface2 plate (Change on the desktop, › on th… — used by K16, K21, NP21, NP22, NP23, NP62, NM31, NM32, NM98, TV211
- `ChainEditor` :278 — The chain: its hops 8 apart, in the order traffic takes them; under them, while it holds fewer than three, the F1 link «Add server»; then one body-s muted li… — used by K16, K21, NP21, NP22, NP23, NP62, NM31, NM32, NM98, TV211
- `RouteTargetBody` :302 — The picker's body. — used by K16, K21, NP21, NP22, NP23, NP62, NM31, NM32, NM98, TV211
- `chainFooter` :316 — A chain is confirmed by Done (F1 secondary across the footer, disabled until two hops are set); a server or a group is taken on the tap that picks it, and th… — used by K21, NP21, NP22, NP23, NP62, NM31, NM32, NM98, TV211
- `RouteTargetDrawer` :320 — The rule drawer's Route to step on the desktop, opened from the form's target: ← back to the form; a provider's servers replace the providers under ← and the… — used by NP21, NP22, NP23, NP62
- `RouteTargetSheet` :330 — The phone: the picker replaces the rule's sheet content under ←, which goes back to the rule (F6, a step deeper); a provider's servers replace the providers… — used by K21, NM31, NM32, NM98
- `CatchAllRow` :342 — Catch All over Advanced Routing's columns: 40, the label, the selector at the column's edge. — used by no card or frame
- `DisclosureRow` :360 — A desktop row that opens elsewhere or expands in place (Split tunneling, Geo files): 40 (LIST_ROW), padding 0 12, radius 8, no fill or ring at rest — hover s… — used by K16, K17, K19, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5 and 62 more (4 cards, 70 frames)
- `SplitTunnelingLink` :378 — Split tunneling opens its drawer (desktop) or sheet (phone): a row of the group's section. — used by K16, K17, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)

### `design/cross-platform/cards/K16-routing-preview.jsx`

- `dnsSource` :8 — The group whose DNS a connection to `server` uses: the first in order that is on, applies to it and sets DNS. — used by K16, NP12, NM14
- `OutcomeWord` :39 — An outcome's word in its outbound's accent, as a rule's outcome is written. — used by K16, NP12, NM14
- `AppliedRuleRow` :47 — One applied rule, read-only: the parsed type as the input row's chip in a 96 column, the value in code-s (wrapping at its tokens, never cut), and at the end… — used by K16, NP12, NM14
- `SectionCount` :66 — A section's count after its overline, in code-s muted. — used by K16, NP12, NM14
- `ServerPreview` :75 — The preview's body, the F12 drawer's on the desktop and the F6 sheet's on the phone. — used by K16, NP12, NM14
- `ServerPreviewContainer` :124 — used by NP12, NM14

### `design/cross-platform/cards/K16-routing-rules.jsx`

- `RulesTableHead` :10 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `RuleActions` :20 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `RuleRow` :50 — A rule: 32 tall, padding 8, radius 8, a list row of the Rules section — no fill or ring at rest, surface2 under the pointer; rows 4 apart, so two checked row… — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `NoRules` :95 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `RulesTable` :99 — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `KindChip` :113 — The parsed type as the field reads it: 24, padding 0 8, radius 8, code-s; one cue, the surface3 fill, no ring. — used by K16, K21, AS9, AP8, AM11, AM50, NP55, NP56, NP57, NP11, NP61, NP53 and 39 more (2 cards, 49 frames)
- `RuleTypeChoices` :123 — K16 and K21: single-select wrapping F1 secondaries, 8 apart; the chosen one in the picked green (PICKED_TYPE). — used by K16, K21, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleDrawer` :138 — used by AP18, NP31, NP32
- `ViewToggle` :161 — `height`: var(--control) on the desktop's Rules toolbar, where every control is 32. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `ToolbarSearch` :169 — The search of the rules toolbar: the F2 search, compact, so every control on the line shares one height; a fixed 240 that never gives way. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `RulesToolbar` :177 — The Rules section's head: one 32 line — the overline «Rules», the search, «Table | Text», every control 32 (--control) on the line's centre; a primary sectio… — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `namedInTable` :210 — The text view: an F2-boxed editor in code 14/20 with a 32 gutter of line numbers in muted-fg; a line wraps at its tokens' edges. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `RulesTextEditor` :212 — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `RulesCard` :241 — The «Rules» section of Advanced, not a card: the rows lie on the page, as every list of the tab does. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)
- `AdvancedGroupHead` :259 — The selected group's head over its rules: its header with ⋮, then Applies to, Split tunneling, Geo files and DNS as rows of one list with no gap between them. — used by K16, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10 and 32 more (1 cards, 43 frames)

### `design/cross-platform/cards/K16-routing-standard.jsx`

- `EntryMark` :22 — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `EntryStatus` :44 — An entry's status line. — used by K16, K35, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4 and 16 more (2 cards, 26 frames)
- `ListRow` :76 — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `ValueLine` :88 — The value and its tag on one line: the value in code-s (or the label role for a name), the tag in body-s muted after it; `under`: where the two do not fit, t… — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `RemoveSlot` :99 — × 12 in the 32 trailing slot: removes, with an undo toast and no dialog. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `RefreshSlot` :109 — Refresh, K17's glyph and act, before the row's own control: a row whose file is not there fetches it again. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `EntryRow` :114 — `refresh`: the state of the row's Refresh. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `EntryRows` :127 — A list's entries are the rows of one F19 block, on the desktop and the phone alike. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `MoreRulesLine` :133 — The rules a mode cannot show stay untouched; one F1 link to the Mode setting counts them. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `PresetRow` :140 — The preset waits for a geo file as a country does: `status` is GEO_FILE_STATE's, the second line under its label. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `ProviderRuleLine` :151 — A provider's rule, read-only: 32 tall on the provider row's columns — the mark, the value and its tag, the outcome in its outbound's accent at the end. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `ProviderRuleGroup` :172 — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `PriorityRow` :197 — «Priority»: the position of My rules in the group order, first or last. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `RoutingToolbar` :211 — The toolbar over Standard's lists. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `BlockRows` :229 — Block's rows: the preset first, then the entries, in one F19 block. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)
- `StandardRouting` :245 — Routing in Standard, desktop tab and phone screen alike: the toolbar, the mode's list, Block (the preset first), Provider rules (a row per provider, then Pri… — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)

### `design/cross-platform/cards/K17-geo-files.jsx`

- `GeodatStatus` :15 — The line under the URL: what the file is doing on the left in body-s, its size on the right in code-s. — used by K17, K47, K51, NP8, NM43, VM1, VM2, VM3, VM13, VM15, VM16, VM17 and 19 more (3 cards, 28 frames)
- `Geodat` :47 — geodat-settings, with no card of its own: a header line — the file's name in row-title and the refresh, an F1 ghost icon-btn (reset; 28 on the desktop, 32 on… — used by K17, NP8, NM43
- `GeoFilesRow` :76 — Geo files (advanced and the phone): a row of the selected group's section that opens its panel. — used by K16, K17, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)
- `GeoFilesBody` :82 — The panel's body: geoip over geosite 24 apart, each a header, the field and the status. — used by K17, NP8, NM43
- `GeoFilesSheet` :93 — The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. — used by NM43
- `GeoFilesDrawer` :101 — used by NP8

### `design/cross-platform/cards/K18-split-tunneling.jsx`

- `RuleTypeRow` :5 — «Rule type»: which list the picked apps join, direct or proxy (never reject — VpnService cannot). — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `AppRow` :22 — routing-select-app's row, a list row: 56 on the phone and 48 on the desktop (LIST_ROW_TALL), padding 0 12, radius 8, no fill or ring at rest — hover surface2… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5, TV60, TV61, TV67 and 1 more (1 cards, 12 frames)
- `TypedProcessRow` :67 — The search's offer of what was typed as a process (Windows), the last row of the list: a list row of one line (LIST_ROW), padding 0 12, radius 8, no fill at… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `ProcessSearchLine` :99 — The search's line on Windows: the F2 search across the rest, at least 200, and the K14 segmented «Installed | Running» raised to the line's 32, as the rules… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `HideSystemAppsLine` :112 — The phone's search block: the F2 search across the full width, and under it, left-aligned with the field's edge, the F3 checkbox «Hide system apps» at the co… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingBody` :130 — The picker's body, shared by the F12 drawer (Windows: «Choose processes») and the F6 sheet (Android: «Choose apps»): the rule type, the list's label, the sea… — used by K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5
- `SplitTunnelingFooter` :154 — The drawer's footer on Windows: «Browse…» opens the system's open-file dialog for programs (.exe), and the file's exe name joins the list as a typed one does. — used by K18, NP5, NP25, NP26

### `design/cross-platform/cards/K19-dns.jsx`

- `EngineTags` :18 — The engines' limits on a server field, as tags: 24, padding 0 8, radius 8, surface3, body-s strong-muted. — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NP6, NP34 and 16 more (2 cards, 26 frames)
- `DnsServerFields` :33 — dns-server's body: an F2 field in code holding the servers, one per line, each wrapping at its tokens' edges and never cut; 4 under it the formats in body-s… — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NP6, NP34 and 16 more (2 cards, 26 frames)
- `DnsRecordRow` :57 — One record: the domain in an F2 field in code, the icon-btn that removes the record on its first line (RemovableField); 4 under it the addresses in a second… — used by K19, NP6, NP34, NP58, NM10, NM42, NM93
- `DnsRecords` :71 — The records 8 apart, a 1 px border line between two, and the F1 link «Add record» with its icon. — used by K19, NP6, NP34, NP58, NM10, NM42, NM93
- `DnsRecordsField` :87 — The records as a labelled setting of the panel: on the phone the label line carries the list's Edit (ListEditButton), `editing` its Edit mode. — used by K19, NP6, NP34, NP58, NM10, NM42, NM93
- `dnsOf` :102 — What a group's DNS section holds: every group's DNS is edited — a provider's, like its rules, until the subscription next updates (K16, the line under the gr… — used by K16, K19, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)
- `dnsValue` :105 — What the DNS row holds: the servers through the VPN as the group sets them, one line. — used by K16, K19, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)
- `DnsSectionRow` :111 — The group's DNS: a row of the group's list beside Split tunneling and Geo files, the servers in force as its value before › 12 on the desktop and as its seco… — used by K16, K19, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25 and 61 more (3 cards, 70 frames)
- `DnsPanelField` :120 — One labelled setting of the panel: the label in row-title, 8 under it the control, across the body. — used by K19, NP6, NP34, NP58, NM10, NM42, NM93
- `DnsBody` :136 — The panel's body, 24 between the settings: the two servers (fields with their formats line and tags), Domain Strategy — the K14 segmented row, across the pan… — used by K19, NP6, NP34, NP58, NM10, NM42, NM93
- `DnsSheet` :164 — The F6 sheet without × on the phone and the F12 drawer on the desktop, titled with the row's label. — used by NM10, NM42, NM93
- `DnsDrawer` :172 — used by NP6, NP34, NP58
- `DnsStandard` :204 — Standard's DNS: the last section of Standard's Routing, desktop tab and phone screen alike — «DNS server», one F19 block of choice rows: Automatic, Provider,… — used by K16, K19, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4 and 10 more (2 cards, 20 frames)

### `design/cross-platform/cards/K2-rail.jsx`

- `QuickThemeToggler` :5 — ── quick-theme-toggler (161:8732): previews the theme it switches to, so its swatch never follows the active theme ── — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0, AP1 and 332 more (2 cards, 342 frames)
- `withHotspot` :40 — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0, AP1 and 332 more (2 cards, 342 frames)
- `Rail` :47 — ── Rail: app-bar sidebar, 56 (--rail) ── Items are 40 squares (--rail-item), radius 8, 8 apart and 8 from the rail's edges; the active one is a surface2 fill… — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0, AP1 and 332 more (2 cards, 342 frames)
- `MobileNav` :101 — `floating` lays the bar over the bottom of a scrolling page, which then ends in MOBILE_NAV_AREA of padding so its last row can clear the pill. — used by K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6, AM7, AM35, AM24, AM34 and 368 more (1 cards, 379 frames)
- `ShellSpecimen` :122 — The shell with a stand-in for a page's first block, 16 from the panel's top and left. — used by K2

### `design/cross-platform/cards/K20-about.jsx`

- `VersionRow` :11 — One version, a row of the versions' list: an F19 value row (SettingsGroupValueRow) — the name in label-s muted-fg on the label line, with copy at its right e… — used by K20, K35, NS7, NS10, NS11, NS23, NP7, NP38, NM1, NM69, NM52, NM53 and 106 more (2 cards, 116 frames)
- `VersionsList` :22 — The versions as one list: one F19 block (surface, no ring, radius 8 on the desktop, 12 on the phone) of the rows, divided by its lines, across the page's col… — used by K20, NS7, NS10, NS11, NS23, NP7, NP38, NM1, NM69, NM52, NM53, NM54 and 102 more (1 cards, 113 frames)
- `SupportRow` :35 — The entry to the diagnostics for a provider's support (K26–K28): «Support» and the F1 secondary «Collect diagnostics» at the end of one F19 row — 40 on the d… — used by K20, NS7, NS10, NS11, NS23, NP7, NP38, NM1, NM69, NM52, NM53, NM54 and 102 more (1 cards, 113 frames)
- `ReceiveFromTvRow` :47 — The entry to what a TV sends (K38, B-0473): one F19 link row, devices, «Receive from TV» and › 12 — 40 on the desktop, 48 on the phone — in a block of its ow… — used by K20, NS7, NS10, NS11, NS23, NP7, NP38, NM1, NM69, NM52, NM53, NM54 and 102 more (1 cards, 113 frames)
- `AboutLinks` :63 — The app's own links, one F19 block, About's last (B-0687): telegram, «Telegram group» and ↗ 12 — the system opens the address, the row leaves the app — over… — used by K20, NS7, NS10, NS11, NS23, NP7, NP38, NM1, NM69, NM52, NM53, NM54 and 102 more (1 cards, 113 frames)
- `CommunityAddressRow` :75 — The TV's row for the group (B-0687): an F19 value row to read, with no focus — «Telegram group» over the address in code-s strong-muted, for the phone's Tele… — used by K35, TV165, TV27, TV143
- `AboutTab` :85 — The desktop About tab: the versions, Support, Receive from TV and the links' block, 24 apart, in the page's column. — used by K20, NS7, NS10, NS11, NS23, NP7, NP38, DS1, DS2, DS3, DS4, DS5 and 9 more (1 cards, 20 frames)
- `AboutPhone` :99 — The phone's ABOUT section: the versions, then Support, Receive from TV and the links' block, 24 apart, one F19 block each. — used by K20, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 82 more (1 cards, 93 frames)
- `licenceGroupsFor` :177 — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicencesNote` :198 — The line at the top of the list: the shipped app links GPL-3.0 engines, so as distributed it is a GPL-3.0 combined work, while its own sources stay MPL-2.0 (… — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicenceRow` :218 — One component: its name over its licence, › 12 — an F19 link row; a tap opens the licence's text as the next step of the same container. — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicencesList` :224 — The list: the note, then one section per group — an overline over one F19 block — 24 apart, from the top of the container's body. — used by K20, NS10, NS11, NM44, NM45, NM46, TV40, TB18
- `LicenceText` :238 — One licence's text: the paragraphs in body strong-muted, wrapping in full, 12 apart; never a field, never cut. — used by K20, NS10, NS11, NM44, NM45, NM46, TV41, TB18
- `ScrolledToLicence` :249 — Starts the nearest scroller at the row of `name`, so the cut falls between rows. — used by NM44, NM45, NM46
- `LicencesDrawer` :268 — The container. — used by NS10, NS11, TB18
- `LicencesSheet` :283 — The phone: the F6 sheet without × (swipe, back, scrim), description in the header, up to 80 % (675); the body scrolls under the 36 fade. — used by NM44, NM45, NM46

### `design/cross-platform/cards/K21-phone-routing.jsx`

- `NavRow` :15 — used by K21, K24, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 84 more (2 cards, 94 frames)
- `NavGroup` :22 — ids: the rows of one block — the sections in Settings, logs and inspector on the Info screen. — used by K21, K24, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 84 more (2 cards, 94 frames)
- `PhoneConnection` :34 — used by NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60 and 78 more (0 cards, 90 frames)
- `PhoneRuleRow` :60 — used by K21, AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM7, NM23 and 33 more (1 cards, 44 frames)
- `PhoneRulesBar` :106 — Above the phone's rows: at rest the F1 secondary «Add rule» across the column and under it the filter chips; with a selection, the count and «Cancel» (F1 sec… — used by K21, AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM7, NM23 and 33 more (1 cards, 44 frames)
- `RuleFormField` :138 — One labelled field of the rule's form: the label in row-title, 8 under it the control. — used by K16, K21, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleForm` :152 — The rule's form, the F6 sheet's body: Type (RuleTypeChoices: wrapping F1 secondaries 40, the chosen one green), Value (the F2 field in code with its message… — used by K16, K21, AM45, AP18, NP31, NP32, NM24, NM25, NM26, NM30
- `RuleSheet` :174 — «Add rule» and a tap on a rule open this F6 sheet, without ×. — used by K21, AM45, NM24, NM25, NM26, NM30
- `PhoneGroupSection` :196 — The selected group's section on the phone: its header with ⋮ (`menu` opens it) — for a provider's group the reset line and its profile's state (`profile`), f… — used by K21, AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM7, NM23 and 33 more (1 cards, 44 frames)
- `PhoneRoutingAdvanced` :216 — Advanced Routing on the phone's Routing screen, the desktop's columns stacked: the settings that belong to no group (Catch All, FakeIp) as one F19 block; the… — used by K21, AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM7, NM23 and 33 more (1 cards, 44 frames)
- `phoneStage` :240 — used by K21

### `design/cross-platform/cards/K22-connection-info.jsx`

- `AddressValue` :25 — An address in code-s fg, or the family's phrase in body-s muted-fg. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 16 more (1 cards, 27 frames)
- `StatusWord` :30 — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 16 more (1 cards, 27 frames)
- `StripSlot` :37 — A slot of the strip: its parts 8 apart (an icon 12 and its value 4 apart), on the strip's centre line. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 5 more (1 cards, 16 frames)
- `ConnectionStrip` :53 — advanced, under the window header across the body: 48, padding 0 16, slots 24 apart, a 1 px border line under it. — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 5 more (1 cards, 16 frames)
- `proxyAccessValues` :140 — used by K22, SS8, SM13, TB39
- `proxyUrl` :145 — What «Copy as URL» copies: http://login:password@host:port, or http://host:port without Auth. — used by no card or frame
- `ProxyAddressLink` :149 — The address where a status names it — under the mascot (K9), at the strip's end, in the phone's card, beside the advanced home's mode chip (K4): an F1 link ·… — used by K22, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11 and 16 more (1 cards, 27 frames)
- `ProxyAccessBody` :157 — The panel's body, one content in the drawer and the sheet: one F19 block of value rows — Address, Login, Password — each its value in code-s fg, wrapping at… — used by K22, SS8, SM13, TB39
- `ProxyAccessFooter` :171 — The footer: «Copy as URL», an F1 secondary across the width with copy — the one string an app that takes a proxy URL needs (proxyUrl); it confirms itself, th… — used by K22, SS8, SM13, TB39
- `ProxyAccessDrawer` :175 — The desktop: the F12 drawer titled with the mode's word; ×, Esc and the scrim close it. — used by SS8, TB39
- `ProxyAccessSheet` :184 — The phone: the F6 sheet without ×, with the mode row's lan; swipe, Back and the scrim close it. — used by SM13
- `ConnectionSummaryCard` :201 — The phone's Info screen: K13's setting card with mobiledata_arrows and the status word in its colour; under the header the rows, no fill. — used by K22, IM1, IM16, IM15, IM14, TV31, TV174, TV80, TB14, TB41, TB24, TB25

### `design/cross-platform/cards/K23-logs.jsx`

- `LogLevelSegmented` :22 — K14's segmented control, one colour: the selected level is the picked green. — used by K23, IP1, IP2, IP4, IP7, IP14, IM2, IM3, IM6, IM7, TV32, TB14 and 1 more (1 cards, 12 frames)
- `LogsToolbar` :29 — The Logs toolbar: «Log level» in label muted-fg and the level, the search, the stream actions. — used by K23, IP1, IP2, IP4, IP7, IP14, IM2, IM3, IM6, IM7
- `logTemplate` :57 — Time 88, Level 56, Component 136, Message the rest. — used by K23, IP1, IP2, IP4, IP7, IP14, TV32
- `LogsTableHead` :60 — used by K23, IP1, IP2, IP4, IP7, IP14, TV32
- `LogRow` :67 — A log line: 32, padding 0 8, radius 12, code-s on one line each, cut with an ellipsis: the time in muted-fg, the level as the core writes it in its colour, t… — used by K23, IP1, IP2, IP4, IP7, IP14, TV32
- `LogsTable` :78 — used by K23, IP1, IP2, IP4, IP7, IP14
- `PhoneLogRow` :89 — The phone's log line: the time in muted-fg and the level in its colour over the message in fg. — used by K23, IM2, IM3, IM6, IM7, TB14, TB41

### `design/cross-platform/cards/K24-inspector-recording.jsx`

- `ruPlural` :10 — The recording's words, and the toolbar's around them, in the locales its width is checked in: English, which every frame draws; Russian, the longest line; Ge… — used by K24, K27, AM46, AM47, AP19, IP3, IP6, IP5, IP8, IP9, IP10, IP11 and 36 more (2 cards, 46 frames)
- `RecordingDot` :37 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 16 more (1 cards, 27 frames)
- `TimeLeft` :49 — «4:12 left» — the minutes and seconds in code-s fg, so the digits do not shift as they count, the word in body-s strong-muted. — used by K24, K27, AM46, AM47, AP19, IP3, IP6, IP5, IP8, IP9, IP10, IP11 and 34 more (2 cards, 44 frames)
- `RecordingClock` :62 — The recording's time left: the dot, 8, then TimeLeft. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 16 more (1 cards, 27 frames)
- `recordingCount` :71 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingCount` :74 — What the buffer holds once the recording has stopped: body-s muted-fg. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingStatus` :80 — state: recording — the time left; stopped — the count; idle, before the first recording — nothing: Start recording stands alone in its place, and the list un… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingButton` :88 — Stop while it runs, Start recording before the first and once it has stopped: one F1 secondary in one place. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `RecordingControl` :94 — The desktop toolbar's recording, in the place pause holds in Logs: the status, 12, the button. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `PhoneRecordingLine` :105 — The phone's recording line, the toolbar's first: 32, the status at the left, the F1 secondary compact (32) at the right edge, on one centre line. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `PhoneInspectorActions` :115 — The phone Inspector's header: Clear and Share, in the places they hold in Logs' header; pause has no place here. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `InspectorRecordingSpecimens` :127 — used by K24

### `design/cross-platform/cards/K24-inspector.jsx`

- `outcomeOf` :10 — Which outcome a connection had: block and a rejected connection are reject, direct is direct, and whatever leaves through a server is proxy — the tags proxy… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `outcomeColor` :21 — The core's outbound tag in its K16 colour: proxy and proxy-N accent-green, direct accent-blue, block and a rejected connection accent-pink, the core's own pl… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `byOutcome` :32 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `OutcomeFilter` :38 — K14's segmented control, one colour, as the log level is: the selected tab is the picked green, the others strong-muted, and the outcomes keep their colours… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `InspectorToolbar` :58 — The Routing Inspector's toolbar: no level — the level drives logs, not the inspector — and the outcome filter in the level's place, before the search. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 7 more (1 cards, 18 frames)
- `NoConnections` :113 — A list with nothing to show: one line in body muted-fg on the rows' text inset, no illustration, as an empty list reads elsewhere (K16 «No rules», K30 «No no… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 14 more (1 cards, 25 frames)
- `inspectorTemplate` :137 — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `InspectorTableHead` :148 — `handle` draws one edge in a state, to show it: { column: 'Outbound', state: 'hover' } — the edge before that column. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `NamedOutbound` :170 — The outbound of a connection that took a named server, group or chain (a rule's «server» outcome, K16): the target's name in fg with the glyph the Route to p… — used by K24, K25, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1 and 15 more (2 cards, 25 frames)
- `InspectorRow` :192 — A connection: 32, padding 0 8, gap 8, radius 12, code-s: the time and network in muted-fg, host:port in strong-muted, source and inbound in fg, the outbound… — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `InspectorTable` :208 — `filter`: the outcome tab; `selected` and `hover` count the rows it leaves. — used by K24, IP3, IP6, IP5, IP8, IP9, IP10, IP11, IP12, IP13, IS1, IS2 and 5 more (1 cards, 16 frames)
- `PhoneInspectorList` :218 — The phone's list of connections under the outcome tab. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `PhoneInspectorRow` :229 — The phone's connection: host:port in fg over the time, the network and the outbound in their colours, or the named target, which gives way first. — used by K24, IM4, IM5, IM8, IM10, IM11, IM12, IM13, TB24, TB25
- `tableHeight` :247 — used by K24

### `design/cross-platform/cards/K25-record-details.jsx`

- `DetailField` :12 — A field: the label in label-s muted-fg in a 96 column, 8, the value in code 14/20 on one line. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `detailValue` :29 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `columnTitle` :33 — The record's name: a log by its time, a connection by its host. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `sheetTitle` :34 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `copyAction` :36 — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `RecordDetails` :45 — The containers of the same fields. — used by K25, IP2, IP3, IP12, IP13, IS2, IM3, IM5
- `LogDetails` :74 — A log: named by its time; the level in its colour, the component, the whole message. — used by K25, IP2, IM3
- `splitAddress` :87 — host:port, IPv6 in brackets, as the core writes it → the host and the port. — used by K25, IP3, IP12, IP13, IS2, IM5
- `ConnectionDetails` :97 — A connection: named by its host; the port, network, source, inbound, the outbound in its colour or its named target, the engine, the time and the rule. — used by K25, IP3, IP12, IP13, IS2, IM5

### `design/cross-platform/cards/K26-diagnostics-provider.jsx`

- `DiagnosticsProviderList` :19 — One provider is picked: K10's choice rows, LIST_GAP apart — 8 on the phone, none in the drawer. — used by K26, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 5 more (1 cards, 16 frames)
- `CheckAddressRow` :34 — One address: the F2 config field, wrapping at the URL's tokens and growing by 20 lines, with its message line, and the icon-btn that removes it on the field'… — used by K26, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 8 more (1 cards, 19 frames)
- `CheckAddressesSection` :49 — «Check addresses», a section with no card: a 32 line with the overline and, at its right, the disclosure glyph in its 32 slot — ⌄ collapsed (the default), ⌃… — used by K26, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 8 more (1 cards, 19 frames)
- `DiagnosticsProviderStep` :82 — Step 1: the providers and, 24 under them, the addresses' section; «Run» is the footer. — used by K26, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 5 more (1 cards, 16 frames)

### `design/cross-platform/cards/K27-diagnostics-run.jsx`

- `Millis` :21 — A number in code-s with «ms» in muted-fg, as K8 writes the ping. — used by K27, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 16 more (1 cards, 27 frames)
- `ChecksPassed` :31 — «6/6»: every check passed in accent-green, some in accent-yellow. — used by K27, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 16 more (1 cards, 27 frames)
- `DiagnosticServerRow` :39 — One server of the run, 32, padding 0 12, radius 12, no ring: flag 16, the name in body, then its state. — used by K27, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 16 more (1 cards, 27 frames)
- `DiagnosticsListHead` :69 — The head over the rows: 24, overline muted-fg, a border line under it, the rows' padding and columns. — used by K27, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 16 more (1 cards, 27 frames)
- `DiagnosticsProgress` :90 — «12 of 30 servers», body-s muted-fg, and at the line's right end the time left as K24 writes it, «1:20 left» (TimeLeft, without the recording's dot): the ste… — used by K27, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 6 more (1 cards, 17 frames)
- `ProgressAtDoubleText` :100 — The line at the system's text size 2: the same type at twice its size in the same column. — used by K27
- `DiagnosticsList` :111 — The rows under their head; `height` fixes the list's own scroller (the phone's sheet), else it takes what its column leaves (the drawer). — used by AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8, DP1 and 15 more (0 cards, 27 frames)

### `design/cross-platform/cards/K28-diagnostics-result.jsx`

- `DiagnosticsSummary` :9 — «28 of 30 servers answering» in the title role; a stopped run says so under it in body-s muted-fg, with the servers checked out of the provider's total (`tot… — used by K28, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 15 more (1 cards, 26 frames)
- `failureCounts` :30 — The failures of a finished run, counted by kind. — used by K28, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 15 more (1 cards, 26 frames)
- `DiagnosticsActions` :41 — The footer of step 3: «Open provider support», the F1 link in its external form, only when the provider set a support-url; then two F1 buttons of equal width… — used by K28, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 14 more (1 cards, 25 frames)

### `design/cross-platform/cards/K29-share-server.jsx`

- `ServerNameRow` :5 — A server as one F19 value row: its name in body-s fg and its K8 protocol, 8 apart. — used by K8, K29, AS8, AS14, AS27, AS17, AP7, AP12, AM10, AM16, AM36, AM20 and 15 more (2 cards, 25 frames)
- `qrModules` :23 — A version-2 code's fixed patterns — three finders, their separators, the timing lines, the alignment square — over modules drawn from `seed`: a stand-in for… — used by K29, K34, K37, SS5, SP3, SM5, TV137, TV138, TV58, TV162, TV164, TV19 and 14 more (3 cards, 23 frames)
- `QrCode` :56 — The link's QR code, 240: the ink on its paper — dark on light in every theme (--qr-ink, --qr-paper) — with a 20 quiet zone, radius 12 and a border ring. — used by K29, K34, K37, SS5, SP3, SM5, TV137, TV138, TV58, TV162, TV164, TV19 and 14 more (3 cards, 23 frames)
- `ShareServer` :74 — Share — a server of the user's own: its QR code centred, 24 under it one F19 block — the server by name and protocol, and the text it was added from in full… — used by K29, SS5, SP3, SM5

### `design/cross-platform/cards/K3-empty-state.jsx`

- `EmptyState` :9 — ── Empty state "No servers" ── layout: desktop (simple body) · advanced (servers-table, text-to-button gap 16) · mobile (full-width button). — used by K3, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0, AP1 and 138 more (2 cards, 148 frames)
- `ProviderSaid` :28 — The provider's answer is plain text. — used by K3, K7, K11, K16, K21, AS1, AS2, AS3, AS4, AS5, AS6, AS7 and 90 more (5 cards, 97 frames)
- `WaitingState` :44 — reason: an entry of NO_SERVERS or KILL_SWITCH_DOWNLOAD. — used by K3, SM79, SM80, SM82, SM83, SM86, SM84, SS57, SS59, SP37, SS67, TV191 and 14 more (1 cards, 25 frames)
- `WaitingSubscriptionRow` :66 — used by K3, SM79, SM80, SM82, SM83, SM84, SS57, SS59, SS67

### `design/cross-platform/cards/K30-notifications.jsx`

- `AnnouncementCard` :11 — One provider's announcement: the F8 inbox card titled with the provider's name, its text as the body, the time it arrived in the footer; no action, since an… — used by K30, US1, US2, US8, US12, US13, US14, US15, US16, UP1, UM1, UM2 and 12 more (1 cards, 23 frames)
- `NotificationCentre` :17 — The centre's body: the announcements newest first, 12 apart; with none, one line in body muted-fg. — used by K30, US1, US2, US8, US12, US13, US14, US15, US16, UP1, UM1, UM2 and 12 more (1 cards, 23 frames)
- `NotificationsDrawer` :30 — used by US1, US2, UP1, UM1, UM2, UM4
- `AnnouncementSwitches` :41 — Settings, desktop: the section «Announcements» under General's block, one F19 block with a 40 row per provider with a subscription — the provider's name as t… — used by K30, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1 and 5 more (1 cards, 16 frames)
- `PhoneAnnouncementSwitches` :54 — Settings, phone: the same section as one F19 block after INTERFACE, a 48 row per provider. — used by K30, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 79 more (1 cards, 90 frames)

### `design/cross-platform/cards/K31-record-share.jsx`

- `asShown` :10 — used by IP4, IP5, IM6, IM7
- `asShared` :11 — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `sharedTime` :14 — What leaves carries the time in UTC; the samples' device is three hours ahead of it. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `shareConnection` :42 — A Mihomo session's connections; a process rule names the app. — used by K31, IP5, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `logsOnScreen` :67 — The rows as the Logs table and the Routing Inspector show them. — used by IP4, IM6, IM7
- `connectionsOnScreen` :68 — used by IP5
- `logsShareText` :74 — What leaves, as the app writes it, for either position of the switch: logs one line a record — the time in UTC, the level, the component and the message (the… — used by K31, IP4, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8 and 1 more (1 cards, 12 frames)
- `connectionsShareText` :75 — used by K31, IP5, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `HideAppNamesRow` :84 — «Hide app names»: one F19 row — visibility_off, the label, the F3 toggler — that toggles from anywhere on it. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `SharePreview` :94 — The preview: K7's config editor holding exactly the text that leaves, read-only — the filled look, no caret and no message line. — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `ShareActions` :102 — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)
- `RecordShare` :119 — What Share opens in Logs (K23) and the Routing Inspector (K24): the F12 drawer on the desktop, the F6 sheet without × on the phone, titled «Share». — used by K31, IP4, IP5, IM6, IM7, DS6, DS7, DS8, DP4, DM6, DM7, DM11 and 2 more (1 cards, 13 frames)

### `design/cross-platform/cards/K32-tv-focus.jsx`

- `TvFocusScaled` :20 — used by K32
- `focusRow` :25 — used by K32
- `TvFocusCells` :27 — used by K32
- `TvFocusEdge` :81 — A strip of the shelf at the main column's left edge: the lead's last 40 at the left, the gutter, the main column's clip (FOCUS_ROOM outside its edge, as the… — used by K32
- `TvFocusRowEdge` :110 — A list row across the main column at C's 1.04: the row grows past the column's clip at both ends. — used by K32
- `TvFocusEdgeEnd` :137 — The shelf's end at the main column's right edge: the row stopped, Add (the last tile) focused on the column's edge, and the row's clip running on past it by… — used by K32
- `TvFocusRecord` :161 — The record under K32's grid: the four looks side by side, then the edges. — used by K32

### `design/cross-platform/cards/K32-tv-shell.jsx`

- `TvLeadHead` :13 — The navigation is the F5 pill under the logo, in the lead column, on the mascot's axis: Home, Info, Settings. — used by K33, K52, TV211, TV165, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV133 and 142 more (2 cards, 152 frames)
- `TvPage` :24 — A page with the navigation: the lead (its head, then the page's `lead`) and the main column beside it from the top. — used by TV211, TV165, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV136, TV23, TV93 and 29 more (0 cards, 41 frames)
- `TvBack` :43 — The way up from a screen: an F1 secondary with arrow_back and the name of the page Back returns to, standing in the band where a page has its logo. — used by K32, TV189, TV190, TV209, TV210, TV40, TV41, TV137, TV138, TV58, TV162, TV163 and 53 more (1 cards, 64 frames)
- `TvScreen` :53 — A screen opened from a page (adding a config, the link, the logs, a setting's choice, the diagnostics): no navigation; its band keeps the page's places — the… — used by TV189, TV190, TV209, TV210, TV40, TV41, TV137, TV138, TV58, TV162, TV163, TV164 and 52 more (0 cards, 64 frames)
- `TvScreenBand` :74 — A screen's band: the way up in the lead column, the title in the main column's place, the actions at its end. — used by K32, TV189, TV190, TV209, TV210, TV40, TV41, TV137, TV138, TV58, TV162, TV163 and 53 more (1 cards, 64 frames)
- `TvBandSpecimen` :88 — The band at the safe area's true width with the main column's edge marked, for the card's specimens: the dashed line is an annotation, not product. — used by K32
- `MarqueeMark` :105 — used by K8, K9, K15, K32, K33, K36, K40, K52, TV133, TV1, TV2, TV3 and 187 more (8 cards, 191 frames)
- `TvMarquee` :113 — used by K8, K9, K15, K32, K33, K36, K40, K52, TV133, TV1, TV2, TV3 and 187 more (8 cards, 191 frames)
- `tvCell` :140 — used by K32
- `TvCanvasDiagram` :142 — used by K32

### `design/cross-platform/cards/K33-tv-home-provider.jsx`

- `TvPaneHead` :10 — The name occupies up to two lines above a single line of subscription facts. — used by K33, K36, K42, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87 and 177 more (4 cards, 185 frames)
- `SubscriptionFacts` :39 — geoFiles: the provider's geo files are coming or did not come (K4's GeoFilesNote): the note stands in the dates' place. — used by K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 99 more (3 cards, 108 frames)
- `PoolFacts` :61 — The facts of a head with no provider of its own — Auto, Favourites, My own servers: how many servers the pool holds, and, while the provider in use waits for… — used by TV187, TV188, TB50, TB51, LM40, LM41, LM42, LM43, LS20, LS21
- `TvSubscriptionBlocks` :110 — Updates, Routing profile and DNS blocks shared by Details (TV63–TV65) and step 4 of the add flow (TV84). — used by TV63, TV64, TV65, TV84
- `TvSubscriptionDetails` :141 — `focus` is what the D-pad holds: 'update', 'interval', 'routing' or 'dns'; `update` the button's state (calm, loading) or 'failed', which puts TV16's warning… — used by TV63, TV64, TV65
- `TvAddedSubscriptionDetails` :166 — Step 4 of the TV add flow (B-0574, TV84): two columns like TV63. — used by TV84
- `TvOptionsMenu` :191 — The F18 panel a long OK opens on the TV, at its row or tile, 4 from it: a row's under the row, 8 from its right edge (`up` above it where the screen ends fir… — used by K33, TV51, TV55

### `design/cross-platform/cards/K33-tv-home-servers.jsx`

- `TvServerRow` :47 — On the TV a long OK on a server of the user's own (or the remote's Menu key) opens its options (Rename, Edit config, Share, Delete): `focus` 'menu' keeps the… — used by K8, K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7 and 170 more (5 cards, 177 frames)
- `TvAutoRow` :117 — TvListArea pins the pool's Auto across the country and server columns. — used by K33, K39, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 171 more (3 cards, 180 frames)
- `TvAutoBar` :135 — Update and Ping all beside the pool's Auto. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 118 more (2 cards, 128 frames)
- `TvCountryHead` :154 — A country's head inside the list: the name in the overline role and the count, a quiet divider. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 152 more (2 cards, 162 frames)
- `TvCountryColumn` :182 — used by K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88 and 119 more (3 cards, 128 frames)
- `TvServerList` :222 — The open provider's servers, each country under its head; the provider's Auto is not among them but pinned over the area (TvListArea). — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 152 more (2 cards, 162 frames)
- `MoreBelow` :261 — The list's end: a fade into the page where the list goes on. — used by K23, K24, K33, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6, AM7 and 310 more (4 cards, 318 frames)
- `TvListArea` :282 — The area under the head: the provider's Auto pinned across its whole width, then the countries column beside the servers; or the servers alone (`columns` fal… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 118 more (2 cards, 128 frames)
- `TvPoolPane` :300 — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89 and 54 more (2 cards, 64 frames)

### `design/cross-platform/cards/K33-tv-home-shelf.jsx`

- `tileBox` :20 — used by K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7 and 103 more (4 cards, 111 frames)
- `TvTile` :37 — `look` 'menu' is the tile whose options a long OK has opened: lit, with no ring, the ring gone into the menu. — used by K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7 and 103 more (4 cards, 111 frames)
- `TileFact` :67 — The meta and the ping. — used by K32, K33, K36, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7 and 103 more (4 cards, 111 frames)
- `TvAddTile` :98 — Add: the last tile, square, the add glyph alone — the one action every launcher draws as a plus. — used by K32, K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87 and 102 more (3 cards, 111 frames)
- `shelfLength` :117 — `add` is the Add tile at the end: the TV's only way to add; a tablet adds from the band (K36) and has none. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 101 more (2 cards, 111 frames)
- `shelfOffset` :121 — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 101 more (2 cards, 111 frames)
- `TvShelf` :138 — The shelf: `focus` the tile the D-pad is on ('add' for Add), `open` the tile whose servers are below, `selected` the provider of the choice in force; `start`… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 101 more (2 cards, 111 frames)
- `ShelfThumb` :174 — The track is surface2 across the main column, so the thumb reads as a place along the shelf and not as an underline of the tiles over it. — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 101 more (2 cards, 111 frames)
- `TvShelfStrip` :194 — `start` is where the shelf stood when it folded: the strip shows the open tile where the shelf had it, the tile before it cut into a fade at the left, as the… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 60 more (2 cards, 70 frames)

### `design/cross-platform/cards/K33-tv-home.jsx`

- `TvHeroStatus` :26 — `killSwitch`: the kill switch holds traffic (K15, B-0186): not connected or after an error its line takes the empty traffic line. — used by K9, K15, K32, K33, K40, K52, TV133, TV1, TV2, TV3, TV4, TV5 and 105 more (6 cards, 111 frames)
- `TvHero` :71 — On a tablet the logo and the navigation are the band's and the hero is the mascot and its status alone (`head` false); the mascot is the phone's D 217, its s… — used by K33, K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88 and 101 more (2 cards, 111 frames)
- `TvHome` :94 — Home is one page: the hero at the left under the logo and the navigation, at the right the shelf of tiles from the top of the safe area, and the open tile's… — used by K52, TV133, TV1, TV2, TV3, TV4, TV5, TV6, TV7, TV87, TV88, TV89 and 59 more (1 cards, 70 frames)
- `tvMainCell` :114 — The main column's specimens stand on the page's bg, as on the TV, so the shelf's fades meet their own colour. — used by K33

### `design/cross-platform/cards/K34-tv-link.jsx`

- `TvLinkPeer` :33 — used by K34, TV162, TV164, TV19, TV71, TV29, TV72, TV33, TV128, TV194
- `TvLinkCode` :43 — used by K34, TV162, TV164, TV19, TV71, TV29, TV72, TV33, TV128, TV194
- `TvLinkClosed` :79 — The code once it has closed, or when it could not open: no QR, the glyph and the reason in its place, `hint` in body muted-fg 4 under the reason, and one but… — used by K34, TV22, TV69, TV70
- `TvLinkText` :96 — The left of a link screen: what goes where, in a few lines, then what the user can still change (the Hide app names row for logs). — used by TV162, TV164, TV19, TV71, TV22, TV69, TV29, TV72, TV70, TV33, TV128, TV194
- `TvPayload` :111 — What leaves the TV, as a card: an icon, the name in label and its size and facts in body-s muted-fg. — used by K34, TV162, TV164, TV29, TV72, TV70, TV33
- `TvAddWays` :138 — used by K34, TV18, TV20, TV49
- `TvSystemKeyboard` :155 — used by TV20, TV46, TV47, TV45, TV48
- `TvTypingPanel` :185 — The panel alone. — used by K34, TV20, TV46, TV47, TV45, TV48
- `TvTypingOverlay` :216 — used by TV20, TV46, TV47, TV45, TV48
- `tvLinkCell` :241 — used by K34

### `design/cross-platform/cards/K35-tv-settings.jsx`

- `TvSectionList` :24 — The sections: rows of 40 with a 16 icon and the label, 4 apart, no block — the shown one surface3, the one under the D-pad surface2 and the ring. — used by K35, K36, TV211, TV165, TB19, TB40, TB18, TB36, TB44, TB45, TB46, TV109 and 41 more (2 cards, 51 frames)
- `TvSettingsPage` :56 — used by TV211, TV165, TV23, TV93, TV119, TV175, TV204, TV205, TV206, TV207, TV25, TV26 and 5 more (0 cards, 17 frames)
- `TvGroup` :67 — An F19 block whose rows a D-pad walks: the block lets the ring out (`TvGroup`), and the row with the D-pad on it takes the hover fill, rounded to the block's… — used by K34, K35, TV40, TV63, TV64, TV65, TV18, TV20, TV49, TV155, TV156, TV157 and 9 more (2 cards, 19 frames)
- `TvFocusRow` :71 — used by K34, K35, TV40, TV63, TV64, TV65, TV18, TV20, TV49, TV155, TV156, TV157 and 9 more (2 cards, 19 frames)
- `TvChoiceGroup` :77 — A single choice a D-pad walks (a setting's own screen: the DNS server): K16's choice rows in one F19 block, the radio alone marking the one in force; the row… — used by K35, TV60, TV61, TV67, TV68
- `TvSegmentFocus` :91 — The ring on one tab of a segmented control (K14), which clips its own segments: drawn over the control, on the tab's box, `index` tabs of `width` from its st… — used by TV36, TV76, TV77, TV78, TV79
- `TvList` :105 — used by K35, K51, TV165, TV109, TV110, TV130, TV134, TV135, TV131, TV132, TV136, TV23 and 27 more (2 cards, 37 frames)
- `TvListRow` :109 — used by K35, K51, TV165, TV109, TV110, TV130, TV134, TV131, TV132, TV136, TV23, TV93 and 16 more (2 cards, 26 frames)
- `tvRow` :117 — used by K35, TV165, TV109, TV110, TV130, TV134, TV131, TV132, TV136, TV23, TV93, TV119 and 7 more (1 cards, 18 frames)
- `TvSettingsChoice` :123 — A choice opened in place: the main column shows, over the choices, the section's name in body-s muted-fg — where Back and ← return, to the row — and the sett… — used by TV120, TV24, TV106, TV66, TV107, TV39, TV46, TV47
- `TvChoices` :139 — used by K35, TV135, TV120, TV24, TV106, TV66, TV107, TV39, TV46, TV47, TV149, TV150
- `MoreBelowIfTall` :152 — The fade under a level taller than the column, measured: a short level shows none. — used by TV135, TV131, TV132, TV120, TV24, TV106, TV66, TV107, TV39, TV46, TV47, TV149 and 1 more (0 cards, 13 frames)
- `tvDnsChoices` :173 — used by TV39, TV46, TV47
- `TvInterfaceBody` :182 — `reduceMotion`: the Reduce motion row's toggle (K40) after App theme, off unless the frame shows it on. — used by K35, TV23, TV93, TV119
- `TvRoutingBody` :199 — `adsFile`: the state of the geo file the preset waits for (K16, EntryStatus), the row's second line, with no Refresh: a row does one thing, and off and on ag… — used by K35, TV109, TV110, TV25, TV181, TV182, TV183
- `tvRuleTypeFor` :222 — used by TV60, TV61
- `TvSplitTunnelingLead` :228 — `ruleType` is the list in force; `focus` what the D-pad holds in the lead: 'hide' or a rule type. — used by K35, TV60, TV61, TV67, TV68
- `TvSplitTunnelingList` :244 — `ruleType` is the list the ticked apps are in; `focus` the app the D-pad holds. — used by TV60, TV61, TV67, TV68
- `TvToastLayer` :272 — used by TV209, TV210, TV109, TV110, TV133, TV166, TV178, TV151
- `TvConnectionBody` :280 — Connection on a TV holds Share HWID with providers (K15's row, #934), a switch, and Change HWID under it (#1179, `hwid`: TvHwidRows' props), and after them,… — used by K35, TV175, TV204, TV205, TV206, TV207, TV148, TV158, TV159
- `TvNotificationsBody` :293 — used by K35, TV26
- `TvAboutBody` :309 — About: the versions to read, with no copy buttons (nothing to paste them into) and no focus, then the Telegram group's address to read (K20's CommunityAddres… — used by K35, TV165, TV27, TV143
- `TvLicencesList` :325 — The licences on a screen of their own (K20): the note with the source's address written out, the groups as F19 blocks the D-pad walks; the row under the D-pa… — used by TV40
- `TvLicenceText` :338 — One licence's text on a screen under the licences: the text in a surface block the D-pad holds — the hover fill and the ring outside it — ↑↓ scrolling it; th… — used by TV41
- `TvInfoLinks` :352 — Info: the two record screens as F19 link rows in the lead, under the navigation, where Settings keeps its sections; the K22 card stands in the main column. — used by K35, TV31, TV174, TV80
- `tvSettingsCell` :364 — used by K35

### `design/cross-platform/cards/K36-tablet-pages.jsx`

- `TabletHome` :13 — Home is the TV's one page at touch density: the hero (TvHero, no logo — the band holds it) in the lead, the shelf and the open tile's head and servers in the… — used by TB1, TB2, TB3, TB4, TB5, TB6, TB7, TB8, TB9, TB10, TB57, TB42 and 29 more (0 cards, 41 frames)
- `TabletHead` :33 — The open tile's head on a tablet: the TV's, with the provider's ⋮ after Update and Ping all. — used by K36, TB1, TB2, TB3, TB6, TB7, TB8, TB10, TB57, TB20, TB21, TB22 and 21 more (1 cards, 32 frames)
- `TabletProviderMenu` :38 — The F18 menu of the open provider, under the head's ⋮ and right-aligned on it (the column's right edge). — used by TB10
- `TabletPage` :55 — A page with the band: the lead and the main column under it. — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB11, TB12, TB13, TB14, TB41 and 5 more (0 cards, 17 frames)
- `TabletLead` :71 — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB11, TB12, TB13, TB14, TB41 and 5 more (0 cards, 17 frames)
- `TabletScroll` :77 — A column that scrolls on its own, ending in a fade where it goes on. — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB11, TB12, TB13, OB5, VB2 and 1 more (0 cards, 13 frames)
- `TabletSettings` :97 — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB11, TB12, TB13, OB5, VB2 and 1 more (0 cards, 13 frames)
- `TabletInfo` :110 — Info: the K22 card in the lead, beside the hero's place on Home; in the main the K13 tabs Logs and Routing Inspector with the stream's actions at the line's… — used by TB14, TB41, TB24, TB25
- `TabletLogsToolbar` :129 — The Logs toolbar on one line: «Log level» and the level, then the search across the rest — every control 32. — used by TB14, TB41
- `TabletInspectorActions` :143 — The Inspector's end of the tabs' line, in the places Logs' actions hold: the recording where pause stands — its status, 12, the F1 secondary compact (32, the… — used by TB24, TB25
- `TabletInspectorToolbar` :157 — The Inspector's toolbar on one line: the outcome tabs (4 × 72) in the level's place, then the search across the rest — every control 32. — used by TB24, TB25
- `TabletPortraitBand` :175 — The phone's top-bar across the portrait screen: the logo, then Add, QR and the bell at the right. — used by TB16, LB1, LB2, LB3, LB10
- `TabletPortraitHome` :187 — used by TB16
- `TabletPortraitStage` :206 — used by TB16, LB1, LB2, LB3, LB10

### `design/cross-platform/cards/K36-tablet-stage.jsx`

- `tabletGeometry` :25 — The lead column holds the hero, the settings' sections or the connection card; the main column the rest. — used by K36, K39, TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3 and 52 more (2 cards, 62 frames)
- `TabletStatusBar` :38 — The device's chrome, not the app's: the clock at the left, signal, Wi-Fi and battery at the right. — used by AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82, TB19 and 81 more (0 cards, 93 frames)
- `TabletGestureBar` :55 — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3, TB4, TB5 and 55 more (0 cards, 67 frames)
- `TabletKeyboard` :67 — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3, TB4, TB5 and 50 more (0 cards, 62 frames)
- `TabletStage` :77 — A frame: the system's bars, the app inside its insets, and `overlay` (a scrim with a drawer, a dialog) from the status bar down to the screen's bottom, or to… — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3, TB4, TB5 and 50 more (0 cards, 62 frames)
- `TabletBand` :98 — The band over both columns, 56: the logo centred over the lead, on the mascot's axis as on the TV; over the main the F5 pill at its start and at its end the… — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3, TB4, TB5 and 46 more (0 cards, 58 frames)
- `useTabletGeometry` :116 — used by TB19, TB40, TB18, TB36, TB44, TB45, TB46, TB1, TB2, TB3, TB4, TB5 and 46 more (0 cards, 58 frames)

### `design/cross-platform/cards/K36-tablet.jsx`

- `TabletDiagram` :5 — used by K36
- `TabletCell` :35 — A specimen stands on the page's bg in the phone scope, inside the tablet's geometry. — used by K36
- `tabletCell` :43 — used by K36
- `EndingTiles` :47 — used by K36
- `LargeEndingTiles` :54 — The tile grows with the text both ways, so the words break where they do at the ordinary size. — used by K36

### `design/cross-platform/cards/K37-hotspot-page.jsx`

- `hotspotState` :43 — Running is told by the tunnel and the block switch. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `bandLabel` :59 — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `wifiQrText` :63 — The text the Share Wi-Fi code carries: the standard a phone's camera reads (WPA, the name, the password), with \ ; , : " in the name or the password escaped… — used by K37
- `HotspotStateAction` :71 — The state's one action, at the state row's end: an F1 secondary, 32 (the desktop's --control), in every state — on the air, with the tunnel up or down, «Shar… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotStateRow` :80 — The state row: «Wi-Fi hotspot», the state as its second line in the state's colour, the state's action at the row's end; a failed start reads «Couldn't start… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotNetworkRow` :97 — The network on the screen: one F19 facts row — Network name, Password masked in code (read whole in Share Wi-Fi or in the panel), Band — and one › on its cen… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `BlockWithoutVpnRow` :116 — What the devices get while the tunnel is down: an F19 row of 40, the label and the F3 toggler, a press anywhere on the row toggles it. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotBlock` :126 — The hotspot's block: the state, the network, the block switch. — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotNetworkSettings` :142 — The network's panel body, the proxy's panel's build (ProxySettings, K15): one F19 block. — used by K37, HS6, HP2
- `hotspotSave` :170 — Save, the panel's footer: the F1 secondary across the width, disabled until a value is changed and while a value has an error. — used by K37, HS6, HP2
- `HotspotNetworkDrawer` :173 — The network's panel on the desktop: the F12 drawer «Wi-Fi network» over the hotspot's screen. — used by HS6, HP2
- `HotspotShare` :185 — Share Wi-Fi's body: the code that joins the network (K29's QR code, 240, centred), 24 under it one F19 block — Network name in body fg and Password in code f… — used by K37, HS7
- `HotspotShareDrawer` :202 — Share Wi-Fi on the desktop: the F12 drawer over the hotspot's screen, no footer: ×, Esc and the scrim close it. — used by HS7
- `DeviceFacts` :212 — A device's second line: the address and the MAC in code-s, two slots 8 apart with no separator; a blocked device shows «Blocked» in place of the address — it… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `DeviceRow` :224 — A device: an F19 row of 48 — `devices` 16 (a blocked one `block`), the host name in row-title («Unnamed device» when the lease gives none), the facts as its… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotDevices` :240 — DEVICES: the overline and, at its line's end, how many are on the network of 8 (Windows' count: a blocked device on the network holds a place); the rows in o… — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2
- `HotspotPage` :262 — The screen's content, in the page's 640 column: the hotspot's block, 24, the devices. — used by HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2

### `design/cross-platform/cards/K38-device-link.jsx`

- `tvName` :12 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 16 more (1 cards, 27 frames)
- `LinkField` :24 — One labelled field of the form: the label in label, 8, the F2 config field on one line (code 14/20: an address and a code are values typed from the TV's scre… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 16 more (1 cards, 27 frames)
- `LinkCodeForm` :43 — The two fields Send to TV and Receive from TV open on, on the phone and the desktop alike: Address and Code, as the TV labels them under its QR (K34), 16 apart. — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 16 more (1 cards, 27 frames)
- `LinkFailure` :83 — used by K38, AM27, AM28
- `LinkConnecting` :104 — The link opening after a scan, in the camera's place: the code read is a TV's, and the sheet connects to it at once — the scan is the person's action, there… — used by K38, AM33
- `LinkPeerAddress` :122 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 17 more (1 cards, 28 frames)
- `LinkPeer` :130 — The TV at the other end, once the link is open, at the top of what follows: «To <TV>» while a config is chosen to go, «From <TV>» over what came — body muted… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 16 more (1 cards, 27 frames)
- `LinkConfigChoice` :152 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 7 more (1 cards, 18 frames)
- `LinkChosenConfig` :175 — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 7 more (1 cards, 18 frames)
- `LinkSent` :191 — Sent: check_circle 32 in accent-green-fg, «Sent to <TV>» in title, what went and what the TV asks next in body muted-fg — the config waits at the TV's K7 ste… — used by K38, AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26 and 7 more (1 cards, 18 frames)
- `LinkReceiving` :206 — Receiving: the link is open and the TV is sending — the F1 loader and the TV's name, centred, and 4 under the name its address, as in LinkPeer. — used by K38, DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `LinkContainer` :222 — The phone's sheet (F6, no ×) and the desktop's drawer (F12). — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 15 more (0 cards, 27 frames)
- `linkAction` :238 — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 15 more (0 cards, 27 frames)
- `SendToTv` :247 — Send to TV, step by step. — used by AS21, AS22, AS26, AS25, AS23, AS24, AP16, AM24, AM25, AM31, AM26, AM29 and 6 more (0 cards, 18 frames)
- `ReceiveFromTv` :271 — used by DS6, DS7, DS8, DP4, DM6, DM7, DM11, DM8, DM9
- `linkSheetStage` :319 — The specimens stand on the containers' surface, as in the sheet and the drawer. — used by K38
- `linkDrawerStage` :320 — used by K38

### `design/cross-platform/cards/K4-status-bar.jsx`

- `TrafficBar` :5 — ── bottom-status-bar (11:6747) ── — used by K4, K11, K16, K21, K33, K36, K52, AP0, AP1, AP2, AP3, AP5 and 584 more (7 cards, 589 frames)
- `GeoFilesNote` :36 — used by K4, K12, K33, K36, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11 and 582 more (5 cards, 589 frames)
- `DesktopStatusRow` :53 — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11, AS12, AP7, AP12 and 442 more (2 cards, 452 frames)
- `DetailCell` :73 — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11, AS12, AP7, AP12 and 442 more (2 cards, 452 frames)
- `StatusDetails` :86 — status-details/desktop (18:8266): floats above the bar when Details is open. — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11, AS12, AP7, AP12 and 442 more (2 cards, 452 frames)
- `SubscriptionsHeader` :122 — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11, AS12, AP7, AP12 and 442 more (2 cards, 452 frames)
- `StatusBar` :139 — variant: desktop-collapsed · desktop-opened · mobile-refill · type4 · advanced-mode connected: the desktop bar leads with the session's duration only while a… — used by K4, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11, AS12, AP7, AP12 and 442 more (2 cards, 452 frames)
- `SubscriptionsFooter` :200 — The advanced footer under the details column, as drawn with no subscriptions (73:16021). — used by K4, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP17, SP37 and 1 more (1 cards, 12 frames)
- `ModeChip` :222 — used by K4, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP9, AP10 and 51 more (1 cards, 62 frames)
- `ModeLine` :242 — The proxy's address stands beside the chip while the proxy runs (`running`), as under the mascot (K9): at rest nothing listens there. — used by K4, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP9, AP10 and 51 more (1 cards, 62 frames)

### `design/cross-platform/cards/K40-power-comet-motion.jsx`

- `cometTimeline` :11 — The comet's moments as one timeline: `ms` from the start of connecting, the outcome arriving at `outcomeAt` ms. — used by K40, SM41, SM42, SM43, SM44
- `posedBtn` :26 — used by K40
- `CometStrip` :33 — A row of moments: each a button with its time under it, in a cell that holds Arrival's ring at its widest (12 px out). — used by K40
- `msText` :55 — used by K40
- `cometStripMoments` :57 — used by K40
- `useSpecimenClock` :85 — A clock for a live specimen: `cycle` ms on a loop while the page's pause pill is live (or `always`), else held at `start`; `replay()` plays one cycle from `f… — used by K40
- `CometLive` :111 — The live specimen: a scene plays on a loop — idle, connecting, the outcome, a pause — at the large and the medium size, K9 under the large. — used by K40
- `CometMotionSpecimens` :141 — K40's section on the comet: the live specimen, a lap's moments, each outcome's moments, and Reduce motion beside them. — used by K40
- `IdleLive` :183 — used by K40
- `idleMoment` :207 — used by K40
- `ConnectedIdle` :209 — used by K40

### `design/cross-platform/cards/K40-reduce-motion.jsx`

- `useReduceMotion` :9 — used by K1, K2, K9, K32, K33, K40, K42, K52, AS0, AS1, AS2, AS3 and 835 more (8 cards, 839 frames)
- `ReduceMotionOn` :11 — used by K9, K40, K42, K52, SS19, SS20, SS21, SS22, SS23, SS24, SS25, SS26 and 52 more (4 cards, 60 frames)
- `LogoStill` :34 — used by K1, K2, K33, K40, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6 and 832 more (5 cards, 839 frames)
- `useConnectLook` :43 — used by K9, K33, K52, AS11, AS12, AP9, AP10, AS21, AS22, AS26, AS25, AS23 and 363 more (3 cards, 372 frames)
- `ConnectLookOn` :45 — used by K9, K52, SS19, SS20, SS21, SS22, SS29, SS30, SS32, SS46, SS47, SP14 and 35 more (2 cards, 45 frames)
- `OrbitRing` :82 — A ring `width` thick standing `inset` inside the button's edge, its fill `background`. — used by K9, K14, K32, K33, K40, K42, K43, K52, AS11, AS12, AP9, AP10 and 481 more (8 cards, 485 frames)
- `cubicAt` :102 — A cubic-bezier's progress at time `x` (0–1), as CSS and Flutter's Cubic read it. — used by K9, K40, K42, K52, SM41, SM42, SM43, SM44, LM1, LM2, LM3, LM4 and 77 more (4 cards, 85 frames)
- `clamp01` :116 — used by K40, SM41, SM42, SM43, SM44
- `cometLap` :119 — Where the comet stands `ms` into connecting: the head's angle from twelve and the tail's length. — used by K40, SM39, SM41, SM42, SM43, SM44
- `closingMs` :121 — The closing run after Connected came with the comet at `from` (cometLap's): the arc left to twelve in closeMs × arc / 360. — used by K40, SM41, SM42, SM43, SM44
- `cometClosing` :122 — used by K40, SM41, SM42, SM43, SM44
- `CometArc` :193 — The comet with its head at `head` degrees from twelve and `tail` degrees behind it, at `alpha`. — used by K9, K32, K33, K40, K52, AS11, AS12, AP9, AP10, AS21, AS22, AS26 and 365 more (5 cards, 372 frames)
- `RunningComet` :207 — A lap running on the page (keyframes xp-comet-lap), caught at COMET.at when it is paused or shot. — used by K9, K32, K33, K40, K52, AS11, AS12, AP9, AP10, AS21, AS22, AS26 and 365 more (5 cards, 372 frames)
- `CometPoseOn` :220 — used by K40, SM39, SM41, SM42, SM43, SM44
- `PowerBtn` :230 — `focus` is the keyboard's and the D-pad's: F1's ring, the focus token at --focus-width (2 on every shell), 2 clear of the contour (--focus-offset-round, whic… — used by K9, K32, K33, K40, K52, AS11, AS12, AP9, AP10, AS21, AS22, AS26 and 365 more (5 cards, 372 frames)
- `HomeConnect` :295 — Connect on Home, on every shell: the mascot at D `width`, standing still in Reduce motion; or, where Power Comet is the look, the power button of the same sh… — used by K9, K33, K52, AS11, AS12, AP9, AP10, AS21, AS22, AS26, AS25, AS23 and 363 more (3 cards, 372 frames)
- `LogoStillSpecimen` :307 — The still wordmark at 1:1 on the top bar's surface, and four times larger to read its slices. — used by K40
- `powerCell` :322 — used by K40
- `withStatus` :324 — used by K40
- `mascotState` :335 — used by K40
- `stillMascot` :337 — used by K40
- `stillStatus` :338 — used by K40
- `tvStillCell` :341 — used by K40
- `tvCell` :349 — used by K40

### `design/cross-platform/cards/K42-play-button.jsx`

- `mixColour` :41 — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 72 more (3 cards, 81 frames)
- `PlayMorphGlyph` :43 — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 72 more (3 cards, 81 frames)
- `PlayBtn` :83 — The look is «Lens» (the person, q52): the contour and the glyph on the state's accent-bg, the mascot visor's lens tint. — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 72 more (3 cards, 81 frames)
- `PlayMorphBtn` :127 — The button part-way through a change of state: the glyph morphs, the colours follow, a contour that appears, goes or breaks crossfades. — used by K9, K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 72 more (3 cards, 81 frames)
- `ThemeCell` :187 — A cell in one theme: the theme scope is the page's own [data-theme] block, so every token below it takes that theme. — used by K42
- `PlayStateGrid` :197 — used by K42
- `PlayInteractionGrid` :228 — used by K42
- `PlayStopGrid` :258 — used by K42
- `PlayMorphGrid` :290 — used by K42
- `PlaySpeechTable` :310 — What a screen reader says, state by state: the button's label and whether it is available, and the status line's live announcement. — used by K42
- `PlayPlacementGrid` :347 — used by K42
- `PlayButtonSpecimens` :381 — used by K42

### `design/cross-platform/cards/K42-play-home-pages.jsx`

- `PhoneFacts` :10 — The open provider's facts in a phone's column: the traffic and the expiry. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 38 more (0 cards, 50 frames)
- `PlayList` :28 — The phone's list: the open provider's head, its name with the arrow that opens the providers' sheet (`sheetOpen` while it is up), the search inside this prov… — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 38 more (0 cards, 50 frames)
- `StuckProviderBlock` :45 — What stays over the servers while they scroll, from the free height (K42 «What stays while the servers scroll»): `both` the state and the provider's block, `… — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 38 more (0 cards, 50 frames)
- `PlayHomePhone` :68 — The phone's page. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 38 more (0 cards, 50 frames)
- `PlayHomeDesktop` :127 — used by K52, LS1, LS10, LS2, LS11, LS4, LS8, LS9, LS12, LS13, LS14, LS15 and 14 more (1 cards, 25 frames)
- `PlayHomePortrait` :199 — used by LB1, LB2, LB3, LB10

### `design/cross-platform/cards/K42-play-home.jsx`

- `PlayBar` :18 — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM10 and 45 more (1 cards, 56 frames)
- `PlayStatusHead` :70 — used by K42, K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8 and 69 more (2 cards, 79 frames)
- `CountryStrip` :133 — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 39 more (1 cards, 50 frames)
- `ProviderPickName` :173 — The open provider's name in its head with keyboard_arrow_down 12 after it, the two one button: a tap opens the providers' sheet; the arrow turns up while it… — used by K42, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 43 more (1 cards, 54 frames)
- `ProviderChoiceSheet` :191 — K10's search across every server stands over the providers, 12 above them, as K10 has it. — used by LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11, LM26 and 38 more (0 cards, 50 frames)
- `ProviderSearch` :259 — The search inside the open provider, the phone's field under the head (F2 search, 40). — used by K42, TB1, TB2, TB3, TB4, TB6, TB7, TB8, TB10, TB57, TB42, TB20 and 76 more (1 cards, 87 frames)
- `SearchResults` :264 — The results: `rows` a flat list by ping (inside one provider), or `countries` under their heads (across every server). — used by K52, TB42, TB43, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7 and 66 more (1 cards, 77 frames)
- `NoServersFound` :278 — No match: K3's empty state, its title alone, in the middle of the place the results would take. — used by K52, LM1, LM2, LM3, LM4, LM23, LM24, LM5, LM6, LM7, LM8, LM11 and 64 more (1 cards, 75 frames)
- `ProviderTree` :300 — used by K42, K52, LS1, LS10, LS2, LS11, LS4, LS8, LS9, LS12, LS13, LS14 and 15 more (2 cards, 25 frames)
- `playCell` :336 — used by K42
- `PlayBarSpecimen` :342 — used by K42
- `PointerCell` :355 — A desktop page's column at the remote's density in a mouse's hands, for the tree's specimen. — used by K42
- `PhoneCell` :363 — used by K42

### `design/cross-platform/cards/K43-home-style.jsx`

- `homeStylesFor` :16 — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `block` :32 — used by K2, K3, K4, K5, K7, K8, K9, K10, K11, K12, K13, K14 and 977 more (48 cards, 941 frames)
- `connectDot` :35 — used by K14, K43, K44, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53 and 35 more (3 cards, 44 frames)
- `playDot` :38 — used by K14, K43, K44, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53 and 35 more (3 cards, 44 frames)
- `rows` :39 — used by K2, K3, K4, K8, K9, K10, K11, K12, K13, K14, K15, K16 and 769 more (43 cards, 738 frames)
- `HomeStyleThumb` :57 — `scale` draws the same scheme larger, for the first run's Home style (K44, 2): the blocks grow with it, the screen's ring stays 1. — used by K14, K43, K44, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53 and 35 more (3 cards, 44 frames)
- `ConnectLookThumb` :76 — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 23 more (2 cards, 33 frames)
- `HomeStyleChoices` :106 — The tiles: three on the desktop, two on the phone and the tablet, where Table does not exist. — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `ConnectButtonChoices` :119 — One tile per look; as the list grows the tiles wrap onto further lines. — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `HomeStyleRow` :132 — The rows: the label line, and 12 under it the tiles. — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `ConnectButtonRow` :140 — used by K14, K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54 and 22 more (2 cards, 32 frames)
- `AdvancedSettingsRow` :153 — used by K43, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM1, NM69, NM52, NM53 and 88 more (1 cards, 99 frames)
- `showsConnectButton` :163 — Connect button stands under Button and Table, whose Homes carry the large Connect; under List, Play in the bottom bar is the Connect, so the row is not shown. — used by K14, NS17, NS18, NS21, NS22, NS26, NP37, NP40, NM52, NM53, NM54, NM55 and 21 more (1 cards, 32 frames)
- `PhoneGeneralGroup` :166 — The phone's General: Language and Advanced settings. — used by K43, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 79 more (1 cards, 90 frames)
- `PhoneInterfaceStyled` :180 — Settings › Interface on a touch shell, in the desktop's blocks 24 apart: what Home looks like — Home style, and Connect button where it applies; what the who… — used by K14, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87 and 14 more (1 cards, 25 frames)
- `DesktopGeneralStyled` :205 — The desktop's General with these rows: Advanced settings first, alone in its block with the advanced rows it reveals (Engine and the balancer strategies); th… — used by NS17, NS18, NS21, NS22, NS26, NP37, NP40
- `themed` :239 — A specimen in a theme of its own: the theme's tokens are scoped to the wrapper. — used by K43
- `BlockBody` :248 — The tiles of both pickers on the block's surface, for the four themes' row. — used by K43

### `design/cross-platform/cards/K44-first-run.jsx`

- `firstRunSteps` :10 — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26, OS4
- `FirstRunHead` :30 — A step's head, centred over the column: the title in display, under it one line in body muted-fg. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `AddServersBody` :46 — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `HomeLookBody` :64 — Home style: K43's thumbnails drawn larger in the picker's large tiles, which share the column; Button is chosen until another is picked. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `SettingsModeBody` :77 — Settings mode: the two choices in one F19 block with their radios, Standard chosen. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `FirstRunMascot` :82 — The visual over the first step: the mascot at rest and not pressable, as on the empty Home (K3) it leads to. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `FirstRunMark` :92 — The mark over a step that has no picture of its own: the step's glyph at 32 on a 56 plate of accent-bg-blue, the idle blue of Connect. — used by K44, K45, OM1, OM2, OM3, OM4, OM5, OM6, OM10, OM12, OM25, OM21 and 9 more (2 cards, 19 frames)
- `FirstRunStep` :103 — One step's content: the visual (the mascot on Add servers, the mark on Settings mode), the head, the body. — used by K44, OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26 and 1 more (1 cards, 12 frames)
- `firstRunAction` :121 — The step's action. — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26, OS4
- `FirstRunActionBtn` :127 — used by OM1, OM2, OM3, OM4, OM5, OS1, OS2, OS3, OB1, OB2, OM26, OS4
- `PhoneFirstRun` :137 — A page of its own, no top bar: the status bar on the page's bg; a 56 row with ← (from the second step) and the K16 step indicator between two 32 slots; the s… — used by OM1, OM2, OM3, OM4, OM5, OM26
- `DesktopFirstRun` :165 — used by OS1, OS2, OS3, OS4
- `TabletFirstRun` :192 — used by OB1, OB2
- `TvFirstRunSubscriptions` :224 — waiting: why it has none (NO_SERVERS). — used by TV128, TV194
- `TvFirstRun` :242 — used by TV128, TV194
- `firstRunStage` :266 — used by K44

### `design/cross-platform/cards/K45-permissions.jsx`

- `PermissionBody` :13 — One shape for both, a screen of its own over Home with no top bar, as the first run's pages stand (K44): the mark, the title and the line centred, what the s… — used by K45, OM6, OM10, OM12, OM25, OM21, OB3, OB4
- `ConsentActions` :31 — The two ways: Continue, the one consent, leads to Android's dialog; the way out returns to Home with nothing asked. — used by K45, OM6, OM10, OM12, OM25, OM21, OB3, OB4
- `PhonePermissionScreen` :41 — `scrolls`: on a short screen or at a large text size what the screen says scrolls above its two answers. — used by OM6, OM10, OM12, OM25, OM21
- `TabletPermissionScreen` :56 — The tablet's: the phone's screen in the first run's 480 column, centred on the screen. — used by OB3, OB4
- `VpnFacts` :87 — The two facts as F19 rows with their glyphs: a reader takes in a row each, where a paragraph is skipped. — used by K45, OM6, OM21, OB3, TV129
- `VpnDisclosureBody` :107 — used by K45
- `PhoneVpnDisclosure` :115 — used by OM6, OM21
- `TabletVpnDisclosure` :123 — used by OB3
- `TvVpnDisclosure` :133 — The TV's: a screen opened from Home (K32's band, Back to Home, which is Not now); the line, the facts and what comes next in the main column, Continue and No… — used by TV129
- `AndroidDialog` :153 — used by K45, NM104, NM105, OM9, OM11, OM17, OM22, OM23, VM16
- `AndroidVpnConsent` :180 — VpnService.prepare's dialog, as Android 10–15 words it. — used by K45, OM9, OM22
- `AndroidNotificationPrompt` :197 — POST_NOTIFICATIONS's prompt, Android 13 and later. — used by K45, OM11
- `PreviewHead` :214 — The app's mark and name, the head of every notification in the miniature; `count` is a group's number of notices. — used by K45, OM10, OM12, OB4
- `StatusNotificationPreview` :228 — The notification as Android draws it, in miniature on the screen: the app's mark and name, Connected, the traffic down and up in their own slots, the Disconn… — used by K45, OM10, OM12, OB4
- `NoticeGroupPreview` :255 — used by K45, OM10, OM12, OB4
- `NotificationsPreview` :272 — The miniature of the shade: the status first, then the app's group, 8 apart. — used by K45, OM10, OM12, OB4
- `notifyWayOut` :285 — used by K45, OM10, OM12, OB4
- `NotifyRationaleBody` :287 — used by K45
- `PhoneNotifyRationale` :295 — used by OM10, OM12
- `TabletNotifyRationale` :303 — used by OB4
- `StatusNotificationGroup` :313 — The row that stays, first in Settings › Connection: VPN status, the state Android holds as its value, and ↗ — the permission is Android's, so the row opens t… — used by K45
- `AndroidBatteryRequest` :342 — REQUEST_IGNORE_BATTERY_OPTIMIZATIONS's dialog, as Android 12–15 words it. — used by K45, OM17
- `SystemStateGroup` :372 — used by K45, K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58 and 82 more (2 cards, 92 frames)
- `MiuiSwitch` :405 — used by NM104, NM105, OM20, OM23
- `MiuiAppRow` :413 — used by OM20
- `MiuiAppGroup` :425 — used by OM20
- `MiuiAutostartList` :434 — used by OM20
- `AndroidVpnAppRow` :458 — used by NM104, NM105, OM23
- `AndroidVpnSettings` :475 — used by NM104, NM105, OM23
- `permissionStage` :509 — used by K45
- `permissionSpecimen` :515 — used by K45

### `design/cross-platform/cards/K46-notification-history.jsx`

- `RefusalDetail` :12 — A refusal's detail under its text: the status code in code-s, then the answer's text as plain text, if it gave one. — used by K46, K48, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18 and 10 more (2 cards, 20 frames)
- `NoticeCard` :26 — One item of the history on the F8 inbox card. — used by K46, K48, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18 and 10 more (2 cards, 20 frames)
- `CentreHead` :64 — used by K46, US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19 and 6 more (1 cards, 17 frames)
- `DateHead` :78 — A date head: the overline of the day's group — Today, This week, then each month — pinned under the centre's head while its items scroll under it, until the… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `byDay` :87 — Items into their date groups, in order: an item's `day` names its group. — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `DatedList` :99 — The list under its date heads, groups 24 apart and items 12 apart; `headTop` is where a head pins — under the centre's head on the phone and the desktop, at… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `ScrolledTo` :123 — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 8 more (0 cards, 20 frames)
- `HistoryCentre` :163 — The centre's body: the head, then every item newest first under its date head — the providers' announcements, the old ones among them, and the app's notices… — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 5 more (0 cards, 17 frames)
- `HistoryDrawer` :174 — used by US8, US12, US13, US14, US15, US16, UM5, UM6, UM17, UM18, UM19, UM7 and 5 more (0 cards, 17 frames)
- `ProviderFilterSheet` :184 — The filter's choices on the phone: a sheet over the centre, All providers first and then the providers by name, the radio alone marking the one in force; a p… — used by UM18
- `PhoneCentre` :195 — used by UM5, UM6, UM17, UM18, UM19, UM7, UM13, UM20, UM21, UM22, UM23
- `NotificationsSection` :216 — The section «Notifications»: one F19 block of the app's notices, each a switch, then the providers' announcements as one row with how many are on, which open… — used by K46, K47, US9, US10, UM9, UM14, OM13
- `SystemNotificationsSection` :235 — Android's side, on the phone only: a row per channel, the system's verdict as its value — Sound, Silent or Off, re-read when the app comes back — and ↗ to th… — used by K46, UM9, UM14, OM13
- `AnnouncementList` :251 — The providers' announcements in a list of their own: at its head All providers, a switch over the whole list, then a row per provider with a subscription, it… — used by US10, UM14
- `AnnouncementSheet` :267 — used by UM14
- `AnnouncementDrawer` :273 — used by US10
- `AndroidAppIcon` :282 — The app's small icon in Android's chrome: the glyph on its plate. — used by K46, K48, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24, QM1
- `AndroidAction` :293 — used by K46, K48, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24, QM1
- `AndroidNotification` :300 — Android's own chrome, drawn on the theme's tokens like K45's dialogs: a notification in the shade. — used by K46, K48, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24, QM1
- `AndroidGroup` :349 — The app's notices grouped under one summary (setGroup with a group summary), whatever their channel: collapsed, the summary's header carries the count and a… — used by K46, K48, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24
- `AndroidShade` :396 — Android's shade pulled over the phone: the clock and the date, the quick settings as a row of tiles (VPN lit), then the tunnel's notification and the app's g… — used by K46, K48, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24
- `AndroidChannelSettings` :423 — Android's page for the app's notifications (Settings › Apps › Glitch › Notifications): the app-wide switch, the permission K45 asks for, then the four channels. — used by UM11
- `TvCentreHead` :455 — The section's main column: the head as rows a D-pad walks — Provider, the filter, whose value opens its choices in place (TV135); Mark all as read; Notificat… — used by TV130, TV134, TV136
- `TvHistoryBody` :465 — used by TV130, TV134, TV136
- `TvNoticeLevel` :479 — A level opened in place on the TV: the name of the level above it over the title, then its rows; a level taller than the column runs under its foot into a fa… — used by TV135, TV131, TV132
- `TvNoticeSwitches` :498 — Notification settings opened in place: the app's notices as switches, then Announcements with how many are on, which opens the providers' list as a level of… — used by TV131
- `TvNoticeSettings` :514 — used by TV131
- `TvAnnouncementSwitches` :522 — The providers' switches as a level: All providers first, apart, then a row per provider; with All providers off the rows stand at 0.4 and the D-pad passes ov… — used by TV132
- `TvProviderFilter` :539 — The filter's choices opened in place: All providers, then the providers by name, the radio alone marking the one in force; OK picks and returns to the histor… — used by TV135
- `noticeStage` :547 — used by K46

### `design/cross-platform/cards/K47-app-update.jsx`

- `InstalledLine` :116 — The installed version on one line: the label in label-s muted-fg, 8, the version in code-s strong-muted. — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateNotes` :126 — The release's notes, a paragraph each in body strong-muted, 8 apart, wrapping in full: never a field, never cut. — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateStatusLine` :142 — The line over the buttons: where Update leads in body-s muted-fg; while the GitHub build updates itself, the download's state there — K17's bar with the mega… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateContent` :156 — What the window carries under its title: the security fix's F5 warning, the installed version, the notes, and last, over the buttons, the status line — or `s… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 16 more (2 cards, 26 frames)
- `UpdateWindow` :171 — The «new version» window: F13's news kind (the title says what came, the verb F1 secondary), download on surface2; the security fix takes the warning tone —… — used by K47, K51, VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM6 and 9 more (2 cards, 19 frames)
- `UpdateAllowWindow` :196 — The first update the GitHub build installs: Android installs an APK only from an app the user allowed, so the window turns to this step before the download,… — used by K47, VM13
- `AndroidAppMark` :211 — The app's mark as Android lists it: the launcher icon, the glitch mark on the dark plate. — used by VM14, VM16, TV145
- `AndroidSwitch` :220 — Material's switch, Android's own: a 52 × 32 track, the thumb 24 when on, 16 when off. — used by VM14
- `AndroidInstallUnknownApps` :243 — Settings › Apps › Glitch › Install unknown apps, where Open settings lands: the switch turned on. — used by VM14
- `AndroidUpdatePrompt` :273 — Android's installer, over the window at its Install step: the app's mark and name, the question, Cancel and Update. — used by VM16
- `TvReleaseQr` :297 — The release page for a phone: K29's QR at the TV's size, under it the line K34 uses and the address in code-s, wrapping at its tokens, for a browser or an in… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvUpdateMark` :311 — The window's mark on the TV, at the head of the lead column where a phone's QR would stand: the dialog's icon at the mark's size of K44 and K45 — a plate 56,… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvUpdateScreen` :326 — The window on the TV: a screen of its own over Home, as K45's disclosure stands (K32's band, Back to Home, which is Later); the lead column holds the window'… — used by TV140, TV141, TV142, TV146, TV147, TV160, TV161
- `TvAllowInstalls` :354 — The TV's first update from the GitHub build: the leave to install, a screen of its own in the window's place, the settings mark in the lead column. — used by TV144, TV145
- `TvUnknownSourcesPanel` :387 — used by TV145
- `UpdateRow` :454 — About's first block: one F19 row — download, «App updates», the state as its second line, and the control at the right: F1 secondary 32 on the desktop (the r… — used by K47, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 82 more (1 cards, 93 frames)
- `TvUpdateRow` :473 — The TV's row, first in About's plain list: a remote has no button in a row, so the row is the action — «Check for updates», OK checks, and with a newer versi… — used by TV143
- `updateStage` :485 — used by K47

### `design/cross-platform/cards/K48-notice-links.jsx`

- `linkProps` :10 — A sample address as the bubble and the scope take it: an http address carries K8's unencrypted mark after its host. — used by K48, US15, US16, UM22, UM23, TV137, TV138
- `LinkWarning` :18 — used by K48, US15, US16, UM22, UM23
- `TvLinkWarning` :39 — used by TV137, TV138
- `ShadeSpans` :64 — A provider's text as Android's shade draws it: bold and italic kept as spans, a link as its text alone — no colour, no underline, no address —, since the sha… — used by K48, UM24
- `MarkdownShade` :77 — The shade with one provider's announcement that had markdown, expanded (BigTextStyle) under the tunnel's notification. — used by UM24
- `linkStage` :85 — used by K48
- `dialogStage` :86 — used by K48

### `design/cross-platform/cards/K49-tray.jsx`

- `TrayCloseRow` :13 — used by K49, NS22, NS26, NP40
- `LaunchAtStartRow` :17 — used by K49, NS22, NS26, NP40
- `WindowSwitches` :22 — `hover`: the row under the pointer, `close` or `start`. — used by K49, NS22, NS26, NP40
- `trayOutline` :54 — used by K49, K53, WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9 and 4 more (2 cards, 14 frames)
- `TrayFill` :81 — used by K49, WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10 and 2 more (1 cards, 13 frames)
- `TrayIcon` :86 — `zoom` enlarges a specimen. — used by K49, WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10 and 2 more (1 cards, 13 frames)
- `trayStatus` :118 — used by K15, K49, WS1, WS2, WS3, WS6, WS7, WS8, WS13, WS14, WS10, WS11
- `trayLines` :123 — The status's lines. — used by K15, K49, WS1, WS2, WS3, WS6, WS7, WS8, WS13, WS14, WS10, WS11
- `trayHolds` :131 — The states the kill switch holds traffic in: no tunnel up. — used by K15, K49, WS1, WS2, WS3, WS6, WS7, WS8, WS13, WS14, WS10, WS11
- `trayAction` :135 — What the menu holds in each state: the status, greyed; Connect or Disconnect — Disconnect also cancels a connecting attempt; Show window; Quit, after a separ… — used by K15, K49, WS1, WS2, WS7, WS14, WS10
- `TrayMenuItem` :137 — used by K15, K49, WS1, WS2, WS7, WS14, WS10
- `TrayMenuSeparator` :157 — used by K15, K49, WS1, WS2, WS7, WS14, WS10
- `TrayMenu` :162 — Windows' popup menu (TrackPopupMenu) as Windows 11 draws it: radius 8, padding 4, items 28 with the check column's 32 before the label, Segoe UI 12. — used by K15, K49, WS1, WS2, WS7, WS14, WS10
- `TrayTooltip` :180 — The icon's tooltip: the app's name over the status line; `killSwitch` adds its line under them (K15, B-0186). — used by K15, K49, WS3, WS6, WS8, WS13, WS11
- `WindowsNotice` :195 — A notice of Windows'. — used by K49, WS4, WS9, WS12
- `TrayFirstCloseNotice` :214 — used by K49, WS4
- `OtherTrayIcon` :217 — Another app's icon in the tray: a neutral plate, so the eye goes to ours. — used by WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10, WS11 and 1 more (0 cards, 13 frames)
- `TraySlot` :221 — A slot of the tray: 24 × 40, a `surface2` plate under the pointer or while its menu is open. — used by WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10, WS11 and 1 more (0 cards, 13 frames)
- `Taskbar` :232 — The right end of Windows 11's taskbar: the overflow's chevron, two other apps, Glitch's icon, the clock. — used by WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10, WS11 and 1 more (0 cards, 13 frames)
- `TrayCorner` :249 — A frame of the desktop's corner: the wallpaper (`bg`), the taskbar, and what stands over it. — used by WS1, WS2, WS3, WS4, WS6, WS7, WS8, WS13, WS14, WS9, WS10, WS11 and 1 more (0 cards, 13 frames)
- `TrayIconRow` :268 — One taskbar theme's four icons, at 16 as the tray shows them and at 64 to read the form. — used by K49
- `onTheme` :286 — used by K49

### `design/cross-platform/cards/K5-advanced-table.jsx`

- `ServersToolbar` :30 — K5 — the table's toolbar: the F2 search and, 8 after it, two F1 ghost icon-btns 28 — reset refreshes every subscription, pulse pings every server; tooltips «… — used by K5, K12, AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32 and 40 more (2 cards, 50 frames)
- `ColumnHandle` :52 — Stands in a head cell, at its left edge: the 24 hit zone centred on the gap before the cell, which `gap` names — the whole gap here; the Routing Inspector's… — used by K5, K12, K24, K39, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12 and 70 more (4 cards, 78 frames)
- `ServersTableHead` :73 — `handle` draws one handle in a state, to show it: { column: 'Protocol', state: 'hover' }. — used by K5, K12, K39, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8 and 53 more (3 cards, 62 frames)
- `AdvancedDetails` :140 — `reconnecting` (the link lost under a running session, K9) keeps the session's values in muted-fg: they are the last the session knew, and nothing passes unt… — used by K5, K15, AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP9 and 52 more (2 cards, 62 frames)

### `design/cross-platform/cards/K50-own-traffic.jsx`

- `ownTrafficRoutes` :19 — Standard offers the two that need no typing; Advanced adds the proxy of the user's own, as Download updates had it. — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficRow` :26 — The phone's row of the CONNECTION group: the label, the route as its second line, ›; a tap raises the sheet. — used by K50, RM1, RM2, RM3, RM5
- `OwnTrafficDesktopRow` :32 — The desktop's and the TV's row: the route as the second line, the description under it, › 12; the whole row opens the drawer or the level, which do not repea… — used by K50, TV175, TV204, TV205, TV206, TV207, RS1, RS2, RS4, RP1, TV148, TV158 and 1 more (1 cards, 12 frames)
- `OwnTrafficServer` :38 — What Through a server holds, inset to its label as K15's: the server's button and, 8 under it, the one exception in body-s muted-fg — a note in the content,… — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficChoices` :49 — The container's body: on the phone the line saying what goes this way, then the routes as K16 choice rows, the chosen one carrying its proxy or its server. — used by K50, RM2, RM3, RS2, RP1
- `OwnTrafficSheet` :68 — The phone's F6 sheet without ×; the desktop's F12 drawer. — used by K50, RM2, RM3
- `OwnTrafficDrawer` :74 — used by RS2, RP1
- `OwnTrafficSimpleGroup` :82 — The desktop's simple Connection tab holds the connection mode alone; the row stands in a block of its own 24 under it, since it is not part of the mode. — used by RS1, RS2, RS4
- `TvOwnTrafficLevel` :95 — used by TV149, TV150
- `TvOwnTrafficChoice` :111 — used by TV149
- `TvOwnTrafficServers` :132 — used by TV150

### `design/cross-platform/cards/K51-autostart.jsx`

- `autostartWord` :39 — used by K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 87 more (1 cards, 98 frames)
- `autostartReady` :60 — The tunnel comes back by itself only when the switch is on and every need of the platform reads granted: an unread state counts as not granted. — used by GM4, GM5
- `AutostartNeedRow` :67 — Permissions under Start automatically show the state read from Android on the second line. — used by K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 87 more (1 cards, 98 frames)
- `AutostartHead` :86 — The head of Settings › Connection (K45's SystemStateGroup) as the switch sees it: VPN status, Battery usage and on a Xiaomi Autostart, each with the system's… — used by K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 80 more (1 cards, 91 frames)
- `AutostartSwitchRow` :95 — The switch's row: the glyph K49's «Launch at sign-in» has on Windows, the label, the one line saying when, the F3 toggler; the whole row toggles. — used by K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 87 more (1 cards, 98 frames)
- `ConnectOnLaunchRow` :100 — K49 omits the description to match the other switches in Windows General. — used by K49, K51, NS22, NS26, NP40, NM1, NM69, NM52, NM53, NM54, NM55, NM56 and 91 more (2 cards, 101 frames)
- `AutostartGroup` :107 — The phone's and the tablet's block, a block of its own in CONNECTION between the mode's and the connection's: how the tunnel starts without a tap on Connect. — used by K51, NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59 and 80 more (1 cards, 91 frames)
- `TvAutostartRows` :123 — used by K51, TV175, TV204, TV205, TV206, TV207, TV158, TV159
- `AutostartUpdateLine` :157 — used by K51, GM4, GM5, GM7, TV160
- `AutostartUpdateWindow` :171 — The window at its Install step, Android's installer dismissed, as Install opens it again. — used by K51, GM4, GM5, GM7
- `autostartColumn` :178 — used by K51

### `design/cross-platform/cards/K52-repository-banner-motion.js`

- `RepoBannerMotion` :246 — used by K52

### `design/cross-platform/cards/K52-repository-banner.jsx`

- `RepoBanner` :9 — ── The banner ── One canvas in the kit's units, drawn by RepoBannerMotion in the theme of the element around it, at `zoom`. — used by K52
- `readmeFacts` :44 — used by K52
- `ScaledScreen` :80 — used by K52
- `DeviceFrame` :91 — used by K52
- `ReadmeScreens` :108 — The README's screenshots in one image: no ground of its own, so GitHub's page shows through in either of its themes. — used by K52
- `OnPage` :118 — A specimen's ring and ground: the theme's bg stands in for GitHub's page, which the images carry no edge against. — used by K52

### `design/cross-platform/cards/K53-quick-actions.jsx`

- `TileMask` :19 — used by K53, QM1
- `tileLine` :63 — used by K53, QM1
- `AndroidTile` :65 — used by K53, QM1
- `GlitchTile` :86 — used by K53, QM1
- `systemIcon` :93 — The system's own tiles, its glyphs at 24 in a large or a small tile and at 16 in a classic one. — used by K53, QM1
- `QuickSettings` :96 — The shade's quick settings with Glitch's tile in the second row. — used by K53, QM1
- `ShadeHead` :112 — The shade's head: the clock and the date, and the brightness track. — used by QM1
- `TileShade` :127 — The shade pulled down whole; connected, the tunnel's notification (K46) stands under the tiles. — used by QM1
- `ShortcutIcon` :141 — The shortcut's icon as the launcher shows it, 35 across: the plate of the app's own icon, #212121 in both themes, and the power sign in cream. — used by K53, QM2
- `LauncherMenu` :150 — used by K53, QM2
- `LauncherIcon` :163 — The app's icon in the launcher's round mask, 60 across, with its name; and a neighbour, a neutral plate. — used by QM2
- `LauncherHome` :173 — A phone's home screen, its wallpaper `bg`, the menu over Glitch's icon. — used by QM2
- `onQuickTheme` :195 — used by K53
- `TileIconSheet` :199 — One proposal in one theme: each state's icon four times larger and at 24, then in Android 16's large and small tiles and in Android 12 to 15's. — used by K53

### `design/cross-platform/cards/K6-supported-formats.jsx`

- `DocsLink` :16 — UI-kit F1 link: body-s, accent-blue, underlined, in a 24 row with an outward arrow 12. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3 and 35 more (2 cards, 45 frames)
- `FormatsToggle` :28 — The whole row is the button. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3 and 35 more (2 cards, 45 frames)
- `FormatsLine` :38 — The toggle's line, and at its right end what the stepper puts there (`trailing`: K38's «Send to TV»). — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3 and 35 more (2 cards, 45 frames)
- `SupportedFormats` :49 — One layout for every width: the drawer's 504 body and the sheet's 358 column wrap the chips alike. — used by K6, K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3 and 35 more (2 cards, 45 frames)

### `design/cross-platform/cards/K7-add-stepper.jsx`

- `PasteRow` :31 — Paste stretches beside the phone's QR button, a square of its height, and hugs its label on desktop, which has no QR. — used by K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5 and 44 more (1 cards, 55 frames)
- `SubscriptionSummary` :41 — used by K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5 and 34 more (1 cards, 45 frames)
- `NoServersFailure` :60 — Step 3.1: `reason` (NO_SERVERS, KILL_SWITCH_DOWNLOAD) says what happened and one more fact in muted-fg. — used by K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5 and 34 more (1 cards, 45 frames)
- `AddConfigStepper` :98 — step: '1' empty · '2.1' raw config, valid · '2.2' subscription link, valid · '2.3' http link, a warning · '3' fetching · '3.1' no servers came · '4' added. — used by K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5 and 34 more (1 cards, 45 frames)
- `EditConfigStepper` :186 — result: 'opened' the stored config, Save off until the text changes · 'edited' the Endpoint typed over, Save on · 'unreadable' | 'several' | 'duplicate' a re… — used by K7, SS33, SS34, SP26, SM47, SM48, SM49, SM50, SM51, SM53, TB35
- `ExitDialog` :213 — used by AS1, AS2, AS3, AS4, AS5, AS6, AS7, AM1, AM2, AM3, AM4, AM5 and 3 more (0 cards, 15 frames)

### `design/cross-platform/cards/K8-ping-protocol.jsx`

- `ServerMark` :36 — used by K8, K11, K12, K16, K21, K22, K29, K32, K33, K36, K38, K39 and 334 more (14 cards, 332 frames)
- `UnencryptedMark` :45 — used by K48, US15, US16, UM22, UM23, TV137, TV138
- `ProtocolLine` :58 — K8 — `protocol security transport` in code-s: the protocol and its security in the protocol's colour, one space between the words, the transport in muted-fg;… — used by K8, K11, K12, K16, K21, K22, K29, K32, K33, K36, K38, K39 and 327 more (13 cards, 326 frames)
- `securityTvList` :83 — used by K8
- `RejectedSecurityLook` :103 — The looks the proposal set aside, drawn beside the chosen one so the person compares them on one line. — used by K8
- `securityRows` :114 — `pingAbove` false draws the row with the ping in a column of its own beside both lines: the rejected first proposal's row, where the line gives way. — used by K8
- `securityTvRows` :125 — The D-pad in the list (the column folded) holds every row's button slots; in the countries (the column open) it does not, and a row keeps only its star's slot. — used by K8
- `SecuritySpecimens` :139 — used by K8
- `unverifiedLine` :216 — The mark beside the unencrypted one, the longest line a link with the flag can have, and the phone's confirmation at 390 and at 320. — used by K8
- `UnverifiedSpecimens` :224 — used by K8

### `design/cross-platform/cards/K9-mascot-status.jsx`

- `StatusDots` :15 — used by K9, K15, K32, K33, K40, K42, K52, AS11, AS12, AS21, AS22, AS26 and 400 more (7 cards, 405 frames)
- `proxyRunning` :48 — The running proxy in one line of text, where Windows or Android draws it (the tray K49, the notification K46). — used by K15, K46, K48, K49, K53, SM97, SM99, NM103, UM10, UM12, UM25, UM24 and 11 more (5 cards, 18 frames)
- `StatusWords` :53 — The status line's words, in every Home's line (K9, the TV's and the tablet's hero K33, Home with Play K42): the state's word, and in a proxy mode what stands… — used by K9, K15, K32, K33, K40, K42, K52, AS11, AS12, AS21, AS22, AS26 and 400 more (7 cards, 405 frames)
- `TunnelGoneStatus` :74 — used by K5, K9, K15, K40, K52, AP0, AP1, AP2, AP3, AP5, AP6, AS11 and 267 more (5 cards, 274 frames)
- `ConnectionStatus` :83 — used by K9, K15, K40, K52, AS11, AS12, AS21, AS22, AS26, AS25, AS23, AS24 and 207 more (4 cards, 215 frames)
- `StopLook` :143 — used by K9
- `StopCell` :148 — used by K9
- `PlayStopRow` :179 — Play (K42) on the same columns: it has no TV. — used by K9
- `StopSpeechTable` :202 — used by K9
- `ConnectStopsSpecimens` :225 — used by K9

### `design/cross-platform/cards/K9-status-cause.jsx`

- `causeOf` :6 — A cause by its id, or a cause as an object where a frame's words are another language's. — used by K5, K9, K15, K32, K33, K40, K42, K49, K52, AP0, AP1, AP2 and 471 more (9 cards, 474 frames)
- `causeWord` :12 — The state's word beside a cause: with no network a session waits, in «Reconnecting»'s place. — used by K5, K9, K15, K32, K33, K40, K42, K49, K52, AP0, AP1, AP2 and 471 more (9 cards, 474 frames)
- `CauseTitle` :14 — used by K5, K9, K15, K32, K33, K40, K42, K52, AP0, AP1, AP2, AP3 and 460 more (8 cards, 464 frames)
- `CauseStep` :19 — The step: F1 primary, since it stands only where Connect cannot help. — used by K5, K9, K15, K32, K33, K40, K42, K52, AP0, AP1, AP2, AP3 and 460 more (8 cards, 464 frames)
- `CentredCause` :23 — The centred form, under the state's line: the title in the server's name's line, under it the step. — used by K9, K15, K32, K33, K40, K52, AS11, AS12, AS21, AS22, AS26, AS25 and 320 more (6 cards, 326 frames)
- `CauseTable` :38 — used by K9
- `CauseSpecimens` :66 — used by K9

### `design/cross-platform/data/diagnostics-samples.js`

- `sampleRun` :25 — A provider's servers in a run: the first `done` have a result, the next is being checked, the rest wait. — used by K28, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DS6, DS7, DS8 and 16 more (1 cards, 27 frames)

### `design/cross-platform/data/inspector-samples.js`

- `recordedConnection` :4 — used by IP9, IP10, IP11, IM11, IM12, IM13, TV77, TV78, TV79, TB25

### `design/cross-platform/data/no-servers-reasons.js`

- `triedAt` :48 — used by SM79, SM80, SM82, SM83, SS57, SS59, SP56, SS67, LM44, LM45, LM46, LS22 and 1 more (0 cards, 13 frames)

### `design/cross-platform/data/notify-link-samples.js`

- `withLinkState` :47 — A part list with one link put in a state: `state` pressed, hover or focus, and the bubble over it (`peek`). — used by K48, US14, UM21, TV136
- `linkItem` :51 — The history items the frames stand on: the markdown announcement on top, unread; the text whose link pretends to be another site under it; then the history a… — used by K48, US14, US15, US16, UM20, UM21, UM22, UM23, TV136
- `LINK_HISTORY` :52 — used by K48, US14, US15, US16, UM20, UM21, UM22, UM23, TV136

### `design/cross-platform/data/settings-samples.js`

- `waitingEntries` :30 — Two rules that wait for one geo file: in Standard the preset and Russia, in Advanced two geosite rules. — used by NS37, NS38, NS39, NM70, NM71, NM72, TB44, TB45, TB46
- `waitingRules` :31 — used by NP45, NP46, NM73, NM74

### `design/cross-platform/data/tv-samples.js`

- `ruEnd` :33 — The shelf in Russian with three subscriptions near their end (#1237): the longest count beside a ping and an ordinary one, and one whose servers were never m… — used by K33, K36, TV208, TB57

### `design/cross-platform/screens/A-desktop-add.jsx`

- `DesktopDrawer` :5 — used by AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5, AP6
- `SimpleStep` :13 — used by AS1, AS2, AS3, AS4, AS5, AS6, AS7
- `AdvancedStep` :17 — used by AP1, AP2, AP3, AP5, AP6

### `design/cross-platform/screens/A-desktop-links-details.jsx`

- `StepFourDrawer` :5 — used by AS10
- `LinkedStepThreeDrawer` :11 — used by AS15
- `ImportDrawer` :17 — used by AS9, AP8
- `ConfirmDrawer` :23 — used by AS8, AS14, AS27, AS17, AP7, AP12
- `ProviderMenuDrawer` :29 — used by AS11
- `DetailsDrawer` :37 — From the menu: in simple and on the phone the details replace the provider list, with ←; in advanced the table's ⋮ opens them in a drawer of their own. — used by AS12, AP10
- `advancedGroups` :43 — used by AP9, AP10

### `design/cross-platform/screens/A-desktop-send-to-tv.jsx`

- `sendSimple` :6 — The home under the container has servers: what goes to the TV is a config this device already holds. — used by AS21, AS22, AS26, AS25, AS23, AS24

### `design/cross-platform/screens/A-incoming-link.jsx`

- `IncomingLink` :13 — used by AM45, AM46, AM47, AM48, AM49, AM50, AP18, AP19
- `LinkDuringDiagnostics` :24 — used by AM46, AM47, AP19
- `TvLinkDuringAdd` :37 — Open alone holds the D-pad. — used by TV209, TV210

### `design/cross-platform/screens/A-no-servers.jsx`

- `PhoneAdd` :5 — used by AM37, AM38, AM39, AM40, AM41, AM42, AM43
- `WindowDrawer` :15 — used by AS28, AS30, AS33, AS34, AS35, AS36, AP17
- `TvAdd` :22 — The TV's stepper has no field to correct and no browser: the address is masked, the provider's support address is text. — used by TV189, TV190

### `design/cross-platform/screens/A-phone-add.jsx`

- `MobileStep` :5 — used by AM1, AM2, AM3, AM4, AM5, AM6, AM7
- `TypingOnSmallPhone` :19 — AM35 a small phone at text size 2.0, the caret in the field: the header has scrolled away, the handle stays (F6, #909). — used by AM35

### `design/cross-platform/screens/A-phone-links-details.jsx`

- `sheetOn` :5 — used by AM10, AM16, AM36, AM20, AM17, AM11, AM12, AM13, AM14
- `AddSheet` :11 — used by AM10, AM16, AM36, AM20
- `StepFourSheet` :13 — used by AM12
- `LinkedStepThreeSheet` :16 — used by AM17
- `ImportSheet` :18 — used by AM11
- `ProviderMenuSheet` :22 — On the phone the menu opens on Example VPN: its five items (Send to TV among them, B-0559) fit under that row before the sheet's end, as they would not under… — used by AM13
- `DetailsSheet` :26 — The details scrolled to their end (ScrolledToEnd), so the open select at their bottom is in view. — used by AM14

### `design/cross-platform/screens/A-phone-scanner.jsx`

- `scanHome` :8 — used by AM8, AM32, AM9, AM19

### `design/cross-platform/screens/A-phone-send-to-tv.jsx`

- `sendPhone` :6 — used by AM24, AM25, AM31, AM26, AM29
- `scanPhone` :8 — The «Scan QR code» sheet after it read a TV's code, over the home it was opened from by the top bar's QR. — used by AM33, AM27, AM28

### `design/cross-platform/screens/B-tablet-edit-config.jsx`

- `TabletOwnList` :11 — My own servers open under the shelf: the head with its count and Ping all, the pool's Auto, the servers with no countries column (K33). — used by TB34, TB35

### `design/cross-platform/screens/B-tablet-layout.jsx`

- `TabletHomeList` :8 — Home's main column: the open tile's head with the provider's ⋮, the search inside it (K42's field) and its servers beside the countries column. — used by TB1, TB2, TB3, TB6, TB7, TB8, TB10, TB57, TB20, TB21, TB22, TB23 and 13 more (0 cards, 25 frames)
- `PressedList` :89 — TB6 a long press on Amsterdam 2: the row stays pressed under the finger and its F18 menu opens under it. — used by TB6
- `TabletInterface` :144 — TB11 Settings › Interface: the sections in the lead, in the 640 column Advanced settings and the phone's Interface page with Language, the theme's swatches a… — used by TB11, TB13
- `TabletInfoLogs` :179 — TB14 Info › Logs: the K22 card in the lead; the tabs with the stream's actions, the toolbar on one line, the phone's two-line rows across the main column. — used by TB14, TB41

### `design/cross-platform/screens/D-desktop-diagnostics.jsx`

- `DesktopDiagnostics` :5 — used by DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3

### `design/cross-platform/screens/D-desktop-receive-from-tv.jsx`

- `DesktopReceive` :5 — used by DS6, DS7, DS8, DP4

### `design/cross-platform/screens/D-phone-diagnostics.jsx`

- `PhoneDiagnostics` :6 — `toast`: an F8 toast over the sheet, where the phone's toast layer puts it (MOBILE_TOAST_BOX). — used by DM1, DM2, DM5, DM3, DM4

### `design/cross-platform/screens/D-phone-receive-from-tv.jsx`

- `PhoneReceive` :5 — used by DM6, DM7, DM11, DM8, DM9

### `design/cross-platform/screens/G-autostart.jsx`

- `autostartPhone` :11 — The phone: GM1 Standard's CONNECTION, both switches off (the default); GM2 both on, a stock Android with everything granted — the head of CONNECTION muted, V… — used by GM1, GM2, GM3, GM6, GM8
- `AutostartWindowOverHome` :15 — used by GM4, GM5, GM7
- `TvAutostartConnection` :49 — The TV: TV158 Settings › Connection, both switches off at the head of the list, the D-pad on Start automatically; TV159 both on, the VPN consent taken by ano… — used by TV158, TV159

### `design/cross-platform/screens/H-desktop-hotspot.jsx`

- `HotspotWindow` :8 — The window: header, the rail with the hotspot's screen active, the page; simple keeps its status bar, which reads the VPN's connection. — used by HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2

### `design/cross-platform/screens/I-desktop-info.jsx`

- `InfoWindow` :12 — drawer: an F12 drawer, its scrim over the strip, the tabs and the table; the rail stays outside it. — used by IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10, IP11, IP12 and 4 more (0 cards, 16 frames)

### `design/cross-platform/screens/I-phone-info.jsx`

- `InfoMain` :10 — proxy: { mode } in a proxy mode, the card's header and first row (K22). — used by IM1, IM16, IM15, IM14
- `InfoScreen` :29 — A pushed screen: the back header with the stream actions, the toolbar fixed under it, the list scrolling to the nav's room. — used by IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12, IM13
- `PhoneLogs` :47 — used by IM2, IM3, IM6, IM7
- `PhoneInspector` :59 — recording: idle (before the first recording: Start recording in the recording line over the plain empty list, K24) | recording | stopped. — used by IM4, IM5, IM8, IM10, IM11, IM12, IM13

### `design/cross-platform/screens/L-long-lists.jsx`

- `PhoneDeep` :9 — A phone's Home scrolled deep with the button over its bar. — used by LM70, LM72, LM75, LM73
- `PhoneSideways` :18 — A phone on its side, where nothing stands over the list but the top bar: the state, the provider's head and the countries have gone up with it. — used by LM74
- `TabletDeep` :33 — The tablet in portrait: the button is the servers' column's, 536 wide beside the countries' 200, and stands 24 over the bar, which is itself 24 higher than t… — used by LB10
- `ListDeep` :42 — used by LS30
- `TableDeep` :46 — used by SP50, SP52, SP53

### `design/cross-platform/screens/N-chain-back.jsx`

- `DiscardChain` :8 — used by NP62, NM98, TV211

### `design/cross-platform/screens/N-desktop-settings.jsx`

- `WithLaunchToast` :505 — Launch at sign-in turned off while the kill switch is on (K15, the person's q157 and q166; B-0186): the toast over General, then where its Show leads — Conne… — used by NS26, NP40
- `HwidDesktop` :551 — The HWID (K15, #1179): NP47 at rest, the pointer on copy; NP48 just copied; NP49 the change asks; NP50 just changed; NP51 switching off asks; NP52 not shared. — used by NP47, NP48, NP49, NP50, NP51, NP52
- `WithKillSwitchToast` :571 — The keep (K15, approved 2026-12-10 B-0701): Turn on in NS25 turns the block on at once and the same dialog becomes the second step, counting 15 s down over C… — used by NS29, NP42

### `design/cross-platform/screens/N-disguise.jsx`

- `DisguisePage` :3 — used by NM99, NM100, NM101, NM102

### `design/cross-platform/screens/N-phone-settings.jsx`

- `PhoneInterface` :6 — Settings › Interface, its page standing as `page` says (PhoneInterfaceStyled). — used by NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60, NM87, NM86 and 6 more (0 cards, 18 frames)
- `InTheme` :9 — A page repainted in a theme that is not the frame's own. — used by NM56

### `design/cross-platform/screens/N-routing-files.jsx`

- `FileGroup` :14 — used by NP61, NP53, NP54, NP59, NP60, NM97, NM88, NM96, NM89, NM94, NM95
- `GroupExport` :25 — used by NP55, NP56, NP57, NM90, NM91, NM92

### `design/cross-platform/screens/N-tablet-settings.jsx`

- `ProxyPanelTablet` :8 — TB19 Settings › Connection in Proxy (K15, B-0030): the phone's CONNECTION — the mode's block with the Proxy row, then 24 under it the connection's group — in… — used by TB19, TB40
- `RoutingTablet` :37 — A rule whose geo file is still coming (K16, #1001), the phone's rows in the 640 column: TB44 on its way, TB45 there, TB46 it did not come. — used by TB44, TB45, TB46

### `design/cross-platform/screens/O-phone-first-run.jsx`

- `toastOverPhoneHome` :62 — When Android refuses the VPN or takes it away (approved 2026-12-09 B-0151): the consent closed by Android before it was drawn, another app holding Always-on… — used by OM15, OM16
- `phoneConnectionWith` :79 — Battery usage (approved 2026-12-09 B-0151): the next open after the system stopped the tunnel in the background (OM16); the toast's action, Android's exempti… — used by OM18, OM19

### `design/cross-platform/screens/O-saved-data.jsx`

- `SavedDataScreen` :10 — used by OM27, OM28, OM29, OS5, OS6, OS7

### `design/cross-platform/screens/R-own-traffic.jsx`

- `SimpleConnection` :25 — The desktop: RS1 simple's Connection tab, the row in a block of its own under the mode; RS2 its drawer, Standard's two choices; RS3 the toast over Home, 16 u… — used by RS1, RS2, RS4

### `design/cross-platform/screens/S-bypass-kill-switch.jsx`

- `AskedTable` :4 — used by SP54, SP55
- `AskedList` :8 — used by LS33, LS34
- `AskedDrawer` :13 — The drawer stays at the step whose Add was pressed, the link in its field: Cancel is back there. — used by AS37, AS38
- `AutoPage` :24 — used by LS34

### `design/cross-platform/screens/S-causes.jsx`

- `german` :7 — used by SM100, SM101, SM102, LM52, LM53
- `CausePhone` :9 — used by SM92, SM93, SM94, SM96, SM100, SM101, SM102
- `CauseWindow` :10 — used by SS69, SS61, SS62, SS65, SS66
- `DeleteInUse` :12 — used by SM96, SS65, TV203
- `CauseTablet` :16 — used by TB56
- `CauseTv` :26 — used by TV200, TV202, TV203
- `shade` :34 — used by K46, K48, K53, SM97, SM99

### `design/cross-platform/screens/S-desktop-edit-config.jsx`

- `EditConfigDrawer` :5 — used by SS33, SS34, SP26

### `design/cross-platform/screens/S-desktop-send-to-tv.jsx`

- `fromOptionsSimple` :7 — used by SS17, SS18

### `design/cross-platform/screens/S-desktop-servers.jsx`

- `ProviderDrawer` :12 — favourites: null when the last favourite has been unstarred (SS13); selected 'Favourites' is its Auto chosen (SS14) or a server picked from them (SS15). — used by SS3, SS13, SS14, SS15
- `ServerDrawer` :20 — A provider's servers in Home's choice: each row's star and ⋮ show under the pointer (`hover`); `menu` opens a row's ⋮ (SS10), `pinging` runs one row's ping (… — used by SS4, SS10, SS11
- `FavouritesDrawer` :29 — used by SS9, SS12
- `hovering` :37 — The table's groups stand in the order they were added (TABLE_GROUPS) in every frame: a pick or a connection moves none. — used by SP1, SP7, SP13
- `pinging` :38 — used by K5, K8, K10, K11, K12, K16, K21, K32, K33, K36, K39, K52 and 265 more (12 cards, 265 frames)
- `OwnServersDrawer` :48 — SS16: My own servers in the simple drawer, a server's ⋮ open: Send to TV after Share (B-0559). — used by SS16
- `ShareDrawer` :54 — used by SS5, SP3
- `cometStill` :104 — used by SS19, SS20, SS21, SS22, SS30, SS47, SP14, SP15, SP16, SP17, SP25, SM27 and 5 more (0 cards, 17 frames)

### `design/cross-platform/screens/S-geo-files.jsx`

- `GeoPhone` :10 — used by SM64, SM65, SM66, SM67, SM73, SM76, SM74, SM75, SM77, SM78
- `GeoWindow` :11 — used by SS49, SS50, SS55, SS56
- `TABLE_WAIT` :13 — used by SP35, SP36
- `GeoTablet` :15 — used by TB47, TB48, TB49
- `GeoTv` :26 — `focus` is the D-pad on Connect, `poolFocus` on one of the buttons beside Auto. — used by TV184, TV185, TV186
- `AutoFacts` :44 — used by TV187, TB50, LM40, LM43, LS20
- `FavouriteFacts` :45 — used by TV188, TB51, LM41, LM42, LS21
- `FavouriteRows` :47 — used by TV188, TB51, LM41, LM42, LS21
- `PhonePool` :53 — used by LM40, LM41, LM42, LM43
- `PhoneAuto` :62 — used by LM40, LM43
- `PhoneFavourites` :66 — used by LM41, LM42

### `design/cross-platform/screens/S-no-servers.jsx`

- `PhoneWaiting` :5 — used by SM79, SM80, SM82, SM83
- `WindowWaiting` :9 — used by SS57, SS59, SS67
- `Tried` :13 — used by SM86, SM85, TV191, TV192, TV193, TB52, LM44, LM45, LM46, LS22, LS35
- `WaitingHead` :17 — The head of the List homes, the tablet and the TV: the subscription's name with ⋮, the last try in the facts' place (`tried` null leaves it out on a phone un… — used by TV191, TV192, TV193, TB52, LM44, LM45, LM46, LS22, LS35
- `ListPhone` :19 — used by LM44, LM45, LM46
- `ListWindow` :23 — used by LS22, LS35
- `Middle` :25 — used by SP37, TV191, TV192, TV193, TB52
- `TvWaiting` :30 — The TV's head has no ⋮, and a long OK on the tile is not something a new person knows: Delete stands beside Update. — used by TV191, TV192, TV193
- `WaitingCard` :39 — used by SM85
- `WaitingSheet` :58 — The other providers have servers and Home is as usual: a provider opened in the choice says why it has none in its list's place. — used by SM86
- `TableWaiting` :67 — used by SP37
- `WorkingGroup` :74 — used by SP56
- `TableHeld` :83 — One of several: the group's reason, its step at the line's end. — used by SP56
- `waitingFooterRow` :97 — K4's row of the subscription with no servers, and of the one beside it that is well. — used by SP37, SP56

### `design/cross-platform/screens/S-phone-edit-config.jsx`

- `EditConfigSheet` :6 — used by SM47, SM48, SM49, SM50, SM51, SM53
- `EditConfigHome` :12 — used by SM47, SM48, SM49, SM50, SM51, SM53
- `DiscardEdits` :15 — SM53: the sheet closed with the Endpoint typed over and not saved: F13 over the sheet. — used by SM53

### `design/cross-platform/screens/S-phone-send-to-tv.jsx`

- `fromOptionsPhone` :7 — used by SM24, SM25, SM26

### `design/cross-platform/screens/S-phone-servers.jsx`

- `ProviderSheet` :7 — used by SM3, SM18, SM21
- `ServerSheet` :14 — longPress: the row held, its options under it (SM15); pinging: its ping runs (SM16). — used by SM4, SM15, SM16
- `FavouritesSheet` :21 — selected 'Auto': Favourites' own Auto is the choice (SM20); a server's name: that server was picked here (SM22). — used by SM14, SM17, SM20, SM22
- `OwnServersSheet` :31 — used by SM10, SM23
- `RenameSheet` :38 — SM11: a server of the user's own renamed on the phone: the field and its two 48 targets take the row. — used by SM11
- `ShareSheet` :44 — used by SM5
- `cometMoment` :55 — used by SM39, SM41, SM42, SM43, SM44

### `design/cross-platform/screens/S-switch.jsx`

- `SwitchRefusedHome` :2 — Area: servers | SS43, SS45–SS48, SP30, SM57–SM63 · Switching servers and returning to the previous server (K9). — used by SS45, SM60

### `design/cross-platform/screens/S-update-refused.jsx`

- `RefusedSheet` :21 — used by SM103, SM104
- `RefusalWarning` :52 — used by TV212, TB58, LS36

### `design/cross-platform/screens/T-tv-edit-config.jsx`

- `EditedServerCard` :11 — The server whose config the screen replaces: its name and its address now, the K34 payload card. — used by TV162, TV164

### `design/cross-platform/screens/T-tv-home.jsx`

- `TvHomeList` :5 — Home's main column at rest: the open tile's head and its servers, with the countries beside them. — used by TV133, TV1, TV2, TV3, TV4, TV5, TV7, TV87, TV88, TV89, TV90, TV91 and 11 more (0 cards, 23 frames)
- `TvSwitchList` :243 — The server changed under a connection that stays up (K9 Switching, #840, approved 2026-12-17). — used by TV172

### `design/cross-platform/screens/T-tv-inspector.jsx`

- `TvInspectorSend` :11 — The band's action: Send, as on TV36; disabled before the first recording, with nothing to send. — used by TV36, TV76, TV77, TV78, TV79
- `TvRecordingControl` :19 — The recording on the tabs' line, at its end: the status, 12, Stop or Start recording — together, as on the desktop's toolbar and the phone's line, and on one… — used by TV36, TV76, TV77, TV78, TV79
- `TvInspectorBody` :30 — The tabs' line and the list. — used by TV36, TV76, TV77, TV78, TV79
- `tvInspector` :46 — used by TV76, TV77, TV78, TV79

### `design/cross-platform/screens/T-tv-link.jsx`

- `ReceivedConfirm` :62 — TV152–TV154 the config Send to TV delivered, without its text (approved 2026-12-06, B-0648): the TV's confirmation of a link opened from outside (TV85, TV86)… — used by TV152, TV153, TV154, TV173
- `ReceivedServers` :86 — TV155, TV156 (approved 2026-12-06, B-0670) a sent config's text holds several server links: the same confirmation, its Server block become a list. — used by TV155, TV156, TV157
- `ReceivedServersConfirm` :112 — used by TV155, TV156, TV157

### `design/cross-platform/screens/T-tv-servers.jsx`

- `GlitchPoolPane` :7 — used by TV8, TV9, TV73, TV74, TV75, TV10, TV11, TV12, TV15, TV16
- `AutoTilePane` :91 — The Auto tile's pane: the head and its one row, the pool across every provider. — used by TV13, TV57
- `TvNorthernShelf` :241 — used by TV82, TV83
- `OwnPoolPane` :261 — used by TV59, TV50, TV51, TV52, TV53
- `TvOwnList` :269 — `part` is where the D-pad is in the focused row (row, star, ping, or menu while its options are open); `run` and `mark` are its long name's marquee (K32). — used by TV59, TV50, TV51, TV52, TV53

### `design/cross-platform/screens/T-tv-settings.jsx`

- `TvSplitTunneling` :78 — TV60 split tunneling, a screen under Settings from Routing's row (K35): «Hide system apps» and the rule type in the lead, the apps by name in the main column. — used by TV60, TV61, TV67, TV68
- `TvRoutingPage` :123 — A preset whose geo file is still coming (K16, #1001). — used by TV181, TV182, TV183
- `TvDiagnosticsStep` :150 — The diagnostics' step 1 on the TV: the providers as K10 choice rows and the check addresses, Run under them where the D-pad ends. — used by TV37, TV45, TV48
- `HwidTv` :231 — TV175 (#934) Settings › Connection, the D-pad on Share HWID with providers, the switch on by default; TV204 (#1179) on Change HWID; TV205 the change asks; TV… — used by TV175, TV204, TV205, TV206, TV207

### `design/cross-platform/screens/U-desktop-history.jsx`

- `GeneralWithNotices` :6 — used by US9, US10

### `design/cross-platform/screens/U-desktop-notifications.jsx`

- `ToastOverHome` :14 — Where the desktop's toast stands: 16 under the window's header, centred, 16 clear of each edge, above every drawer and dialog. — used by US3, US4
- `DesktopToastBoard` :26 — A locale's toasts one under another on the window's background, the short first, the longest last. — used by US5, US6, US7

### `design/cross-platform/screens/U-phone-history.jsx`

- `CentreOverHome` :8 — The home with the centre open under its top bar. — used by UM5, UM6, UM17, UM18, UM19, UM7, UM13
- `ToastOverPhoneHome` :16 — The home with a push toast over it, at the app toasts' place. — used by UM15

### `design/cross-platform/screens/U-phone-links.jsx`

- `LinksCentre` :7 — The home with the centre open under its top bar, as UM5 stands. — used by UM20, UM21, UM22, UM23
- `WarningOverCentre` :17 — The centre with the link warning over the whole screen under the status bar. — used by UM22, UM23
- `pressedLookalike` :27 — The history with the second item's link — the one that names another site — held down, its address over it. — used by UM21

### `design/cross-platform/screens/U-tv-notifications.jsx`

- `TvToastBoard` :37 — A locale's toasts one under another in the main column, each as it stands alone: one with an action holds the D-pad on it, one without runs its timer. — used by TV111, TV112, TV113

### `design/cross-platform/screens/V-phone-update.jsx`

- `WindowOverHome` :10 — used by VM1, VM2, VM3, VM13, VM15, VM16, VM17, VM18, VM19, VM10, VM11, VM12
- `AboutWithUpdate` :18 — Settings at ABOUT with K47's row first in it, in `state`; `dialog` the window over it. — used by VM4, VM5, VM6, VM7, VM8, VM9

### `design/cross-platform/system/F1-buttons.jsx`

- `ring` :4 — used by K3, K4, K5, K7, K8, K9, K10, K11, K12, K13, K14, K15 and 1006 more (46 cards, 972 frames)
- `Loader` :16 — bars: 4, or 3 in the square buttons, where four run into the edges; 3 drops the yellow bar and the rest keep their heights and delays. — used by K1, K2, K3, K4, K5, K7, K8, K9, K10, K11, K12, K13 and 980 more (48 cards, 944 frames)
- `aberration` :37 — UI-kit F1 — buttons. — used by K3, K5, K9, K14, K15, K16, K21, K26, K28, K32, K33, K34 and 674 more (19 cards, 667 frames)
- `stopPingName` :87 — used by K1, K2, K3, K4, K5, K7, K8, K9, K10, K11, K12, K13 and 978 more (46 cards, 944 frames)
- `PingGauge` :89 — used by K1, K2, K3, K4, K5, K7, K8, K9, K10, K11, K12, K13 and 978 more (46 cards, 944 frames)
- `ButtonFace` :106 — One face of a button, icon and label; two faces share one grid cell where a button holds the wider one's width. — used by K3, K5, K7, K9, K14, K15, K16, K19, K20, K21, K22, K23 and 910 more (35 cards, 887 frames)
- `ButtonBox` :124 — Radius 8, gap 8, icon 16. — used by K3, K5, K7, K9, K14, K15, K16, K19, K20, K21, K22, K23 and 910 more (35 cards, 887 frames)
- `BtnPrimary` :167 — UI-kit F1 — btn-primary. — used by K3, K5, K9, K14, K15, K16, K21, K26, K28, K32, K33, K34 and 674 more (19 cards, 667 frames)
- `BtnSecondary` :176 — UI-kit F1 — btn-secondary. — used by K3, K7, K14, K15, K16, K19, K20, K21, K22, K23, K24, K25 and 860 more (33 cards, 839 frames)
- `BtnSecondaryIcon` :183 — UI-kit F1 — secondary-icon: the square secondary at the control height (40 on the phone, 32 on the desktop), icon only. — used by K7, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5 and 44 more (1 cards, 55 frames)
- `BtnDanger` :199 — UI-kit F1 — btn-danger: the irreversible verb, only inside a confirmation dialog (F13). — used by K14, K15, K16, K21, K47, K48, K51, AS1, AS2, AS3, AS4, AS5 and 92 more (7 cards, 97 frames)
- `IconBtn` :245 — UI-kit F1 — icon-btn, radius 8, icon 16: ghost by default — every header action (window, phone and screen headers, the sheet's and the drawer's ← and ×), a r… — used by K1, K2, K4, K5, K7, K8, K10, K11, K12, K13, K14, K15 and 915 more (39 cards, 888 frames)
- `IconBtnToggle` :279 — used by K8, K11, K12, K16, K21, K32, K33, K36, K52, AP9, AP10, AP16 and 252 more (9 cards, 255 frames)
- `BtnLink` :296 — used by K4, K7, K9, K15, K16, K18, K19, K20, K21, K22, K26, K28 and 606 more (19 cards, 599 frames)

### `design/cross-platform/system/F18-menu.jsx`

- `MenuItem` :22 — UI-kit F18 — a menu item, 48 tall on the phone and 32 on the desktop, padding 0 12, radius 8: a 16 icon, gap 12, the label in label 14/20. — used by K3, K4, K8, K10, K11, K12, K14, K15, K16, K21, K26, K33 and 336 more (13 cards, 335 frames)
- `MenuPanel` :49 — The F18 panel on its own: surface2, 1px border ring, radius 12, padding 4, no shadow, 160–280 wide and hugging its items. — used by K3, K4, K8, K10, K11, K12, K15, K16, K21, K26, K33, K46 and 265 more (12 cards, 265 frames)
- `Menu` :77 — UI-kit F18 — menu ⋮. — used by K3, K8, K10, K11, K12, K15, K16, K21, K26, K46, AS11, AP9 and 247 more (10 cards, 249 frames)

### `design/cross-platform/system/F19-settings-group.jsx`

- `SettingsGroup` :29 — UI-kit F19 — the settings group: the items of one section in one block. — used by K3, K8, K13, K14, K15, K16, K17, K19, K20, K21, K22, K24 and 398 more (28 cards, 382 frames)
- `SettingsGroupRow` :57 — used by K3, K13, K14, K15, K16, K17, K19, K20, K21, K24, K30, K31 and 348 more (24 cards, 336 frames)
- `SettingsGroupValueRow` :100 — UI-kit F19 — the value row: a fact read off a thing (an address, a resolver) or a setting whose control takes the row's width. — used by K8, K15, K20, K22, K29, K35, K37, AS8, AS14, AS27, AS17, AS10 and 157 more (7 cards, 162 frames)
- `SettingsGroupFactsRow` :118 — UI-kit F19 — the facts row: one entry over several facts of one thing that change together in one panel (the hotspot's network, K37). — used by K37, HS1, HS2, HS3, HS4, HS5, HS6, HS7, HS8, HP1, HP2

### `design/cross-platform/system/F2-config-editor.jsx`

- `configFormat` :36 — The format the editor colours: a WireGuard or AmneziaWG INI opens with a [section], an xray JSON with a brace or a bracket, a mihomo YAML is mostly «key: val… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `withinHighlightLimit` :45 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `flowSegments` :49 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `splitComment` :61 — A comment starts at a # that opens the line or follows a space, as YAML and wg-quick read it. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `iniSegments` :68 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `yamlSegments` :77 — A top-level key with nothing after it (proxies:, rules:) heads a section, as [Peer] does in an INI. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `lineSegments` :86 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `jsonFoldEnd` :98 — A JSON line folds when its last token opens an object or an array whose closing bracket stands further down, with at least one line between them to hide. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `yamlFoldEnd` :120 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `foldRanges` :138 — Each line that folds, by index, with the index of the last line its fold hides. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `highlightedLine` :144 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `ConfigLines` :162 — The value as numbered lines: the gutter is code-s muted-fg, right-aligned, as wide as the largest number; a line wrapped by width keeps its one number, and i… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `useScrollThumb` :210 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `ConfigEditor` :241 — F2 config as the config editor (K7): the box grows with its value, and once its container — the sheet, the drawer — reaches its maximum height, it gives way… — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)

### `design/cross-platform/system/F2-fields.jsx`

- `RenameActions` :75 — The rename field's two actions, 24 boxes with a 12 icon, gap 4: × cancels, ✓ saves. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `RenameTouchActions` :93 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)
- `Caret` :102 — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 461 more (22 cards, 451 frames)
- `addressSpans` :125 — used by K5, K7, K8, K10, K11, K12, K13, K14, K15, K16, K17, K18 and 664 more (32 cards, 644 frames)
- `breakAtTokens` :131 — Wrap opportunities at a token's edge — after / . — used by K5, K7, K8, K10, K11, K12, K13, K14, K15, K16, K17, K18 and 664 more (32 cards, 644 frames)
- `Field` :175 — UI-kit F2 — app input, types `app-input`, `config`, `search` and `rename`. — used by K5, K7, K8, K10, K11, K12, K15, K16, K17, K18, K19, K21 and 446 more (22 cards, 436 frames)

### `design/cross-platform/system/F20-camera.jsx`

- `CameraView` :15 — used by K38, AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19
- `QrScanner` :64 — used by K38, AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19
- `QrScanSheet` :73 — used by AM34, AM8, AM32, AM33, AM27, AM28, AM9, AM19

### `design/cross-platform/system/F3-toggles.jsx`

- `Toggle` :8 — UI-kit F3 — toggler 36 × 20, fully round, no hue: the knob 16, inset 2. — used by K13, K14, K15, K16, K21, K30, K31, K35, K37, K42, K43, K46 and 286 more (15 cards, 283 frames)
- `Checkbox` :38 — UI-kit F3 — checkbox 16, radius 4, no fill: off is a 1px fg ring, on the ring and the check 12 in accent-green. — used by K14, K15, K16, K18, K19, K21, K35, K38, K44, K50, AS21, AS22 and 158 more (10 cards, 160 frames)
- `Radio` :66 — UI-kit F3 — radio 16, the checkbox's sibling for one choice of a set: a circle with no fill; off is a 1px fg ring, on the ring and a dot 8 in accent-green. — used by K10, K14, K15, K16, K19, K21, K26, K35, K38, K44, K50, AS11 and 190 more (11 cards, 191 frames)

### `design/cross-platform/system/F4-connect-button.jsx`

- `maskOf` :9 — used by K9, K14, K32, K33, K40, K43, K44, K52, AS0, AS1, AS2, AS3 and 483 more (8 cards, 487 frames)
- `VisorFocusRing` :72 — The keyboard and D-pad focus of the mascot (F4): the F1 ring in the visor's own shape, not a box round the dog. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 448 more (6 cards, 454 frames)
- `Visor` :115 — The visor at the extension's own 168 × 84, scaled onto the dog by ConnectBtn. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 448 more (6 cards, 454 frames)
- `ConnectBtn` :162 — UI-kit F4 — connect-btn, the extension's mascot. — used by K9, K32, K33, K40, K44, K52, AS0, AS1, AS2, AS3, AS4, AS5 and 448 more (6 cards, 454 frames)

### `design/cross-platform/system/F5-cards.jsx`

- `BottomNav` :29 — `dot` is the item that carries the unread dot (approved 2026-12-04, B-0651: Settings on the TV, where the notification centre is a section of Settings, K46):… — used by K32, K33, K42, K46, K52, AM0, AM1, AM2, AM3, AM4, AM5, AM6 and 546 more (5 cards, 553 frames)
- `pingColor` :89 — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, K32, K33, K36 and 505 more (15 cards, 502 frames)
- `Ping` :93 — K8 — ping in code-s: the number in its level's colour, then «ms» in muted-fg; `unit` false is the advanced table's bare number. — used by K8, K10, K11, K12, K15, K16, K21, K26, K27, K32, K33, K36 and 505 more (15 cards, 502 frames)
- `SelectServerBtn` :110 — UI-kit F5 — select-server-btn, 56 tall: a card, so a fill and no ring — surface, radius 12 on the phone and 8 on the desktop (--round-card) — padding 8 12, g… — used by K15, K16, K21, K50, K52, AS11, AS12, AS21, AS22, AS26, AS25, AS23 and 229 more (5 cards, 236 frames)
- `ContentWarning` :156 — UI-kit F5 — a warning in the content: accent-bg-yellow, the ring and the icon in warning-mark, the words in warning-fg; padding 12, radius 12, gap 8, warning… — used by K16, K33, K47, K51, K52, AS9, AP8, AM11, NP11, NP61, NP53, NP54 and 106 more (5 cards, 113 frames)
- `SummaryRow` :182 — A label/value row of the phone card: 24, the label in label-s muted-fg, the value at the right edge. — used by K8, K16, K22, AS9, AP8, AM11, NP11, NP61, NP53, NP54, NP59, NP60 and 18 more (3 cards, 27 frames)

### `design/cross-platform/system/F6-F12-F13-containers.jsx`

- `useMoreBelow` :13 — Tracks whether a scrolling body still hides content below its fold. — used by K14, K15, K16, K21, K25, K31, K46, K50, AM1, AM2, AM3, AM4 and 295 more (8 cards, 299 frames)
- `Sheet` :49 — used by K14, K15, K21, K25, K31, K50, AM1, AM2, AM3, AM4, AM5, AM6 and 213 more (6 cards, 219 frames)
- `DrawerBody` :132 — The body's scrollbar is thin and shows only under the pointer. — used by K15, K25, K31, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2 and 184 more (3 cards, 193 frames)
- `RightDrawer` :164 — UI-kit F12 — drawer for both desktop modes and K30 notifications on the phone. — used by K15, K25, K31, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2 and 184 more (3 cards, 193 frames)
- `DialogScope` :204 — The affected object as a two-line card: the name in one line, the detail under it in at most two; the icon sits on the first line. — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS6 and 83 more (6 cards, 89 frames)
- `useScrollRange` :242 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS6 and 85 more (6 cards, 91 frames)
- `AddressWrap` :257 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS6 and 85 more (6 cards, 91 frames)
- `AddressScope` :274 — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS6 and 85 more (6 cards, 91 frames)
- `Dialog` :328 — `focus` names the button a D-pad holds: 'cancel' or 'verb' (the TV's Back from Home, K32). — used by K14, K15, K16, K47, K48, K51, AS1, AS2, AS3, AS4, AS5, AS6 and 83 more (6 cards, 89 frames)

### `design/cross-platform/system/F8-notifications.jsx`

- `ToastTimer` :39 — used by K15, K16, K19, K26, K35, K45, K46, K50, AM45, AM46, AM47, AM48 and 54 more (8 cards, 58 frames)
- `Toast` :47 — used by K15, K16, K19, K26, K35, K45, K50, AM45, AM46, AM47, AM48, AM49 and 50 more (7 cards, 55 frames)
- `ToastStack` :80 — used by no card or frame
- `InboxPart` :140 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `InboxText` :154 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `LinkPeek` :175 — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `PeekLayer` :202 — The bubble placed over the card's link marked `peek`: measured once the text is laid out, the TV's zoom divided out. — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `InboxCard` :242 — F8's inbox card. — used by K30, K46, K48, US1, US2, US8, US12, US13, US14, US15, US16, UP1 and 17 more (3 cards, 26 frames)
- `PushToast` :299 — used by K46, US11, UM15, TV133

### `design/cross-platform/system/add-shared.jsx`

- `titleFor` :12 — used by AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP1, AP2, AP3, AP5, AP6 and 8 more (0 cards, 20 frames)
- `masked` :18 — used by AS8, AS14, AS27, AS17, AS15, AS10, AS12, AP7, AP12, AP10, AM10, AM16 and 20 more (0 cards, 32 frames)
- `AddressText` :21 — An address or a resolver as a value of an F19 value row: code-s fg, wrapping where it must, never cut. — used by AS8, AS14, AS27, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM36 and 18 more (0 cards, 30 frames)
- `SubscriptionAddressRow` :27 — The subscription's address as an F19 value row: masked on one line until revealed, then in full, wrapping. — used by AS8, AS14, AS27, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM36 and 18 more (0 cards, 30 frames)
- `DetailsSection` :42 — A section of the details: its overline, 12, one F19 block. — used by AS8, AS14, AS27, AS17, AS10, AS12, AP7, AP12, AP10, AM10, AM16, AM36 and 18 more (0 cards, 30 frames)
- `ServerConfirm` :57 — A single server's confirmation: SERVER — its name and K8 protocol, then what the link sets, each a value row in code-s (address and port, security, SNI, path… — used by AS8, AS14, AS27, AS17, AP7, AP12, AM10, AM16, AM36, AM20, AM48, TV209 and 9 more (0 cards, 21 frames)
- `ToneAddress` :95 — used by AS8, AS14, AS27, AS17, AP7, AP12, AM10, AM16, AM36, AM20, AM48, TV209 and 9 more (0 cards, 21 frames)
- `LinkConfirm` :108 — used by AS8, AS14, AS27, AS17, AP7, AP12, AM10, AM16, AM36, AM20, AM48, TV209 and 9 more (0 cards, 21 frames)
- `bypassesVpn` :142 — used by K16, AS9, AP8, AM11, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97 and 5 more (1 cards, 16 frames)
- `ImportRuleRow` :148 — One rule of the profile, read-only: K16's rule row at the width of a sheet — 32, padding 0 12, radius 12, surface2; the K16 kind chip, the value in code-s fg… — used by K16, AS9, AP8, AM11, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97 and 5 more (1 cards, 16 frames)
- `outsideCount` :185 — used by K16, AS9, AP8, AM11, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97 and 5 more (1 cards, 16 frames)
- `RoutingImport` :187 — used by AS9, AP8, AM11
- `RoutingContents` :200 — A file can also set local addresses. — used by K16, AS9, AP8, AM11, NP11, NP61, NP53, NP54, NP59, NP60, NM13, NM97 and 5 more (1 cards, 16 frames)
- `ImportAction` :231 — used by AS9, AP8, AM11
- `SubscriptionDetails` :255 — Five sections, each an overline over one F19 block of value rows, so a label never runs into the value under the one before: the subscription's own address a… — used by AS10, AS12, AP10, AM12, AM14

### `design/cross-platform/system/diagnostics-wizard.jsx`

- `DiagnosticsWizard` :30 — step: provider | run | done. — used by AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3, DM1 and 4 more (0 cards, 16 frames)
- `DiscardReportDialog` :77 — Closing step 3 before the report was saved or shared: the F13 dialog. — used by DS5
- `supportStage` :81 — used by K26, K27, K28
- `desktopSupportStage` :88 — The drawer's specimens, in the desktop scope of the tokens. — used by K26, K27, K28

### `design/cross-platform/system/info-shared.jsx`

- `ToolbarStrip` :38 — advanced: one 48 strip, padding 0 16, a 1 px border line under it, every control 32 on its centre line, 12 apart: the level, the search, the icon-btns in a 3… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 17 more (2 cards, 27 frames)
- `ToolbarLine` :60 — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 17 more (2 cards, 27 frames)
- `StreamActions` :69 — Pause holds the stream (play_arrow resumes it), Clear empties the list — no dialog, Share opens K31 over the list: a preview of what leaves, then Copy or the… — used by K23, IP1, IP2, IP4, IP7, IP14, IM2, IM3, IM6, IM7
- `PhoneStreamActions` :81 — The phone's stream actions, in the screen header (ScreenHeader `actions`): three F1 icon-btns 32, 8 apart — pause, clear (delete_forever) and share; they do… — used by K23, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12, IM13 and 4 more (1 cards, 15 frames)
- `ToolbarSearch` :92 — `disabled`: the Routing Inspector before its first recording (K24), at F1's 0.4. — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 19 more (2 cards, 29 frames)
- `TableHeadLine` :101 — A table's head: 24, the rows' own padding, overline muted-fg, a 1 px border line under it. — used by K23, IP1, IP2, IP4, IP7, IP14, TV32
- `RecordTable` :121 — A table's body: the head, 8, then the rows with no gap, the whole inset the page's 16, so a row's fill stands under the toolbar's controls, edge to edge, and… — used by K23, K24, IP1, IP2, IP3, IP6, IP4, IP5, IP7, IP8, IP9, IP10 and 11 more (2 cards, 21 frames)
- `PhoneRecordList` :133 — The phone's list: rows with no gap, scrolling, ending in the floating navigation's room. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12 and 5 more (2 cards, 15 frames)
- `PhoneRecord` :138 — A phone row: 48, padding 8 12, radius 12, two code-s lines. — used by K23, K24, IM2, IM3, IM4, IM5, IM8, IM6, IM7, IM10, IM11, IM12 and 5 more (2 cards, 15 frames)
- `rowState` :147 — used by K15, K23, K24, K37, NS12, NS13, NS31, NS36, NS30, NS35, NS14, NS15 and 154 more (4 cards, 162 frames)
- `infoPhoneStage` :160 — used by K22, K23, K24
- `tableStage` :165 — used by K23, K24

### `design/cross-platform/system/servers-homes.jsx`

- `SimpleServerHome` :24 — drawer: the F12 drawer, above the status bar. — used by AS11, AS12, AS21, AS22, AS26, AS25, AS23, AS24, SS1, SS2, SS19, SS20 and 64 more (0 cards, 76 frames)
- `AdvancedServerHome` :62 — The table runs to the window's bottom edge and scrolls under it. — used by AP9, AP10, AP16, AM46, AM47, AP18, AP19, SP1, SP2, SP32, SP34, SP14 and 38 more (0 cards, 50 frames)
- `MobileServerHome` :112 — subscription: false is a server of the user's own, which has no subscription and no status bar. — used by K52, AM24, AM34, AM25, AM31, AM26, AM29, AM8, AM32, AM33, AM27, AM28 and 127 more (1 cards, 138 frames)

### `design/cross-platform/system/servers-shared.jsx`

- `Flag` :23 — The flags are the app's rectangular 3:2 artwork (assets/images/sq-flags) with radius 4: 24 × 16 in the select-server-btn, 16 × 12 in rows. — used by K8, K9, K11, K12, K15, K16, K21, K22, K24, K25, K27, K32 and 421 more (17 cards, 416 frames)
- `serverMenu` :67 — used by K8, K11, K12, K16, K21, AP9, AP10, AP16, AM46, AM47, AP18, AP19 and 75 more (5 cards, 82 frames)
- `ServerMenu` :78 — The same options opened from the row itself — a long press on the phone and the tablet, a right click on the desktop — rather than from a ⋮: the F18 panel 4… — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 23 more (4 cards, 31 frames)
- `rowLook` :99 — A row has no ring in any state: a hover fill, and the selected row's SELECTED_ROW, which the pointer leaves as it is. — used by K8, K10, K11, K12, K15, K16, K21, K26, K39, AS11, AP9, AP10 and 157 more (9 cards, 160 frames)
- `ChoiceListRow` :108 — Simple and mobile lists use the row fill to show hover and selection. — used by K8, K10, K11, K15, K16, K21, K26, K39, AS11, AM13, AM46, AM47 and 108 more (8 cards, 112 frames)
- `TwoLines` :131 — used by K8, K10, K11, K15, K16, K21, K26, AS11, AM13, AM46, AM47, AP19 and 107 more (7 cards, 112 frames)
- `TwoLinesPingAbove` :143 — Proposal B-0675: a server's two lines with the ping on the name's line, at its right end, 12 after the name, so the protocol line under them runs the block's… — used by K8, K11, K16, K21, SS4, SS9, SS10, SS11, SS12, SS16, SM4, SM10 and 19 more (4 cards, 27 frames)
- `RowRename` :158 — The F2 rename field in place of a row's text, focused; the row keeps its height, so the field drops its message line. — used by K8, K10, K11, K12, K15, K16, K21, K26, AS11, AP9, AP10, AP16 and 156 more (8 cards, 160 frames)
- `TrailingSlot` :165 — A list row whose list holds a ⋮ or a chevron ends in a 32 slot after the ping — ⋮, the chevron 12 or nothing — so the pings of Auto, the providers and the se… — used by K10, K11, K15, K16, K21, K26, K39, AS11, AM13, AM46, AM47, AP19 and 107 more (7 cards, 112 frames)
- `AutoRow` :170 — The glyph and empty trailing slot align with the surrounding provider or server list (K39). — used by K10, K11, K15, K16, K21, K39, AS11, AM13, SS3, SS4, SS9, SS10 and 37 more (6 cards, 43 frames)
- `specRow` :192 — used by K8, K10, K11, K12
- `drawerStage` :196 — used by K10, K11, K39
- `sheetStage` :197 — used by K10, K11, K39
- `serverTableStage` :199 — used by K8, K12, K39

### `design/cross-platform/system/settings-pages.jsx`

- `SettingsWindow` :14 — dialog: an F13 dialog over everything under the top bar, the drawer included. — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4, NS5 and 115 more (0 cards, 127 frames)
- `useScrollToEnd` :32 — Scrolls a body to `short` px before its end. — used by AM50, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4 and 252 more (0 cards, 264 frames)
- `useScrollToSection` :50 — Scrolls a body so the section titled `title` starts at its top, or `past` px below it (above it when negative): the cut is measured from a section, so it sta… — used by AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM1, NM69, NM52 and 132 more (0 cards, 144 frames)
- `SettingsPage` :69 — A tab whose content is one column, scrolling inside the body 24 under the tab strip and 16 from the sides: 656 from the left, in the simple and the advanced… — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3, NS4, NS5 and 82 more (0 cards, 94 frames)
- `GroupsTab` :86 — Advanced Routing: the groups column (256 between 16 paddings, a border line at its right) and the content column with the same 16 at its sides, both 24 under… — used by NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10, NP55 and 31 more (0 cards, 43 frames)
- `AdvancedRoutingTab` :103 — Routing in Advanced: the groups column (Catch All and FakeIp over the ordered groups, `selected` chosen), the selected group's head and rows, and 24 under th… — used by NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26, NP9, NP10, NP55 and 31 more (0 cards, 43 frames)
- `SplitTunnelingDrawer` :154 — used by NP5, NP25, NP26
- `AboutPage` :161 — The desktop About tab: versions, Support, Receive from TV, and the Telegram group over the licences. — used by NS7, NS10, NS11, NS23, NP7, NP38, DS1, DS2, DS3, DS4, DS5, DS6 and 8 more (0 cards, 20 frames)
- `MobileSettings` :173 — The phone keeps General and About on the list. — used by NM1, NM69, NM52, NM53, NM54, NM55, NM56, NM51, NM57, NM58, NM59, NM60 and 78 more (0 cards, 90 frames)
- `MobileScreen` :214 — A pushed screen: the iOS status bar and the back header, its body scrolling, the bottom nav with settings active. — used by AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM1, NM69, NM52 and 132 more (0 cards, 144 frames)
- `PhoneRouting` :236 — used by NM3, NM4, NM5, NM6, NM70, NM71, NM72
- `PhoneAdvanced` :243 — The phone's Advanced Routing screen, started at the selected group's section unless `scrolled`. — used by AM50, NP55, NP56, NP57, NP61, NP53, NP54, NP59, NP60, NM7, NM23, NM8 and 30 more (0 cards, 42 frames)
- `GeneralTab` :252 — The General tab: its rows (K14; `reduceMotion`, the Reduce motion row's toggle, K40), then 24 under them the providers' notification switches (K30). — used by NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS26, NP37, NP1, NP18 and 4 more (0 cards, 16 frames)

### `design/cross-platform/system/settings-shared.jsx`

- `SettingNotes` :20 — A setting's explanatory lines: the description in muted-fg, then a warning in warning-fg or a danger note in danger, each its own line. — used by K22, IM1, IM16, IM15, IM14, TV31, TV174, TV80, TB14, TB41, TB24, TB25
- `SettingsLeadIcon` :32 — An icon 16 centred in a 32 box: the lead of a setting row, a card header and a section card. — used by K22, IM1, IM16, IM15, IM14, TV31, TV174, TV80, TB14, TB41, TB24, TB25
- `SettingsChevron` :44 — used by K26, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2, DP3 and 8 more (1 cards, 19 frames)
- `RemovableField` :63 — A row whose value is a field (a check address, a DNS record): the field, and on its first line the F1 ghost icon-btn that removes the row, 8 from it, centred… — used by K19, K26, AM46, AM47, AP19, NP6, NP34, NP58, NM10, NM42, NM93, DS1 and 15 more (2 cards, 25 frames)
- `ListEditButton` :80 — The phone list's Edit mode, opened from its group's header: «Edit», and «Done» while the mode lasts — it switches a mode and goes nowhere, so it is the F1 se… — used by K19, K26, AM46, AM47, AP19, NP6, NP34, NP58, NM10, NM42, NM93, DS1 and 15 more (2 cards, 25 frames)
- `stageFor` :106 — used by K14, K16, K17, K18, K19, K20, K30, K46, K48
- `desktopStageFor` :113 — The same stage in the desktop scope of the tokens, for a specimen of a desktop tab. — used by K14, K16, K17, K19, K20, K30, K46, K48
- `movesHere` :125 — A site or an app lives in one routing list at a time: adding one the opposite list holds moves it, and the picker and the field say so as a warning. — used by K16, K18, NS3, NS4, NS5, NP5, NP25, NP26, NM4, NM5, TV60, TV61 and 2 more (2 cards, 12 frames)
- `parsedKind` :130 — used by no card or frame
- `AppIcon` :157 — used by K16, K18, K21, AM50, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39 and 86 more (3 cards, 95 frames)
- `RuleValue` :181 — An app rule's value in Advanced: the 16 icon on the value's first line, 8 before it. — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `ruleFilters` :197 — used by AM50, NP55, NP56, NP57, NP58, NP63, NM90, NM91, NM92, NM93
- `Section` :220 — A section of a settings page: the overline title (and an optional control on its line), 12, then the rows `gap` apart (8; a desktop list passes LIST_GAP, 0). — used by K13, K15, K16, K19, K20, K21, K30, K35, K37, K38, K46, K47 and 239 more (12 cards, 239 frames)
- `Sections` :233 — A page of sections, 24 apart. — used by K14, K16, K20, K21, K38, K46, AS8, AS14, AS27, AS17, AS10, AS12 and 265 more (6 cards, 271 frames)
- `Chip` :241 — A chip: the compact control's height — 32 on the phone, 24 on the desktop (--control-compact) — padding 0 12 (desktop 0 8), radius 8, the border ring, the la… — used by K16, K21, AM50, NP3, NP6, NP8, NP33, NP34, NP4, NP5, NP25, NP26 and 60 more (2 cards, 70 frames)
- `ChoiceRow` :278 — One choice of a set, as a row: 48 on the phone and 40 on the desktop (LIST_ROW), padding 0 12, radius 12, no ring — a list row has a hover fill only; the F3… — used by K14, K15, K16, K19, K35, K38, K44, K50, AS21, AS22, AS26, AS25 and 101 more (8 cards, 105 frames)
- `ChoiceList` :314 — options: [{ id, label, description, lead, disabled, hint }]. — used by K14, K16, K19, K38, K44, AS21, AS22, AS26, AS25, AS23, AS24, AP16 and 51 more (5 cards, 58 frames)
- `CountryMark` :335 — A country's mark, 24 × 16: its flag, or with no flag in assets/images/flags its ISO code in micro on a surface3 plate of the same size. — used by K16, NS2, NS3, NS4, NS5, NS6, NS37, NS38, NS39, NM3, NM4, NM5 and 9 more (1 cards, 20 frames)

### `design/cross-platform/system/shell-layout.jsx`

- `DesktopBody` :24 — used by K2, K52, AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AP0, AP1 and 332 more (2 cards, 342 frames)
- `OverStatusBar` :50 — The fade at the foot of the scrolling box `scroller`, over Standard's status bar alone, while rows hide below: the lists' own (MoreBelow, 36), laid over the… — used by K23, K24, NS1, NS16, NS17, NS18, NS21, NS22, NS8, NS9, NS2, NS3 and 105 more (2 cards, 115 frames)
- `ScrolledToEnd` :92 — A frame of a scrolled state: the nearest scrolling box around it shows its end, or `short` px before it so the top cut falls between rows; again once the fon… — used by AM14, AM44, AM46, AM47, AP19, DS1, DS2, DS3, DS4, DS5, DP1, DP2 and 6 more (0 cards, 18 frames)
- `SubscriptionRowsFooter` :110 — K4's advanced footer with its rows; `rows` and `total` as StatusBar takes them. — used by AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP9, AP10, AP16 and 50 more (0 cards, 62 frames)
- `SimpleHome` :122 — No subscription yet, so no bottom-status-bar: the body takes the window under the top bar and centres the mascot and the empty state in it. — used by AS0, AS1, AS2, AS3, AS4, AS5, AS6, AS7, AS8, AS14, AS27, AS17 and 14 more (0 cards, 26 frames)
- `AdvancedHome` :154 — drawer: the same F12 drawer as simple; its scrim lies over the servers table, and the details column stays drawn under the panel. — used by AP0, AP1, AP2, AP3, AP5, AP6, AP7, AP12, AP8, AP17, SP37, SP56
- `MobileHome` :186 — sheet: the F6 sheet at MOBILE_OVERLAY_BOX. — used by AM0, AM1, AM2, AM3, AM4, AM5, AM6, AM7, AM35, AM10, AM16, AM36 and 19 more (0 cards, 31 frames)
- `Stage` :208 — The card is surface; components are shown on the app background they sit on. — used by K1, K2, K3, K4, K5, K8, K9, K10, K11, K12, K13, K14 and 31 more (43 cards, 0 frames)

### `design/cross-platform/system/small-phone.jsx`

- `growText` :8 — used by K36, AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82 and 15 more (1 cards, 26 frames)
- `LargeText` :29 — used by K36, AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82 and 15 more (1 cards, 26 frames)
- `AndroidButtons` :45 — used by AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82, LM31 and 9 more (0 cards, 21 frames)
- `PhoneKeyboard` :55 — used by AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82, LM54 and 14 more (0 cards, 26 frames)
- `SmallPhone` :65 — `children` is a phone frame that draws the pages' status bar of 44: it stands 20 higher, so its app starts under Android's 24, which covers the rest. — used by AM35, AM44, SM75, SM78, SM84, SM102, NM66, NM67, NM68, NM81, NM82, LM31 and 9 more (0 cards, 21 frames)
- `AndroidPhone` :80 — Android's bars on a phone of any size with gesture navigation: 24 above, and the gesture handle's 24 below. — used by LM54, LM59, LM55, LM56, LM60

### `design/cross-platform/system/to-top.jsx`

- `ToTopBtn` :14 — The button: a circle of --control, 40 on a touch shell and 32 on the desktop, in the bottom bar's look — bg, a border ring, the pill's shadow — as Play has w… — used by K42, SP50, SP52, SP53, LM70, LM72, LM75, LM73, LM74, LS30, LB10
- `ToTopFloat` :29 — Its place: centred on the list, `gap` over what ends it — the bottom bar's pill (`over` the bar's height with its padding left out) or the panel's foot. — used by SP50, SP52, SP53, LM70, LM72, LM75, LM73, LM74, LS30, LB10

### `design/cross-platform/system/tv-stage.jsx`

- `useTvFocusVars` :29 — used by K8, K9, K15, K32, K33, K34, K35, K40, K46, K48, K52, TV189 and 179 more (11 cards, 180 frames)
- `TvZoom` :55 — used by K8, K9, K15, K32, K33, K34, K35, K40, K46, K48
- `TvStage` :65 — A frame: `children` stand in the title-safe area, `overlay` (a scrim and a dialog) fills the whole canvas. — used by K52, TV189, TV190, TV209, TV210, TV211, TV40, TV41, TV165, TV109, TV110, TV111 and 169 more (1 cards, 180 frames)
- `useDensity` :121 — used by K8, K32, K33, K35, K36, K39, K42, K52, TV211, TV165, TB19, TB40 and 238 more (8 cards, 242 frames)

## Flow texts

### `design/cross-platform/flows/flow-A-steps-add.js` — A Add Config

- :6 — 0 · No servers
- :7 — 1 · An empty field
- :8 — 2.1 · A config pasted
- :9 — 2.2 · A subscription pasted
- :10 — 2.3 · A subscription with a warning
- :11 — 3 · Fetching the subscription
- :12 — 3.1 · No servers came
- :13 — 2.2 → close · Close without adding
- :14 — QR · The «Scan QR code» sheet (phone only)
- :15 — QR · where · What was read is handed on
- :16 — QR · no camera · No access to the camera
- :17 — QR · unavailable · The camera is unavailable

### `design/cross-platform/flows/flow-A-steps-links.js` — A Add Config

- :6 — Link · A link from outside
- :7 — Routing · A link to a Routing profile
- :8 — 4 · details · A subscription’s details while adding
- :9 — Details · A subscription’s details from the provider’s menu

### `design/cross-platform/flows/flow-A-steps-tv.js` — A Add Config

- :5 — TV · Send to TV
- :6 — TV · error · Send to TV: failures

### `design/cross-platform/flows/flow-A-steps-no-servers.js` — A Add Config

- :4 — 3.1 · why · No servers came: why, and one step
- :5 — 2.4 · A text step 1 cannot take

### `design/cross-platform/flows/flow-A-incoming-link.js` — A Add Config

- :4 — Link · Open · A link over work in progress
- :5 — Link · loss · What Open gives up
- :6 — Link · wait · A question that must finish first

### `design/cross-platform/flows/flow-S-steps-choice.js` — S Server selection

- :6 — 1 · Home, not connected
- :7 — 2 · Home, connected
- :8 — 3 · Provider choice
- :9 — 4 · Server choice
- :10 — 5 · Share an own server
- :11 — 6 · Home, own server, not connected
- :12 — 7 · Home, own server, connected
- :13 — 9 · Home, launch
- :14 — 10 · Own servers, measuring ping
- :15 — 11 · Own server, rename
- :16 — 12 · Home, Proxy mode
- :17 — 13 · Advanced: the mode chip
- :18 — 15 · Home, the proxy\'s address open

### `design/cross-platform/flows/flow-S-steps-favourites.js` — S Server selection

- :6 — 16 · Favourites
- :7 — 17 · Server options
- :8 — 18 · Ping of one server
- :9 — 19 · The last star removed
- :10 — 20 · After leaving Favourites
- :11 — 21 · Favourites\' Auto
- :12 — 22 · A server from Favourites
- :13 — 23 · Send to TV from the options

### `design/cross-platform/flows/flow-S-steps-reduce-motion.js` — S Server selection

- :6 — 24 · Home, Reduce motion

### `design/cross-platform/flows/flow-S-steps-reconnecting.js` — S Server selection

- :6 — 25 · Home, the link lost

### `design/cross-platform/flows/flow-S-steps-comet-motion.js` — S Server selection

- :6 — 26 · Home, Power Comet in motion

### `design/cross-platform/flows/flow-S-steps-connect-stops.js` — S Server selection

- :6 — 27 · Connect while connecting

### `design/cross-platform/flows/flow-S-steps-edit-config.js` — S Server selection

- :5 — 28 · Edit an own server\'s config

### `design/cross-platform/flows/flow-S-steps-kill-switch.js` — S Server selection

- :5 — 29 · The kill switch holds traffic

### `design/cross-platform/flows/flow-S-steps-proxy.js` — S Server selection

- :6 — 30 · A proxy mode on every Home
- :7 — 31 · Connect refused in a proxy mode

### `design/cross-platform/flows/flow-S-steps-switch.js` — S Server selection

- :4 — 32 · Another server under a connection that stays up

### `design/cross-platform/flows/flow-S-steps-geo-files.js` — S Server selection

- :4 — 33 · Home, a provider\'s geo files are still coming

### `design/cross-platform/flows/flow-N-steps-1-12.js` — N Settings

- :6 — 1 · General
- :7 — 2 · Connection
- :8 — 3 · Routing, Standard
- :9 — 4 · Add rule, type
- :10 — 5 · Add rule, country
- :11 — 6 · Add rule, site
- :12 — 7 · Routing, Standard: DNS server
- :13 — 8 · About
- :14 — 9 · Routing, provider group
- :15 — 10 · Routing, text
- :16 — 11 · Split tunneling
- :17 — 12 · Routing, a group’s DNS

### `design/cross-platform/flows/flow-N-steps-13-43.js` — N Settings

- :6 — 13 · Phone settings
- :7 — 14 · Phone connection
- :8 — 15 · Phone: Routing, Standard
- :9 — 16 · Phone: Add rule, type
- :10 — 17 · Phone: Add rule, app
- :11 — 18 · Phone: Routing, Standard: DNS server
- :12 — 19 · Phone: Routing, Advanced
- :13 — 20 · Routing, Geo files
- :14 — 21 · Phone: Routing, Advanced, selection
- :15 — 22 · ⋮ of your own group
- :16 — 23 · Deleting a group
- :17 — 24 · New group
- :18 — 25 · What applies, desktop
- :19 — 26 · Phone: provider group
- :20 — 27 · Phone: a group’s DNS
- :21 — 28 · Phone: What applies
- :22 — 29 · An http profile waits
- :23 — 30 · Entries left out
- :24 — 31 · Phone: Download updates
- :25 — 32 · Phone: through your own proxy
- :26 — 33 · Phone: through a server
- :27 — 34 · Phone: choosing a server
- :28 — 35 · Phone: the provider’s server is gone
- :29 — 36 · Phone: your own server was deleted
- :30 — 37 · Download updates: own proxy
- :31 — 38 · Download updates: a server
- :32 — 39 · Download updates: choosing a server
- :33 — 40 · Phone: rules at rest
- :34 — 41 · Phone: Add rule, empty
- :35 — 42 · Phone: Add rule, filled
- :36 — 43 · Phone: Edit rule

### `design/cross-platform/flows/flow-N-steps-44-75.js` — N Settings

- :7 — 44 · Language
- :8 — 45 · TLS fingerprint
- :9 — 46 · Routing, outcome — a server
- :10 — 47 · Route to
- :11 — 48 · Route to, the provider’s servers
- :12 — 49 · Route to, a chain
- :13 — 50 · Phone: Add rule, server
- :14 — 51 · Phone: connection, Advanced
- :15 — 52 · Mode
- :16 — 53 · Phone: changing the look
- :17 — 54 · Split tunneling, a typed name
- :18 — 55 · Split tunneling, running
- :19 — 56 · Phone: Engine
- :20 — 57 · Ping address
- :21 — 58 · Ping address, a custom address
- :22 — 59 · Ping address, the address cannot be read
- :23 — 61 · Desktop: Add rule
- :24 — 62 · Desktop: Edit rule
- :25 — 63 · Routing, Applies to
- :26 — 64 · Routing, the provider group’s DNS
- :27 — 65 · Open-source licences
- :28 — 66 · A licence is open
- :29 — 67 · Open-source licences, scrolling
- :30 — 60 · Balancer strategy
- :31 — 68 · Connection mode, Proxy
- :32 — 69 · Connection mode, System proxy
- :33 — 70 · Turning Auth off
- :34 — 71 · Proxy panel
- :35 — 72 · Android: block without VPN
- :36 — 73 · Wi-Fi hotspot
- :37 — 74 · Wi-Fi hotspot unavailable
- :38 — 75 · About, the Telegram group

### `design/cross-platform/flows/flow-N-steps-76-77.js` — N Settings

- :5 — 76 · Kill switch on Windows
- :6 — 77 · Kill switch on Android, not connected

### `design/cross-platform/flows/flow-N-steps-78.js` — N Settings

- :5 — 78 · Launch at sign-in and the kill switch

### `design/cross-platform/flows/flow-N-steps-79.js` — N Settings

- :5 — 79 · Kill switch, the keep

### `design/cross-platform/flows/flow-N-steps-80-81.js` — N Settings

- :5 — 80 · A proxy mode under the kill switch
- :6 — 81 · The port in use

### `design/cross-platform/flows/flow-N-steps-82.js` — N Settings

- :5 — 82 · A rule waits for its geo file

### `design/cross-platform/flows/flow-N-steps-83.js` — N Settings

- :5 — 83 · The HWID

### `design/cross-platform/flows/flow-N-steps-84-86.js` — N Settings

- :4 — 84 · Export a group
- :5 — 85 · New group from a file
- :6 — 86 · Custom records in a group of your own

### `design/cross-platform/flows/flow-U.js` — U Notifications

- :6 — 1 · A provider’s announcement
- :7 — 2 · The longest announcement
- :8 — 3 · Empty
- :9 — 4 · Settings
- :10 — 5 · A toast read whole on desktop and TV
- :11 — 6 · History (B-0651)
- :12 — 7 · Edge cases
- :13 — 8 · The subscription could not be updated
- :14 — 9 · It arrived while the app is on screen
- :15 — 10 · Notification settings
- :16 — 11 · The Android system notification
- :17 — 12 · The centre on TV
- :18 — 13 · A long history (B-0651)
- :19 — 14 · Plain markup (B-0651)
- :20 — 15 · The full address before opening (B-0651)
- :21 — 16 · A warning before opening (B-0651)
- :22 — 17 · The Android shade with markup (B-0651)

### `design/cross-platform/flows/flow-I.js` — I Connection info

- :6 — 1 · Connection info
- :7 — 2 · Logs
- :8 — 3 · Logs · a record open
- :9 — 4 · Routing Inspector
- :10 — 5 · Routing Inspector · a Route open
- :11 — 6 · Share
- :12 — 7 · Share · names hidden
- :13 — 8 · Routing Inspector · filtered by outcome
- :14 — 9 · Proxy mode
- :15 — 10 · Routing Inspector · before the first recording
- :16 — 11 · Routing Inspector · a recording going
- :17 — 12 · Routing Inspector · the recording stopped
- :18 — 13 · Routing Inspector · a recording in the background
- :19 — 14 · Routing Inspector · the toolbar in Russian, a record open

### `design/cross-platform/flows/flow-D.js` — D Diagnostics for support

- :6 — 0 · Entry
- :7 — 1 · Provider
- :8 — 2 · Check addresses
- :9 — 3 · The run
- :10 — 4 · The result
- :11 — 5 · Receive from TV
- :12 — 6 · Arrived from the TV

### `design/cross-platform/flows/flow-T.js` — T Android TV

- :7 — 1 · Shell and focus
- :8 — 2 · Home
- :9 — 3 · Provider and server on Home
- :10 — 4 · Device link
- :11 — 5 · Settings, diagnostics and Info

### `design/cross-platform/flows/flow-B.js` — B Tablet

- :6 — 1 · When, and the grid
- :7 — 2 · Home by touch
- :8 — 3 · Settings, Info and containers
- :9 — 4 · Portrait and a small screen

### `design/cross-platform/flows/flow-H.js` — H Wi-Fi hotspot

- :6 — 1 · Running, devices on the network
- :7 — 2 · Running, nobody
- :8 — 3 · Running, VPN off
- :9 — 4 · Starting
- :10 — 5 · Did not start
- :11 — 6 · Unavailable
- :12 — 7 · Network: the panel
- :13 — 8 · Share Wi-Fi
- :14 — 9 · Under the kill switch

### `design/cross-platform/flows/flow-L.js` — L Home with Play

- :6 — 1 · Play in the bottom bar
- :7 — 2 · A narrow screen
- :8 — 3 · The state at the top of the page
- :9 — 4 · Servers on the page — phone
- :10 — 5 · Desktop Standard and the tablet in portrait
- :11 — 6 · Turning it on in Settings
- :12 — 7 · Search (q49)
- :13 — 8 · A tap while connecting, and the sign\'s morph

### `design/cross-platform/flows/flow-O.js` — O First run and permissions

- :6 — 1 · When, and how often
- :7 — 2 · Add servers
- :8 — 3 · A provider import link
- :9 — 4 · Home style
- :10 — 5 · Settings mode
- :11 — 6 · VPN disclosure
- :12 — 7 · Notifications rationale
- :13 — 8 · VPN consent refused or taken
- :14 — 9 · Battery usage
- :15 — 10 · Xiaomi
- :16 — 11 · Android TV
- :17 — 12 · Kill switch, the VPN consent
- :18 — 13 · Android TV, the first subscription
- :100 — 14 · Opening saved data

### `design/cross-platform/flows/flow-V.js` — V App updates

- :6 — 1 · The “new version” window
- :7 — 2 · A security fix
- :8 — 3 · The About row
- :9 — 4 · The switch
- :10 — 5 · Notes: edge cases
- :11 — 6 · TV
- :12 — 7 · A GitHub build updates itself

### `design/cross-platform/flows/flow-W.js` — W Window and tray

- :6 — 1 · Toggles in Settings
- :7 — 2 · Closing the window
- :8 — 3 · Icon
- :9 — 4 · Menu
- :10 — 5 · Quit
- :11 — 6 · The tunnel is gone, Kill switch off

### `design/cross-platform/flows/flow-R.js` — R The app's own traffic

- :6 — 1 · The row
- :7 — 2 · Choosing the path
- :8 — 3 · The path does not answer
- :9 — 4 · The row in focus

### `design/cross-platform/flows/flow-G.js` — G Autostart

- :6 — 1 · The switch
- :7 — 2 · What it needs
- :8 — 3 · The update window
- :9 — 4 · The setting found

### `design/cross-platform/flows/flow-Q.js` — Q Quick actions

- :6 — 1 · The tile
- :7 — 2 · The shortcut
- :8 — 3 · When the app opens

### `design/cross-platform/flows/flow-S-steps-no-servers.js` — S Server selection

- :5 — 34 · Home, a subscription with no servers

### `design/cross-platform/flows/flow-S-steps-causes.js` — S Server selection

- :5 — 35 · Home says why there is no VPN

### `design/cross-platform/flows/flow-S-steps-bypass-kill-switch.js` — S Server selection

- :5 — 36 · Update while the kill switch holds: one question

### `design/cross-platform/flows/flow-S-steps-refusal.js` — S Server selection

- :4 — 37 · The provider rejected the update

### `design/cross-platform/flows/flow-L-long-lists.js` — L Home with Play

- :30 — 9 · A long list
- :33 — 36 · Advanced: a long table
