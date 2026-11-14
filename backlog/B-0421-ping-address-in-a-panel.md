# B-0421: The ping address is named for pings and set in a sheet or drawer

Domain: app-ui, copy, design
Kind: defect
Weight: gets in the way
Found: 2026-11-14, the person
Related: B-0391
Milestone: B-0401 (M9)

## What happens

Advanced → Connection holds the core's probe address (B-0391) as «Check address» / «Адрес проверки», an inline
field in the row (K15; NP2, NM33). The person: the name is bad — it reads like the diagnostics' check addresses
— and the address should be set in a sheet or drawer, not in the row.

## What should happen

The person, 2026-11-14:
- The row is «Ping address» / «Адрес для пинга»; its description says the address also checks the connection.
- Advanced only, on the desktop and the phone; Standard draws no row and keeps the stored address in force.
- The row shows the address in force (the default when none is stored) and opens an F6 sheet on the phone, an
  F12 drawer on the desktop, holding the field (the validation message as today), a way back to the default,
  and Save — the shape the app's other one-value settings take in a panel (read how Mode, Engine on the phone
  and the update proxy do it).
- The pages draw it first (K15, NP2, NM33, a frame for the open panel), then the copy (the `settings.checkAddress`
  keys renamed for what they are), then the code.

## Done

The `settings.pingAddress.*` keys («Ping address» / «Адрес для пинга», «Also used to check the connection» /
«Также проверяет соединение», Default / Custom) and the row on both shells opening a drawer or sheet with Default,
Custom and Save; the inline field and its goldens are gone. The panels share `DisposesWith` and the choice row's
label indent.
