# B-0701: Turning on the kill switch asks to keep it, and turns it off when nobody answers

Domain: vpn, app-ui, design, copy
Kind: idea
Weight: blocks a release
Found: 2026-12-10, the person (q170), from B-0179's security review
Related: B-0179, B-0186, B-0187

## What happens
With the VPN off, the kill switch refuses every connection outside the tunnel but the LAN's, inbound too. Turned on
from a remote session that comes over the internet — Remote Desktop, or a remote tool such as AnyDesk or TeamViewer,
which looks like a local session — it cuts that session, and the PC can then be reached only from its own keyboard:
the Start-menu item that turns it off is local too.

## What should happen
Turning it on asks to keep it, as Windows does after a display change: the switch turns on, a countdown of about ten
seconds asks «Keep it?», and with no answer the block goes off by itself. The turn-on dialog (NS25) says there is a
second step, or shows the steps with the onboarding's step bars (the person).

## Decision, 2026-12-10 (q170)
Nothing in v1; a card in Later, with the person's mechanism above.
Weighed: right to keep it out of v1's turn-on text, since a warning line would be read by few; and the mechanism is
the better answer than detecting a remote session: Windows' «Keep these display settings?» and network equipment's
«commit confirmed» protect every way of losing the machine, the remote tools the app cannot detect included. The
better variant holds the timer in the core's service — `set_traffic_block` with a deadline, kept by a second call —
so a closed or hung app still lets the block fall back, and draws the countdown in the same dialog rather than a new
screen. What it costs: one more confirmation on a setting turned on once, a design round for NS25's countdown, strings
in six locales, and a core parameter.

## Decision, 2026-12-10, later the same day (the person)
In v1: «the design round for the dialog is small, and the feature matters». Local networks have no row (K15): they
stay reachable under the block, so the keep is asked only when the switch turns on.
Weighed: right; the core's `set_traffic_block` is not released yet, so the deadline goes into its first release rather
than into a change of a published contract and a second walk, and NS25 is drawn once, before B-0187 builds it. Three
things the decision needs that the first answer did not say: the service holds the timer and reverts when the service
restarts or the PC reboots before the keep; a revert is never silent, since someone who turned it on and left the window
would believe they are protected — the switch goes back to off and a toast says the kill switch was not kept; and the
countdown is 15 s, as Windows gives a display change. What it changes: the core's fifth round (with q169) adds the
deadline and the keep, 601 says while a change waits for its keep; a design round draws NS25's steps, the countdown
and the revert; the copywriter words them; B-0187 builds them.

## Decided by the person, 2026-12-10 (q171–q173)
- q171: the design is approved — NS25 (step 1 of 2, the onboarding's step bars over the icon), NS28 (step 2 in the same
  card: «Keep kill switch on?», the seconds counted in the line without motion, Turn off where the focus lands so Enter
  and Esc undo, then Keep), NS29 and NP42 (the revert: the switch back off and the toast «Kill switch is off. It was not
  kept.»); no toast after Turn off. NS30 goes: there is no local networks row (K15).
  Weighed: right; it is Windows' «Keep these display settings?» drawn in the app's own dialog, the default undoes, and
  a count with no motion serves Reduce motion as is. What it changes: the designer removes NS30 and marks the frames
  approved; the copywriter words the strings; B-0187 builds them.
- q172: a revert the app did not see — the service restarted or the PC rebooted before Keep — shows NS29's toast once,
  at the next open. The service keeps a one-time «not kept» mark and event 601 carries it once.
  Weighed: right; that is exactly the moment someone believes they are protected and is not, and one toast is the
  cheapest honest signal. What it changes: the core's fifth round stores the mark where `repair` also clears it.
- q173: the revert toast is an ordinary toast: F8's 3 s, no Windows notification.
  Weighed: right that it should not be a special toast — every toast behaves one way, and the row shows the state. But
  F8's 3 s run while the window sits behind another one, so a revert while the person is in another window is gone
  before they return. The better way, put to the person as q175: every toast's 3 s count only while the window is in
  front, which fixes this case and every other toast raised in the background.

## Decided by the person, 2026-12-10 (q175, q176)
- q175: every toast's three seconds count only while the window is in front; a toast raised while the window is
  behind another one, minimised or in the tray waits for the person to come back. One rule of F8, for all toasts.
  Weighed: right; a toast raised while the person is elsewhere is gone before they return, and that is when the
  keep's revert and other background news matter; desktop apps keep an unseen notice waiting rather than letting it
  lapse. What it changes: a line in F8's rules (the designer) and the toast's countdown paused while the app is not in
  front (built with B-0187).
- q176: the strings are approved: `settings.killSwitch.keep.title` «Keep kill switch on?» / «Оставить kill switch
  включённым?»; `settings.killSwitch.keep.body` «Turns off in $n second(s) unless you keep it.» / «Выключится через $n
  секунду / секунды / секунд, если не оставить.»; `settings.killSwitch.keep.turnOff` «Turn off» / «Выключить»;
  `settings.killSwitch.keep.keep` «Keep» / «Оставить»; `settings.killSwitch.notKept` «Kill switch is off. It was not
  kept.» / «Kill switch выключен. Изменение не сохранено.»
  Weighed: right; the count is a plural so the last second never reads «1 seconds», and the Russian toast says the
  change was not kept rather than that the switch failed. What it changes: the copywriter writes all six locales.

## Decided by the person, 2026-12-10 (q180)
- q180: HS8 is approved — the Wi-Fi hotspot with the VPN off and the kill switch on: «Block connections without VPN»
  held on and disabled, with «Kill switch is on» / «Включён kill switch» (`hotspot.blockLockedByKillSwitch`) as its
  reason, and the state «Running without internet».
  Weighed: right; the locked switch with its reason shows the hold where the person looks, in K37's own style of
  reasons, and the state tells the truth about the guests. What it changes: the string in six locales, and B-0187 greys
  the switch from the kill switch's state.

## Card
Goal: Turning on the kill switch is kept only when the user confirms it within 15 s; with no answer, the core puts the block back as it was, and the app says so.
Out of scope: detecting a remote session; the Wi-Fi sign-in (B-0698).
Domains: vpn (the core's deadline and keep, event 601, in the fifth round of B-0179), design (NS25's steps, the
countdown, the revert), copy (the strings), app-ui (B-0187 builds it).
Contract: `set_traffic_block` and `SetTrafficBlock` — the same request with a deadline, kept by a second call; no
second command for the same switch.
Design: NS25 (the turn-on dialog), K15 and NS24 (the row); the person: the turn-on dialog says there is a second step,
or shows the steps with the onboarding's step bars; the countdown in the same dialog rather than a new screen; the
revert as the switch back off with a toast (the pages win where they disagree).
Copy: the countdown's title, line and two actions; the revert toast; the steps' labels if drawn.
Flows: the kill switch's walk in B-0697's machine (B-0188), a Remote Desktop session among its steps.
Done when: the frames approved; the strings approved in English and Russian and written in six locales; the core's
fifth round reviewed and walked; B-0187 built against them.
Base: oss at 46b779b5f

## Notes
The walk in B-0697's machine: turn on with no keep and check that the block is gone after 15 s, the app shows the
revert, and a service restart or a reboot inside the 15 s also leaves the block off. The host reaches the machine
through Default Switch's private range, which the block lets through as the LAN, so a cut session is not what it
measures.

## Done

Drawn and worded in #16; built in B-0187 (the dialog's two steps, the 15-second keep, the revert and its toast, also at
the next open) and walked in the walk machine with it, on the released core v0.2.45 and plugin v0.2.49.
