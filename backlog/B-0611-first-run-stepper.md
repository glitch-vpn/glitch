# B-0611: A short first-run stepper

Domain: design, app-ui, copy, data
Kind: idea
Weight: gets in the way
Found: 2026-12-01, the person (q48, q55), while Home with Play was drawn
Related: B-0605, B-0478

## What happens

A first launch opens on Home's empty state. Where Home with Play is offered (B-0605), the interface's
mode and what a newcomer should do first are found in Settings, if at all.

## What should happen

The person, 2026-12-01 (q55, «as proposed»): at most three steps, each skippable, shown once.

1. Add servers: a link, a QR code, or from another device; on the TV, receive from the phone (K38). A
   launch through a provider's import link skips this step, since the import is already under way.
2. Home's look: the usual Home or Home with Play, shown as two pictures.
3. Standard or Advanced, on every platform: the person, «on the phone we have Advanced too, it is mostly
   the routing rules; ask the user whether they are advanced or not».

Not in it: the theme (it follows the system) and the permissions, which are asked when they are needed
(the VPN consent at the first connect, notifications when there is something to say).

## How to see it

A fresh install on any platform.

## Notes

Design first, beside the milestones, after Home with Play's design is merged.

## Scope, 2026-12-03
The person: design the onboarding together with the permission screens — Google Play asks the app to explain
why it needs to intercept all traffic. Google Play's VpnService policy: a prominent in-app disclosure, a
screen of its own (not with other disclosures), saying why the app needs the VpnService and how it uses it,
consent by an explicit action (back or home is not consent), and a video of 90 s or less showing it for the
review. Kept from q55: the permissions are not steps of the stepper; each is asked where it is needed — the
VPN disclosure right before the system's consent at the first Connect (phone, tablet, TV), the notifications'
rationale before Android's prompt where there is something to say, and again after a refusal. One design
round draws all three: the stepper, the VPN disclosure, the notifications' rationale.

