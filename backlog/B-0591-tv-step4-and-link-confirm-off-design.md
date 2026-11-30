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
