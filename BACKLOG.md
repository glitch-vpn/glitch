# Backlog

The board. Each item is a file in `backlog/`; the `backlog` skill says how one is filed, taken and
closed. Only the coordinating session edits this. An item listed as «private» lives in the gitignored
`backlog/private/`.

## In progress


## Next

- [B-0067](backlog/B-0067-m1-every-subscription-profile-link-behaves.md) `data` `vpn` M1: Every subscription, profile and link behaves as the published pages say
  - [B-0025](backlog/B-0025-contract-divergences.md) `data` `vpn` Where the app still diverges from the published contract
  - B-0001 private
  - [B-0181](backlog/B-0181-routing-md-gains-named-outcomes-chains.md) `data` `routing.md` names a server or group as a rule's outcome, and a chain
- [B-0068](backlog/B-0068-m2-core-reports-accepts-everything-v1.md) `vpn` M2: The core reports and accepts everything the v1 screens draw
  - B-0065 private
  - B-0066 private
  - [B-0269](backlog/B-0269-ping-ignores-pinned-engine.md) `vpn` `data` A ping ignores a pinned engine
  - [B-0271](backlog/B-0271-trojan-transport-dropped-on-mihomo.md) `vpn` A Trojan link's h2 transport or HTTP header is dropped when it runs on mihomo
  - [B-0274](backlog/B-0274-mihomo-log-level-race.md) `vpn` mihomo's log level races its own logging under the race detector
  - [B-0276](backlog/B-0276-eventfd-leak-per-connect.md) `vpn` Each xray or mihomo connect leaves one eventfd open
  - [B-0290](backlog/B-0290-awg-session-stopped-carrying-tcp.md) `vpn` An awg session once stopped carrying TCP while the app showed it connected
  - B-0297 private
  - B-0197 private
  - [B-0177](backlog/B-0177-core-routes-named-outcomes-chains.md) `vpn` The core routes a rule to a named server or group, and chains servers
  - [B-0179](backlog/B-0179-core-blocks-traffic-outside-tunnel-windows.md) `vpn` `platform` The core blocks traffic outside the tunnel on Windows
  - [B-0216](backlog/B-0216-process-proxy-precedence.md) `vpn` A per-app «proxy» rule sits at a different place in the rule order on each engine
  - [B-0217](backlog/B-0217-xray-liveness-follows-tiers.md) `vpn` xray's liveness probe follows the routing tiers
  - [B-0226](backlog/B-0226-log-pipeline-edges.md) `vpn` The core's log pipeline has a few edges left after its rework
  - [B-0228](backlog/B-0228-mihomo-tun-no-aaaa.md) `vpn` mihomo's TUN never answers AAAA
  - [B-0229](backlog/B-0229-plugin-android-small-edges.md) `vpn` `platform` The plugin's Android service has small edges
  - [B-0293](backlog/B-0293-core-legacy-ss-ipv6-misread.md) `vpn` The core misreads a legacy base64 ss link to an IPv6 server
- [B-0069](backlog/B-0069-m3-every-component-screens-share-looks.md) `app-ui` `copy` `design` M3: Every component the screens share looks as the UI-kit draws it
  - [B-0051](backlog/B-0051-copy-behind-the-pages.md) `copy` `app-ui` The app's strings say what the pages said before their copy rounds
  - [B-0109](backlog/B-0109-pages-draw-providers-announcement-apps-inbox.md) `design` The pages draw a provider's announcement in the app's inbox, and its switch in Settings
  - [B-0195](backlog/B-0195-protocols-told-apart-without-colour-each.md) `design` Protocols are told apart without a colour each
  - [B-0292](backlog/B-0292-pages-disagree-with-themselves.md) `design` The pages disagree with themselves in a few places
  - [B-0300](backlog/B-0300-focus-rings-the-design-lacks.md) `design` `app-ui` Two focus rings the design has not drawn
- [B-0070](backlog/B-0070-m4-user-adds-subscription-or-config.md) `app-ui` `copy` `data` `platform` M4: A user adds a subscription or a config the way flow A draws it
  - B-0279 private
  - [B-0301](backlog/B-0301-move-over-http-with-warning.md) `data` `app-ui` `copy` `design` A move that arrived over http is offered with a warning
