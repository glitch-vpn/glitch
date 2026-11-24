# B-0547: Invisible characters outside Unicode's format category still reach the screen

Domain: data, app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the security re-review of B-0473 (b0473-second at d67637aa)
Related: B-0294, B-0473

## What happens

The display clamp (`clampedForDisplay` in `lib/core/utils/untrusted_input.dart`) and the spelling of a
received log line drop or spell out every format character (Unicode category Cf) and every control. Some
characters draw as blank without being in Cf, and they pass through as they came:

- U+3164, U+115F and U+FFA0, the Hangul fillers (Lo);
- U+034F, the combining grapheme joiner (Mn);
- U+2800, the blank braille pattern (So).

A server name, a host or a received log line holding one shows a gap, or a name that reads as another.

## What should happen

The clamp also treats as invisible the code points that draw as blank whatever their category:
Unicode's Default_Ignorable_Code_Point property plus the blank braille pattern. Every untrusted string
the clamp already covers gets the same treatment, and the stored value stays as it came.

## How to see it

A subscription server named `aㅤb`, or a log line holding U+2800, received from a TV over the device
link. The row shows a blank where the character is.

## Evidence

The security re-review probed the received log path: U+3164, U+115F, U+FFA0, U+034F and U+2800 pass raw,
while U+E0041, U+0600, U+00AD, U+1D173, U+202E, U+0000 and CR are spelled out.

## Notes

The same class as B-0294, which made the clamp drop Cf. The narrowest fix is one set beside the clamp's
Cf test. The set should be Default_Ignorable_Code_Point (it already covers U+115F, U+3164, U+FFA0 and
U+034F) plus U+2800, not a hand-picked list.
