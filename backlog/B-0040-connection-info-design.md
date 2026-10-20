# B-0040: Connection info has no frames on the pages yet

Domain: design, app-ui
Kind: debt
Weight: gets in the way
Found: 2026-10-20, the design work on «Cross-platform app»
Related: B-0012

## What happens

«Cross-platform app» carries Add Config, server selection and settings, each as a section of frames in
the simple, advanced and phone rows. Connection info — the top strip, the logs, the Routing Inspector
and its detail panel — has none, so it cannot be built against the pages.

## What should happen

The coordinator builds the section from the Figma redesign's connection-info screens, as the other
three were built, with the K cards it needs. The detail panel carries the note that the matched rule is
not supported by the current engine.

## Card

Goal: the Cross-platform app page carries connection info as its fourth flow — the top strip, the logs
with a row inspected, the Routing Inspector with its detail panel — on the advanced desktop and the
phone, so the screen can be built against the pages. With it the transfer from the Figma file is
complete and the file is not opened again.
Out of scope: the app's code (its own card once the frames exist); the simple desktop, which has no
connection-info screen.
Domains: design.
Contract: none.
Design: Figma `l5Kiis8finPGtgMJaxiqPw`, section `200:16267` — advanced Logs `216:10449`, Logs with a row
inspected `218:11015`, Routing inspector `218:11354`, the phone's info screen `233:11269`; components in
`1:2914` (panel `1:2915`, inspectors `1:3217` / `1:3338`, log row, level, verbosity, inspector row, net
attribute, outcome message). The pages' system wins over Figma wherever they differ.
Copy: the frames quote `lib/i18n/en.i18n.json`; new text follows the copy rule.
Flows: none.
Done when: the flow is on the page with its K cards, every frame and card checked at 2× in dark and
light-neutral against the layout rules, `probe_page.py` clean, the digest re-synced.
Base: oss at a1501b6
