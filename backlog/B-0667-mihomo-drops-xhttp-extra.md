# B-0667: On mihomo a VLESS xhttp link runs without its extra

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-06, the review of B-0666, libglitchcore v0.2.39 `internal/mihomoconfig/mihomoconfig.go:1122-1133`
Related: B-0460, B-0662, B-0666, B-0271, B-0668

## What happens
The core's mihomo parser builds a VLESS xhttp link's `xhttp-opts` from `path`, `host` and `mode` only; nothing in
`internal/mihomoconfig` reads `extra`. So on mihomo the link runs without everything xhttp keeps there: its
`downloadSettings` (its own address, security and sockopt), headers, padding, `xmux`, `noGRPCHeader` and post sizes.
A server that needs them fails or behaves differently, with no word. Mihomo is the stored engine on the test phone,
and since B-0666 an xhttp group xray refuses can move to mihomo.

## What should happen
On mihomo an xhttp link's `extra` is carried as far as mihomo's own xhttp options reach (read mihomo's adapter for
v1.19.34, B-0662), each field mapped exactly; a link whose `extra` holds a field mihomo cannot carry is refused with
its reason, so `auto` runs it on xray. The app's `mihomoCarries` follows the core in the same change (B-0666's mirror).

## How to see it
Build a mihomo config from `vless://…@example.com:443?type=xhttp&security=tls&extra=<{"downloadSettings":{…},"headers":{…}}>`
and read its `xhttp-opts`: only path, host and mode.

## Evidence
`review-claude` of B-0666 (session scratchpad, `b0666-review/`): «mihomoconfig.go:1122-1133 builds xhttp-opts from
path, host and mode only, and nothing in internal/mihomoconfig reads extra».

## Notes
Same class as B-0271 (a Trojan transport dropped on mihomo), done. Belongs with the core's mihomo work (B-0460's Core C,
after B-0662's update), since mihomo's xhttp options depend on its version.
