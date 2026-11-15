# B-0077: M12: v1 is walked as a user walks it

Domain: repo, vpn, platform, data, copy
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none

## Goal

The release candidate, walked end to end before `v1.0.0` is cut.

## Done when

Every agent flow passes on the release candidate; the person ticks UC-01 to UC-08; the leak walk and the
detection checkers pass on every engine and both platforms; a whole-v1 security review has no open
blocker.

## Depends on

Everything above.

## Cards

- B-0163 Agent flows for A, S, N, I and D
- B-0164 Nothing leaks and nothing detects the tunnel
- B-0165 A real provider's subscription, Remnawave included
- B-0166 Install, update, remove, tray and autostart on Windows
- B-0167 Every locale fits, and the phone works under a finger
- B-0168 A whole-v1 security review against the threat model
- B-0380 A download through a server is walked on Windows with a tunnel up
- B-0025 Where the published pages still need correcting
- B-0181 `routing.md` names a server or group as a rule's outcome, and a chain
- B-0169 The app holds up at scale
- B-0170 A release cut on a fork with no secrets
- B-0188 The Windows kill switch is walked on a VM

From M2 (2026-11-16): the Windows walks of B-0065, B-0066, B-0306, B-0458 and B-0462 (private cards)
need an elevated session with a connected tunnel, and a service of the same release as the plugin the
app pins.