## Card (design)
Goal: draw the first-run stepper (at most three skippable steps, shown once) and the two just-in-time
permission screens: the VPN disclosure before the system's consent at the first Connect, and the
notifications' rationale.
Out of scope: the code (a card after the design is approved); the theme and Advanced beyond step 3.
Domains: design — new frames on the phone, the tablet, the desktop (stepper only; no VPN consent there) and
the TV; copy drafted in English on the frames.
Contract: none.
Design: the stepper's steps as listed above; Home with Play's choice as two pictures (K43's thumbnails); the
add flow's entry points (K6, K7, K38); the VPN disclosure says, in the product's own words, that the VPN
service carries the device's traffic through the server the user chose, that nothing is collected or sent
anywhere else (no telemetry, no account), and has one clear Continue that leads to the system dialog and a
way out that is not consent; the notifications' rationale says what the app notifies about.
Copy: drafted on the frames; the copywriter writes the locales with the code.
Flows: none yet.
Done when: the frames exist with their rules, marked proposals; a live page if the stepper moves; the design
index regenerated; renders for the questions page.
Base: oss at 77a84e505

## Decisions, 2026-12-03
- q85: the stepper as drawn (its own page, three steps, the 200 ms crossfade of K7).
- q86: one step on the TV, receiving servers from the phone (K43 leaves the TV no Advanced and one Home).
- q87: the VPN disclosure is a screen of its own (OM6) right before the system's consent at the first Connect;
  «Not now» and Back leave without connecting and the next Connect shows it again. The copy speaks only for
  the app, which is a client, not a provider: no «nothing is collected» and no «no account» (providers have
  accounts and see the traffic their servers carry). It says the traffic goes through the server the user
  chose, as the routing rules say, and that the app reports nothing about the user (no telemetry); what the
  server sees is the provider's.
- q88: notifications asked at the first Connected, once more after a refusal with «Don't ask again», then the
  Settings row only; the rationale is a screen in the VPN disclosure's style, not a sheet.

## Card (code, the stepper)
Goal: a first launch opens the stepper of K44 (OM1–OM5, OS1–OS3, OB1–OB2, TV128) once; every step can be
skipped; a launch through a provider's import link starts after the add step.
Out of scope: the permission screens (the next card); the theme.
Domains: data — one stored fact «the first run is done» in `AppSettings` (schema bump, migration, the drift
schema dump and steps as CLAUDE.md says); app-ui — the stepper as a route shown before Home while that fact is
false, its three steps (add servers through the existing add entry points, K6/K7/K38; Home style through
`homeStyleProvider` with K43's thumbnails; Standard or Advanced through the existing Advanced switch), the TV's
one step (the receive-from-phone screen, K34/K38), the 200 ms crossfade of K7.
Contract: none; the steps write through the providers that already own each choice.
Design: K44 and flow O as approved 2026-12-03 (q85, q86).
Copy: the keys merged from the table (q90).
Flows: the sections `dart run tool/areas.dart --files <changed files>` names; a new flow section for the first
run if none fits.
Done when: tests: the stepper shows on a fresh database and never after Done or Skip; each step writes its
choice; an import-link launch skips step 1; the migration test; goldens for its frames drawn and read;
`flutter analyze` clean; `tool/merge_task.dart <branch> --dry-run --goldens` passes.
Base: oss at the commit this card lands on

## Card (code, the permission screens)
Goal: on Android (phone, tablet, TV) the VPN disclosure (OM6, OB3, TV129) stands right before the system's VPN
consent until that consent has been granted once; the notifications' rationale (OM10) comes at the first
Connected, once more in a later session with «Don't ask again» (OM12), then only the Settings row «Status
notification» (OM13), which opens Android's notification settings.
Out of scope: the stepper; the desktop, which has no such consent; iOS.
Domains: vpn — `VpnService` asks for the notification permission on every connect today
(`lib/data/vpn/vpn_service.dart` ~578, `_askNotificationPermission`): that ask moves to the rationale's
Continue; the consent stays the plugin's. data — stored facts: the VPN consent granted once, the
notification asks made and «Don't ask again». app-ui — the two screens (one component, K45), Home's Connect
going through the disclosure while the consent was never granted, the Settings › Connection row. platform —
whether the notification permission is granted (read it; if the plugin lacks the call, say so: a plugin change
is the coordinator's core chain, not this card's).
Contract: none beyond the plugin's existing calls, unless the read above is missing.
Design: K45 and flow O as approved 2026-12-03 (q87, q88).
Copy: the keys merged from the table (q90).
Flows: the connect flow sections `dart run tool/areas.dart --files <changed files>` names.
Done when: tests: the disclosure shows before the first connect and not once the consent was granted; Not now
and Back do not connect; the rationale's schedule (first Connected, one more ask, then never) and Don't ask
again; the notification ask no longer runs on every connect; goldens for the frames drawn and read; `flutter
analyze` clean; `tool/merge_task.dart <branch> --dry-run --goldens` passes; walked on the phone and the stick
by the coordinator.
Base: oss at the commit this card lands on

## Merged and walked, 2026-12-04
Merged at 3b88e53af (10 commits: the permission screens, the stepper, one plate mark and tablet column, a
declined consent ending the connect). Walked on the phone with a fresh package (`io.github.glitchvpn.firstrun.debug`):
the disclosure, Not now and Back, a declined dialog with no second one, the rationale's schedule and «Don't ask
again», the Settings row — passed. Open:
- Defect: on a fresh database Add servers shows Next, not Skip, with no server added: `first_run_stepper.dart`
  reads «added» from the groups, and a fresh database already holds the empty «My servers» group. It must read
  servers.
- An upgraded install that already held Android's VPN consent sees the disclosure once (the flag starts false;
  Continue records it, Android asks nothing). Accepted: there are no current users.
- Not walked yet: an import-link launch on a fresh first run; the stick (TV128, TV129; the fresh package is
  installed there).

## Done
7f1570db6 (the contract), 8bafe8825 (copy), 3b88e53af batch (the permission screens, the stepper, one mark and column, a declined consent ending the connect), bdab58fbe (Skip on a fresh database), 82702b7b3 and d3ab92463 (the TV disclosure's D-pad and rounded facts). Walked on the phone and the stick with fresh packages: the stepper, Skip, an import-link launch, the disclosure with Not now, Back and a declined dialog, the rationale's schedule, the Settings row. The rationale's text is rewritten with B-0651's copy (notifications now carry more than the status).

## Cost
- designer, Opus: three rounds (stepper and permissions; answers; copy fix).
- copywriter, Sonnet: two passes.
- domain-dev, Sonnet: the contract; the stepper (382k, handed over); the permissions (323k, handed over); two fix rounds; the batch.
- reviewers: domain (high), style; qa: three walks.
