# B-0151: Android's permission, consent and battery paths

Domain: platform, app-ui, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0042
Milestone: B-0075 (M11)
Depends on: nothing
Size: M

## What happens

The notification permission and VPN consent come only through `connect()`; there is no
battery-optimisation request.

## What should happen

The notification permission, the VPN consent, the battery-optimisation request and MIUI's own, each
walked on the phone. The pages do not draw them yet: they go to the design through the coordinator
first.

## Decided by the person, 2026-12-09 (q160–q162)
- q162: the design is approved — OM14 (consent closed because another app is always-on, a toast with «VPN settings»),
  OM15 and TV166 (another VPN took the tunnel), OM16 (the tunnel the system killed, a toast with «Battery usage»), OM17
  (Android's battery dialog), OM18 and OB5 (the rows at the head of Settings › Connection), OM19 and OM20 (Xiaomi's
  Autostart through App info); asked at first Connect (the disclosure and the consent), at first Connected
  (notifications, Android 13+, not the TV), and the battery only after a killed tunnel or under Start automatically.
  Weighed: right; nothing is asked before the user wants a tunnel, and the battery request comes when it explains
  itself; MIUI's page wording is checked on the Redmi before it is built.
- q160: K51 keeps only VPN access under its switch; the head rows of Settings › Connection carry the notification and
  battery states and turn warning while Start automatically needs them.
  Weighed: right; one place for each permission, and the warning sits where the user looks when autostart fails.
- q161: Android's battery dialog in both flavours; if Google Play refuses the permission, the play flavour opens the
  app's battery page instead.
  Weighed: right; the dialog is the one-tap path, and the fallback keeps the play flavour within Play's policy.
