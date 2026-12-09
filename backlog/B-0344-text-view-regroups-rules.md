# B-0344: Editing rules through the text view regroups them by outcome

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-05, the Windows walk of B-0331 (qa), oss at 91d41393
Related: B-0341
Milestone: B-0401 (M9)

## What happens

Going from the table to the text view of a group's rules and back reorders the list: block rules first,
then proxy, then direct, whatever order the user kept. A list of geosite category-ru → direct, geoip ru →
direct, geosite category-ads-all → reject, steam.exe → direct, chrome.exe → proxy, Despotism3k.exe →
direct came back as the reject, the proxy, then the four direct rules.

## What should happen

The text view keeps the user's order, or the table shows the order the engine reads anyway; either way a
round trip does not move rules the user did not touch.

## How to see it

Windows debug app, Settings → Routing (advanced), My rules with mixed outcomes; open the text view, add
one line, return to the table.

## Notes

Within a tier the engine reads block, direct and proxy in a fixed order (`docs/map/vpn.md`), so the meaning
is unchanged; only the user's list moves. The text view writes one box per outcome, which is the likely
cause.

## Done

99f2e8b7 and 0a74da1e: K16's text view is one editor per group, a line per rule `<outbound> <matcher>` in list
order, Cancel and Save; Save matches the written lines against the stored rules so an untouched rule keeps its
row and place, `route` rules are never touched, and a malformed line writes nothing.
