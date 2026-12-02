# B-0630: «Reconnecting» shows only on Home with Play

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-12-02, the B-0616 walk on the phone
Related: B-0615, B-0616, B-0605

## What happens

With Wi-Fi cut under a connected tunnel, the core logs the link down (12–17 s after the cut since
B-0616), yet Home's status kept reading «Подключено» for 93 s on awg and on vless: the walk ran Home's
Button style, the mascot and K9's status line. `linkLostProvider` (B-0615) is read only by Home with Play
(`home_play_button.dart`, `play_status_head.dart`, `provider_servers.dart`), so the mascot, Power Comet,
the TV and the tablet never show «Переподключение».

## What should happen

Every Home says the link is lost while the core calls it down, as Home with Play does: K9's status line,
the connect look's state, the TV's lead and the tablet.

## Notes

K9 draws four states (idle, connecting, connected, error) and no «Reconnecting»: the design decides how
the mascot and Power Comet read it — likely the connecting colour with K9's word, as Play's stop turns
yellow. The signal itself is in place: `VpnStats.linkUp` through `linkLostProvider`.
