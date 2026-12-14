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

## Decided by the person, 2026-12-09 (q163–q164)
- q163: the strings are approved: `vpnConsent.alwaysOnElsewhere` «Another app is set as always-on VPN» / «Постоянный
  VPN включён для другого приложения», `vpnConsent.vpnSettings` «VPN settings» / «Настройки VPN»,
  `vpnConsent.taken` «Another VPN app took over the connection» / «Другое VPN-приложение перехватило подключение»,
  `batteryRequest.stoppedBySystem` «The system stopped the VPN in the background» / «Система остановила VPN в фоновом
  режиме»; the battery and autostart rows reuse their keys.
- q164: the notification row reads «VPN status» / «Статус VPN», the name of the app's channel in Android's notification
  settings; K51's «Notifications» key goes in the same change.
  Weighed: right; a user whose notification is off looks for the same name in Android's settings, and the dead key goes
  rather than stays.

## Decided by the person, 2026-12-10 (q174)
- q174: K51's GM2, GM3 and GB1 are approved as redrawn: only VPN access under Start automatically; VPN status, Battery
  usage and, on Xiaomi, Autostart in the head rows of Settings › Connection, in warning colour while Start automatically
  needs them; the notification row named «VPN status» on OM13, OM18, OM19 and OB5 too (q164).
  Weighed: right; the frames now draw what q160 decided and the code already builds, so the pages stop contradicting
  the goldens, and each permission has one place, where the user looks when autostart fails. What it changes: the
  three goldens follow the frames, and nothing else in the code.

## Done

Pull request #19, rebased onto `main` on 14 Dec 2026 and built against the VPN core plugin's v0.2.49, released with
B-0187's batch after that card's walk (q182). Walked on the Redmi over six rounds before the rebase. The exception a
route over Home throws when it pops is filed as B-0711.

## Cost

The build and its six rounds ran in the 9–10 Dec 2026 coordinating session; their costs were not recorded on the card.
14 Dec 2026: the rebase onto `main` and the plugin's pin by the coordinator; one fix round for two tests in agy
(`gemini-4-neon-medium`): about 183k tokens, 15 minutes, no blocking finding.
