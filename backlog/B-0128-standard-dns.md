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

K19 Standard: Automatic, Provider's, Custom with its presets, and the engine tags (NS6, NM6).

## Evidence

2026-10-21, the golden pass after the shared components: `settings_dns_*_mobile`: the help under each DNS field wraps to three lines where F2 allows one; three nested cards (DNS › User's rules › fields); copy errors («use their own», «it's rules», «couldn't show»).

2026-10-26, B-0236: a resolver the session's engine cannot read is left out of the session; the list
marks it on its row, the way a rule an engine ignores is marked (B-0021).
