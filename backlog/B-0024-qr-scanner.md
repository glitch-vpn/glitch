# B-0024: There is no QR scanner, and `mobile_scanner` is a dependency nothing uses

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-08-21, the contract audit (38c); checked 2026-10-20
Related: B-0022
Milestone: B-0070 (M4)
Depends on: B-0112
Size: M

## What happens

The contract says any link works as a QR code scanned from the add flow. `pubspec.yaml` declares
`mobile_scanner`, and no file in `lib/` imports it. The scan control reopens the paste field.

## What should happen

On the phone, the add flow's input swaps to the scanner, as the pages draw it; the desktop has no QR.
A scanned code feeds the same parsers as a paste. The scanner is
ZXing-based, its licence checked first, and this card removes `mobile_scanner` in the same change.

## Notes

Decided by the person on 2026-10-20 (D-3): a ZXing-based scanner, not `mobile_scanner`, which pulls
Google's ML Kit on Android.

2026-10-26, the build of B-0112: the top bar still draws a scan icon (`lib/app/home_shell.dart` `onScanQr`) that opens the add stepper, while `docs/map/app-ui.md` says the QR control is hidden until a scanner exists.

## Decisions, 2026-10-26

The person: the camera view becomes a UI-kit card; under it «Enter manually» is the primary text button and Paste becomes an icon button beside it; with camera access off the button is «Allow access» (it asks again; only a permanently refused permission sends the user to the system settings).

## Copy and decisions, 2026-10-27 (round four, approved)

«Camera access is off» / «Доступ к камере выключен», «Allow access» / «Разрешить доступ», «Enter
manually» / «Ввести вручную», «Camera is unavailable» / «Камера недоступна» — the last when there is no
camera or another app holds it, without «Allow access», «Enter manually» staying (q48). A scanned code
goes through the paste's parsers and says what a paste says (q47). No hint text over the camera view.

## Done

14f57c8..8e01b55: the top bar's scan control opens the camera in the add stepper on the phone (`camera`
with `zxing2`, both BSD, no ML Kit, no network code; `mobile_scanner` removed); «Enter manually»,
«Camera access is off» with «Allow access» (asking again, then the system settings once refused for
good), «Camera is unavailable» without it; a read code goes through the paste's parsers. The manifest
adds CAMERA only. Phone only: the desktop keeps the paste field. Walked on d3c7fce1 except decoding a
real QR code, which the person checks.
