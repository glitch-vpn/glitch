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
