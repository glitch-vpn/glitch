# B-0128: Standard DNS

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0072 (M6)
Depends on: B-0122
Size: M

## What happens

DNS is an advanced-only card.

## What should happen

K19 Standard: one list of choices, each a row with a radio — Automatic, Provider's, Cloudflare,
Quad9, AdGuard, Google (each with its address at the end of the row), Custom — and only under Custom
the server field with the formats line and the engine tags (NS6, NM6). The field keeps what was typed
while another choice is picked, so going back to Custom brings the address back. Decided by the person
on 2026-11-04: presets as chips under Custom left it unclear which address was in use.

## Evidence

2026-10-21, the golden pass after the shared components: `settings_dns_*_mobile`: the help under each DNS field wraps to three lines where F2 allows one; three nested cards (DNS › User's rules › fields); copy errors («use their own», «it's rules», «couldn't show»).

2026-10-26, B-0236: a resolver the session's engine cannot read is left out of the session; the list
marks it on its row, the way a rule an engine ignores is marked (B-0021).
