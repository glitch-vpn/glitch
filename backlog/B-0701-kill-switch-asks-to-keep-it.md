# B-0701: Turning on the kill switch asks to keep it, and turns it off when nobody answers

Domain: vpn, app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-12-10, the person (q170), from B-0179's security review
Related: B-0179, B-0186, B-0187

## What happens
The kill switch with local networks off also refuses inbound connections. Turned on from a remote session — Remote
Desktop, or a remote tool such as AnyDesk or TeamViewer, which looks like a local session — it cuts that session, and
the PC can then be reached only from its own keyboard: the Start-menu item that turns it off is local too.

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

## Notes
The walk is a Remote Desktop session into B-0697's machine: turn on with local networks off and check that the
session comes back after the countdown.
