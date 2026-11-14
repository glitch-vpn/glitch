# B-0181: `routing.md` names a server or group as a rule's outcome, and a chain

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0177, B-0182, B-0183
Milestone: B-0077 (M12), pre-release
Depends on: nothing
Size: S
Lands in: glitch-vpn/docs

## What happens

A rule's outcome on the published `routing.md` is block, direct or proxy.

## What should happen

The page gains a named outcome (`proxy:<group>`, a server or a group) and a chain of servers, with what
the app does when the name is missing. A contract change the person asked for; the person approves the
wording.

## Notes

Decided by the person on 2026-10-20: routing to a named server or group, and chains, are in v1, in the
advanced mode.

2026-10-27: `routing.md` keeps reject, direct and proxy only until B-0177 (core) and B-0183 (app) land; the page changes with them.
