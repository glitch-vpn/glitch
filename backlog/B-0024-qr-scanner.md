# B-0024: There is no QR scanner, and `mobile_scanner` is a dependency nothing uses

Domain: app-ui, platform
Kind: debt
Weight: gets in the way
Found: 2026-08-21, the contract audit (38c); checked 2026-10-20
Related: B-0022

## What happens

The contract says any link works as a QR code scanned from the add flow. `pubspec.yaml` declares
`mobile_scanner`, and no file in `lib/` imports it. The scan control reopens the paste field.

## What should happen

On the phone, the add flow's input swaps to the scanner, as the pages draw it; the desktop has no QR.
A scanned code feeds the same parsers as a paste. Until it is built, the dependency goes — delete
rather than deprecate — and returns with the scanner.