- [B-0071](backlog/B-0071-m5-user-picks-provider-server-way.md) `app-ui` `copy` `data` `vpn` M5: A user picks a provider and a server the way flow S draws it
  - [B-0115](backlog/B-0115-copy-for-flow-s.md) `copy` Copy for flow S
  - [B-0255](backlog/B-0255-auto-pool-left-out-links-silent.md) `app-ui` `copy` Auto across all providers leaves out the links its engine cannot carry without saying so
  - [B-0057](backlog/B-0057-ping-and-protocol-badges-vs-k8.md) `app-ui` The ping and protocol badges draw colours K8 does not
- [B-0072](backlog/B-0072-m6-settings-both-depths-way-flow.md) `app-ui` `copy` `vpn` `data` `design` `platform` M6: Settings, in both depths, the way flow N draws them
  - [B-0121](backlog/B-0121-copy-for-flow-n.md) `copy` Copy for flow N
  - [B-0122](backlog/B-0122-settings-has-tabs-columns-each-shell.md) `app-ui` Settings has its tabs and columns on each shell, and a settings home on the phone
  - [B-0020](backlog/B-0020-shell-setting-in-settings.md) `app-ui` `copy` The shell's depth is a setting in Settings, «Standard / Advanced»
  - [B-0059](backlog/B-0059-engine-control.md) `app-ui` `vpn` `data` There is no engine control, and pinning one has two traps waiting
  - [B-0032](backlog/B-0032-mimic-to-app.md) `platform` `design` Changing the app's name and icon on the device needs artwork the design has not drawn — waiting on the person's choice
  - [B-0123](backlog/B-0123-connection-settings-hwid-ipv6-udp.md) `app-ui` Connection settings: HWID, IPv6, UDP
  - [B-0124](backlog/B-0124-standard-routing.md) `app-ui` `vpn` Standard routing
  - [B-0125](backlog/B-0125-add-rule-wizard.md) `app-ui` The Add rule wizard
  - [B-0126](backlog/B-0126-advanced-routing-ordered-groups-rules-table.md) `app-ui` `vpn` Advanced routing: ordered groups and the rules table
  - [B-0041](backlog/B-0041-routing-profile-import-export.md) `app-ui` `data` Import and export of a routing profile is undecided — waiting on the person's choice
  - [B-0127](backlog/B-0127-routing-change-offers-reconnect-removal-offers.md) `app-ui` `copy` A routing change offers Reconnect, and a removal offers Undo
  - [B-0021](backlog/B-0021-engine-limits-on-the-row.md) `app-ui` `vpn` A rule the engine does not honour looks like any other rule
  - [B-0027](backlog/B-0027-geo-card-default.md) `app-ui` `design` The geo card shows the built-in address as though a provider set it — waiting on the design
  - [B-0008](backlog/B-0008-split-tunnel-picker-moves-rules.md) `app-ui` `vpn` The split-tunnelling picker picks one value, where K18 manages a group's apps
  - [B-0128](backlog/B-0128-standard-dns.md) `app-ui` `data` Standard DNS
  - [B-0129](backlog/B-0129-advanced-dns.md) `app-ui` Advanced DNS
  - [B-0058](backlog/B-0058-about-page-core-versions.md) `app-ui` `vpn` The About page shows no versions of the core and its engines
  - [B-0130](backlog/B-0130-phones-routing-dns-screens-both-depths.md) `app-ui` The phone's Routing and DNS screens, in both depths
  - [B-0132](backlog/B-0132-pages-draw-tls-fingerprint-select-advanced.md) `design` The pages draw a TLS fingerprint select in Advanced › Connection
  - [B-0133](backlog/B-0133-user-chooses-tls-fingerprint.md) `app-ui` `vpn` `data` A user chooses the TLS fingerprint
  - [B-0134](backlog/B-0134-notification-centre-shows-providers-announcement-switch.md) `app-ui` `copy` The notification centre shows a provider's announcement, with a switch per provider
  - [B-0182](backlog/B-0182-pages-draw-named-outcome-advanced-rule-row.md) `design` The pages draw a named outcome and a chain in advanced routing
  - [B-0183](backlog/B-0183-advanced-rule-routes-named-server-group.md) `app-ui` `vpn` `data` An advanced rule routes to a named server or group, or through a chain
  - [B-0262](backlog/B-0262-dns-card-hides-linked-group-dns.md) `app-ui` `design` `copy` The DNS card does not show when a linked group's resolvers or domain strategy are in force
  - [B-0280](backlog/B-0280-panel-body-cannot-hold-lazy-list.md) `app-ui` A sheet's or drawer's body cannot hold a lazy list, so a long one scrolls inside a scroll
  - [B-0298](backlog/B-0298-home-idle-raster-near-budget.md) `app-ui` `platform` The home's idle raster takes most of a frame on the phone
  - [B-0299](backlog/B-0299-settings-tab-past-lazy-edge.md) `app-ui` Tab cannot reach the settings below the list's build edge
