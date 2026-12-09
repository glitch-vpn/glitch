# B-0134: The notification centre shows a provider's announcement, with a switch per provider

Domain: app-ui, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0085, B-0109
Milestone: B-0072 (M6)
Depends on: B-0085, B-0109, B-0122
Size: M

## What happens

A provider's text appears nowhere in the app.

## What should happen

The notification centre (F8's inbox) shows a provider's announcement as B-0109 draws it, a link live
only where B-0085 kept it so; Settings turns one provider's notices off. The copy goes through the
copywriter first.

## Card
Goal: The notification centre shows each provider's announcement (K30, flow U: US1–US2, UP1, UM1–UM4) with an unread dot on the bell (K1), opened as a drawer or a sheet; Settings has a Notifications section with a switch per provider; an announcement is kept up to 300 characters (B-0325).
Out of scope: the app's own messages; a system notification.
Domains: app-ui (the centre, the bell, the settings section), data (the 300-character limit where 200 is enforced today, `docs/map/data.md`; read state per announcement — no schema step if it can live in an existing column, else v26 after B-0133's, coordinated at merge).
Contract: none beyond the existing `announce`/`announceEnabled`.
Design: K1, K30, F8 (`InboxCard`), flow U frames; the pages win.
Copy: merged (`notificationCentre.*`, `settings.notificationsSection`).
Flows: from `dart run tool/areas.dart --files <changed>`.
Done when: drawn on each shell and the phone, goldens in four themes looked at; tests for unread → read on close, the switch hiding a provider's announcement, a 300-character announcement kept; analyze clean; areas' tests green.
Base: oss at c81ac506
