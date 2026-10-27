# B-0294: A server's name and a link's host keep invisible and control characters on screen

Domain: app-ui, data
Kind: defect
Weight: cosmetic
Found: 2026-10-27, the security review of B-0210
Related: B-0210, B-0114
Milestone: B-0070 (M4)

## What happens

`clampedForDisplay` removes bidi overrides and controls but keeps zero-width characters (U+200B, U+200D,
U+2060, U+FEFF), so a host with one shows as a name it is not in the link-from-outside confirmation
(`incoming_link.dart`). A server's name in the lists — from a link's fragment, or `host:port` when it has
none — is not clamped at all, so a bidi override or a control character reaches the row.

## What should happen

Every name and host that came from a link or a subscription is drawn through one display clamp that
drops format characters (Unicode category Cf) and controls, in the lists, the picker, the details and the
confirmation; the stored value stays as it came.
