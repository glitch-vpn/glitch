# B-0251: The pages offer «Share» for a server of the user's own, which nothing implements

Domain: app-ui, design
Kind: decision
Weight: cosmetic
Found: 2026-10-26, the build of B-0117
Related: B-0117

## What happens

K10–K12 draw «Share» in the menu of the user's own servers; the app has no share and leaves the item
out.

## What should happen

The person decides what Share does (the link as text to the system share sheet, a QR code, or nothing)
before it is drawn and built; until then the item stays out of the app and the pages say so.

## Decision, 2026-10-26

The person: q32 a drawer with the link to copy and its QR, plus a system-share icon button.

## Copy, 2026-10-27 (round four, approved)

Title «Share» / «Поделиться»; rows «Server» / «Сервер», «Link» / «Ссылка»; the system-share icon's label
«Share» / «Поделиться»; no QR caption, no Done, the copy confirmed by the button itself.

## Done

A server of the user's own has Share in its ⋮: K29 as a drawer/sheet (the picker swaps to it under ←,
the advanced table opens it in a container) with the server row, its link (copy confirmed by the button)
and its QR (`qr_flutter`, BSD; `qrPaper`/`qrInk`), and the system share (`share_plus`, BSD, no network
code, reached through `linkSharerProvider`). The Windows debug build links it. Not run on a device; the
shared link keeps the name the server arrived with (B-0275).