- [B-0073](backlog/B-0073-m7-connection-info-logs-routing-inspector.md) `app-ui` `copy` `vpn` M7: Connection info, logs and the Routing Inspector, the way flow I draws them
  - [B-0135](backlog/B-0135-copy-for-flow-i.md) `copy` Copy for flow I
  - [B-0063](backlog/B-0063-connection-info-screen.md) `app-ui` `vpn` `copy` The Info destination draws the old panel, where the pages draw logs and the Routing Inspector
  - [B-0136](backlog/B-0136-logs.md) `app-ui` `vpn` Logs
  - [B-0137](backlog/B-0137-routing-inspector.md) `app-ui` `vpn` The Routing Inspector
  - [B-0138](backlog/B-0138-record-details.md) `app-ui` Record details
  - [B-0139](backlog/B-0139-phones-info-screen-pushed-screens.md) `app-ui` The phone's Info screen and its pushed screens
  - [B-0140](backlog/B-0140-what-share-copy-json-hand-over.md) `vpn` `app-ui` What Share and Copy JSON hand over is redacted by construction
- [B-0074](backlog/B-0074-m8-user-hands-providers-support-report.md) `app-ui` `copy` `vpn` `data` `platform` M8: A user hands a provider's support a report, the way flow D draws it
  - [B-0141](backlog/B-0141-copy-for-flow-d.md) `copy` Copy for flow D
  - [B-0064](backlog/B-0064-support-diagnostics.md) `vpn` `data` `app-ui` A user cannot hand a provider's support anything to go on
  - [B-0142](backlog/B-0142-diagnostics-check-addresses-users-change.md) `data` Diagnostics' check addresses are the user's to change
  - [B-0143](backlog/B-0143-diagnostics-report.md) `vpn` `data` The diagnostics report
  - [B-0144](backlog/B-0144-support-row-provider-step.md) `app-ui` The Support row and the provider step
  - [B-0145](backlog/B-0145-diagnostics-run-step.md) `app-ui` The diagnostics run step
  - [B-0146](backlog/B-0146-diagnostics-result.md) `app-ui` `platform` The diagnostics result
- [B-0075](backlog/B-0075-m9-app-lives-machine-tray-start.md) `platform` `app-ui` `copy` `release` M9: The app lives on its machine: tray, start at sign-in, permissions, links from outside
  - [B-0147](backlog/B-0147-what-closing-window-does-trays-menu.md) `platform` `design` What closing the window does, and the tray's menu
  - [B-0042](backlog/B-0042-tray-autostart-update-check.md) `platform` `release` The tray, autostart and the update check are not built
  - [B-0148](backlog/B-0148-app-starts-at-sign.md) `platform` The app starts at sign-in
  - [B-0149](backlog/B-0149-about-checks-for-updates-tap.md) `platform` `release` About checks for updates on a tap
  - [B-0151](backlog/B-0151-androids-permission-consent-battery-paths.md) `platform` `app-ui` `copy` Android's permission, consent and battery paths
  - [B-0152](backlog/B-0152-always-block-connections-without-vpn-work.md) `platform` Always-on and «Block connections without VPN» work on Android
  - [B-0153](backlog/B-0153-notification-speaks-users-language.md) `platform` `copy` The notification speaks the user's language
  - [B-0154](backlog/B-0154-elevation-machine-without-service.md) `platform` Elevation on a machine without the service
  - [B-0034](backlog/B-0034-window-opens-simple.md) `platform` The desktop window opens at the simple frame and grows when the setting arrives
  - [B-0035](backlog/B-0035-header-square-corners.md) `platform` The desktop header's top corners are square where the design rounds them
  - [B-0062](backlog/B-0062-window-manager-windows-11-check.md) `platform` The window's size depends on a window_manager check that is named backwards
  - [B-0186](backlog/B-0186-pages-draw-kill-switch-setting.md) `design` The pages draw the kill switch setting in Settings › Connection
  - [B-0187](backlog/B-0187-app-turns-on-kill-switch-windows.md) `platform` `app-ui` `vpn` `copy` The user turns on the kill switch on Windows
