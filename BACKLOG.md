# Backlog

The board. Each item is a file in `backlog/`; the `backlog` skill says how one is filed, taken and
closed. Only the coordinating session edits this. An item listed as «private» lives in the gitignored
`backlog/private/`.

## In progress

- B-0001 private

## Next

- [B-0004](backlog/B-0004-providers-by-last-use.md) `data` `app-ui` Order the providers in the picker by their last use — parked until K10's picker
- [B-0007](backlog/B-0007-deadline-and-usage-formats.md) `app-ui` Land the deadline, usage and ping formatting as pure, tested logic — the byte figure landed, the rest parked until its screens
- [B-0008](backlog/B-0008-split-tunnel-picker-moves-rules.md) `app-ui` `vpn` The split-tunnelling picker picks one value, where K18 manages a group's apps

## Later

- [B-0013](backlog/B-0013-plugin-single-tier-comma-join.md) `vpn` The plugin comma-joins a single routing tier, so a regexp may not hold a comma
- [B-0014](backlog/B-0014-release-workflow-proprietary-layout.md) `release` The release workflow still builds the proprietary app's layout
- [B-0015](backlog/B-0015-installer-service-path.md) `release` `platform` The installer takes the service binary from a folder that no longer exists
- [B-0016](backlog/B-0016-no-ci-workflow.md) `release` `repo` No CI workflow checks a change
- [B-0018](backlog/B-0018-first-token-sync-from-pages.md) `app-ui` The theme still carries Figma's light overlay, its container shadows and the yellow selection
- [B-0019](backlog/B-0019-type-role-scale.md) `app-ui` The app's type is the old header ramp, where the pages have one role scale
- [B-0020](backlog/B-0020-shell-setting-in-settings.md) `app-ui` `copy` The shell's depth is a setting in Settings, «Standard / Advanced»
- [B-0021](backlog/B-0021-engine-limits-on-the-row.md) `app-ui` `vpn` A rule the engine does not honour looks like any other rule
- [B-0022](backlog/B-0022-deep-link-listener.md) `data` `platform` `app-ui` A link opened from outside the app imports nothing
- [B-0023](backlog/B-0023-subscription-move.md) `data` `app-ui` A provider's `new-url` and `new-domain` are read and acted on by nothing
- [B-0024](backlog/B-0024-qr-scanner.md) `app-ui` `platform` There is no QR scanner, and `mobile_scanner` is a dependency nothing uses
- [B-0025](backlog/B-0025-contract-divergences.md) `data` `vpn` Where the app still diverges from the published contract
- [B-0026](backlog/B-0026-dead-rule-group-columns.md) `data` Two rule-group columns nobody writes, and one the contract needs — waiting on the person's choice
- [B-0027](backlog/B-0027-geo-card-default.md) `app-ui` `design` The geo card shows the built-in address as though a provider set it — waiting on the design
- [B-0028](backlog/B-0028-nested-yaml.md) `data` Deliberately nested YAML parses superlinearly
- [B-0029](backlog/B-0029-autorouting-withdrawal.md) `data` A withdrawal published at an autorouting address does nothing
- [B-0030](backlog/B-0030-proxy-mode.md) `vpn` `app-ui` Proxy mode is not a feature — waiting on the person's word
- [B-0031](backlog/B-0031-mcp-server.md) `app-ui` `vpn` An MCP server in the app, after v1
- [B-0032](backlog/B-0032-mimic-to-app.md) `platform` `design` Changing the app's name and icon on the device needs artwork the design has not drawn — waiting on the person's choice
- [B-0033](backlog/B-0033-free-resize.md) `app-ui` `design` What a free resize of the desktop window does is undecided — waiting on the person's choice
- [B-0034](backlog/B-0034-window-opens-simple.md) `platform` The desktop window opens at the simple frame and grows when the setting arrives
- [B-0035](backlog/B-0035-header-square-corners.md) `platform` The desktop header's top corners are square where the design rounds them
- [B-0037](backlog/B-0037-shortcut-with-a-home-path.md) `platform` `repo` A tracked Windows shortcut names a developer's home directory
- [B-0038](backlog/B-0038-happ-docs-licence.md) `data` `release` Happ's own documentation is tracked here without a known licence — waiting on the person's choice
- [B-0039](backlog/B-0039-untracked-clutter.md) `repo` Untracked folders in the checkout that nothing ignores
- [B-0041](backlog/B-0041-routing-profile-import-export.md) `app-ui` `data` Import and export of a routing profile is undecided — waiting on the person's choice
- [B-0042](backlog/B-0042-tray-autostart-update-check.md) `platform` `release` The tray, autostart and the update check are not built
- B-0043 private
- B-0044 private
- B-0045 private
- B-0046 private
- B-0048 private
- B-0065 private
- B-0066 private
- [B-0049](backlog/B-0049-failed-first-fetch.md) `app-ui` `design` A subscription whose first fetch fails is still shown as added — waiting on the person's choice
- [B-0050](backlog/B-0050-group-folding-persistence.md) `app-ui` Whether a folded group in the advanced servers table stays folded after a restart — waiting on the person's choice
- [B-0051](backlog/B-0051-copy-behind-the-pages.md) `copy` `app-ui` The app's strings say what the pages said before their copy rounds
- [B-0052](backlog/B-0052-connected-mascot-light-themes.md) `app-ui` The connected mascot is drawn in `fg` in the light themes too
- [B-0053](backlog/B-0053-geo-file-precedence-providers-first.md) `vpn` `data` Which geo file wins when the user puts the provider's rules first — waiting on the person's choice
- [B-0054](backlog/B-0054-toast-kinds-and-copy-feedback.md) `app-ui` `copy` A copy is confirmed by a toast, and the toast kinds are info, warning and danger
- [B-0055](backlog/B-0055-ink-test-covers-only-roles.md) `app-ui` The ink test measures only the glyphs a role names
- [B-0056](backlog/B-0056-even-odd-fill-rule.md) `app-ui` Some icon vectors fill by the even-odd rule
- [B-0057](backlog/B-0057-ping-and-protocol-badges-vs-k8.md) `app-ui` The ping and protocol badges draw colours K8 does not
- [B-0058](backlog/B-0058-about-page-core-versions.md) `app-ui` `vpn` The About page shows no versions of the core and its engines
- [B-0059](backlog/B-0059-engine-control.md) `app-ui` `vpn` `data` There is no engine control, and pinning one has two traps waiting
- [B-0060](backlog/B-0060-rail-expands-with-labels.md) `app-ui` The rail still expands to 140 with labels, where the design's rail is 76 icons with tooltips
- [B-0061](backlog/B-0061-home-screen-test-builds-the-database-twice.md) `app-ui` Home screen tests build the database class more than once
- [B-0062](backlog/B-0062-window-manager-windows-11-check.md) `platform` The window's size depends on a window_manager check that is named backwards
- [B-0063](backlog/B-0063-connection-info-screen.md) `app-ui` `vpn` `copy` The Info destination draws the old panel, where the pages draw logs and the Routing Inspector
- [B-0064](backlog/B-0064-support-diagnostics.md) `vpn` `data` `app-ui` A user cannot hand a provider's support anything to go on

