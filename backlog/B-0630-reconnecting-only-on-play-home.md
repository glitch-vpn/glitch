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

The person approved the design (q72, 2026-12-02): every Home takes the connecting look with K9's word
«Reconnecting», the server's name and the timer held, a tap disconnecting; frames SM35–38, SS27–30,
SP22–25, TV121–124, TB30–33. The person added that this needed no question, being Home with Play's
decision carried over.

## Card
Goal: The design says how every Home reads a lost link while the core calls it down: K9's status line,
the mascot's and Power Comet's states, the TV's lead, the tablet.
Out of scope: Home with Play (already drawn, K42); the core's timing (B-0616).
Domains: design — a «Reconnecting» state for the connect looks and K9 (and the TV's and tablet's
Homes), in the look contract's terms (B-0627: every look draws every state, and a still one under Reduce
motion); then app-ui on a card of its own.
Contract: none — `linkLostProvider` is the signal.
Design: K9, F4, K40, K33, K36, K42's reconnecting frames for reference. The pages win.
Copy: K9's word for it, the one Home with Play already uses.
Flows: none yet.
Done when: frames for each look and shell exist with ids, the rules say what is true, the design index
is regenerated.
Base: oss at a269b8ec4