- [B-0076](backlog/B-0076-m10-build-anyone-can-install-from.md) `release` `repo` `platform` `app-ui` M10: A build anyone can install, from a tag, with its sources and licences
  - [B-0016](backlog/B-0016-no-ci-workflow.md) `release` `repo` No CI workflow checks a change
  - [B-0014](backlog/B-0014-release-workflow-proprietary-layout.md) `release` The release workflow still builds the proprietary app's layout
  - [B-0015](backlog/B-0015-installer-service-path.md) `release` `platform` The installer takes the service binary from a folder that no longer exists
  - [B-0155](backlog/B-0155-android-builds-signed-for-play.md) `release` Android builds are signed for Play
  - [B-0156](backlog/B-0156-play-listing.md) `release` `copy` The Play listing
  - [B-0157](backlog/B-0157-release-carries-sources-combined-work.md) `release` A release carries the sources of its combined work
  - [B-0158](backlog/B-0158-app-shows-open-source-licences.md) `release` `app-ui` The app shows its open-source licences
  - [B-0159](backlog/B-0159-every-dependencys-licence-checked-none-phones.md) `release` Every dependency's licence is checked, and none phones home
  - [B-0037](backlog/B-0037-shortcut-with-a-home-path.md) `platform` `repo` A tracked Windows shortcut names a developer's home directory
  - [B-0038](backlog/B-0038-happ-docs-licence.md) `data` `release` Happ's own documentation is tracked here without a known licence — waiting on the person's choice
  - [B-0039](backlog/B-0039-untracked-clutter.md) `repo` Untracked folders in the checkout that nothing ignores
  - [B-0160](backlog/B-0160-cut-v1-0-0.md) `release` Cut v1.0.0
  - [B-0161](backlog/B-0161-core-change-reaches-users-known-path.md) `release` `vpn` A core change reaches users on a known path
  - [B-0162](backlog/B-0162-remnawaves-subscription-page-knows-glitch.md) `release` Remnawave's subscription page knows Glitch
- [B-0077](backlog/B-0077-m11-v1-walked-user-walks.md) `repo` `vpn` `platform` `data` `copy` M11: v1 is walked as a user walks it
  - [B-0163](backlog/B-0163-agent-flows-for-s-n-i.md) `repo` Agent flows for A, S, N, I and D
  - [B-0164](backlog/B-0164-nothing-leaks-nothing-detects-tunnel.md) `vpn` `platform` Nothing leaks and nothing detects the tunnel
  - [B-0165](backlog/B-0165-real-providers-subscription-remnawave-included.md) `data` A real provider's subscription, Remnawave included
  - [B-0166](backlog/B-0166-install-update-remove-tray-autostart-windows.md) `platform` `release` Install, update, remove, tray and autostart on Windows
  - [B-0167](backlog/B-0167-every-locale-fits-phone-works-under.md) `copy` `app-ui` Every locale fits, and the phone works under a finger
  - [B-0168](backlog/B-0168-whole-v1-security-review-against-threat.md) `vpn` `data` A whole-v1 security review against the threat model
  - [B-0169](backlog/B-0169-app-holds-up-at-scale.md) `data` `app-ui` The app holds up at scale
  - [B-0170](backlog/B-0170-release-cut-fork-no-secrets.md) `release` A release cut on a fork with no secrets
  - [B-0188](backlog/B-0188-windows-kill-switch-vm-test-plan.md) `platform` `vpn` The Windows kill switch is walked on a VM

## Later

