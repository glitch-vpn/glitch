# B-0335: The core accepts control characters in a base64-decoded proxy login

Domain: vpn
Kind: defect
Weight: cosmetic
Found: 2026-11-04, the security review of B-0317's app half (verified by running)
Related: B-0317
Milestone: B-0068 (M2)
Lands in: libglitchcore, then the plugin, then this app

## What happens

`socks://YToK@good.example:80` and `http://YToB@good.example:80` decode to a password of `\n` or `\x01`:
no `/` or `@` is written in the userinfo, so `sharelink.Split`'s base64 check never runs, and
`proxylink.credentials` decodes without a control check. Not exploitable today (the configs are built as
structures, the credentials are base64'd into the header), but it breaks the rule that control
characters are refused in every decoded part. The app refuses them already.

## What should happen

`proxylink.credentials` refuses a control character in a decoded login or password, with a test.

## Card
Goal: The core refuses a control character in a base64-decoded proxy login or password, as the app already does.
Out of scope: other link kinds' parts (already checked).
Domains: vpn (libglitchcore `proxylink.credentials`)
Contract: none
Design: none
Copy: none
Flows: none
Done when: the core's gate passes; tests for `socks://YToK@…` and `http://YToB@…` refused
Base: libglitchcore main at 1c1f002

## Done

libglitchcore d31b6b4 in v0.2.11: a decoded login or password with a C0 or C1 control or text that is not
UTF-8 is refused. In the app with pin b1cbeaea. Cost: shared with B-0331.
