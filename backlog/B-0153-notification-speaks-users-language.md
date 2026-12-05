# B-0153: The notification speaks the user's language

Domain: platform, copy
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0075 (M11)
Depends on: B-0103
Size: S

## What happens

The notification's words are the plugin's English.

## What should happen

The app hands its texts to the plugin in the user's locale.

## Done, 2026-12-05
The notification's texts in six locales are wired on connect and on a language change (B-0087); the M11 audit
found nothing left. Closed.
