# B-0178: xray-JSON subscriptions, and mihomo's groups and rules — not planned

Domain: data, vpn
Kind: decision
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0078 (After v1)
Depends on: nothing
Size: M for the outbounds, L for groups and rules
Lands in: here; for groups and rules also libglitchcore and glitch-vpn/docs, then a new ref here

## What happens

The app reads base64, plain lines, Clash `proxies:` and `.conf`; no JSON body, and `subscription.md`
says Clash routing is not translated.

## What should happen

The outbounds of an xray JSON body become links where they map, and what does not map is refused with a
counted reason. Groups and rules are a contract change.

## Notes

Remnawave picks the format by User-Agent. What decides it: whether a target provider serves only JSON.

Decided by the person on 2026-10-20: not planned («super specific»), unless a target provider needs it.

## Decided, 2026-10-28

The person: build it whole, xray-JSON subscriptions and mihomo's groups and rules. They offer a server to
set up Remnawave on for debugging; ask for it when the work starts, and keep its address and keys
outside the repository.
