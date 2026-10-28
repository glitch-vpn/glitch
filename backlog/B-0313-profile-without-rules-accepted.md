# B-0313: A routing profile with no rules but DNS or a strategy is refused

Domain: data
Kind: decision
Weight: gets in the way
Found: 2026-10-28, the person's review of how strict the rules are against other clients
Related: B-0312
Milestone: B-0067 (M1)

## What happens

A profile whose every rule list is empty is refused (`docs/map/data.md`), though Happ's own `routing` example carries only DNS and a domain strategy; revoking a profile is already `off` and `routing-enable: 0`.

## What should happen

A profile with no rules is accepted when it carries DNS, a domain strategy or geo addresses, and applies them.

As built: geo addresses count only alongside rules, since no rule reads a file a profile without rules
names; a profile carrying only geo addresses is refused and the provider's group stands.

## Done

b86f1b15, 0b2546af on oss. The provider page says so (docs repo). Android whitelist safety waits on B-0328.
