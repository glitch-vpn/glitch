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

## Notes, 2026-10-21

Lane B (`libglitchcore-wt/lane-b`, branch `lane-b/logs`) was stopped mid-way to save spend; its own
safety review of 463e1ad (the deferred event queue) found no blocker. To carry when it resumes: the queue
has no bound and stays queueing while a sink is slow (`status_sink.go:44-72`, `controller.go:155`): cap
it with drop-oldest for 400/402, or state the never-block contract beside `setStatusSink`. File for the
backlog: queued events can clear a hot-restarted isolate's fresh registration (`status_sink.go:31-35`,
`main.go:81-90, 168-173`; compare-and-clear the port, drop events of a stale sink); `inFFICall` is one
boolean, not a counter (`ffi_helpers.go:3-7`). The commit message names xray's detour forms wrongly:
`==>` is a forced outbound, `->` any router pick, `>>` the catch-all.

## Done

core main f3c68dc: xray's access log runs only for the inspector, all three detour forms read, the service's inspector command applied, and events during an FFI call deferred in order in a capped queue. Reviewed per commit by the core's own safety and style reviewers.
