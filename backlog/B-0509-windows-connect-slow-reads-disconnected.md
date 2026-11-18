# B-0509: On Windows a connect and a disconnect take long, and a connect reads Disconnected midway

Domain: vpn, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-18, the person, debug build of 6e804fc5 run elevated (the core in-process; the installed
GlitchVpnCore service was stopped)
Related: B-0503, B-0486, B-0502

## What happens

Connecting and disconnecting on Windows take noticeably long. While connecting, the button reads
«Connecting…», then «Disconnected» for a couple of seconds, then the connection comes up. The person
judged by the button, not by what the core reported.

## What should happen

The button goes from Connecting to Connected with nothing in between, and a connect and a disconnect take
about as long as the engine itself needs.

## How to see it

Windows, the debug app run as administrator, connect to any server and watch the button; disconnect.
On 2026-11-18 the hotspot's switch was on (B-0486), so the core also received the hotspot's sharing state
on the engine's connecting event.

## Evidence

The person's words only, so far; no timings and no log.

## Notes

Suspects, none checked: the start held until the previous adapter's close returns (B-0503's adapter
gate) and how long Wintun takes to close and create; a status the plugin or the core emits between
`connecting` and `connected` (a failed first attempt retried, a reattach replaying `disconnected`); the
hotspot's work on the connecting event; how the home maps the statuses to the button.
