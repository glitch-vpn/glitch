# B-0150: The OS hands a link to the running app

Domain: platform
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0022
Milestone: B-0075 (M9)
Depends on: nothing
Size: M

## What happens

Nothing reads the launch value of a `glitchvpn://` link.

## What should happen

Android delivers the intent (`app_links` or a channel of our own, after a licence check); on Windows the
runner forwards activation arguments to the single instance, ported from history. Walked cold and warm
on both platforms.

## Evidence

2026-10-21, B-0022's builder: `afterDeepLinkScheme` treats a bare `://…` as any link, so `routing/add` is accepted with no scheme or with `happ://`, `incy://` and `glitch://`. The OS listener filters by scheme itself (`glitchvpn://` only; `happ://` and `incy://` stay paste-only) and calls `routingProfileFromLink` before `readImportedLink`.
