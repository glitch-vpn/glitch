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
Goal: Every Home reads a lost link as the approved design draws it (q72): while `linkLostProvider`
holds, K9's status line says «Reconnecting» with the server's name and the timer held in muted-fg and
no traffic; Glitch Dog and Power Comet wear their connecting look, still under Reduce motion; a tap (OK
on the TV) disconnects; K4's bar and K5's details hold their values muted; the TV's lead and the tablet
do the same.
Out of scope: Home with Play (built in B-0605); the core's timing (B-0616); what a tap does while
connecting (B-0610).
Domains: app-ui — K9's status (`home_status` / the hero), `HomeConnect` and the looks' phase mapping
(connected + link lost → the connecting look), K4, K5, the TV hero, the tablet lead.
Contract: `linkLostProvider` (`lib/features/home/application/link_lost.dart`), the reconnecting word
already in `lib/i18n` (`reconnecting`).
Design: K9 (its rules' column «Связь потеряна — Reconnecting»), K4, K5, K33, K40; frames SM35–38,
SS27–30, SP22–25, TV121–124, TB30–33. The pages win.
Copy: none new.
Flows: the flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: widget tests for each Home under a lost link, the look's state and a tap that disconnects;
goldens for the frames above only, looked at; `flutter analyze` clean; areas `--check` and the named
tests outside `test/golden` pass; walked on the phone with Wi-Fi cut under a connected tunnel.
Base: oss at the golden pass's merge

## Done
c39268307, d7129573b — while `linkLostProvider` holds, K9 says «Reconnecting» with the server's name and
the timer held, Glitch Dog and Power Comet draw their connecting look (`ConnectLookState.reconnecting`,
`drawnPhase`; the control keeps the real phase, so a tap disconnects), K4 and K5 hold their values muted,
and the TV's hero and live row and the tablet follow; 48 goldens for SM35–38, SS27–30, SP22–25,
TV121–124, TB30–33. Not walked yet with Wi-Fi cut: that waits on the core's B-0616 release. K4's
floating Details panel still shows full colour while the link is lost; the design is silent on it.

## Cost
- designer, Opus: 243k tokens, 104 tool calls, 17 min.
- domain-dev, Sonnet: 229k tokens, 80 tool calls, 14 min; merged by `tool/merge_task.dart`.
