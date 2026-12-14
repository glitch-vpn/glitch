# B-0187: The user turns on the kill switch on Windows

Domain: platform, app-ui, vpn, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0188, B-0697, B-0701, B-0712
Milestone: B-0075 (M11)
Depends on: B-0179, B-0186, B-0123
Size: M

## What happens

Nothing in the app turns a kill switch on.

## What should happen

The row B-0186 draws, stored and passed to the core on connect; the state it draws while traffic is
held. Walked live, since goldens cannot see it.

## Decision, 2026-12-10 (the person)
In a portable build — the app run with no service installed — the kill switch row is hidden.
Weighed: right; the switch needs the service — the core refuses it without one — and every escape from it (the
Start-menu item, the uninstaller's repair) comes with the installer, so a portable copy could neither hold the block
nor undo it, and a disabled row would promise what the build cannot do. Where the service is installed but not
running, the row stays, disabled, with «The VPN service isn't running» (K15), since starting the service brings the
switch back. What it changes: the app tells «no service installed» from «installed but not running» (the service
manager knows both), and K15's rules say the row is absent in a portable build.

The walk runs in the Windows virtual machine of B-0697, never on the host.

## For the build, from the core's review (2026-12-09)
The core's kill switch (B-0179, on the core's `main` once reviewed, not tagged) needs from the app's side:
- The installer, in both the create and the update branch of `InstallAndStartService` (`installer/inno/glitch_vpn.iss`),
  before starting the service: `sc sidtype GlitchVpnCore unrestricted` and `sc config GlitchVpnCore start= auto
  depend= BFE` — the service's own SID is its hard permit, and it is in the token only after a start with that type.
- The uninstaller runs the service binary's `repair` verb before deleting the service, or the persistent and boot-time
  filters keep the PC offline with no service to remove them.
- The Start-menu item «Turn off Glitch kill switch» runs `repair` as administrator (q121; its wording, q168).
- The app draws the switch from event 601's `on`, never from the request it sent, and words the core's «the service
  needs a restart» refusal.
- The walk runs in B-0697's virtual machine, with a reboot and an uninstall, and measures whether traffic forwarded
  by the host (WSL2, Hyper-V, Docker NAT) escapes the block, which the connect and accept layers do not see.

## Decided by the person, 2026-12-10 (q181, q182)
- q181: the core's two refusals of a turn-on show as a warning toast (F8), with the switch left off:
  `settings.killSwitch.needsRestart` «The VPN service needs a restart» / «Службе VPN нужен перезапуск» and
  `settings.killSwitch.serviceNotAutomatic` «The VPN service doesn't start automatically» / «Служба VPN не запускается
  автоматически»; no action, no «restart Windows».
  Weighed: right; both come only from a service someone changed by hand, since the installer sets the SID type and the
  automatic start before the first start, and a state line in the style of «The VPN service isn't running» says it
  without promising a fix the app cannot make unelevated. What it changes: the strings in six locales; two toasts.
- q182: the core, the sing-tun fork and the plugin are released only after this card's walk on a local build of the
  app; B-0151 waits for that release too.
  Weighed: right; the walk in the machine drove the service with a probe, not through the plugin's `setTrafficBlock`,
  event 601 and the app's screens, which only this card's walk exercises, and one release instead of two keeps the
  pins in step. What it changes: this card builds against the plugin's unreleased `traffic-block` branch through a
  local override, its CI and B-0151's stay red until the release, and one batch tags the fork, the core and the plugin
  and raises the app's pin in both pull requests.

