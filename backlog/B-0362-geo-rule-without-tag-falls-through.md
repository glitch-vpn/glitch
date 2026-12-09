# B-0362: A block or proxy rule whose geo file was skipped or lacks the tag falls to the catch-all

Domain: vpn, data
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the B-0183 security review
Related: B-0318, B-0183, B-0324

## What happens

`resolveGeoRules` (`lib/data/vpn/routing_rules_service.dart` ~200) drops a rule whose geo file the build
skipped or whose file does not carry the tag. The connect is refused only when the whole geo build errs
(B-0318) or a code still waits for its download (8a24ffe1), so a `geosite:x → block` rule whose tag is
absent lets the session start with the site unblocked, and under direct-all a `proxy` rule's site leaves
direct. The row is marked, but the session does not do what it says.

## What should happen

A user's block or proxy rule that cannot be resolved refuses the connect and names the rule, as a route
rule does (B-0183); a direct rule is left out and named (B-0318's split).
