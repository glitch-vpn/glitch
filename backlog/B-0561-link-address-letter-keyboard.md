# B-0561: The device link's Address field opens a letter keyboard

Domain: app-ui
Kind: defect
Weight: cosmetic
Found: 2026-11-24, the QA walk of B-0473's one QR scanner at oss 9a102214
Related: B-0473

## What happens

On the phone, Send to TV's and Receive from TV's Address field (`192.168.1.22:38919`) opens Gboard's
letter layout in the system language, so typing an address needs the symbols page for every digit,
dot and colon.

## What should happen

The field asks for a keyboard that types an address and port directly (digits, dot and colon), as
the platform offers for such fields, without changing what the field accepts.

## How to see it

Phone: Add configuration › Send to TV, tap Address.

## Done

The Address field asks for `TextInputType.datetime`: on Android that is the number pad that also carries the
dot and the colon, where `url` is the letter layout and a decimal pad has no colon. Not checked on a phone's
Gboard (a device was not to be driven); the field accepts what it did, as before. Test:
`test/core/ui/link_form_test.dart`.
