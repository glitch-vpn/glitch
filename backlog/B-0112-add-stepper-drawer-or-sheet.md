# B-0112: The add stepper, in its drawer or sheet

Domain: app-ui, data
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: B-0201
Milestone: B-0070 (M4)
Depends on: B-0106, B-0107, B-0110
Size: L

## What happens

`AddConfigSheet` is one paste field in a `showDialog`, and its outcomes are reported by toasts.

## What should happen

K7's steps 1-4 in an F12 drawer on the desktop and an F6 sheet on the phone: empty, config,
subscription, the http warning, fetching, «Subscription Added» and its grid; K6's formats (AS1-AS6,
AP1-AP6, AM1-AM6). The dialog goes.

## Evidence

2026-10-21, the golden pass after B-0018/B-0019: `screen_*-add-config_*.png`: the scrim blurs what is behind it, where the pages allow no blur; the desktop close × sits in a 48 tab hanging outside the panel's top-right corner.

2026-10-21, B-0105: the pages draw a labelled Paste beside QR at one height; the sheet's paste and scan are icon-only for want of a key, and its submit is a block primary where the design's sheets use a full-width secondary.

2026-10-21, the integration of the shared components: K7 (`kit-controls.jsx` `AddConfigStepper`) draws the field first, then a labelled «Paste» beside QR, then Supported formats, then a full-width Add, and no clear ×; the sheet draws icon-only paste, scan and a clear × above the field and no Supported formats.

## Card
Goal: A user adds a subscription or a config through K7's stepper — in an F12 drawer on the desktop and
an F6 sheet on the phone — from an empty home that offers that one way in (B-0111), and closing it over
a recognised subscription link asks first (B-0113). The old dialog goes.
Out of scope: the QR scanner (B-0024, next; the phone's QR button is left out until it lands); a step
for a failed first fetch (B-0049, waiting on the person: a failed fetch closes the stepper and the group
stays with its error, as today); a subscription's details (B-0200/B-0201); links from outside (B-0114,
B-0150).
Domains: app-ui — `lib/features/home/presentation/add_config_sheet.dart` is replaced by the stepper,
the empty home's `no_servers_card.dart` by K3's empty state; home — `HomeNotifier.addSubscription`
awaits the first fetch so step 3 shows «Fetching server configs…» and step 4 the summary (servers,
traffic limit, limit resets, expires — read off the stored subscription row), instead of returning
before it.
Contract: none.
Design: the pages win. `design/cross-platform/kit-controls.jsx` `AddConfigStepper` (steps: '1' empty ·
'2.1' raw config valid · '2.2' subscription link valid · '2.3' http link warning · '3' fetching · '4'
added; field first, then a labelled Paste (and QR on the phone), then Supported formats K6
collapsed/open, then a full-width secondary Add; no clear ×), `ExitDialog` (F13) beside it;
`design/cross-platform/screens-add-config.jsx` registers AS1-AS7, AP1-AP3, AP5, AP6, AM1-AM7 (AP4 does
not exist); the empty homes AS0/AP0/AM0 come from `kit-shell.jsx` EmptyState (dimmed mascot, one
primary button, no status bar). Containers: `lib/core/ui/glitch_drawer.dart` (desktop),
`glitch_sheet.dart` (phone, maxHeight 675, title icon vpn_lock, no close ×),
`glitch_dialog.dart` (F13). Title: `addConfig.title` on steps 1-3, `addConfig.addedTitle` on step 4.
Step 2.1 (raw configs) adds on Add and closes with the existing outcome toast. Step 2.3 keeps Add enabled
with `addConfig.insecureLink` as the field message. The Supported-formats link opens
`glitch-vpn.github.io/docs` in the browser on tap only.
Copy: merged in 5088d32 and ed0edb8 — `home.empty.*`, `addConfig.*` (`formats.*`, `facts.*`, `exit.*`,
`addedTitle`, `fieldPlaceholder`, `insecureLink`, `fetching`, `subscriptionKind`, `valid`, `done`),
reused `addConfig.title`, `addConfig.submit`, `configImport.malformedLink`, `accessibility.paste`,
`accessibility.close`. The old dialog's keys nothing reads afterwards are deleted in all six locales.
Flows: `dart run tool/areas.dart --files <changed files>` names them.
Done when: `flutter analyze` clean; the area tests green; widget tests drive steps 1→2.2→3→4, 2.1, 2.3
and the exit dialog (cancel keeps the link, close discards it); goldens for AS0, AS1, AS3, AS5, AS6,
AS7, AM0, AM1, AM3, AM6, AM7 drawn and read; `dart run tool/areas.dart --check` passes.
Base: oss at ed0edb8

## Done

e68f87c..31fa36c: the stepper in an F12 drawer and an F6 sheet, steps 1 to 4 with the http warning and the summary read off the stored subscription after the first fetch is awaited; the old dialog and its strings are deleted. Not walked live yet; goldens drawn for AS0, AS1, AS3-AS7, AM0-AM7.

## Cost

fullstack, Sonnet, medium: 414k tokens, 191 tool calls, 28 min; no separate review (it ran the style-reviewer itself).
