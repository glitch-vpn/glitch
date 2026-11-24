# B-0559: Send to TV from a server's or a subscription's options

Domain: app-ui, design, copy
Kind: idea
Weight: gets in the way
Found: 2026-11-24, the person, asking why a provider's or own server's options have no Send to TV
Related: B-0473, B-0550

## What happens

Send to TV is offered in one place only: the link in Add configuration's step 1, after which the
person connects to the TV and picks what to send. An own server's options offer Share (a QR code and the
link, which a TV cannot scan), a subscription's offer Details and Rename. Neither offers Send to TV.

## What should happen

Decided by the person, 2026-11-24:
- an own server's options offer «Send to TV» beside Share, and a subscription's options offer it too
  (its address is what goes), on the phone and the desktop;
- it opens Send to TV with that config already chosen; the person still enters the address and code
  or scans the TV's QR, sees «To <TV>» with the host under it, and taps Send. The last tap stays: it is
  where the person sees which TV the config goes to;
- the TV itself is unchanged.

## How to see it

Phone: Home › the server list › an own server's options, or a subscription's.

## Notes

Builds on B-0473's Send to TV step (AM24, AM25) and the one QR scanner. Design first, then code.
