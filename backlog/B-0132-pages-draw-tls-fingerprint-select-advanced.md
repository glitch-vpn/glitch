# B-0132: The pages draw a TLS fingerprint select in Advanced › Connection

Domain: design
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0133
Milestone: B-0072 (M6)
Depends on: nothing
Size: S

## What happens

K14-K19 have no fingerprint control.

## What should happen

One select in Advanced › Connection: «From the server» by default, then the engine's list
(`fingerprintsFor(engine)`). Drawn on the pages first; it goes to the design through the coordinator
(`docs/map/design.md`).

## Card
Goal: The pages draw the TLS fingerprint select in Advanced › Connection (B-0132) and a rule whose outcome is a named server or group, or a chain of servers, in advanced routing (B-0182), on each shell and the phone.
Out of scope: any Dart; the core; the published pages.
Domains: design (`design/`), and the design index.
Contract: none. B-0177's plan (backlog/B-0177-*.md, *Plan, 2026-10-28*) fixes what a named outcome may be: a user's server, a user's group, a provider's own `proxy:<name>`; a chain is 2–3 servers, hops are servers only, no `app:`/`process:` matcher takes one; a missing target is marked on the row and blocks.
Design: the routing frames as B-0341 redrew them (groups that say where they apply, DNS inside the group, the phone's rule sheet with its «Action» field) are the base: the named outcome is a value of that Action field and of the desktop table's outcome cell, with a picker of servers and groups and a chain editor. The fingerprint select is an F-kit select in the Connection card. Read `docs/map/design-index.md` first and reuse components.
Copy: none (English placeholders only).
Flows: none.
Done when: the frames render from disk and are checked against the «Review rules»; the index regenerated and committed; a list of the new frame ids.
Base: oss at 17cce4e9
