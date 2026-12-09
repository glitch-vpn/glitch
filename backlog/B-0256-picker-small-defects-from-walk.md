# B-0256: Three small defects the phone walk of flow S found in the picker

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-10-26, the phone walk of M5 (oss ebcaef5, d3c7fce1)
Related: B-0117, B-0116

## What happens

- K10 opens with its search focused and the keyboard up, covering half the list on the phone.
- With the search keyboard up in K11, a tap on a result can land on the summary's Support button and
  open the provider's support link: the sheet moves down as the keyboard hides under the finger.
- With a balancer (Auto) selected, the select-server button's flag slot draws a blank grey box.

## What should happen

Check each against K10, K11 and F5: the search takes focus only when tapped (unless the pages say
otherwise), a tap that hides the keyboard does not reach a control the sheet moved under it, and the
flag slot under Auto shows what F5 draws for a balancer (the globe-lock glyph or nothing).

## Done

ac768e4: K10 and K11 open with the search at rest; a tap on a sheet while the keyboard inset moves (and
300 ms after) is absorbed (`KeyboardSettleGuard`); under a balancer the select-server button shows
`vpn_lock` in the flag slot. The tap-through was not reproduced; the phone walk checks it. The slot for
a server without a country is B-0263.
