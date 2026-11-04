# B-0333: Fields on the pages scroll or cut the values the user must check

Domain: design, app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-04, the field audit the person asked for after B-0332 (every field on «Cross-platform app» measured)
Related: B-0332
Milestone: B-0072 (M6)

## What happens

Measured on the pages: K26 check addresses (DS2, DM2) cut 4 of 6 defaults on the phone; the K16 rule
input (NP3, NP5, NP8) is the narrowest piece of its row (280 at 1180), and rule values read back cut with
an ellipsis (desktop 280, phone 170); the phone log/inspector search (IM2–IM5) leaves 133 for a host;
rename in the servers table (SP1–SP4) leaves 140; the rules toolbar search shrinks to 96; K19's DNS
server field breaks a DoH URL mid-word and has no message line, and the hosts JSON field has neither a
message line nor a height cap; the add-config field (K7) has no height cap; the step-4 link line (AM6)
is cut; error lines under rule rows are cut; search placeholders have no margin for Cyrillic.

## What should happen

Each of the above redrawn as the audit proposes (wrap at token boundaries, the field on its own line with
controls under it, stacked DNS cards, record rows for hosts, a height cap with «Show all» on K7, errors
never cut), and an F2 rule on the UI-kit that keeps it from coming back — the rule's text waits on the
person's approval.
