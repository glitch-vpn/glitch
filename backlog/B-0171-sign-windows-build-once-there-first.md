# B-0171: Sign the Windows build once there are first customers

Domain: release
Kind: decision
Weight: gets in the way
Found: 2026-10-20, the v1 implementation plan
Related: none
Depends on: nothing
Size: S

## What happens

The Windows installer and app are unsigned, so SmartScreen warns on install.

## What should happen

When the first customers arrive, a signing step in the release workflow. The candidate is Azure Trusted
Signing, at about $10 a month.

## Notes

Decided by the person on 2026-10-20 (D-5): Windows ships unsigned for now. Not a v1 blocker.
