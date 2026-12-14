# B-0712: Home on Android does not say the system's lockdown blocks the internet

Domain: app-ui, platform
Kind: idea
Weight: gets in the way
Found: 2026-12-14, B-0187's coordinator, reading the card's `Design:` line against the pages
Related: B-0186, B-0187, B-0379, B-0152

## What happens
B-0186 drew Home's «Internet blocked by kill switch» line for Android too (SM54, phone; the same Android code draws
the tablet's and the TV's Home), and K15's rules say when it stands. B-0187 builds the line on Windows only, where the
service reports the block; nothing builds it on Android. B-0379, done before B-0186, built only the Settings row.

## What should happen
On Android, after a session that saw Always-on VPN with «Block connections without VPN» (the plugin's `alwaysOn()`
answers `enabled && lockdown` while the tunnel is up, `lib/data/vpn/system_kill_switch.dart`), Home shows the line in
the empty name line once not connected (SM54), until the app leaves the foreground: back from the background it cannot
know whether the user turned lockdown off, and draws nothing. No line while connecting or reconnecting. K15's bullet
«When Home knows it holds» is the rule.

## How to see it
On the Redmi: Settings › VPN › Glitch, Always-on and Block connections without VPN on; connect, then disconnect in the
app. Home shows «Not connected» with no line.

## Notes
B-0187's card names SM54 in its `Design:` line, but its scope is Windows; the Windows line is
`windowsKillSwitchHoldsProvider`. The Android one is a second source of «holds» feeding the same Home line, not a
second line.
