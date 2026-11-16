# B-0156: The Play listing

Domain: release, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0076 (M10)
Depends on: B-0014
Size: M

## What happens

There is no listing.

## What should happen

Six locales, screenshots from the goldens, data safety saying nothing is collected, and the declarations
for the VPN service, the special-use foreground service and `QUERY_ALL_PACKAGES`.

2026-11-16: the old Play developer account is lost (B-0155), so the listing is a new app on a new account,
under a new package id.

2026-11-16, the person: Google Play moves to the milestone after v1 (B-0078). It holds:
- the new developer account;
- the app created under `io.github.glitchvpn` with our signing key uploaded (B-0155's two options);
- the listing;
- the AAB's upload from CI on a final tag.
