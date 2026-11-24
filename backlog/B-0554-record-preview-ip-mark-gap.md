# B-0554: K31's preview draws the redaction mark `<ip>` with a gap

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the QA walk of B-0473 at oss dfca8321
Related: B-0473

## What happens

In K31's preview of logs received from the TV (`GlitchRecordPreview`,
`lib/core/ui/glitch_record_preview.dart`), the redaction mark reads «<ip >», with a visible gap before
the closing bracket. Seen on the phone and on Windows. The mark itself is `<ip>`
(`_ipMark`, `lib/data/vpn/record_redaction.dart`), and Copy puts `<ip>` on the clipboard.

## What should happen

The mark draws as it is spelled, in the code face, as in the phone's own log view.

## How to see it

The stick's logs at level Debug, connected for a minute, sent to the phone (Settings › About › Receive
from TV) or to Windows. Look at any line with an address.

## Notes

Suspected: the code font's contextual alternates or a ligature on `<i` / `p>`, or a fallback font for one
of the glyphs. Compare with the phone's own Logs screen, which draws the same text.
