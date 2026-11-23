# B-0542: Send to TV reads «Code expired» when the link is only cut

Domain: app-ui, data
Kind: defect
Weight: gets in the way
Found: 2026-11-23, the security review of B-0473 part 1b
Related: B-0473

## What happens

When a Send to TV connection is cut after the TV's share arrived — the 10 s connection deadline passing
on a slow device, or the wire dropping — the client ends in `LinkClosed`, and `send_to_tv_flow.dart`
(around line 249) shows it as «Code expired. Press New code on the TV». The TV's code is still live and
no try was counted, so the person is sent to press New code for nothing.

## What should happen

A cut connection reads as what it is, and Connect can be tried again with the same code while the TV
still shows it. Which words it takes is the copywriter's; no string exists for it yet.

## Notes

A cut before the share arrives already reads «TV not reached». The mapping predates part 1b; part 1b
makes a slow handshake on a weak TV more likely to meet the deadline.
