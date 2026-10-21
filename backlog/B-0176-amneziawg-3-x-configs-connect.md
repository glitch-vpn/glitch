# B-0176: AmneziaWG 3.x configs connect

Domain: vpn, data
Kind: idea
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: M
Lands in: libglitchcore, glitch-vpn/docs, then a new ref here

## What happens

The core vendors amneziawg-go `v0.2.15`, which does not read AWG 3.x configs.

## What should happen

The core takes AWG 3.x, core first: amneziawg-go bumped past `v0.2.15`, or a backport onto 2.x, with the
new keys read. The app's `.conf` reader takes the new keys after the ref bump, and `subscription.md`
names them.

## Notes

Decided by the person on 2026-10-20: AWG 3.x is in v1. The person believes a backport from 2 exists;
check upstream before sizing.

## Evidence

2026-10-20: the core pins `github.com/amnezia-vpn/amneziawg-go v0.2.15`; upstream tags `v3.1.20260828`.

2026-10-21, core lane A: amneziawg-go v0.2.15 puts no S4 header junk on keepalive packets (`device/send.go:603-613`), while its receiver strips S4 from every packet and mihomo's fork pads keepalives; with S4 > 0 the native awg engine's keepalives may be dropped by the peer. Send side checked, the rest inferred.

2026-10-21, core lane D (branch `lane-d/awg`): the app's `.conf` reader accepts the nine 3.x keys (HeaderProtectionKey, ContentPaddingAddition, RekeyAfterTime, RekeyTimeout, RejectAfterTime, KeepaliveTimeout, MaxHandshakeAttempts, RandomTrailers, DisableCookies) and a PersistentKeepalive range; `subscription.md` names them and says RandomTrailers and HeaderProtectionKey must match the server, header protection needs S1-S4 of 12 or more, and J1-J3, Itime and `<c>` are not supported on the awg engine.

## Done

core main 97a2a2a: amneziawg-go v3: the nine 3.x keys on the awg engine and on mihomo (version 3), the header key normalised to 32 bytes, timings range-checked on both engines, control characters refused, keepalives padded with S4. `<c>` in I1-I5 is refused by v3: a question for the person. Reviewed (style and core safety in one pass), findings fixed before the push.