## Card
Goal: On Windows the user turns the kill switch on in Settings › Connection, keeps it within 15 s, and the app shows
what the service holds everywhere it matters; the installer sets the service up for it and the uninstaller and the
Start menu undo it.
Out of scope: the core's switch (B-0179); a remote-session warning (B-0701 covers it with the keep); the Wi-Fi sign-in
(B-0698); WSL's mirrored networking and routes a network pushes (the core's documented limits).
Domains: release (the Inno installer: `sc sidtype GlitchVpnCore unrestricted`, `start= auto`, `depend= BFE` in both the
create and the update branch, before the start; `repair` before the uninstaller deletes the service; the Start-menu
item «Turn off Glitch kill switch» running `repair` elevated, worded as q168 decided); app-ui (the row NS24/K15, hidden
in a portable build and disabled with its reason while the installed service is not running; the dialog NS25 → NS28
with the keep; the revert toast NS29/NP42, also once at the next open; Home's line SS36, the tray's SM54/K49; the
launch-at-sign-in coupling NS26/NP40; SS38's toast; HS8's locked block switch; F8's toast time counted only while the
window is in front); vpn (the plugin's `setTrafficBlock`, the 601 event as the only source of the switch's state, every
result code worded).
Contract: the plugin's `setTrafficBlock({on, localNetworks, keepWithinSeconds, keepTrial})`, `TrafficBlockEvent` (601)
and `trafficBlockSupported()` (plugin branch `traffic-block`, unreleased; built through a `pubspec_overrides.yaml`) over
the core's `SetTrafficBlock` and event 601 (B-0179). One mechanism: the switch's state comes from 601 alone.
Design: K15 (NS24–NS29, NP39–NP42), SS36, SS38, SM54, SP28, K49, HS8 (K37), F8's rule; the pages win where they
disagree.
Copy: `settings.killSwitch.*`, `home.killSwitchHolds`, `hotspot.blockLockedByKillSwitch` exist; the core's refusals
«the service needs a restart» (5) and «the service does not start automatically» (6) need words.
Flows: the kill switch's walk in B-0697's machine (B-0188), with a reboot, an update over and an uninstall.
Done when: the installer and the app build; the tests the areas name pass; the walk in the machine shows each frame's
state and every refusal; CI green with the plugin and the core released and pinned.
Base: oss at 35bdeaea9

## Done

The pull request after #19 (B-0151), on `main` once it merges. Part 1 (the installer) and part 2 (the row, the dialog
and the keep) came from the 10 Dec 2026 session; part 3 (Home's and the tray's line, the app's own traffic held, the
launch-at-sign-in toast, the hotspot's held switch, a toast's time in front, every desktop toast under the header) and
the uninstaller's end of a running app were built on 14 Dec 2026. Walked in the walk machine (B-0697) on a profile
build of the released core (v0.2.45, with the sing-tun fork's v0.4.30-glitch.1) and plugin (v0.2.49): the install,
every state of the row, both refusals, a session through a real server, a restart with the switch on, an update over,
the Start-menu way out, an uninstall with the app open and in the tray, a copy with no service. Not walked: the
hotspot's held switch (the machine has no Wi-Fi adapter). Filed along the way: B-0712 to B-0717.

## Cost

14 Dec 2026, part 3 and after, by role (Cursor reports no token counts):
- builders: Codex (`gpt-6.2-sol`, xhigh) part A, one round and most of a second before its five-hour window ran out;
  Grok 4.7 high in Cursor: part B (three rounds), part A's third round, the lifecycle tests, the style findings, the
  walk's two defects, the last review's findings, the uninstaller — about ten runs of 10–40 minutes each.
- reviewers: Gemini 4 Neon High in agy, five reviews (part A twice, part B's second round, the late rounds); GPT in
  Codex, part B's first review; Claude Opus in agy stopped at its five-hour limit after about 100 steps. Blocking
  findings: part A 2 then 1, part B 2 then 1, none after.
- style-reviewer (Claude Code): 151k tokens, 18 calls, 2.5 minutes; 8 should-fix, no blocking.
- qa (Claude Code, Opus, medium): part 1 234k tokens, 143 calls, 24 minutes; part 2 190k, 104 calls, 19 minutes;
  the uninstall again 141k, 61 calls, 11 minutes.
