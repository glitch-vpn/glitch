# B-0613: A glitchvpn:// link sent to the stick shows nothing

Domain: app-ui, platform
Kind: defect
Weight: gets in the way
Found: 2026-12-01, the qa walk of B-0608 on the stick
Related: B-0469

## What happens

On the stick, `adb shell am start` with a `glitchvpn://add/…` link (unreadable, encrypted, or a broken
vless) reaches the running activity («delivered to currently running top-most instance»), but no toast
and no screen follows, not even after a toast that held the D-pad closes. Not yet checked against an
older build, and not checked with a well-formed link.

## What should happen

A link from outside on the TV opens what it opens on the phone, or says why it cannot.

## How to see it

The stick, the app on Home: `adb -s 26919800005961273 shell am start -a android.intent.action.VIEW -d
'glitchvpn://add/<link>' io.github.glitchvpn.debug`.

## Notes

Check a well-formed link first, then the refusals; `test/app/tv_incoming_link_test.dart` covers the
TV's path in tests.