- [B-0277](backlog/B-0277-servers-table-test-hangs-after-failure.md) `app-ui` A failing servers table test leaves a timer that hangs the next one — not reproduced
- [B-0246](backlog/B-0246-xray-native-tun-instead-of-bridge.md) `vpn` xray's own TUN inbound could replace the tun2socks bridge for xray
- [B-0240](backlog/B-0240-connect-nothing-selected-silent.md) `app-ui` Connect with nothing selected does nothing and says nothing
- [B-0241](backlog/B-0241-keyboard-under-floating-bar.md) `app-ui` With the keyboard open, the phone's floating bar covers the rule value field
- [B-0238](backlog/B-0238-settings-overline-not-capitals.md) `app-ui` Settings section titles are drawn in the overline style without its capitals
- [B-0171](backlog/B-0171-sign-windows-build-once-there-first.md) `release` Sign the Windows build once there are first customers
- [B-0078](backlog/B-0078-after-v1-what-waits-until-v1.md) `vpn` `data` `app-ui` `platform` After v1: what waits until v1 ships
  - [B-0030](backlog/B-0030-proxy-mode.md) `vpn` `app-ui` Proxy mode is not a feature — waiting on the person's word
  - [B-0031](backlog/B-0031-mcp-server.md) `app-ui` `vpn` An MCP server in the app, after v1
  - B-0048 private
  - [B-0172](backlog/B-0172-routing-inspector-shows-matched-rule-xray.md) `vpn` The Routing Inspector shows the matched rule on xray
  - [B-0178](backlog/B-0178-xray-json-subscriptions-mihomos-groups-rules.md) `data` `vpn` xray-JSON subscriptions, and mihomo's groups and rules — not planned
  - [B-0180](backlog/B-0180-ios-client.md) `vpn` `platform` An iOS client — undecided
  - [B-0189](backlog/B-0189-macos-client.md) `vpn` `platform` A macOS client
  - [B-0190](backlog/B-0190-linux-desktop-client.md) `vpn` `platform` `release` A Linux desktop client

## Done

- [B-0284](backlog/B-0284-masks-disagree-and-unlabelled-menus.md) `app-ui` The details and the confirmation mask an address differently, and the ⋮ menus have no label — a572e8d5..8a2b30b9
- [B-0288](backlog/B-0288-keyboard-focus-gaps.md) `app-ui` Several controls show no focus ring when reached by the keyboard
- [B-0023](backlog/B-0023-subscription-move.md) `data` `app-ui` A provider's `new-url` and `new-domain` are read and acted on by nothing — b9f4a8d3..bd1d8920
- [B-0296](backlog/B-0296-links-the-core-refuses-still-saved.md) `data` Some links the core refuses are still saved
- [B-0282](backlog/B-0282-local-address-warning-says-http.md) `app-ui` `copy` A subscription at a local https address is warned about as an «insecure http link»
- [B-0294](backlog/B-0294-untrusted-names-keep-invisible-characters.md) `app-ui` `data` A server's name and a link's host keep invisible and control characters on screen
- [B-0283](backlog/B-0283-russian-zero-servers.md) `copy` Russian says «0 сервера» for an empty group, and a provider's name is not declined — 44e84ba9
- B-0281 private
- [B-0286](backlog/B-0286-ui-micro-stutter.md) `app-ui` `platform` The interface stutters slightly; profile it and find why — 28227c7b
- [B-0295](backlog/B-0295-add-sheet-field-focused-on-open.md) `app-ui` A text field draws its focus ring without the keyboard — c7b8df3d..f308934d
- [B-0043](backlog/B-0043-autorouting-correlation.md) `data` `vpn` A provider can name an address that ties the tunnel to the user's real IP — 4f582722
- B-0045 private
- [B-0210](backlog/B-0210-hosts-the-core-spells-differently.md) `data` `vpn` A non-ASCII host or an ss link over IPv6 never matches the host the core reports — c8f3cd55..fbfc3843
- [B-0291](backlog/B-0291-phone-empty-status-line-reserves-room.md) `app-ui` On the phone an empty subscription status still holds room under the button — 998a1adb
- [B-0285](backlog/B-0285-scanner-camera-preview-black.md) `app-ui` `platform` The QR scanner opens but its camera view stays black — ef72aa61
- [B-0287](backlog/B-0287-focus-ring-shows-without-keyboard.md) `app-ui` The focus ring shows on a click or a tap, not only after keyboard navigation — 77037534
- [B-0289](backlog/B-0289-phone-select-button-bottom-anchored.md) `design` `app-ui` On the phone the select-server button is anchored from the top, where Figma anchors it to the bottom — 7c7eb04d, 62f024e8
- [B-0278](backlog/B-0278-link-from-outside-with-several-servers.md) `design` `app-ui` `copy` A link from outside that carries several servers is refused
- [B-0275](backlog/B-0275-shared-link-keeps-old-name.md) `data` A renamed server is shared under its old name — 019f8f5, ae97e91
- [B-0273](backlog/B-0273-xray-leaks-connections-across-sessions.md) `vpn` xray leaves dialed connections behind across sessions — 447b9df, 2a467de
