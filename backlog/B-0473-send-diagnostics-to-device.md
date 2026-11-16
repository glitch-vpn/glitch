# B-0473: Diagnostics, logs and the Inspector can be sent to another device of the user's

Domain: app-ui, data, platform, copy, design
Kind: idea
Weight: gets in the way
Found: 2026-11-16, the person's review of the TV design (B-0469)
Related: B-0469, B-0405

## What happens

A TV has no share target and no file a user can reach, so its diagnostics report (About), its logs and
its Inspector cannot leave the box. The phone and the desktop save or share them through the system.

## What should happen

Each of the three can be sent to the user's phone or desktop app. The same device link carries a
config from the phone to the TV (B-0469, «Receive from phone»): a short-lived listener on the LAN with a
one-time key in a QR, never a first-party endpoint. Nothing leaves the device until the user starts it,
as CLAUDE.md's rule on diagnostics says.

## Notes

The link is one mechanism in both directions; it gets a security review before it is built.
