# B-0085: A provider's `announce` is read and kept for the notification centre

Domain: data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0109, B-0134, B-0086
Milestone: B-0067 (M1)
Depends on: nothing
Size: M

## What happens

The app ignores a subscription's `announce`.

## What should happen

It is read as `docs/map/data.md`, *What a provider may set*, says: plain text, the provider's, at most
200 characters; a link in it is kept live only when it points at the subscription's own host, its
`support-url` or its `profile-web-page-url`. The next response replaces it. The per-provider switch is
stored, on by default. `announce-url` and the banner keys stay ignored.

## Notes

Decided by the person on 2026-10-20: a provider's announcement is shown (commit ca730cb wrote the rule
into `docs/map/data.md`).

## Done

24e3a4a's successor on oss (schema v11): `announce` read from the header or a `#announce:` body line, one plain line of at most 200 characters, replaced by every 200 and kept by a 304; the user's switch per provider, on by default, written by nothing a response sends. `announceLinkOpens` opens only the subscription's own host on its scheme, the `support-url` or the `profile-web-page-url`, never with userinfo. The notification centre's UI is B-0134; the published pages, B-0086.
