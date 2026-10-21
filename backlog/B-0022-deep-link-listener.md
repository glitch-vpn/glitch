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

Answered by the person on 2026-10-21: a `routing/add` link attaches to no subscription. Its rules and
geo addresses merge into the user's own group, through a drawer that lists them as a table (B-0114).
A row the user's group already has with another outcome, or a geo address that differs, is a
conflict, and every conflict starts as the link's; the user picks per row which to keep. Happ and INCY
document no binding for a profile that arrives by link, and attaching one to a subscription would let
any page pass its rules off as the provider's. A walk on both platforms, cold and warm, is part of
done.

Open: whether the profile's resolvers and domain strategy join the table or are left out.

## Scope, 2026-10-20

This card is now the data half only: percent-decoding, and for `glitchvpn://routing/add/` the merge
plan against the user's group — each row new, the same, or a conflict with the link's side chosen —
and applying the rows the user kept. The OS listener is B-0150, the drawer B-0114.
