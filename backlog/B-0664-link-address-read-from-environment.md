# B-0664: A link can make the core dial a value from the machine's environment

Domain: vpn
Kind: defect
Weight: blocks a release
Found: 2026-12-06, Claude's review of Core B round 7 (B-0460), libglitchcore `internal/xrayconfig` (xhttp `extra`)
Related: B-0460

## What happens
xray's config decoder expands an address written `env:NAME` to the value of the environment variable NAME. A share
link's xhttp `extra` reaches that decoder, so `downloadSettings.address` of `env:COMPUTERNAME` (or USERNAME, or any
variable the link author picks) makes the core, capability off, dial and resolve a name taken from the user's machine:
the machine's name or the user's login leaves in a DNS query or a connection the link's author can see.

## What should happen
No field of a link can name the environment: an `env:` address anywhere in `extra` refuses the link at parse time,
with its reason, capability on and off.

## How to see it
Parse a VLESS xhttp link whose `extra` holds `{"downloadSettings":{"address":"env:COMPUTERNAME","port":443,...}}` and
read the built outbound: the address is the machine's name.

## Evidence
Measured by the reviewer in a scratch copy (`rv7/src/internal/xrayconfig/zz_probe2_test.go` in the session scratchpad's
`b0460-core-b/`); review in `review-claude-7.md` there, SHOULD 3.

## Notes
Older than Core B: xray's decoder has expanded `env:` since before the core read `extra`.

## Done
libglitchcore `5fda65a` refuses an `env:` value in every field of `extra` that xray expands (the address and the
UDP-hop `remotePorts`, nested settings included), at parse time, capability on and off; released in core v0.2.38 on
2026-12-06. The app has it once its plugin pin moves to a plugin built against v0.2.38.
