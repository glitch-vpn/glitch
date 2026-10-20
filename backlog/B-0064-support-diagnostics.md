# B-0064: A user cannot hand a provider's support anything to go on

Domain: vpn, data, app-ui, copy, platform
Kind: idea
Weight: gets in the way
Found: 2026-10-20, the person, when the simple desktop lost its Info destination
Related: B-0063, B-0030

## What happens

The simple desktop has no logs, and no shell has a way to gather what a provider's support needs: which
servers answer, which connect, and what goes through them.

## What should happen

Settings › About › Support offers «Collect diagnostics» in every shell and on the phone. A wizard (F12
drawer, F6 sheet; the frames are flow D on the pages) picks a provider, runs the checks and hands over a
report, as `docs/map/vpn.md`, *Diagnostics for a provider's support*, says. The last step offers Save
and Share, and «Open provider support» when the provider set a `support-url`.

## Notes

- The run takes the core's one session and gives it back. Proxy mode would leave the system's traffic
  alone while a server is checked, but AmneziaWG rejects it (B-0030); the builder measures both before
  choosing.
- The report is handed off the device, so the security reviewer reads its redaction against a real
  core log before it ships.
- Copy goes through the copywriter first: the row, the wizard's steps, the warning that the
  connection drops for the run, the summary, the three actions.
