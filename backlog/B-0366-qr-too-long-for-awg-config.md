# B-0366: Sharing an AmneziaWG config throws QrInputTooLongException

Domain: app-ui
Kind: defect
Weight: gets in the way
Found: 2026-11-06, the person's walk of the phone build; `lib/core/ui/glitch_qr_code.dart`
Related: B-0367

## What happens

Opening Share on an AmneziaWG server, whose stored text is a whole config rather than a link, throws
`QrInputTooLongException` and the share container breaks instead of drawing.

## What should happen

Share opens for any server. A payload no QR code can hold draws no code, and Copy and Share still hand
the text over. Whether a word says why there is no code is a question for design and the copywriter.

## How to see it

Share an AmneziaWG server whose config is longer than 2953 bytes (`ShareServerBody`, K29), in the
phone's sheet or the desktop's drawer. How long a real config is was not measured here: a long one is
suspected to come from a server that puts long signature packets in its config.

## Evidence

- `GlitchQrCode._fits` is meant to keep an oversized payload out: it calls `QrValidator.validate` and
  draws nothing unless the status is `valid`. A probe against `qr` 3.0.2 (the version in `pubspec.lock`),
  error correction `L` as in the widget, 2026-11-06: `QrCode.fromData` returns without throwing for
  1000, 2900, 2953, 2954 and 4000 bytes, and `QrImage(qr)` throws `InputTooLongException` from 2954 on.
  The package builds the bit buffer lazily, when the image is made, so `QrValidator` answers `valid`
  for every length and `_fits` never refuses. The exception comes out of `QrImageView`'s painter.
- 2953 bytes is the capacity of version 40 at level `L` in byte mode.
- `test/features/home/share_server_test.dart` has no case with an oversized payload.

## Notes

The fix is to ask the package for the data itself (the image, not the validator) inside a try, or to
compare the UTF-8 length with the version 40 capacity, and to cover it with a test whose payload is just
over the limit. A payload of exactly 2953 bytes must still draw.
