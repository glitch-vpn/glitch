# B-0064: A user cannot hand a provider's support anything to go on

Domain: vpn, data, app-ui, copy, platform
Kind: idea
Weight: gets in the way
Found: 2026-10-20, the person, when the simple desktop lost its Info destination
Related: B-0063, B-0030
Milestone: B-0074 (M8)
Depends on: B-0090
Size: L

## What happens

The simple desktop has no logs, and no shell has a way to gather what a provider's support needs: which
servers answer, which connect, and what goes through them.

## What should happen

Settings › About › Support offers «Collect diagnostics» in every shell and on the phone. A wizard (F12
drawer, F6 sheet; the frames are flow D on the pages) picks a provider, runs the checks and hands over a
report, as `docs/map/vpn.md`, *Diagnostics for a provider's support*, says.

This card is the run itself. It pings every server of the provider, then connects to each in turn
through the plugin's normal `connect()`, one session per server, reading a refusal by the code B-0090
adds; it runs the checks with their times, stops at once on Stop, and gives the user's selection back
when it ends. The user's connection drops for the run, and the wizard warns of it before it starts.

## Notes

- Decided by the person on 2026-10-20 (D-1): a session per server, as the pages draw it, so each
  server's log is clean. There is no probe in the core that would leave the connection up, and the
  frames of flow D stay as drawn.
- The rest of flow D is its own cards under B-0074: the copy B-0141, the check addresses B-0142, the
  report B-0143, the Support row and the provider step B-0144, the run step B-0145, the result B-0146.
- The report is handed off the device, so the security reviewer reads its redaction against a real
  core log before it ships (B-0143).
