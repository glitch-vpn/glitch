# B-0474: The app can connect by itself when it starts, and at boot where the system lets it

Domain: data, app-ui, platform, vpn, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person
Related: B-0148, B-0102, B-0469

## What happens

The app connects only when the user presses the button. Nothing connects it when it starts, or when the
device boots.

## What should happen

A setting, «Connect on launch» (the copywriter words it), connects to the selected server when the app
starts. It does nothing if a tunnel is already up, if the user disconnected by hand during the session,
or if no server is chosen. At boot, ideally, but within what each system allows:
- **Android phone:** boot is the system's Always-on VPN, which the plugin already serves through its
  system-start handler (B-0102). The setting points to it, and does not run a boot receiver of its own.
- **Android TV:** the stick has no VPN settings screen (B-0469), so Always-on cannot be reached. A
  `BOOT_COMPLETED` start through the same system-start handler is the way, if Android lets a VPN
  foreground service start from boot. Check that on API 29 and on API 34+.
- **Windows:** with the app started at sign-in (B-0148), connecting on launch is connecting at boot.

## Notes

The setting needs a row on the pages (Settings › Connection, K15) before code, and a TV row in flow T.

2026-11-16, the person asks whether «Launch at system start» can work on Android too (B-0147). Android does
not start an app's UI at boot. What it allows: the system's Always-on VPN connects at boot on phones, and on
TV, which has no VPN settings screen, the app's own `BOOT_COMPLETED` start of the VPN service. On Android
the switch therefore means «connect at boot», not «open the app».

2026-12-07: B-0672 brings an «autostart» switch in Settings, off by default (the person, q126): the system's own starts
(after an in-app update, at boot on TV) bring the tunnel back only when it is on and its permissions are granted. This
card's «Connect on launch» builds on that switch rather than adding a second boot path.
2026-12-07, the person: «Connect on launch» is drawn in B-0672's block beside «Start automatically», and built with it.
2026-12-07, the person (q127): «Start automatically» starts the app at power-on on phones too, so the phone's boot no
longer rests on Always-on VPN alone; the notes above about phones are superseded by B-0672's card.


## Done
Built with B-0672 and merged 2026-12-08 (`c9a990851`..`c7ba053d5`): «Connect on launch» and «Start automatically» in
Settings › Connection, the boot and update starts, and the restore of a tunnel left up. B-0672's `## Done` and
`## Cost` hold the rest.
