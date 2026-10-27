# B-0022: A link opened from outside the app imports nothing

Domain: data, platform, app-ui
Kind: debt
Weight: blocks a release
Found: 2026-08-21, the contract audit (38b, 38d, 38e) and backlog item 40
Related: B-0023, B-0024, B-0198, B-0199
Milestone: B-0067 (M1)
Size: S

## What happens

The published contract says a `glitchvpn://` link opened from outside imports, through a confirmation
sheet. Android's manifest registers the scheme as BROWSABLE and the Windows installer registers it for
the user, but nothing reads the launch value. Beside that: `<data>` may be percent-encoded, while the
parser takes plain or base64 only, so a `%2F` arrives as three characters; and
`glitchvpn://routing/add/<base64>` attaches a profile, while `importedLinkFrom` handles `import/`,
`add/`
and `crypt*` only.

## What should happen

An OS listener on both platforms (Android: an intent delivery, choosing `app_links` or a channel of
our own after a licence check; Windows: the runner forwards activation arguments to the single
instance, ported from history). Every incoming link passes the confirmation sheet, which stores nothing
before the user accepts and shows the decoded target — the host, the profile — never the raw link,
because a base64 payload is unreadable to whoever approves it. Percent-decoding, and `routing/add`.
`happ://` and `incy://` stay paste-only.

## Notes

Answered by the person on 2026-10-21: a `routing/add` link attaches to no subscription. Its rules, geo
addresses, resolvers and domain strategy merge into the user's own group, through a drawer that lists them as a table (B-0114).
A row the user's group already has with another outcome, or a geo address, a resolver list or a
domain strategy that differs from the user's, is a conflict, and every conflict starts as the link's; the user picks per row which to keep. Happ and INCY
document no binding for a profile that arrives by link, and attaching one to a subscription would let
any page pass its rules off as the provider's. A walk on both platforms, cold and warm, is part of
done.

## Scope, 2026-10-20

This card is now the data half only: percent-decoding, and for `glitchvpn://routing/add/` the merge
plan against the user's group — each row new, the same, or a conflict with the link's side chosen —
and applying the rows the user kept. The OS listener is B-0150, the drawer B-0114.

## Done (data half)

7ecaf04 to 711a1e0: a `glitchvpn://` payload is read as written, percent-decoded, or base64; a
`routing/add` link reads as `ImportedRoutingProfile` through `routingDeliveryFrom`. `planRoutingMerge`
(on a worker, under the 8 MB cap) compares the link's rules, geo addresses, resolvers and domain
strategy with the user's own group and settings, every conflict starting on the link's side;
`applyRoutingMerge` writes exactly the kept rows in one transaction, refuses a stale plan, and never
touches a subscription. Matchers compare by the published equivalences. Refusals name the field, never
the address. Reviewed (one blocking finding, fixed). Still to come: the drawer (B-0114), its strings
(`routingLink.*`), and the OS listener (B-0150).

2026-10-26, B-0249: `openRoutingLink` opens the «Import routing profile» drawer, but a routing link pasted into the add stepper still reads as unreadable (`add_config_flow.dart`, `ImportedRoutingProfile` → `AddConfigStep.empty`); the paste goes to the same drawer as the OS link.

## Done

`OsLinkListener` is the one way in (Android intent, Windows `WM_COPYDATA` through the app's own channel,
no new dependency): percent-decoding, base64, a 64 KiB cap before decoding, `routing/add` to the import
drawer, a routing link pasted or scanned into the stepper to the same drawer; the Windows forwarding goes
only to a window of the app's own class whose process is the same exe, under a per-session mutex. Two
security reviews. Walked on the phone and on Windows (unelevated).
