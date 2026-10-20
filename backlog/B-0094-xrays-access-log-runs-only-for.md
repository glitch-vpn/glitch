# B-0094: xray's access log runs only for the inspector, and every detour form is read

Domain: vpn
Kind: debt
Weight: blocks a release
Found: 2026-10-20, the v1 implementation plan
Related: none
Milestone: B-0068 (M2)
Depends on: nothing
Size: S
Lands in: libglitchcore, then a new ref here

## What happens

xray's access log runs at log level 0 with the inspector off; its parser reads only ` -> ` lines; the
service's inspector command skips `applyConnInspector`; connection events are dropped during any FFI
call.

## What should happen

The access log runs only while the inspector is on; ` ==> ` and ` >> ` are parsed too; the flag has one
path; nothing is dropped under the FFI lock.
