# B-0159: Every dependency's licence is checked, and none phones home

Domain: release
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: B-0024, B-0140, B-0146
Size: S

## What happens

The audit CLAUDE.md asks for has not been run over the whole tree.

## What should happen

Every entry of `pubspec.lock` and the plugin's native libraries checked for its licence and for traffic
of its own.

## Notes, 2026-11-16 (B-0158)

The app's licences list carries the core, its engines, Wintun, the fonts, the icons and the Flutter
packages, but not the engines' transitive Go modules, whose MIT and BSD notices must travel with copies.
The core's release generates one notices file for them (for instance with `go-licenses`), and the app
registers it as one more entry; checked here with the rest of the audit.

## Card
Goal: Every module and package a release links is named with its licence text in About › Open-source
licences, and none of them starts traffic of its own.
Out of scope: the release's sources and checksums (B-0157); a licence decision for the person (a finding
goes to them as a question, not into code).
Domains: vpn (the core's notices of its Go modules, carried by the plugin), app-ui (the licences list
registers them), release (the audit's record).
Contract: one generated text file of the core's Go module notices, at the core's tag, carried by the
plugin as a package asset; the app reads it as one entry.
Design: none; the licences list as it stands (B-0158).
Copy: none expected.
Runs:
1. Core (`glitch-vpn/libglitchcore`): a make target writes every Go module the release's binaries link
   (the main TUN layer, xray and mihomo, each release target: android arm64, armv7 and x86_64, windows
   amd64, linux amd64) with its licence name and full text, one copy per module, sorted; committed at the
   root; CI fails when it is stale; the release zip carries it.
2. Plugin and pin (the coordinator): the file as a package asset, copied from the core's tag on every bump.
3. App: the file registered as one entry in the core's group; the list's entries match what the shipped
   binary links (tun2socks is linked only in the core's other variant now, B-0246); the audit of every
   `pubspec.lock` entry (licence, and any traffic of its own) recorded on this card.
Flows: none; About › Open-source licences on the phone and Windows, read by the coordinator.
Done when: the core's CI green with the stale check; the plugin and the app pinned to it; the licences
list shows the Go modules' entry; `flutter analyze` clean; the licences tests pass; the audit table on
the card with nothing unexplained.
Base: core main at 3821b97 (v0.2.23); app oss at 58848a8b.

## Decided, 2026-11-17

The audit found `github.com/rasky/go-lzo` (GPL-2.0 only, by its `LICENSE.gpl` and README) linked on every
target through mihomo's OpenVPN outbound (`transport/openvpn/lzo.go`), inside a GPL-3.0 combined work.
The person: replace it with a stub. The core's `go.mod` replaces the module with a small module of the
core's own with the same API, which refuses an LZO-compressed packet; OpenVPN without compression keeps
working, as OpenVPN 2.6 itself refuses compression by default since VORACLE.
