# B-0591: The TV's add step 4 and outside-link confirmation are not built as TV84–TV86 draw them

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-27, the designer of B-0574, drawing TV84–TV86 against the code
Related: B-0574, B-0562, B-0517, B-0469

## What happens

- **Step 4 (B-0562).** The TV puts K7's summary, the masked subscription address and TV63's blocks in
  one `main` column above `Done`, leaving `lead` empty. With `Done` taking the focus on arrival, the
  summary and the address can scroll off the top, and no D-pad stop above Update brings them back
  (the designer's reading; not yet walked).
- **The outside link's confirmation (B-0517).** TV21 reuses the shared `LinkConfirmBody`: a
  subscription shows Show address and Copy, and a server shows a per-server TLS fingerprint select,
  which TV63 and TV66 keep off the TV (no clipboard on the TV; the fingerprint is a general setting
  there). Add at the bottom pushes a long server's Name and Address off the top. B-0517's walks reached
  those controls with the D-pad, so they work; they are off the design, not dead.

## What should happen

As TV84–TV86 draw it: step 4 in two columns like TV63 (the summary and the masked address in `lead`,
TV63's blocks in `main`, `Done` at the band's right end holding the opening focus); the outside
link's confirmation with Add in the band, no Show, Copy or fingerprint on the TV, and `Server` a
reading stop.

## How to see it

The stick: add a subscription through TV18–TV21 to reach step 4; `am start` a made-up
`glitchvpn://import/…` or `glitchvpn://add/…` link to reach the confirmation.

## Notes

Design: TV84–TV86 and the K34 rules (B-0574).

## Card

Goal: The TV's add step 4 and an outside link's confirmation look and walk as TV84–TV86 draw them.
Out of scope: the phone's and the desktop's confirmation and step 4; the link's routing and the input
hold (B-0517, merged); the TLS fingerprint as a general setting (TV66 stays as it is).
Domains: app-ui — `lib/features/home/presentation/tv/tv_add_config.dart` (step 4 and TV21's
confirmation on the TV), the shared `LinkConfirmBody` only through a TV variant or parameters, never a
second confirmation path.
Contract: K7's `AddConfigFlow` and its steps as they are; the TV builds its own layout over the same
flow state, as TV63 does over a subscription.
Design: TV84 (step 4: `lead` the summary and the masked address, `main` TV63's blocks, `Done` at the
band's right end with the opening focus), TV85 (a subscription link: Add in the band, the masked address
without Show or Copy), TV86 (a server link: Add in the band, `Server` a reading stop, no Connection or
fingerprint); the K34 rules; read through `docs/map/design-index.md`.
Copy: none (existing strings).
Flows: AF-01/shells; walked on the stick: step 4 after adding a made-up subscription, and both
confirmations through `am start`.
Done when: `flutter analyze` clean; `dart run tool/areas.dart --check`; the tests the areas tool lists;
D-pad tests for each frame's focus path; goldens of TV84–TV86 tagged with their frame ids; the walk.
Base: oss at abbee2ef.

## Done

ed1df832: step 4 in two columns as TV84 draws it, with K7's summary and the masked address in `lead`,
TV63's blocks in `main` and Done at the band's right end holding the opening focus; an outside link's
confirmation with Add in the band, no Show, Copy or fingerprint on the TV (`LinkConfirmBody` takes
parameters, no second path), and Server one reading stop. 12c52bc1: the tests press the band's actions,
and a long Server block scrolls. Goldens `tv_add_tv84/85/86_*`, tagged with their frames.

The walk on the stick (2026-11-30, `io.github.glitchvpn.debug` built from 12c52bc1) passed all three
steps: step 4 after adding a made-up subscription through TV18–TV21 (↓ Update → Interval → Routing
profile → DNS with the lead column in view, Update refetched, Interval picked and reset, Done back to
Home with the tile kept); a `glitchvpn://add/…` link (Add focused, the address masked with no Show or
Copy, Back adds nothing); a `glitchvpn://import/…` server link with a long path (Server one stop that
↓ scrolls to its end and ↑ back, Back adds nothing). With the system's animations off, ↓ on that Server
block does not scroll in a debug build: an assertion in the shared scroll helper, older than this card
(B-0594).

## Cost

One app build, a coordinator review of the diff, and one QA walk on the stick of about twenty minutes
and 107 tool calls. The runner did not report the build's tokens.