## Done

- [B-0040](backlog/B-0040-connection-info-design.md) `design` `app-ui` Connection info has no frames on the pages yet — flow I on the pages
- [B-0047](backlog/B-0047-land-the-uncommitted-work.md) every domain: Land the uncommitted work, in the order its analysis gave — 001f838
- [B-0012](backlog/B-0012-old-figma-ui-as-reference.md) `app-ui` `design` Keep the UI built against the old Figma file as a reference, out of the tree — `wip/old-figma-ui`
- [B-0011](backlog/B-0011-style-guide-rules.md) `repo` Land the style guide's new rules, corrected — 1e9e581
- [B-0002](backlog/B-0002-format-churn.md) `repo` Files written under the old formatter are rewritten by the current one — 8e0ed41
- [B-0003](backlog/B-0003-schema-v8-v9.md) `data` Land schema v8 and v9, with every step naming itself and every added column guarded — 7594981
- [B-0005](backlog/B-0005-engine-and-core-versions.md) `vpn` `data` Land the engine choice and the core versions in the data layer — 37b930a, 805bfe1
- [B-0006](backlog/B-0006-clash-document-pasted.md) `data` `platform` Read a Clash document that is pasted or picked, not only one a subscription answers — 3e1672b, 0611b41
- [B-0009](backlog/B-0009-shell-model-and-harness.md) `app-ui` `platform` Land the shell model, the window sizing and the three-shell golden harness — cc80f33 to 36d2ed2
- [B-0010](backlog/B-0010-token-deltas.md) `app-ui` Land the token changes that survive the redesign, and drop the ones it reversed — 92ee92f, 910c64b
- [B-0036](backlog/B-0036-width-named-golden-matrix.md) `app-ui` Some goldens are still drawn at the old width breakpoints — with B-0009
- [B-0017](backlog/B-0017-missing-glyphs.md) `app-ui` `design` Draw the missing glyphs — 5128d9a
